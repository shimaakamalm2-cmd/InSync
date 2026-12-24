import 'package:flutter/material.dart';
import 'package:insync/model/org/invitation_code.dart';
import 'package:insync/screens/auth-screens/create_org_screen.dart';
import 'package:insync/screens/auth-screens/sign_up_screen.dart';
import 'package:insync/services/auth_service.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/widgets/auth_widgets/auth_components.dart';
import 'package:insync/widgets/common/GlassSnackBar.dart';

import '../../widgets/common/button.dart';
import '../../widgets/common/text_field.dart';

/// Figma: Pages / Auth – "Join your org." (474:4805)
class JoinOrgScreen extends StatefulWidget {
  final AuthService? authService; // replaced in tests

  const JoinOrgScreen({super.key, this.authService});

  @override
  State<JoinOrgScreen> createState() => _JoinOrgScreenState();
}

class _JoinOrgScreenState extends State<JoinOrgScreen> {
  final _code = TextEditingController();
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();

    _code.addListener(() {

      String cleanedCode = _code.text.trim().replaceAll(RegExp(r'[^A-Za-z0-9]'), '');

      if (cleanedCode.length > InvitationCode.length) {
        cleanedCode = cleanedCode.substring(0, InvitationCode.length);
      }

      // Only touch the field when something was stripped, the old selection
      // could point past the end of the shorter text
      if (cleanedCode != _code.text) {
        _code.value = TextEditingValue(
          text: cleanedCode,
          selection: .collapsed(offset: cleanedCode.length),
        );
      }

      setState(() {});
    });
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _showError(String text) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(GlassSnackBar(text: text, color: InSyncColors.red));

  Future<void> _next() async {
    final code = _code.text;
    if (_isChecking || code.isEmpty) return;

    setState(() => _isChecking = true);
    try {
      await (widget.authService ?? AuthService()).checkCode(code);
    } catch (e) {
      debugPrint('Check code failed: $e');
      if (mounted) _showError(e.toString());
      return;
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
    if (!mounted) return;

    //the sign up screen comes back with a message when the code did not work
    final error = await Navigator.of(context).push<Object?>(
      MaterialPageRoute(builder: (_) => SignUpScreen(organizationCode: code)),
    );
    if (error is String && mounted) _showError(error);
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingSkeleton(
      children: [
        Column(
          crossAxisAlignment: .start,
          spacing: 20,
          children: [
            const AuthTitle('Join your org.'),
            const AuthSubtitle(
              'If you are already part of an organization, ask the administrators '
                  'to issue a code for you to join right away.',
            ),
            ActionTextField(
              hint: 'Paste your invitation code',
              controller: _code,
              placeholderColor: Colors.white.withAlpha(150),
              textInputAction: TextInputAction.next,
              onSubmit: (_) => _next(),
            ),
          ],
        ),
        Column(
          spacing: 15,
          children: [
            ActionButton(
              label: _isChecking ? 'Checking...' : 'Next',
              onPressed: _next,
              disabled: _isChecking || _code.text.isEmpty,
            ),
            ActionButton(
              label: 'Create an org',
              style: ActionButtonStyle.secondary,
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const CreateOrgScreen()),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
