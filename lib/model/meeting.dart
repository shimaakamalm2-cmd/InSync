import 'package:cloud_firestore/cloud_firestore.dart';

class Meeting {
  DateTime creationDate;
  String id;
  String transcript;
  String projId;
  String summary;
  DateTime? meetingDate;

  Meeting(
    this.id,
    this.transcript,
    this.projId,
    this.creationDate, {
    this.summary = '',
    this.meetingDate,
  });

  factory Meeting.fromMap(Map<String, dynamic> map, String id) {
    return Meeting(
      id,
      map['transcript'] as String,
      map['projId'] as String,
      (map['creationDate'] as Timestamp).toDate(),
      summary: map['summary'] as String? ?? '',
      meetingDate: (map['meetingDate'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    final date = meetingDate;
    return {
      'transcript': transcript,
      'projId': projId,
      'creationDate': Timestamp.fromDate(creationDate),
      'summary': summary,
      'meetingDate': date == null ? null : Timestamp.fromDate(date),
    };
  }
}
