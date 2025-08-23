import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// import 'package:twitch_clone/provider/user_provider.dart';
import 'package:twitch_clone/repositories/database_repo.dart';
import 'package:twitch_clone/utils/colors.dart';
import 'package:twitch_clone/widgets/loader.dart';

class Chat extends StatefulWidget {
  final String channelId;
  const Chat({super.key, required this.channelId});

  @override
  State<Chat> createState() => _ChatState();
}

class _ChatState extends State<Chat> {
  final _controller = TextEditingController();
  @override
  Widget build(BuildContext context) {
    // final userProvider = Provider.of<UserProvider>(context).user;
    // final size = MediaQuery.of(context).size;
    return SizedBox(
      width: double.infinity,
      child: Column(
        children: [
          Expanded(
            child: StreamBuilder<dynamic>(
              stream: Supabase.instance.client
                  .from('comments')
                  .stream(primaryKey: ['id']).eq('channel_id', widget.channelId)
                  .order('created_at'),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Loader();
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                if (!snapshot.hasData) return Loader();


                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No comments yet'));
                }
                final comments = snapshot.data;
                return ListView.builder(
                  reverse: true,
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    return ListTile(
                      leading: const Icon(Icons.person),
                      title: Text(comment['username'] ?? 'Unknown'),
                      subtitle: Text(comment['message']),
                    );
                  },
                );
              },
            ),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: 'Type a message...',
                    border: OutlineInputBorder(
                      borderSide: BorderSide(color: buttonColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: buttonColor),
                    ),
                  ),
                  onSubmitted: (value) {
                    DatabaseRepo().chat(
                      _controller.text.trim(),
                      widget.channelId,
                      context,
                    );
                    _controller.clear();
                  },
                ),
              ),
              IconButton(
                icon: const Icon(Icons.send),
                onPressed: () async {
                  DatabaseRepo().chat(
                    _controller.text.trim(),
                    widget.channelId,
                    context,
                  );
                  _controller.clear();
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
