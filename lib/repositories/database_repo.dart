import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:twitch_clone/errors/exception.dart';
import 'package:twitch_clone/models/live_stream.dart';
import 'package:twitch_clone/provider/user_provider.dart';
import 'package:twitch_clone/repositories/storage_repository.dart';
import 'package:twitch_clone/utils/utils.dart';

class DatabaseRepo {
  final _storageRep = StorageRepository();
  final _supabaseClient = Supabase.instance.client;
  Future<String> startLiveStream(
    BuildContext context,
    String title,
    Uint8List? image,
  ) async {
    final user = Provider.of<UserProvider>(context, listen: false).user;
    String channelId = '';
    try {
      if (title.isNotEmpty && image != null) {
        String thumbnail = await _storageRep.uploadImageToStorage(
          image,
          user.uid,
        );
        channelId = '${user.uid}${user.username}';
        LiveStream liveStream = LiveStream(
          title: title,
          imageUrl: thumbnail,
          uid: user.uid,
          username: user.username,
          viewers: 0,
          channelId: channelId,
          startedAt: DateTime.now(),
        );
        final response = await _supabaseClient
            .from('live_streams')
            .select('channel_id')
            .eq('channel_id', channelId)
            .maybeSingle();
        if (response != null) {
          throw ServerException(message: 'Two live streams not possible');
        }
        await _supabaseClient.from('live_streams').insert(liveStream.toMap());
      }
    } on ServerException catch (e) {
      // ignore: use_build_context_synchronously
      debugPrint(e.message);
      // ignore: use_build_context_synchronously
      showSnackBar(context, e.message);
    } catch (e) {
      // ignore: use_build_context_synchronously
      debugPrint(e.toString());
      // ignore: use_build_context_synchronously
      showSnackBar(context, e.toString());
    }
    return channelId;
  }

  Future<void> endLiveStream(String channelId) async {
    try {
      await _supabaseClient
          .from('live_streams')
          .delete()
          .eq('channel_id', channelId);
    } on PostgrestException catch (e) {
      debugPrint(e.message);
    }
  }

  Future<void> updateViewCount(String channelId, bool isIncrease) async {
    try {
      final res = await _supabaseClient.rpc(
        'update_viewers',
        params: {'channel_id': channelId, 'is_increase': isIncrease},
      );
      if (res.error != null) {
        throw res.error.toString();
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future<void> chat(String message, String channelId, BuildContext context) async{
    final user = Provider.of<UserProvider>(context,listen: false).user;
    try {
     await  _supabaseClient.from('comments').insert({
        'channel_id': channelId,
        'message': message,
        'username': user.username,
        'user_id': user.uid,
      });
    } on PostgrestException catch (e) {
      // ignore: use_build_context_synchronously
      showSnackBar(context, e.message);
    }
  }
}
