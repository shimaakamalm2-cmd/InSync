import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:insync/model/invite.dart';
import 'package:insync/model/org/invitation_code.dart';
import 'package:insync/model/user.dart';

/// Why an account can't be used, worded to be shown to the user.
class AccountException implements Exception {
  final String message;

  const AccountException(this.message);

  @override
  String toString() => message;
}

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
    //this comes before joining because the database can only be written by
    //signed in users
    final account = await openAccount(email, password);
    //user object here is the authinticated user by firebase auth , not our user class
    final user = account.user;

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
      await closeAccount(account);
      rethrow;
    }
  }

  //checks a code before the sign up form is filled in
  //returns false when the database does not let signed out users read invites ,
  //the code is then only checked while signing up
  Future<bool> checkCode(String code) async {
    final invitationCode = InvitationCode.parse(code);
    try {
      final doc = await _db
          .collection('organizations')
          .doc(invitationCode.orgId)
          .collection('inviteCodes')
          .doc(invitationCode.inviteId)
          .get(const GetOptions(source: Source.server));
      if (!doc.exists) {
        throw const InvitationCodeException('Invalid invitation code');
      }
      Invite.fromMap(doc.data()!, doc.id).ensureUsable(DateTime.now());
      return true;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return false;
      rethrow;
    }
  }

  //creates an account , or opens one that never got into an organization
  //(its sign up stopped halfway) if the password is right
  Future<({User user, bool isNew})> openAccount(
    String email,
    String password,
  ) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return (user: credential.user!, isNew: true);
    } on FirebaseAuthException catch (e) {
      if (e.code != 'email-already-in-use') rethrow;
      final User user;
      try {
        user = (await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        )).user!;
      } on FirebaseAuthException catch (_) {
        throw e; // the email is taken , whatever the password was
      }
      if (await _hasProfile(user.uid)) {
        await _auth.signOut();
        throw const AccountException(
          'This email is already in an organization. Log in instead, or use another email.',
        );
      }
      return (user: user, isNew: false);
    }
  }

  //after a failed sign up : the new account is removed so the user can retry
  //with the same email , and nobody stays signed in without an organization
  Future<void> closeAccount(({User user, bool isNew}) account) async {
    if (account.isNew) {
      try {
        await account.user.delete();
        return;
      } catch (_) {}
    }
    await _auth.signOut();
  }

  Future<bool> _hasProfile(String uid) async {
    try {
      final doc = await _db
          .collection('users')
          .doc(uid)
          .get(const GetOptions(source: Source.server));
      return doc.exists;
    } catch (_) {
      await _auth.signOut();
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

      final user = credential.user;
      if (user != null && !await _hasProfile(user.uid)) {
        await _auth.signOut();
        throw const AccountException(
          'This account is not in an organization yet. Sign up with this email and password to join or create one.',
        );
      }
      return user;

      //print(user?.uid);
    } on FirebaseAuthException catch (_) {
       rethrow;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
