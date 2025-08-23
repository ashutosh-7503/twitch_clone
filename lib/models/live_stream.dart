
// ignore_for_file: public_member_api_docs, sort_constructors_first
class LiveStream {
  final String title;
  final String imageUrl;
  final String uid;
  final String username;
  final DateTime startedAt;
  final int viewers;
  final String channelId;
  LiveStream({
    required this.title,
    required this.imageUrl,
    required this.uid,
    required this.username,
    required this.viewers,
    required this.channelId,
    required this.startedAt,
  });


  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'title': title,
      'image_url': imageUrl,
      'uid': uid,
      'username': username,
      'started_at': startedAt.toIso8601String(),
      'viewers': viewers,
      'channel_id': channelId,
    };
  }

  factory LiveStream.fromMap(Map<String, dynamic> map) {
    return LiveStream(
      title: map['title'] as String,
      imageUrl: map['image_url'] as String,
      uid: map['uid'] as String,
      username: map['username'] as String,
      startedAt: DateTime.parse(map['started_at'] as String),
      viewers: map['viewers'] as int,
      channelId: map['channel_id'] as String,
    );
  }

}
