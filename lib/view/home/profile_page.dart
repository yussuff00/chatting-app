import 'package:chatting/view/home/edit_name_page.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class ProfilePage extends StatelessWidget {
  final String name;
  final String username;
  final String email;
  const ProfilePage({
    super.key,
    required this.name,
    required this.username,
    required this.email,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profile')),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              Gap(20),
              CircleAvatar(
                radius: 50,
                child: Icon(
                  Icons.person,
                  size: 70,
                  color: Theme.of(context).colorScheme.tertiary,
                ),
              ),
              Gap(10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      textAlign: TextAlign.center,
                      name,

                      maxLines: 1,
                      style: TextStyle(
                        overflow: TextOverflow.ellipsis,
                        color: Theme.of(context).colorScheme.tertiary,
                        fontWeight: FontWeight.bold,

                        fontSize: 25,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => EditNamePage(name: name),
                          ),
                        );
                      },
                      icon: Icon(Icons.edit),
                      color: Theme.of(context).colorScheme.tertiary,
                    ),
                  ],
                ),
              ),
              Gap(15),

              ListTile(
                title: Text(
                  'username',
                  style: TextStyle(
                    color: Color(0xff3E9341),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '@$username',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                ),
              ),
              Container(
                color: Theme.of(context).colorScheme.primary,
                height: 5,
              ),
              ListTile(
                title: Text(
                  'Email',
                  style: TextStyle(
                    color: Color(0xff3E9341),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Text(
                  '@$email',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
