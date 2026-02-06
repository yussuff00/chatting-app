import 'package:chatting/components/custom_alert.dart';
import 'package:chatting/components/customized_btn.dart';
import 'package:chatting/components/customized_field.dart';
import 'package:chatting/components/customized_loading.dart';
import 'package:chatting/core/services/auth_services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final TextEditingController _controller = TextEditingController();
  final AuthServices _auth = AuthServices();
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(),
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  "Reset Your Password",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.tertiary,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Gap(25),
                CustomizedField(
                  hint: 'Email',
                  controller: _controller,
                  textInputType: TextInputType.emailAddress,
                ),
                Gap(15),
                CustomizedBtn(
                  onPressed: () async {
                    if (_controller.text.isNotEmpty) {
                      try {
                        setState(() {
                          isLoading = true;
                        });
                        await _auth.resetPassword(_controller.text);
                        setState(() {
                          isLoading = false;
                        });
                        CustomAlert.show(
                          context: context,
                          message:
                              'check your email and click on the link we sent you to reset your password.',
                          title: 'Email Sent',
                          type: AlertType.success,
                        );
                      } catch (e) {
                        setState(() {
                          isLoading = false;
                        });
                        print('reset password err: $e');
                      }
                    }
                  },
                  title: Text('Send mail'),
                ),
              ],
            ),
          ),
        ),
        isLoading ? CustomizedLoading() : SizedBox.shrink(),
      ],
    );
  }
}
