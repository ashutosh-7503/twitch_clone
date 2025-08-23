import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:twitch_clone/errors/exception.dart';

class StorageRepository {
  final _supabaseClient = Supabase.instance.client;
  Future<String> uploadImageToStorage(Uint8List image, String uid) async {
    try {
      await _supabaseClient.storage
          .from('thumbnails')
          .uploadBinary(
            '$uid/thumbnail.png',
            image,
            fileOptions: const FileOptions(upsert: true),
          );
      final publicUrl = _supabaseClient.storage
          .from('thumbnails')
          .getPublicUrl('$uid/thumbnail.png');
      print(publicUrl);
      return publicUrl;
    } on StorageException catch (e) {
      throw ServerException(message: e.message);
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
