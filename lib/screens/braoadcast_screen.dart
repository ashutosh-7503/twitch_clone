import 'dart:convert';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:twitch_clone/config/app_id.dart';
import 'package:twitch_clone/provider/user_provider.dart';
import 'package:twitch_clone/repositories/database_repo.dart';
import 'package:twitch_clone/screens/home_screen.dart';
import 'package:twitch_clone/utils/colors.dart';
import 'package:twitch_clone/utils/utils.dart';
import 'package:twitch_clone/widgets/chat.dart';
import 'package:twitch_clone/widgets/loader.dart';
import 'package:http/http.dart' as http;

class BraoadcastScreen extends StatefulWidget {
  final bool isBroadCaster;
  final String channelId;
  const BraoadcastScreen({
    super.key,
    required this.isBroadCaster,
    required this.channelId,
  });

  @override
  State<BraoadcastScreen> createState() => _BraoadcastScreenState();
}

class _BraoadcastScreenState extends State<BraoadcastScreen> {
  late final RtcEngine _engine;
  List<int> remoteUids = [];
  String baseUrl = "https://agora-token-server-8ien.onrender.com";
  String? token;
  bool _isLeaving = false;
  bool switchCam = true;
  bool isMuted = false;
  bool isScreenSharing = false;

  @override
  void initState() {
    super.initState();
    _initEngine();
  }

  @override
  void dispose() {
    _engine.release();
    super.dispose();
  }

  Future<void> getToken() async {
    final res = await http.get(
      Uri.parse('$baseUrl/rtc-token?channelName=${widget.channelId}&uid=0'),
    );
    if (res.statusCode == 200) {
      token = res.body;
      token = jsonDecode(token!)['rtcToken'];
    } else {
      debugPrint(res.body);
      // ignore: use_build_context_synchronously
      showSnackBar(context, 'Failed');
    }
  }

  void _initEngine() async {
    _engine = createAgoraRtcEngine();
    await _engine.initialize(RtcEngineContext(appId: appId));
    _addListeners();

    await _engine.enableVideo();
    await _engine.setChannelProfile(
      ChannelProfileType.channelProfileLiveBroadcasting,
    );
    _engine.setClientRole(
      role: widget.isBroadCaster
          ? ClientRoleType.clientRoleBroadcaster
          : ClientRoleType.clientRoleAudience,
    );
    
    // Start preview for the broadcaster to see their own camera feed
    if (widget.isBroadCaster) {
      await _engine.startPreview();
    }

    _join();
  }

  void _join() async {
    await getToken();
    if (defaultTargetPlatform == TargetPlatform.android) {
      await [Permission.camera, Permission.microphone].request();
    }
    
    // Set up channel media options based on role
    ChannelMediaOptions options = ChannelMediaOptions(
      clientRoleType: widget.isBroadCaster
          ? ClientRoleType.clientRoleBroadcaster
          : ClientRoleType.clientRoleAudience,
      channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
    );
    
    // Join channel
    await _engine.joinChannel(
      token: token!,
      channelId: widget.channelId,
      uid: 0,
      options: options,
    );
  }

