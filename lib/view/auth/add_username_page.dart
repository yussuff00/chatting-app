import 'package:chatting/components/app_icon.dart';
import 'package:chatting/components/customized_btn.dart';
import 'package:chatting/components/customized_field.dart';
import 'package:chatting/components/customized_loading.dart';
import 'package:chatting/components/custom_alert.dart';
import 'package:chatting/core/services/chat_services.dart';
import 'package:chatting/core/services/fire_store_services.dart';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class AddUsernamePage extends StatefulWidget {
  const AddUsernamePage({super.key});

  @override
  State<AddUsernamePage> createState() => _AddUsernamePageState();
}

class _AddUsernamePageState extends State<AddUsernamePage> {
  final TextEditingController usernmaeController = TextEditingController();
  bool isLoading = false;
  final ChatServices _service = ChatServices();
  final FireStoreServices _fireStore = FireStoreServices();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool validateUsername(String? value) {
    if (value == null || value.trim().isEmpty) return false;
    String trimmed = value.trim();
    return RegExp(r'^[a-zA-Z0-9_]{3,15}$').hasMatch(trimmed);
  }

  @override
  void initState() {
    super.initState();
    print(
      FirebaseAuth.instance.currentUser != null
          ? "User is Signed in"
          : "User is not Signed in",
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => FocusScope.of(context).unfocus(), // remove focus
      child: Scaffold(
        body: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppIcon(),
                    const Gap(15),
                    Text(
                      "Please Add a Username",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.tertiary,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const Gap(20),
                    CustomizedField(
                      hint: "Username",
                      controller: usernmaeController,
                      textInputType: TextInputType.text,
                    ),
                    const Gap(20),
                    CustomizedBtn(
                      title: const Text("Add Username"),
                      onPressed: () async {
                        String username = usernmaeController.text.trim();
                        if (validateUsername(username)) {
                          setState(() {
                            isLoading = true;
                          });
                          try {
                            await _fireStore.addUsername(
                              username: username.toLowerCase(),
                              uid: FirebaseAuth.instance.currentUser!.uid,
                            );

                            Navigator.pushReplacementNamed(context, 'home');
                          } catch (e) {
                            if (e.toString().contains('USERNAME_EXISTS')) {
                              CustomAlert.show(
                                context: context,
                                message:
                                    "Username is already taken. please, try something else.",
                                type: AlertType.error,
                                confirmText: "OK",
                                onConfirm: () {},
                                title: 'Not Avilable Username',
                              );
                            }
                          } finally {
                            setState(() => isLoading = false);
                          }
                        } else {
                          CustomAlert.show(
                            context: context,
                            message:
                                "Username must be 3-15 characters and contain only letters, numbers, or _",
                            type: AlertType.error,
                            confirmText: "OK",
                            onConfirm: () {},
                            title: 'Invalid Username',
                          );
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            isLoading ? CustomizedLoading() : SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
