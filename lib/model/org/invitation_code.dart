import 'package:insync/model/invite.dart';
import 'package:insync/model/user.dart';

/// The code an admin shares with a new member.
///
/// It is the organization's document ID followed by the invite's document ID,
/// so signing up can read organizations/{orgId}/inviteCodes/{inviteId} directly
/// instead of searching every organization for the invite.
class InvitationCode {
  // length of the auto generated firestore document IDs
  static const _idLength = 20;
  static const length = _idLength * 2;

  final String orgId;
  final String inviteId;

  const InvitationCode({required this.orgId, required this.inviteId});

  factory InvitationCode.parse(String code) {
    if (!RegExp('^[A-Za-z0-9]{$length}\$').hasMatch(code)) {
      throw const InvitationCodeException('Invalid invitation code');
    }
    return InvitationCode(
      orgId: code.substring(0, _idLength),
      inviteId: code.substring(_idLength),
    );
  }

  @override
  String toString() => '$orgId$inviteId';
}

/// Why an invitation code can't be used, worded to be shown to the user.
class InvitationCodeException implements Exception {
  final String message;

  const InvitationCodeException(this.message);

  @override
  String toString() => message;
}

extension InviteRedemption on Invite {
  /// Throws an [InvitationCodeException] if the invite can't be used anymore.
  void ensureUsable(DateTime now) {
    if (isUsed) {
      throw const InvitationCodeException(
          'This invitation code has already been used');
    }
    if (!now.isBefore(expiryDate)) {
      throw const InvitationCodeException('This invitation code has expired');
    }
  }
}

extension InviteUserRole on InviteRole {
  /// The role given to the user who joins with the invite.
  UserRole get userRole => switch (this) {
        InviteRole.employee => UserRole.employee,
        InviteRole.head => UserRole.depHead,
      };
}
