import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:insync/model/project.dart';
import 'package:insync/services/meeting_analysis_service.dart';
import 'package:insync/services/meeting_service.dart';
import 'package:insync/services/user_service.dart';
import 'package:intl/intl.dart';

//the meeting screen : paste a transcript , the ai suggests a summary and
//tickets , then saving stores the meeting and the accepted tickets in the project
//pops with true when a meeting was saved
class TestTicketsScreen extends StatefulWidget {
  const TestTicketsScreen({super.key, required this.project});

  final Project project;

  @override
  State<TestTicketsScreen> createState() => _TestTicketsScreenState();
}

class _TestTicketsScreenState extends State<TestTicketsScreen> {
  final _transcript = TextEditingController();
  final _analysis = MeetingAnalysisService();
  final _meetings = MeetingService();
  MeetingReview? _review;
  String? _reviewTranscript; // the transcript the review was made from
  String? _meetingId; // made once per review so saving twice does not duplicate
  String? _orgId;
  String? _error;
  bool _isAnalyzing = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _transcript.dispose();
    super.dispose();
  }

  Future<void> _analyze() async {
    if (_isAnalyzing) return;
    final transcript = _transcript.text.trim();
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (transcript.isEmpty || uid == null) {
      setState(() {
        _error = uid == null
            ? 'Sign in to analyze a meeting.'
            : 'Enter a meeting transcript.';
      });
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _error = null;
      _review = null;
      _meetingId = null;
    });
    try {
      final user = await UserService().getUserbyId(uid);
      final review = await _analysis.analyze(
        user.orgId,
        widget.project.projId,
        transcript,
      );
      if (mounted) {
        setState(() {
          _review = review;
          _reviewTranscript = transcript;
          _orgId = user.orgId;
          _meetingId = _meetings.newReviewId(user.orgId, widget.project.projId);
        });
      }
    } on StateError catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not analyze the meeting. Try again.');
      }
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  Future<void> _save() async {
    final review = _review;
    final orgId = _orgId;
    final meetingId = _meetingId;
    final transcript = _reviewTranscript;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (_isSaving ||
        review == null ||
        orgId == null ||
        meetingId == null ||
        transcript == null ||
        uid == null) {
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });
    try {
      await _meetings.saveReview(
        orgId: orgId,
        projId: widget.project.projId,
        meetingId: meetingId,
        transcript: transcript,
        review: review,
        reviewerId: uid,
      );
      if (mounted) Navigator.of(context).pop(true);
    } on StateError catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (error) {
      debugPrint('Save meeting failed: $error');
      if (mounted) {
        setState(() => _error = 'Could not save the meeting. Try again.');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final review = _review;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('New Meeting')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(widget.project.name, style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: _transcript,
            enabled: !_isAnalyzing && !_isSaving,
            minLines: 5,
            maxLines: 10,
            maxLength: 100000,
            decoration: const InputDecoration(
              labelText: 'Meeting transcript',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
          FilledButton(
            onPressed: _isAnalyzing || _isSaving ? null : _analyze,
            child: const Text('Analyze meeting'),
          ),
          if (_isAnalyzing) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
          ],
          if (_error case final error?)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                error,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          if (review != null) ...[
            const SizedBox(height: 24),
            Text('Meeting summary', style: theme.textTheme.titleLarge),
            SelectableText(review.summary),
            const SizedBox(height: 24),
            Text('Suggested tickets', style: theme.textTheme.titleLarge),
            if (review.tickets.isEmpty)
              const Text('No tickets were suggested for this transcript.'),
            for (final ticket in review.tickets)
              Card(
                child: CheckboxListTile(
                  value: ticket.accepted,
                  onChanged: _isSaving
                      ? null
                      : (value) => setState(() => ticket.accepted = value!),
                  title: Text(ticket.title),
                  subtitle: Text(
                    [
                      ticket.description,
                      review.members[ticket.assigneeId] ?? 'Unassigned',
                      ticket.priority.priorityText,
                      if (ticket.dueDate case final date?)
                        'Due ${DateFormat.yMMMd().format(date)}',
                    ].join('\n'),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isSaving ? null : _save,
              child: Text(
                _isSaving
                    ? 'Saving...'
                    : 'Save meeting and ${review.tickets.where((t) => t.accepted).length} tickets',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
