import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:insync/model/user.dart';

class UserService {

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<UserModel> getUserbyId(String id) async {
    return await _db.collection("users").doc(id).get().then((result) => UserModel.fromMap(result.data()!, id));
  }

  Future<List<UserModel>> getAllUsersOfOrg(String orgId) async {
    final snapshot = await _db.collection("users").where("orgId", isEqualTo: orgId).get();
    return snapshot.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)).toList();
  }
}