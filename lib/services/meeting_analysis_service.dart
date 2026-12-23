import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:insync/model/ticket.dart';
import 'package:intl/intl.dart';

class MeetingAnalysisService {
  static const _baseUrl = String.fromEnvironment(
    'MEETING_API_URL',
    defaultValue: 'https://aimodule-production.up.railway.app',
  );

  Future<MeetingReview> analyze(
    String orgId,
    String projectId,
    String transcript,
  ) async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null) throw StateError('Sign in to analyze a meeting.');

    final base = _baseUrl.replaceFirst(RegExp(r'/+$'), '');
    final response = await http
        .post(
          Uri.parse('$base/meetings/analyze'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'orgId': orgId,
            'projectId': projectId,
            'transcript': transcript,
          }),
        )
        .timeout(const Duration(seconds: 90));
    if (response.statusCode != 200) {
      throw StateError(switch (response.statusCode) {
        401 => 'Sign in again and retry.',
        403 => 'You do not have access to this project.',
        404 => 'This project could not be found.',
        422 => 'Enter a transcript of up to 100,000 characters.',
        429 => 'Gemini quota is exhausted. Try again when quota is available.',
        502 => 'Meeting analysis failed. Try again.',
        503 => 'The meeting service could not read project context.',
        _ => 'The meeting service returned an error (${response.statusCode}).',
      });
    }

    final data =
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final meeting = data['meeting'] as Map<String, dynamic>;
    return MeetingReview(
      summary: meeting['meeting_summary'] as String,
      meetingDate: _parseDate(meeting['meeting_date'] as String?),
      tickets: (data['tickets'] as List)
          .map((item) => ReviewTicket.fromJson(item as Map<String, dynamic>))
          .toList(),
      members: {
        for (final member in data['members'] as List)
          member['id'] as String: member['name'] as String,
      },
    );
  }
}

class MeetingReview {
  final String summary;
  final DateTime? meetingDate;
  final List<ReviewTicket> tickets;
  final Map<String, String> members;

  MeetingReview({
    required this.summary,
    required this.meetingDate,
    required this.tickets,
    required this.members,
  });
}

class ReviewTicket {
  String title;
  String description;
  Priority priority;
  DateTime? dueDate;
  String? assigneeId;
  bool accepted = true;

  ReviewTicket.fromJson(Map<String, dynamic> data)
    : title = data['title'] as String,
      description = data['description'] as String,
      priority =
          Priority.values.asNameMap()[(data['priority'] as String?)
              ?.toLowerCase()] ??
          Priority.undetermined,
      dueDate = _parseDate(data['dueDate'] as String?),
      assigneeId = data['assignedToId'] as String?;
}

DateTime? _parseDate(String? value) {
  if (value == null) return null;
  final date = value.trim();
  final parts = date.split('/');
  if (parts.length == 3 && parts[2].length == 2) {
    return DateFormat('d/M/yyyy')
        .tryParseStrict('${parts[0]}/${parts[1]}/20${parts[2]}');
  }
  return DateFormat('d/M/yyyy').tryParseStrict(date);
}
