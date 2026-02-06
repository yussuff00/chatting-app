import 'package:chatting/components/custom_alert.dart';
import 'package:chatting/core/cubit/user_cubit.dart';
import 'package:chatting/core/services/fire_store_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthServices {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<bool?> checkFirstSignin(String email) async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(email)
        .get();

    if (!doc.exists) return null;

    return doc.data()?['first_signin'] ?? true;
  }

  Future<UserCredential?> signUp(
    String email,
    String password,
    String name,
    BuildContext context,
  ) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final FireStoreServices storeServices = FireStoreServices();
      await storeServices.addUser(email, name, userCredential.user!.uid);

      await userCredential.user!.sendEmailVerification();

      await _auth.signOut();

      CustomAlert.show(
        context: context,
        message: 'Account created successfully. Please verify your email.',
        title: 'Success',
        type: AlertType.success,
        confirmText: 'Go To Sign in',
        onConfirm: () => Navigator.pushReplacementNamed(context, "login"),
      );

      return userCredential;
    } on FirebaseAuthException catch (e) {
      handleSignUpError(e, context);
      return null;
    } catch (e) {
      print("Unknown error: $e");
      return null;
    }
  }

  Future<UserCredential?> signinWithEmail(
    String email,
    String password,
    BuildContext context,
  ) async {
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = credential.user;
      if (user != null) {
        await user.reload();
        if (!user.emailVerified) {
          await _auth.signOut();
          CustomAlert.show(
            context: context,
            message: 'Please verify your email before signing in.',
            title: 'Email Not Verified',
            type: AlertType.error,
          );
          return null;
        }

        if (context.mounted) {
          bool? firstLogin = await checkFirstSignin(user.uid);
          if (firstLogin != null) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              firstLogin ? "addUsername" : "home",
              (_) => false,
            );
          }
        }
      }
      context.read<UserCubit>().fetchUserData();
      return credential;
    } on FirebaseAuthException catch (e) {
      handleSigninError(e, context);
      return null;
    }
  }

  Future<UserCredential?> signInWithGoogle(BuildContext context) async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        print("Sign in cancelled by user");
        return null;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);

      final user = userCredential.user;

      if (user != null) {
        if (!user.emailVerified) {}
        final fireStore = FireStoreServices();
        await fireStore.addUser(user.email, user.displayName, user.uid);

        if (context.mounted) {
          bool? firstLogin = await checkFirstSignin(user.uid.toString());
          if (firstLogin != null) {
            Navigator.pushNamedAndRemoveUntil(
              context,
              firstLogin ? "addUsername" : "home",
              (_) => false,
            );
          }
        }
      }
      context.read<UserCubit>().fetchUserData();
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print("FirebaseAuth Error: ${e.code} - ${e.message}");
      return null;
    } catch (e) {
      print("Unknown error: $e");
      return null;
    }
  }

  Future<void> signOut(BuildContext context) async {
    await GoogleSignIn().signOut();
    await _auth.signOut();

    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(context, "login", (_) => false);
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      print(e.code);
    }
  }

  // Handling Errors
  void handleSigninError(FirebaseAuthException e, BuildContext context) {
    String title;
    String message;

    if (e.code == 'invalid-credential') {
      title = 'Account Not Found';
      message =
          'Wrong email address or password,       '
          'Please check the email or create a new account.';
    } else if (e.code == 'invalid-email') {
      title = 'Invalid Email';
      message =
          'The email address format is not valid. '
          'Please enter a valid email address.';
    } else if (e.code == 'user-disabled') {
      title = 'Account Disabled';
      message =
          'This account has been disabled. '
          'Please contact support for more information.';
    } else if (e.code == 'too-many-requests') {
      title = 'Too Many Attempts';
      message =
          'Access to this account has been temporarily disabled due to many failed login attempts. '
          'Please wait a few minutes and try again.';
    } else if (e.code == 'network-request-failed') {
      title = 'Network Error';
      message =
          'A network error occurred. '
          'Please check your internet connection and try again.';
    } else {
      title = 'Authentication Error';
      message =
          'An unexpected error occurred while signing in. '
          'Please try again later.';
    }
    CustomAlert.show(
      context: context,
      message: message,
      title: title,
      type: AlertType.error,
    );
  }

  void handleSignUpError(FirebaseAuthException e, BuildContext context) {
    String title;
    String message;

    if (e.code == 'email-already-in-use') {
      title = 'Email Already In Use';
      message =
          'This email address is already associated with an existing account. '
          'Please sign in instead or use a different email.';
    } else if (e.code == 'invalid-email') {
      title = 'Invalid Email';
      message =
          'The email address you entered is not valid. '
          'Please enter a valid email address.';
    } else if (e.code == 'weak-password') {
      title = 'Weak Password';
      message =
          'Your password is too weak. '
          'Please use at least 8 characters including letters and numbers.';
    } else if (e.code == 'operation-not-allowed') {
      title = 'Sign Up Disabled';
      message =
          'Email and password sign up is currently disabled. '
          'Please contact support or try another sign-in method.';
    } else if (e.code == 'network-request-failed') {
      title = 'Network Error';
      message =
          'A network error occurred while creating your account. '
          'Please check your internet connection and try again.';
    } else {
      title = 'Sign Up Failed';
      message =
          'An unexpected error occurred while creating your account. '
          'Please try again later.';
    }

    CustomAlert.show(
      context: context,
      message: message,
      title: title,
      type: AlertType.error,
    );
  }
}
