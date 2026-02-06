import 'package:chatting/components/my_snackbar.dart';
import 'package:chatting/components/question_dialog.dart';
import 'package:chatting/core/services/chat_services.dart';
import 'package:chatting/view/home/chat_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AllUsersListView extends StatefulWidget {
  final AsyncSnapshot<QuerySnapshot> snapshot;
  const AllUsersListView({super.key, required this.snapshot});

  @override
  State<AllUsersListView> createState() => _AllUsersListViewState();
}

class _AllUsersListViewState extends State<AllUsersListView> {
  void optionsDialog(String friendID, String name, BuildContext context) {
    final parentContext = context;

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                QuestionDialog.show(
                  context: parentContext,
                  title: 'Are You Sure?',
                  message: 'Are you sure you want to unfriend $name',
                  onYes: () async {
                    await ChatServices().unfriend(parentContext, friendID);
                    await ChatServices().clearChat(
                      FirebaseAuth.instance.currentUser!.uid,
                      friendID,
                    );

                    if (!mounted) return;

                    MySnackBar.show(
                      parentContext,
                      'Unfriend $name successfully',
                    );
                  },
                );
              },
              child: const Text(
                'Unfriend',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: widget.snapshot.data!.docs.map((DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        return Column(
          children: [
            InkWell(
              onLongPress: () {
                print('Long Press');
                optionsDialog(data['uid'], data['name'], context);
              },
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        ChatPage(username: data["username"], id: data['uid']),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    radius: 30,
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ),
                  title: Text(
                    data['name'].toString(),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.tertiary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    '@${data['username']}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Divider(
                height: 0,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}
