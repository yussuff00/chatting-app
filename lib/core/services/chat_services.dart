import 'package:chatting/components/custom_alert.dart';
import 'package:chatting/components/my_snackbar.dart';
import 'package:chatting/core/models/message.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatServices {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get Chat Room ID
  String getChatRoomID(String user1, String user2) {
    List<String> ids = [user1, user2];
    ids.sort();
    return '${ids[0]}_${ids[1]}';
  }

  // Send a Message
  Future<void> sendMessage(String receiverID, String message) async {
    final String senderID = _auth.currentUser!.uid;
    final String senderEmail = _auth.currentUser!.email!;
    final Timestamp timestamp = Timestamp.now();

    Message newMessage = Message(
      senderID: senderID,
      senderEmail: senderEmail,
      receiverID: receiverID,
      message: message,
      timestamp: timestamp,
      showDate: false,
    );

    await _firestore
        .collection('chat-rooms')
        .doc(getChatRoomID(senderID, receiverID))
        .collection('messages')
        .add(newMessage.toMap());
  }

  // Get Messages
  Stream<QuerySnapshot> getMessages(String senderID, String receiverID) {
    return _firestore
        .collection('chat-rooms')
        .doc(getChatRoomID(senderID, receiverID))
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Future<void> updateShowDate(
    String senderID,
    String receiverID,
    String messageID,
    bool showDate,
  ) {
    return _firestore
        .collection('chat-rooms')
        .doc(getChatRoomID(senderID, receiverID))
        .collection('messages')
        .doc(messageID)
        .update({'showDate': showDate})
        .then((value) => print("date Updated"))
        .catchError((error) => print("Failed to update date: $error"));
  }

  Future<void> deleteMessage(
    String senderID,
    String receiverID,
    String messageID,
  ) {
    return _firestore
        .collection('chat-rooms')
        .doc(getChatRoomID(senderID, receiverID))
        .collection('messages')
        .doc(messageID)
        .delete()
        .then((value) => print("message deleted"))
        .catchError((error) => print("Failed to delete message: $error"));
  }

  Future<void> clearChat(String senderID, String receiverID) async {
    try {
      final chatRoomId = getChatRoomID(senderID, receiverID);
      final messagesRef = _firestore
          .collection('chat-rooms')
          .doc(chatRoomId)
          .collection('messages');

      final snapshot = await messagesRef.get();
      final batch = _firestore.batch();

      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      await _firestore.collection('chat-rooms').doc(chatRoomId).delete();

      print('Chat cleared fast 🔥');
    } catch (e) {
      print("Failed to clear chat: $e");
    }
  }

  // Adding Friend

  Future<bool> addFriend({
    required String friendUid,
    required String name,
    required String username,
    required String email,
    required BuildContext context,
  }) async {
    try {
      final myUid = _auth.currentUser!.uid;

      if (friendUid == myUid) {
        CustomAlert.show(
          context: context,
          message: 'You Cannot add yourself!',
          title: 'This is your username',
          type: AlertType.error,
        );
        return false;
      }
      final friendRef = _firestore
          .collection('users')
          .doc(myUid)
          .collection('friends')
          .doc(friendUid);

      final doc = await friendRef.get();
      if (doc.exists) {
        CustomAlert.show(
          context: context,
          message: 'This friend already exists',
          title: 'Already Exists',
          type: AlertType.error,
        );
        return false;
      }

      await friendRef.set({
        'uid': friendUid,
        'name': name,
        'username': username,
        'email': email,
        'addedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Friend added & chat created');
      return true;
    } catch (e) {
      print('❌ Failed to add friend: $e');
      return false;
    }
  }

  // Add myself to the friend
  Future<bool> addToFriend({
    required String friendID,
    required String name,
    required String username,
    required String email,
    required BuildContext context,
  }) async {
    try {
      final myUid = _auth.currentUser!.uid;
      final myRef = _firestore
          .collection('users')
          .doc(friendID)
          .collection('friends')
          .doc(myUid);
      await myRef.set({
        'uid': myUid,
        'name': name,
        'username': username,
        'email': email,
        'addedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<Map<String, dynamic>?> getMyData(BuildContext context) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('users')
          .where('uid', isEqualTo: _auth.currentUser!.uid)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        return null;
      }

      final doc = query.docs.first;

      return {
        'uid': doc.id,
        'name': doc['name'],
        'email': doc['email'],
        'username': doc['username'],
      };
    } catch (e) {
      print('Error fetching user: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> getUserByUsername(
    String username,
    BuildContext context,
  ) async {
    try {
      final query = await FirebaseFirestore.instance
          .collection('users')
          .where('username', isEqualTo: username)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        return null;
      }

      final doc = query.docs.first;

      return {
        'uid': doc.id,
        'name': doc['name'],
        'email': doc['email'],
        'username': doc['username'],
      };
    } catch (e) {
      print('Error fetching user: $e');
      return null;
    }
  }

  Future<void> addFriendByUsername(
    String username,
    BuildContext context,
  ) async {
    final friendData = await getUserByUsername(username, context);
    final myData = await getMyData(context);
    if (friendData == null) {
      CustomAlert.show(
        context: context,
        message: 'This Username does not exist',
        title: 'Not Exists',
        type: AlertType.error,
      );
      return;
    }

    bool added =
        await addFriend(
          friendUid: friendData['uid'],
          name: friendData['name'],
          email: friendData['email'],
          username: friendData['username'],
          context: context,
        ) &&
        await addToFriend(
          friendID: friendData['uid'],
          name: myData?['name'],
          email: myData?['email'],
          username: myData?['username'],
          context: context,
        );
    ;

    if (added) {
      MySnackBar.show(context, '${friendData['name']} added as a friend!');
      Navigator.pop(context);
    }
  }

  Future<void> unfriend(BuildContext context, String friendID) async {
    try {
      await _firestore
          .collection('users')
          .doc(_auth.currentUser!.uid)
          .collection('friends')
          .doc(friendID)
          .delete();

      await _firestore
          .collection('users')
          .doc(friendID)
          .collection('friends')
          .doc(_auth.currentUser!.uid)
          .delete();

      print('====== Friend Removed Successfuly ======');
    } catch (e) {
      print('====== Unfriend Error: $e ======');
    }
  }
}
