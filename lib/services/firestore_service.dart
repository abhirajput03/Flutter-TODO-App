import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:first_flutter_app/models/user_model.dart';

class FirestoreService {
  static final FirebaseFirestore db = FirebaseFirestore.instance;

  static Future<void> addUser(UserModel user) async {
    try {
      await db.collection("users").doc(user.id).set(user.toMap());
      log("User added with id: ${user.id}");
    } catch (e) {
      log("Error in addUser: $e");
      throw Exception("Something went wrong!");
    }
  }

  static Future<UserModel?> getUser(String docId) async {
    try {
      final doc = await db.collection("users").doc(docId).get();

      if (!doc.exists) return null;

      return UserModel.fromMap(doc.data()!);
    } catch (e) {
      log("getUser Error: $e");
      return null;
    }
  }

  static Future<UserModel?> getUserWithEmail(String email) async {
    try {
      final snapshot = await db
          .collection("users")
          .where("email", isEqualTo: email)
          .where("isDeleted", isEqualTo: false)
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) return null;

      return UserModel.fromMap(snapshot.docs.first.data());
    } catch (e) {
      log("Get User Error: $e");
      return null;
    }
  }

  static Future<void> updateUser(String docId, UserModel user) async {
    try {
      await db.collection("users").doc(docId).update(user.toMap());
      log("User updated successfully");
    } catch (e) {
      log("Error in updateUser: $e");
      throw Exception("Something went wrong!");
    }
  }

  static Future<void> deleteUser(String docId) async {
    try {
      await db.collection("users").doc(docId).update({"isDeleted": true});
      log("User marked as deleted");
    } catch (e) {
      log("Error in deleteUser: $e");
      throw Exception("Something went wrong!");
    }
  }

  static Future<void> updateMpin(String docId, String newMpin) async {
    try {
      await db.collection("users").doc(docId).update({"mpin": newMpin});
      log("MPIN updated successfully");
    } catch (e) {
      log("Error in updateMpin: $e");
      throw Exception("Something went wrong!");
    }
  }
}
