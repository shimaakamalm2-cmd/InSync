import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:insync/model/invite.dart';
import 'package:insync/model/org/invitation_code.dart';
import 'package:insync/model/user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance; //instance to use auth for its functions
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  //this function registers user with email and pass , ready function in firebase
  //---------------

  Future<void> registerWithCode(
    String email,
    String password,
    String name,
    String code,
    //role , orgId , depId is retrieved from code
  ) async //means wait for creds from form
  {
    final invitationCode = InvitationCode.parse(code);

    //---creating the user by auth---
    //this comes before reading the invite because the database can only be
    //read by signed in users
    final credentials = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    //user object here is the authinticated user by firebase auth , not our user class
    final user = credentials.user;
    if (user == null) throw Exception('User creation failed');

    try {
      final inviteRef = _db
          .collection('organizations')
          .doc(invitationCode.orgId)
          .collection('inviteCodes')
          .doc(invitationCode.inviteId);

      //the transaction stops two people from joining with the same code
      await _db.runTransaction((transaction) async {
        final inviteDoc = await transaction.get(inviteRef);
        if (!inviteDoc.exists) {
          throw const InvitationCodeException('Invalid invitation code');
        }

        final invite = Invite.fromMap(inviteDoc.data()!, inviteDoc.id);
        invite.ensureUsable(DateTime.now());

        //----saving to db----
        final newUser = UserModel(
          id: user.uid,
          name: name,
          email: email,
          role: invite.role.userRole,
          orgId: invitationCode.orgId,
          depId: invite.depId,
        );
        //inviteId lets the security rules check the role and organization
        //against the invite
        transaction.set(_db.collection('users').doc(user.uid), {
          ...newUser.toMap(),
          'inviteId': invitationCode.inviteId,
        });
        transaction.update(inviteRef, {'isUsed': true});
      });
    } catch (_) {
      //joining failed , so remove the account to let the user retry with the
      //same email and not stay signed in without an organization
      try {
        await user.delete();
      } catch (_) {
        await _auth.signOut();
      }
      rethrow;
    }
  }

  //Same logic as prevoius but with login
  Future<User?> login(String email, String password) async {
    try {
      UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return credential.user;

      //print(user?.uid);
    } on FirebaseAuthException catch (_) {
       rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
