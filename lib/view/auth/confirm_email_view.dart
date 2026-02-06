import 'package:chatting/components/custom_alert.dart';
import 'package:chatting/components/customized_btn.dart';
import 'package:chatting/components/customized_loading.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class ConfirmEmailView extends StatefulWidget {
  final String email;
  const ConfirmEmailView({super.key, required this.email});

  @override
  State<ConfirmEmailView> createState() => _ConfirmEmailViewState();
}

class _ConfirmEmailViewState extends State<ConfirmEmailView> {
  bool isLoading = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'confirm Your Email',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.tertiary,
                    fontWeight: FontWeight.bold,
                    fontSize: 26,
                  ),
                ),
                Text(
                  textAlign: TextAlign.center,
                  'Please go to your Email: ${widget.email}, And click on the link we sent you.',
                  style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Gap(15),
                CustomizedBtn(
                  onPressed: () async {
                    setState(() {
                      isLoading = true;
                    });
                    final user = FirebaseAuth.instance.currentUser;
                    if (user != null) {
                      await user.reload();
                      if (user.emailVerified) {
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          'addUsername',
                          (_) => false,
                        );
                        setState(() {
                          isLoading = false;
                        });
                      } else {
                        setState(() {
                          isLoading = false;
                        });
                        CustomAlert.show(
                          context: context,
                          message: 'Please verify your email',
                          title: 'Email is not verified',
                          type: AlertType.error,
                        );
                      }
                    }
                  },
                  title: Text('I have verified my email'),
                ),
              ],
            ),
          ),
          isLoading ? CustomizedLoading() : SizedBox.shrink(),
        ],
      ),
    );
  }
}
