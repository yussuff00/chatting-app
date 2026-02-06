import 'package:chatting/components/my_snackbar.dart';
import 'package:chatting/core/cubit/user_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FireStoreServices {
  CollectionReference users = FirebaseFirestore.instance.collection('users');
  Future<void> addUser(String? email, String? name, String uid) {
    return users
        .doc(uid)
        .set({
          'email': email,
          'name': name,
          'uid': uid,
        }, SetOptions(merge: true))
        .then((value) => print("User Added"))
        .catchError((error) => print("Failed to add user: $error"));
  }

  Future<void> addUsername({
    required String username,
    required String uid,
  }) async {
    final firestore = FirebaseFirestore.instance;

    final usernameRef = firestore.collection('usernames').doc(username);
    final userRef = firestore.collection('users').doc(uid);

    await firestore.runTransaction((tx) async {
      final usernameSnap = await tx.get(usernameRef);

      if (usernameSnap.exists) {
        throw Exception('USERNAME_EXISTS');
      }

      tx.set(usernameRef, {'uid': uid});

      tx.set(userRef, {
        'username': username,
        'first_signin': false,
      }, SetOptions(merge: true));
    });
  }

  Future<void> updateName(String newName) async {
    try {
      await users.doc(FirebaseAuth.instance.currentUser!.uid).update({
        'name': newName,
      });

      print('name updated successfuly');
    } catch (e) {
      print('Update name error: $e');
    }
  }
}
