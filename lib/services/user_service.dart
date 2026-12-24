import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:insync/model/user.dart';

import 'dart:convert';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class UserService {

  static final ValueNotifier<int> userChanged = ValueNotifier(0);

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<UserModel> getUserbyId(String id) async {
    return await _db.collection("users").doc(id).get().then((result) => UserModel.fromMap(result.data()!, id));
  }

  Future<List<UserModel>> getAllUsersOfOrg(String orgId) async {
    final snapshot = await _db.collection("users").where("orgId", isEqualTo: orgId).get();
    return snapshot.docs.map((doc) => UserModel.fromMap(doc.data(), doc.id)).toList();
  }

  // updates the signed in user's name and/or picture, pass only what changed
Future<void> updateProfile({String? name, File? image}) async {
  final uid = FirebaseAuth.instance.currentUser?.uid;
  if (uid == null) throw StateError('Not logged in');

  final data = <String, dynamic>{};

  if (name != null) {
    if (name.trim().isEmpty) throw ArgumentError('Name cannot be empty');
    data['name'] = name.trim();
  }

  if (image != null) {
    data['profileImageUrl'] = await _uploadProfileImage(image);
  }

  if (data.isEmpty) return;

  await FirebaseFirestore.instance.collection('users').doc(uid).update(data);
}

Future<String> _uploadProfileImage(File image) async {
    const cloudName = 'k48odgim';
    const uploadPreset = 'InSync';

  final request = http.MultipartRequest(
    'POST',
    Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload'),
  )
    ..fields['upload_preset'] = uploadPreset
    ..files.add(await http.MultipartFile.fromPath('file', image.path));

  final response = await http.Response.fromStream(await request.send());

  if (response.statusCode != 200) {
    throw Exception('Upload failed: ${response.statusCode} ${response.body}');
  }

  userChanged.value++;
  return jsonDecode(response.body)['secure_url'] as String;
}

  //reads many users at once , firestore allows up to 30 ids per whereIn
  //so the ids are split into chunks of 30
  Future<List<UserModel>> getUsersByIds(List<String> ids) async {
    if (ids.isEmpty) return [];

    final chunks = [
      for (var i = 0; i < ids.length; i += 30)
        ids.sublist(i, i + 30 > ids.length ? ids.length : i + 30),
    ];
    final results = await Future.wait(
      chunks.map(
        (chunk) => _db
            .collection("users")
            .where(FieldPath.documentId, whereIn: chunk)
            .get(),
      ),
    );

    final byId = {
      for (final result in results)
        for (final doc in result.docs) doc.id: UserModel.fromMap(doc.data(), doc.id),
    };
    //keep the order of the given ids , deleted users are skipped
    return [for (final id in ids) ?byId[id]];
  }
}