import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:twitch_clone/models/live_stream.dart';
import 'package:twitch_clone/repositories/database_repo.dart';
import 'package:twitch_clone/screens/braoadcast_screen.dart';
import 'package:twitch_clone/widgets/loader.dart';
// import 'package:timeago/timeago.dart' as timeago;

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10).copyWith(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            const Text(
              'Live Streams',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
            ),
            const SizedBox(height: 16),
            StreamBuilder(
              stream: Supabase.instance.client
                  .from('live_streams')
                  .stream(primaryKey: ['id']),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Loader();
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                // if (!snapshot.hasData) return Loader();
                final liveStreams = (snapshot.data)!
                    .map((e) => LiveStream.fromMap(e))
                    .toList();
                return Expanded(
                  child: ListView.builder(
                    itemCount: liveStreams.length,
                    itemBuilder: (context, index) {
                      final liveStream = liveStreams[index];
                      return InkWell(
                        onTap: () {
                          DatabaseRepo().updateViewCount(
                            liveStream.channelId,
                            true,
                          );
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => BraoadcastScreen(
                                isBroadCaster: false,
                                channelId: liveStream.channelId,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          height: size.height * 0.14,
                          margin: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AspectRatio(
                                aspectRatio: 16 / 9,
                                child: Image.network(liveStream.imageUrl),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      liveStream.title,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 22,
                                      ),
                                    ),
                                    Text(
                                      liveStream.username,
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    Text(
                                      '${liveStream.viewers} watching',
                                      maxLines: 1,
                                      overflow: TextOverflow.fade,
                                    ),
                                    Text(
                                      'Started At ${(liveStream.startedAt)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
