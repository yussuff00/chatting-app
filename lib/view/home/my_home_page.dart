import 'package:chatting/components/all_users_list_view.dart';
import 'package:chatting/components/customized_loading.dart';
import 'package:chatting/core/cubit/user_cubit.dart';
import 'package:chatting/core/cubit/user_state.dart';
import 'package:chatting/core/services/auth_services.dart';
import 'package:chatting/view/home/my_drawer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:lottie/lottie.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<String> result = [];
  TextEditingController controller = TextEditingController();
  TextEditingController usernameController = TextEditingController();
  AuthServices authServices = AuthServices();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool isLoading = false;

  @override
  void initState() {
    print(
      FirebaseAuth.instance.currentUser != null
          ? "User is Signed in"
          : "User in not Signed in",
    );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserCubit, UserState>(
      builder: (context, state) {
        if (state is UserLoaded) {
          return Scaffold(
            backgroundColor: Theme.of(context).colorScheme.surface,
            drawer: MyDrawer(
              name: state.user.name,
              username: state.user.username,
              email: state.user.email,
            ),
            floatingActionButton: FloatingActionButton(
              onPressed: () {
                Navigator.pushNamed(context, 'addFriend');
              },
              backgroundColor: const Color.fromARGB(255, 62, 147, 65),
              child: Icon(Icons.person_add, size: 30, color: Colors.white),
            ),
            appBar: AppBar(centerTitle: true, title: Text("Home")),
            body: Padding(
              padding: EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        "Welcome Back, ",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.tertiary,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          state.user.name,
                          maxLines: 1,
                          style: TextStyle(
                            color: Color(0xff3E9341),
                            overflow: TextOverflow.ellipsis,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(_auth.currentUser!.uid)
                          .collection('friends')
                          .snapshots(),
                      builder:
                          (
                            BuildContext context,
                            AsyncSnapshot<QuerySnapshot> snapshot,
                          ) {
                            if (snapshot.hasError) {
                              return Text('Something went wrong');
                            }

                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return Text('');
                            }
                            final docs = snapshot.data?.docs ?? [];

                            if (docs.isEmpty) {
                              return Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Lottie.asset(
                                    'assets/animations/empty.json',
                                    width: 300,
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Click on ',
                                        style: TextStyle(
                                          fontSize: 20,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.tertiary,
                                        ),
                                      ),
                                      Icon(
                                        Icons.person_add,
                                        size: 30,
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.tertiary,
                                      ),
                                      Text(
                                        ' to add new friend',
                                        style: TextStyle(
                                          fontSize: 20,
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.tertiary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Gap(200),
                                ],
                              );
                            }
                            return AllUsersListView(snapshot: snapshot);
                          },
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Scaffold(body: Center(child: CustomizedLoading()));
      },
    );
  }
}
