import 'package:chatting/core/cubit/user_cubit.dart';
import 'package:chatting/firebase_options.dart';
import 'package:chatting/themes/theme_provider.dart';
import 'package:chatting/view/auth/add_username_page.dart';
import 'package:chatting/view/auth/confirm_email_view.dart';
import 'package:chatting/view/auth/reset_password_page.dart';
import 'package:chatting/view/home/add_friend_page.dart';
import 'package:chatting/view/home/setting_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:chatting/view/auth/login_view.dart';
import 'package:chatting/view/auth/sign_up.dart';
import 'package:chatting/view/home/my_home_page.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => ThemeProvider())],
      child: MultiBlocProvider(
        providers: [BlocProvider(create: (_) => UserCubit()..fetchUserData())],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Chatting App',
          theme: ThemeData(
            appBarTheme: AppBarTheme(
              titleTextStyle: GoogleFonts.cairo(
                color: themeProvider.colorScheme.tertiary,
                fontWeight: FontWeight.bold,
                fontSize: 25,
              ),
              elevation: 0,
              iconTheme: IconThemeData(
                color: themeProvider.colorScheme.tertiary,
              ),
              backgroundColor: themeProvider.colorScheme.surface,
            ),
            colorScheme: themeProvider.colorScheme,
            textTheme: GoogleFonts.cairoTextTheme(Theme.of(context).textTheme),
          ),
          routes: {
            "login": (context) => LoginView(),
            "signup": (context) => SignUp(),
            "home": (context) => MyHomePage(),
            "setting": (context) => SettingPage(),
            "addUsername": (context) => AddUsernamePage(),
            "resetPass": (context) => ResetPasswordPage(),
            "addFriend": (context) => AddFriendPage(),
            "confirmEmail": (context) => ConfirmEmailView(
              email: FirebaseAuth.instance.currentUser!.email.toString(),
            ),
          },
          home: FirebaseAuth.instance.currentUser == null
              ? LoginView()
              : MyHomePage(),
        );
      },
    );
  }
}
