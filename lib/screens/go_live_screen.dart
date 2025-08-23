import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:twitch_clone/repositories/database_repo.dart';
import 'package:twitch_clone/screens/braoadcast_screen.dart';
import 'package:twitch_clone/utils/colors.dart';
import 'package:twitch_clone/utils/utils.dart';
import 'package:twitch_clone/widgets/custom_button.dart';
import 'package:twitch_clone/widgets/custom_text_field.dart';
import 'package:twitch_clone/widgets/loader.dart';

class GoLiveScreen extends StatefulWidget {
  const GoLiveScreen({super.key});

  @override
  State<GoLiveScreen> createState() => _GoLiveScreenState();
}

class _GoLiveScreenState extends State<GoLiveScreen> {
  bool _isLoading = false;
  final _titleController = TextEditingController();
  Uint8List? image;

  void goLive() async {
    setState(() {
      _isLoading = true;
    });
    String channelId = await DatabaseRepo().startLiveStream(
      context,
      _titleController.text.trim(),
      image,
    );
    setState(() {
      _isLoading = false;
    });
    if (channelId.isNotEmpty) {
      // ignore: use_build_context_synchronously
      // showSnackBar(context, 'Live stream started');
      // ignore: use_build_context_synchronously
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              BraoadcastScreen(isBroadCaster: true, channelId: channelId),
        ),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            children: [
              GestureDetector(
                onTap: () async {
                  // debugPrint('tapped');
                  Uint8List? pickedImage = await pickImage();
                  if (pickedImage != null) {
                    setState(() {
                      image = pickedImage;
                    });
                  }
                },
                child: image != null
                    ? SizedBox(height: 300, child: Image.memory(image!))
                    : DottedBorder(
                        options: RoundedRectDottedBorderOptions(
                          radius: Radius.circular(10),
                          dashPattern: const [10, 4],
                          strokeCap: StrokeCap.round,
                          color: buttonColor,
                        ),
                        child: Container(
                          height: 300,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: buttonColor.withAlpha(13),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.folder_outlined,
                                color: buttonColor,
                                size: 40,
                              ),
                              const SizedBox(height: 15),
                              Text(
                                'Select your thumbnail',
                                style: TextStyle(fontSize: 15),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              CustomTextField(controller: _titleController, hintText: 'Title'),
              const SizedBox(height: 16),
              _isLoading
                  ? const Loader()
                  : CustomButton(
                      text: 'Go live',
                      color: buttonColor,
                      onTapped: goLive,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
