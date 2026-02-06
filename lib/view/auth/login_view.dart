import 'package:chatting/components/app_icon.dart';
import 'package:chatting/components/customized_loading.dart';
import 'package:chatting/core/services/auth_services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:chatting/components/customized_btn.dart';
import 'package:chatting/components/customized_field.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passController = TextEditingController();
  GlobalKey<FormState> globalKey = GlobalKey();
  AuthServices authServices = AuthServices();
  final AuthServices _authServices = AuthServices();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    print(FirebaseAuth.instance.app.name);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: Center(
          child: Form(
            key: globalKey,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AppIcon(),
                        Gap(30),
                        Text(
                          "Welcome Back, You Have Been Missed!",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.tertiary,
                          ),
                        ),
                        Gap(30),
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
                        Gap(10),
                        Align(
                          alignment: Alignment.topRight,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.pushNamed(context, 'resetPass');
                            },
                            child: Text(
                              "Forget Password?",
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.tertiary,
                              ),
                            ),
                          ),
                        ),
                        Gap(20),
                        CustomizedBtn(
                          onPressed: () async {
                            if (globalKey.currentState!.validate()) {
                              try {
                                setState(() {
                                  isLoading = true;
                                });
                                await _authServices.signinWithEmail(
                                  emailController.text,
                                  passController.text,
                                  context,
                                );
                                setState(() {
                                  isLoading = false;
                                });
                              } catch (e) {
                                setState(() {
                                  isLoading = false;
                                  print("Sign-in error: $e");
                                });
                              }
                            }
                          },
                          title: Text("Login"),
                        ),
                        Gap(20),
                        CustomizedBtn(
                          color: Theme.of(context).colorScheme.secondary,
                          onPressed: () async {
                            setState(() {
                              isLoading = true;
                            });
                            await authServices.signInWithGoogle(context);
                            setState(() {
                              isLoading = false;
                            });
                          },
                          title: Text(
                            "Sign-in with Google",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Gap(20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Have No Account? ",
                              style: TextStyle(color: Colors.grey.shade400),
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.pushReplacementNamed(
                                  context,
                                  "signup",
                                );
                              },
                              child: Text(
                                "Sign Up",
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
                isLoading ? CustomizedLoading() : SizedBox.shrink(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
