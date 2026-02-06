import 'package:chatting/components/custom_alert.dart';
import 'package:chatting/components/customized_loading.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:chatting/components/customized_btn.dart';
import 'package:chatting/components/customized_field.dart';
import 'package:chatting/core/services/auth_services.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passController = TextEditingController();
  TextEditingController confirmPassController = TextEditingController();
  GlobalKey<FormState> globalKey = GlobalKey();
  AuthServices authServices = AuthServices();
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: Form(
                  key: globalKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_rounded,
                          size: 55,
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                        Text(
                          "Create Your Personal Account.",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                        ),
                        Gap(30),
                        CustomizedField(
                          hint: "Name",
                          controller: nameController,
                          textInputType: TextInputType.text,
                        ),
                        Gap(15),
                        CustomizedField(
                          hint: "Email",
                          controller: emailController,
                          textInputType: TextInputType.emailAddress,
                        ),
                        Gap(15),

                        CustomizedField(
                          hint: "Password",
                          controller: passController,
                          textInputType: TextInputType.visiblePassword,
                          obscureText: true,
                        ),
                        Gap(20),
                        CustomizedField(
                          hint: "Confirm Password",
                          controller: confirmPassController,
                          textInputType: TextInputType.visiblePassword,
                          obscureText: true,
                        ),
                        Gap(20),
                        CustomizedBtn(
                          onPressed: () async {
                            if (globalKey.currentState!.validate()) {
                              if (passController.text !=
                                  confirmPassController.text) {
                                CustomAlert.show(
                                  context: context,
                                  message: 'Passwords does not match',
                                  title: 'Password Error',
                                  type: AlertType.error,
                                );
                              } else {
                                try {
                                  setState(() {
                                    isLoading = true;
                                  });
                                  await authServices.signUp(
                                    emailController.text,
                                    passController.text,
                                    nameController.text,
                                    context,
                                  );
                                  setState(() {
                                    isLoading = false;
                                  });
                                } catch (e) {
                                  setState(() {
                                    isLoading = false;
                                  });
                                }
                              }
                            }
                          },
                          title: Text("Sign Up"),
                        ),
                        Gap(20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Already Have an Account? ",
                              style: TextStyle(color: Colors.grey.shade400),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushReplacementNamed(
                                  context,
                                  "login",
                                );
                              },
                              child: Text(
                                "Sign in",
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.tertiary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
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
