import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:insync/model/invite.dart';
import 'package:insync/model/org/invitation_code.dart';
import 'package:insync/model/user.dart';

class InvitationCodeService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _userId = FirebaseAuth.instance.currentUser?.uid;

  Future<String> generateCode(String expiryDate, // will make it timestamp
    String depId,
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

  //the invites of the organization with the code that is shared for each one
  Future<Map<Invite, String>> getInvites() async {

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

    return {
      for (final doc in depResult.docs)
        Invite.fromMap(doc.data(), doc.id): InvitationCode(
          orgId: admin.orgId,
          inviteId: doc.id,
        ).toString(),
    };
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