  void _addListeners() {
    _engine.registerEventHandler(
      RtcEngineEventHandler(
        onJoinChannelSuccess: (connection, elapsed) {
          debugPrint(
            "Joined channel: ${connection.channelId}, uid: ${connection.localUid}",
          );
        },
        onUserJoined: (connection, remoteUid, elapsed) {
          debugPrint("Remote user $remoteUid joined");
          // Add remote user to the list
          setState(() {
            remoteUids.add(remoteUid);
          });
        },
        onUserOffline: (connection, remoteUid, reason) {
          debugPrint("Remote user $remoteUid left");
          setState(() {
            remoteUids.removeWhere((el) => el == remoteUid);
          });
          if (!widget.isBroadCaster) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              HomeScreen.routeName,
              (route) => false,
            );
          }
        },
        onRemoteVideoStateChanged: (connection, remoteUid, state, reason, elapsed) {
          debugPrint("Remote video state changed for uid: $remoteUid, state: $state");
          if (state == RemoteVideoState.remoteVideoStateStopped || state == RemoteVideoState.remoteVideoStateFailed) {
            // Remove the video stream if it's stopped or failed
            setState(() {
              remoteUids.removeWhere((el) => el == remoteUid);
            });
          } else if (state == RemoteVideoState.remoteVideoStateStarting) {
            // Add the UID if it's a new video stream and not already in the list
            if (!remoteUids.contains(remoteUid)) {
              setState(() {
                remoteUids.add(remoteUid);
              });
            }
          }
        },
        onLeaveChannel: (connection, stats) {
          debugPrint('$stats');
          setState(() {
            remoteUids.clear();
          });
        },
        onTokenPrivilegeWillExpire: (connection, token) async {
          await getToken();
          await _engine.renewToken(token);
        },
      ),
    );
  }

  Future<void> _leaveChannel() async {
    await _engine.leaveChannel();
    // ignore: use_build_context_synchronously
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    if ('${userProvider.user.uid}${userProvider.user.username}' ==
        widget.channelId) {
      await DatabaseRepo().endLiveStream(widget.channelId);
    } else {
      await DatabaseRepo().updateViewCount(widget.channelId, false);
    }
  }

  void _switchCamera() {
    _engine.switchCamera().then((val) {
      setState(() {
        switchCam = !switchCam;
      });
    });
  }

  void onToggleMute() async {
    setState(() {
      isMuted = !isMuted;
    });
    await _engine.muteLocalAudioStream(isMuted);
  }

  void _toggleScreenShare() async {
    if (isScreenSharing) {
      // Stop screen share and go back to camera
      await _engine.stopScreenCapture();
      await _engine.updateChannelMediaOptions(const ChannelMediaOptions(
        publishCameraTrack: true,
        publishScreenTrack: false,
      ));
      await _engine.startPreview();
    } else {
      // Start screen share
      await _engine.stopPreview(); // Stop the camera preview before starting screen share
      await _engine.updateChannelMediaOptions(const ChannelMediaOptions(
        publishCameraTrack: false,
        publishScreenTrack: true,
      ));

      await _engine.startScreenCapture(
        const ScreenCaptureParameters2(
          captureAudio: true,
          captureVideo: true,
          videoParams: ScreenVideoParameters(
            dimensions: VideoDimensions(width: 1280, height: 720),
            frameRate: 15,
            bitrate: 0,
          ),
          audioParams: ScreenAudioParameters(sampleRate: 44100, channels: 2),
        ),
      );
    }

    setState(() {
      isScreenSharing = !isScreenSharing;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = Provider.of<UserProvider>(context).user;
    return PopScope(
      canPop: false,
      // ignore: deprecated_member_use
      onPopInvoked: (didPop) async {
        if (didPop) {
          return;
        }
        if (_isLeaving) {
          return;
        }
        setState(() {
          _isLeaving = true;
        });
        await _leaveChannel();
        if (mounted) {
          // ignore: use_build_context_synchronously
          Navigator.pushReplacementNamed(context, HomeScreen.routeName);
        }
      },
      child: Scaffold(
        body: _isLeaving
            ? const Loader()
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Column(
                  children: [
                    _renderVideo(user),
                    const SizedBox(height: 20),
                    if ('${user.uid}${user.username}' == widget.channelId)
                      Row(
                        children: [
                          InkWell(
                            onTap: _switchCamera,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: buttonColor,
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Text('Switch Camera'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: onToggleMute,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: buttonColor,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(isMuted ? 'Unmute' : 'Mute'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: _toggleScreenShare,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                color: buttonColor,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  isScreenSharing
                                      ? 'Stop Screen Share'
                                      : 'Start Screen Share',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    Expanded(child: Chat(channelId: widget.channelId)),
                  ],
                ),
              ),
      ),
    );
  }

  _renderVideo(user) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: '${user.uid}${user.username}' == widget.channelId
          ? isScreenSharing
              ? AgoraVideoView(
                  controller: VideoViewController(
                    rtcEngine: _engine,
                    canvas: const VideoCanvas(
                      uid: 0,
                      sourceType: VideoSourceType.videoSourceScreen,
                    ),
                    useFlutterTexture: true,
                  ),
                )
              : AgoraVideoView(
                  controller: VideoViewController(
                    rtcEngine: _engine,
                    canvas: const VideoCanvas(uid: 0),
                  ),
                )
          : remoteUids.isNotEmpty
              ? AgoraVideoView(
                  controller: VideoViewController.remote(
                    rtcEngine: _engine,
                    canvas: VideoCanvas(uid: remoteUids[0]),
                    connection: RtcConnection(channelId: widget.channelId),
                  ),
                )
              : const Loader(),
    );
  }
}