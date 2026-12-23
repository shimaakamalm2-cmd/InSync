import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:insync/model/project.dart';
import 'package:insync/model/user.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;

class ProjectService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  //bumped every time a project is created , screens that show projects
  //listen to it to reload (the creation sheet is opened from the nav bar ,
  //so it has no direct access to the projects list screen)
  static final ValueNotifier<int> projectsChanged = ValueNotifier(0);

  //helper that points to the projects subcollection of an org
  //organizations/{orgId}/projects
  CollectionReference<Map<String, dynamic>> _projectsRef(String orgId) {
    return _db.collection('organizations').doc(orgId).collection('projects');
  }

  //---------------
  //creates a new project inside the org , returns the new project id
  //image is optional , if given it is uploaded to storage first
  Future<String> createProject(
    String orgId,
    String name,
    String description,
    String? depId, // the department that owns the project , null for org wide (admin)
    String createdBy, { // uid of the admin / dep head
    File? image,
    List<String> memberIds = const [], // members picked in the creation sheet
  }) async {
    final projRef = _projectsRef(orgId).doc(); // auto ID of project

    //upload before writing the doc so a failed upload does not leave
    //a project without its picture
    String? imageUrl;
    if (image != null) {
      imageUrl = await _uploadProjectImage(orgId, projRef.id, image);
    }

    final project = Project(
      projRef.id,
      name,
      description,
      '', // summary is empty until the first meeting
      DateTime.now(),
      0, // progression starts at 0
      imageUrl: imageUrl,
    );

    //extra fields that are not in the model yet are added next to toMap()
    //projId is saved too because Project.fromMap reads it from the map
    await projRef.set({
      ...project.toMap(),
      'projId': projRef.id,
      'orgId': orgId,
      'depId': depId,
      'createdBy': createdBy,
      'memberIds': memberIds,
    });

    projectsChanged.value++;
    return projRef.id;
  }

  //uploads the picture to organizations/{orgId}/projects/{projId}/cover
  //and returns its download url
  Future<String> _uploadProjectImage(
    String orgId,
    String projId,
    File image,
  ) async {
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

    return jsonDecode(response.body)['secure_url'] as String;
  }

  //---------------
  // Admins see all organization projects. Other users see their department's projects.
  Future<List<Project>> getProjectsForUser(UserModel user) async {
    final projects = _projectsRef(user.orgId);
    if (user.role == UserRole.orgAdmin) {
      final result = await projects.get();
      return result.docs
          .map((doc) => Project.fromMap(doc.data(), doc.id))
          .toList();
    }

    final depId = user.depId;
    if (depId == null || depId.isEmpty) return [];

    final results = await Future.wait([
      projects.where('depId', isEqualTo: depId).get(),
      projects.where('depId', arrayContains: depId).get(),
    ]);
    final byId = {
      for (final result in results)
        for (final doc in result.docs) doc.id: Project.fromMap(doc.data(), doc.id),
    };
    return byId.values.toList();
  }

  //---------------
  //edits the name and description of the project
  Future<void> updateProject(
    String orgId,
    String projId,
    String name,
    String description,
    File? image
  ) async {

    String? url = image != null ? await _uploadProjectImage(orgId, projId, image) : null;

    await _projectsRef(orgId)
        .doc(projId)
        .update({'name': name, 'description': description, 'imageUrl': url});

    projectsChanged.value++;
  }

  //---------------
  //firestore does not delete subcollections with the doc ,
  //so meetings and tickets are deleted first then the project
  //a batch so either everything is deleted or nothing is
  Future<void> deleteProject(String orgId, String projId) async {
    final projRef = _projectsRef(orgId).doc(projId);

    final meetings = await projRef.collection('meetings').get();
    final tickets = await projRef.collection('tickets').get();

    final batch = _db.batch();
    for (final doc in meetings.docs) {
      batch.delete(doc.reference);
    }
    for (final doc in tickets.docs) {
      batch.delete(doc.reference);
    }
    batch.delete(projRef);

    projectsChanged.value++;
    await batch.commit();
  }

  //---------------
  //progression = done tickets / all tickets * 100
  Future<void> recalculateProgression(String orgId, String projId) async {
    final projRef = _projectsRef(orgId).doc(projId);
    final tickets = await projRef.collection('tickets').get();

    int progression = 0;
    if (tickets.docs.isNotEmpty) {
      final doneCount = tickets.docs
          .where((doc) => doc.data()['status'] == 'done')
          .length;
      progression = ((doneCount / tickets.docs.length) * 100).round();
    }

    await projRef.update({'progression': progression});
  }

  //---------------
  //members of a project are saved as a list of uids in the project doc
  //(memberIds) , this only decides who shows in the project members list ,
  //which projects a user can see is still decided by getProjectsForUser
  Future<List<String>> getMemberIds(String orgId, String projId) async {
    final doc = await _projectsRef(orgId).doc(projId).get();
    return List<String>.from(doc.data()?['memberIds'] ?? const []);
  }

  //adds the users to the project , arrayUnion ignores ids already in the list
  Future<void> addMembers(
    String orgId,
    String projId,
    List<String> userIds,
  ) async {
    if (userIds.isEmpty) return;
    await _projectsRef(orgId)
        .doc(projId)
        .update({'memberIds': FieldValue.arrayUnion(userIds)});
  }

  Future<void> removeMember(String orgId, String projId, String userId) async {
    await _projectsRef(orgId)
        .doc(projId)
        .update({'memberIds': FieldValue.arrayRemove([userId])});
  }

  //---------------
  //saves the summary made by the ai after a meeting
  Future<void> updateSummary(
    String orgId,
    String projId,
    String summary,
  ) async {
    await _projectsRef(orgId).doc(projId).update({'projectSummary': summary});
  }

  Future<Project?> getProjectById(String orgId, String projId) async {
    final docSnapshot = await _projectsRef(orgId).doc(projId).get();

    if (!docSnapshot.exists) return null;

    return Project.fromMap(docSnapshot.data()!, docSnapshot.id);
  }

  Future<List<Project>> getAllProjects(String orgId) async {
  final snapshot = await _projectsRef(orgId).get();

  debugPrint('orgId=$orgId, docs found: ${snapshot.docs.length}');

  return snapshot.docs
      .map((doc) => Project.fromMap(doc.data(), doc.id))
      .toList();
 }

  Future<Stream<QuerySnapshot<Map<String, dynamic>>>> getAllProjectsListener(String orgId) async {
    final snapshot = _projectsRef(orgId);

    return snapshot.snapshots();
  }

  Future<Stream<QuerySnapshot<Map<String, dynamic>>>> getProjectsListener(String orgId) async {
    final snapshot = _projectsRef(orgId);

    return snapshot.snapshots();
  }
}
