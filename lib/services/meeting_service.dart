// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:insync/model/meeting.dart';
// //import 'package:insync/services/meeting_analysis_service.dart';
// import 'package:insync/services/ticket_service.dart';

// class MeetingService {
//   final FirebaseFirestore _db = FirebaseFirestore.instance;

//   //helper that points to the meetings subcollection of a project
//   //organizations/{orgId}/projects/{projId}/meetings
//   CollectionReference<Map<String, dynamic>> _meetingsRef(
//     String orgId,
//     String projId,
//   ) {
//     return _db
//         .collection('organizations')
//         .doc(orgId)
//         .collection('projects')
//         .doc(projId)
//         .collection('meetings');
//   }

//   String newReviewId(String orgId, String projId) =>
//       _meetingsRef(orgId, projId).doc().id;

//   Future<void> saveReview({
//     required String orgId,
//     required String projId,
//     required String meetingId,
//     required String transcript,
//     required MeetingReview review,
//     required String reviewerId,
//   }) async {
//     final meetingRef = _meetingsRef(orgId, projId).doc(meetingId);
//     final projectRef = meetingRef.parent.parent!;
//     final ticketsRef = projectRef.collection('tickets');
//     final accepted = review.tickets.where((ticket) => ticket.accepted).toList();
//     if (accepted.length > 499) {
//       throw StateError('Accept up to 499 tickets per meeting.');
//     }
//     final now = DateTime.now();
//     final meeting = Meeting(
//       meetingId,
//       transcript,
//       projId,
//       now,
//       summary: review.summary,
//       meetingDate: review.meetingDate,
//     );
//     final ticketWrites = [
//       for (final (index, ticket) in accepted.indexed)
//         TicketService.ticketData(
//           ticketId: '${meetingId}_$index',
//           orgId: orgId,
//           projId: projId,
//           title: ticket.title.trim(),
//           description: ticket.description.trim(),
//           priority: ticket.priority,
//           dueDate: ticket.dueDate,
//           assignedBy: reviewerId,
//           assignedTo: [?ticket.assigneeId],
//           isConfirmed: true,
//           now: now,
//           meetingId: meetingId,
//         ),
//     ];

//     await _db.runTransaction((transaction) async {
//       if ((await transaction.get(meetingRef)).exists) return;
//       if (!(await transaction.get(projectRef)).exists) {
//         throw StateError('This project could not be found.');
//       }
//       transaction.set(meetingRef, meeting.toMap());
//       for (final ticket in ticketWrites) {
//         transaction.set(ticketsRef.doc(ticket['ticketId'] as String), ticket);
//       }
//     });
//   }

//   //---------------
//   //saves a new meeting with its transcript , returns the new meeting id
//   //the ai uses the meeting id later to link the tickets it makes to this meeting
//   Future<String> createMeeting(
//     String orgId,
//     String projId,
//     String transcript,
//   ) async {
//     final meetingRef = _meetingsRef(orgId, projId).doc(); // auto ID of meeting

//     final meeting = Meeting(meetingRef.id, transcript, projId, DateTime.now());

//     await meetingRef.set(meeting.toMap());

//     return meetingRef.id;
//   }

//   //---------------
//   //gets all the meetings of a project , newest first
//   Future<List<Meeting>> getMeetings(String orgId, String projId) async {
//     final result = await _meetingsRef(
//       orgId,
//       projId,
//     ).orderBy('creationDate', descending: true).get();

//     //converting each doc into a model using the fromMap
//     return result.docs
//         .map((doc) => Meeting.fromMap(doc.data(), doc.id))
//         .toList();
//   }

//   //---------------
//   //gets one meeting , returns null if it does not exist
//   Future<Meeting?> getMeeting(
//     String orgId,
//     String projId,
//     String meetingId,
//   ) async {
//     final doc = await _meetingsRef(orgId, projId).doc(meetingId).get();

//     if (!doc.exists) {
//       return null;
//     }

//     return Meeting.fromMap(doc.data()!, doc.id);
//   }
// }
