import 'package:flutter_test/flutter_test.dart';
import 'package:insync/model/invite.dart';
import 'package:insync/model/org/invitation_code.dart';
import 'package:insync/model/user.dart';

final _now = DateTime(2026, 1, 10);

Invite _invite({DateTime? expiry, bool used = false}) => Invite(
      'dep',
      'id',
      expiry ?? _now.add(const Duration(days: 7)),
      _now,
      'admin',
      InviteRole.employee,
      used,
    );

Matcher _throwsCodeError(String text) => throwsA(isA<InvitationCodeException>()
    .having((e) => e.message, 'message', contains(text)));

void main() {
  test('a generated code parses back to its org and invite', () {
    final code =
        InvitationCode(orgId: 'o' * 20, inviteId: 'i' * 20).toString();
    expect(code, hasLength(InvitationCode.length));

    final parsed = InvitationCode.parse(code);
    expect(parsed.orgId, 'o' * 20);
    expect(parsed.inviteId, 'i' * 20);
  });

  test('malformed codes are rejected', () {
    for (final code in ['', 'a' * 20, 'a' * 41, '${'a' * 39}/']) {
      expect(() => InvitationCode.parse(code), _throwsCodeError('Invalid'));
    }
  });

  test('used and expired invites are rejected', () {
    expect(() => _invite().ensureUsable(_now), returnsNormally);
    expect(() => _invite(used: true).ensureUsable(_now),
        _throwsCodeError('already been used'));
    expect(() => _invite(expiry: _now).ensureUsable(_now),
        _throwsCodeError('expired'));
  });

  test('invite roles map to user roles', () {
    expect(InviteRole.employee.userRole, UserRole.employee);
    expect(InviteRole.head.userRole, UserRole.depHead);
  });
}
