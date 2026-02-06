import 'package:bloc/bloc.dart';
import 'package:chatting/core/cubit/user_state.dart';
import 'package:chatting/core/models/user.dart';
import 'package:chatting/core/services/fire_store_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserCubit extends Cubit<UserState> {
  UserCubit() : super(UserInitial());

  Future<void> fetchUserData() async {
    try {
      emit(UserLoading());

      final uid = FirebaseAuth.instance.currentUser!.uid;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (!doc.exists) {
        emit(UserError('User not found'));
        return;
      }

      final UserModel user = UserModel.fromMap(doc.id, doc.data()!);
      emit(UserLoaded(user));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> updateName(String newName) async {
    await FireStoreServices().updateName(newName);
    fetchUserData();
  }
}
