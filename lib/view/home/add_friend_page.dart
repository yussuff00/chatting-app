import 'package:chatting/components/customized_btn.dart';
import 'package:chatting/components/customized_field.dart';
import 'package:chatting/components/customized_loading.dart';
import 'package:chatting/core/services/chat_services.dart';
import 'package:flutter/material.dart';

class AddFriendPage extends StatefulWidget {
  const AddFriendPage({super.key});

  @override
  State<AddFriendPage> createState() => _AddFriendPageState();
}

class _AddFriendPageState extends State<AddFriendPage> {
  final TextEditingController usernameController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool isLoading = false;

  @override
  void dispose() {
    usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(title: const Text('Add Friend'), centerTitle: true),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  CustomizedField(
                    hint: 'Enter a username',
                    controller: usernameController,
                    textInputType: TextInputType.text,
                  ),
                  const SizedBox(height: 20),
                  CustomizedBtn(
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        setState(() {
                          isLoading = true;
                        });

                        try {
                          await ChatServices().addFriendByUsername(
                            usernameController.text.trim(),
                            context,
                          );
                          usernameController.clear();
                          setState(() {
                            isLoading = false;
                          });
                        } catch (e) {
                          setState(() {
                            isLoading = false;
                          });
                        }
                      }
                    },
                    color: Color(0xff3E9341),
                    title: Text(
                      'Add',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        isLoading ? CustomizedLoading() : SizedBox.shrink(),
      ],
    );
  }
}
