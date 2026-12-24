import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:insync/model/invite.dart';
import 'package:insync/model/org/invitation_code.dart';
import 'package:insync/model/user.dart';

class InvitationCodeService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _userId = FirebaseAuth.instance.currentUser?.uid;

  Future<String> generateCode(String expiryDate, // will make it timestamp
      String depName, // from the name i'll get the id
      InviteRole role, // assignee role (employee or head)
      ) async {

    // getting admin first for the orgId
    final adminResult = await _db
        .collection('users')
        .doc(_userId)
        .get();

    if (!adminResult.exists) {
      throw Exception("Admin user not found");
    }

    final adminDoc = adminResult;
    final admin = UserModel.fromMap(adminDoc.data()!, adminDoc.id);


    // get the department by the name to get the id
    final depResult = await _db
        .collection('organizations')
        .doc(admin.orgId)
        .collection('departments')
        .where('name', isEqualTo: depName)
        .get();


    if (depResult.docs.isEmpty) {
      throw Exception("Department not found");
    }

    final depDoc = depResult.docs;
    final depId = depDoc.first.id;

    // reference the organization subcollection
    final subcollectionRef = _db
        .collection('organizations')
        .doc(admin.orgId)
        .collection('inviteCodes');

    // converting string expiryDate to a firestore Timestamp
    DateTime parsedDate = DateTime.parse(expiryDate);
    Timestamp firestoreTimestamp = Timestamp.fromDate(parsedDate);

    // save the invite code document
    final docRef = await subcollectionRef.add({
      'expiryDate': firestoreTimestamp, // Fixed spelling from 'expiryDare'
      'createdAt': FieldValue.serverTimestamp(),
      'createdBy': admin.id,
      'depId': depId,
      'role': role.toString(),
      'isUsed': false,
    });

    return InvitationCode(orgId: admin.orgId, inviteId: docRef.id).toString();
  }

  Future<List<Invite>> getInvites() async {

    final adminResult = await _db
        .collection('users')
        .doc(_userId)
        .get();

    if (!adminResult.exists) {
      throw Exception("Admin user not found");
    }

    final adminDoc = adminResult;
    final admin = UserModel.fromMap(adminDoc.data()!, adminDoc.id);

    // get the department by the name to get the id
    final depResult = await _db
        .collection('organizations')
        .doc(admin.orgId)
        .collection('inviteCodes')
        .get();

    List<Invite> invites = [];

     for (var action in depResult.docs) {
       invites.add(Invite.fromMap(action.data(), action.id));
     }

     return invites;
  }

  Future<void> deleteInvites(List<Invite> invites) async {

    final adminResult = await _db
        .collection('users')
        .doc(_userId)
        .get();

    if (!adminResult.exists) {
      throw Exception("Admin user not found");
    }

    final adminDoc = adminResult;
    final admin = UserModel.fromMap(adminDoc.data()!, adminDoc.id);

   for (Invite invite in invites) {
     await _db
         .collection('organizations')
         .doc(admin.orgId)
         .collection('inviteCodes')
         .doc(invite.id)
         .delete();
   }
  }
}