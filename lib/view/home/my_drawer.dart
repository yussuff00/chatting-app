import 'package:chatting/components/app_icon.dart';
import 'package:chatting/components/question_dialog.dart';
import 'package:chatting/view/home/profile_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class MyDrawer extends StatefulWidget {
  final String name;
  final String username;
  final String email;
  const MyDrawer({
    super.key,
    required this.name,
    required this.username,
    required this.email,
  });

  @override
  State<MyDrawer> createState() => _MyDrawerState();
}

class _MyDrawerState extends State<MyDrawer> {
  Widget buildOption(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.tertiary),
        title: Text(
          title,
          style: TextStyle(
            color: Theme.of(context).colorScheme.tertiary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,

      child: Column(
        children: [
          Gap(100),

          AppIcon(),
          Gap(50),

          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProfilePage(
                    name: widget.name,
                    username: widget.username,
                    email: widget.email,
                  ),
                ),
              );
            },
            child: buildOption("P R O F I L E", Icons.person),
          ),
          InkWell(
            onTap: () {
              Navigator.of(context).pushNamed("setting");
            },
            child: buildOption("S E T T I N G", Icons.settings),
          ),
          InkWell(
            onTap: () {
              QuestionDialog.show(
                context: context,
                title: "Are you sure?",
                message: "Are you sure you want to sign out?",
                onYes: () {
                  FirebaseAuth.instance.signOut();
                  Navigator.of(
                    context,
                  ).pushNamedAndRemoveUntil("login", (_) => false);
                },
              );
            },
            child: buildOption("L O G  O U T", Icons.logout),
          ),
        ],
      ),
    );
  }
}
