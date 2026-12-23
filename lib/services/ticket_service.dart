import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:insync/model/project.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/model/user.dart';
import 'package:insync/services/project_service.dart';

class TicketService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final ProjectService _projectService = ProjectService();

  //bumped every time tickets are saved , edited or deleted ,
  //the home and my tickets tabs listen to it to reload
  static final ValueNotifier<int> ticketsChanged = ValueNotifier(0);

  //helper that points to the tickets subcollection of a project
  //organizations/{orgId}/projects/{projId}/tickets
  CollectionReference<Map<String, dynamic>> _ticketsRef(
    String orgId,
    String projId,
  ) {
    return _db
        .collection('organizations')
        .doc(orgId)
        .collection('projects')
        .doc(projId)
        .collection('tickets');
  }

  //---------------
  //the Ticket model holds a full Project and full UserModels ,
  //but firestore only saves their ids , so this helper reads them back
  //and builds the Ticket model
  //usersCache is shared between tickets so the same user is not read twice
  Future<Ticket> _ticketFromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc,
    Project project,
    Map<String, UserModel> usersCache,
  ) async {
    final data = doc.data()!;

    if (kDebugMode) print(doc.data());

    final assignedBy = await _getUser(data['assignedBy'], usersCache);

    final List<UserModel> assignedTo = [];
    for (final uid in List<String>.from(data['assignedToIds'] ?? [])) {
      assignedTo.add(await _getUser(uid, usersCache));
    }

    return Ticket(
      doc.id,
      project,
      Priority.values.byName(data['priority']), //saved as string
      data['title'],
      data['description'],
      (data['dueDate'] as Timestamp?)?.toDate(), //saved as Firestore Timestamp
      (data['lastUpdated'] as Timestamp).toDate(),
      (data['creationDate'] as Timestamp).toDate(),
      assignedBy,
      assignedTo,
      data['isConfirmed'] ?? false,
      status: data['status'] as String? ?? 'todo',
    );
  }

  //reads a user from the users collection , or from the cache if read before
  Future<UserModel> _getUser(
    String uid,
    Map<String, UserModel> usersCache,
  ) async {
    if (usersCache.containsKey(uid)) {
      return usersCache[uid]!;
    }
    final doc = await _db.collection('users').doc(uid).get();
    final user = UserModel.fromMap(doc.data()!, doc.id);
    usersCache[uid] = user;
    return user;
  }

  //reads a project doc and turns it into a model
  Future<Project> _getProject(
    DocumentReference<Map<String, dynamic>> projRef,
  ) async {
    final doc = await projRef.get();
    return Project.fromMap(doc.data()!, doc.id);
  }

  //---------------
  //creates a new ticket inside the project , returns the new ticket id
  //meetingId is optional , only tickets made by the ai from a meeting have it
  Future<String> createTicket(
    String orgId,
    String projId,
    String title,
    String description,
    Priority priority,
    DateTime? dueDate,
    String assignedBy, // uid of the one who made the ticket
    List<String> assignedTo, // uids of the employees
    bool
    isConfirmed, { // false when the ai makes it , true when a person makes it
    String? meetingId,
  }) async {
    final ticketRef = _ticketsRef(orgId, projId).doc(); // auto ID of ticket
    final now = DateTime.now();

    await ticketRef.set(
      ticketData(
        ticketId: ticketRef.id,
        orgId: orgId,
        projId: projId,
        title: title,
        description: description,
        priority: priority,
        dueDate: dueDate,
        assignedBy: assignedBy,
        assignedTo: assignedTo,
        isConfirmed: isConfirmed,
        meetingId: meetingId,
        now: now,
      ),
    );

    ticketsChanged.value++;
    await _projectService.recalculateProgression(orgId, projId);
    return ticketRef.id;
  }

  //---------------
  //saves the tickets made in the ticket creation sheet in one batch ,
  //so either all of them are saved or none , then updates the progression once
  //tickets made by a person are confirmed right away
  Future<void> createTickets(
    String orgId,
    String projId,
    List<Ticket> tickets,
  ) async {
    if (tickets.isEmpty) return;
    if (tickets.length > 500) {
      throw StateError('Create up to 500 tickets at once.');
    }

    final ticketsRef = _ticketsRef(orgId, projId);
    final now = DateTime.now();
    final batch = _db.batch();
    final ids = <String>[];

    for (final ticket in tickets) {
      final ticketRef = ticketsRef.doc(); // auto ID of ticket
      ids.add(ticketRef.id);
      batch.set(
        ticketRef,
        ticketData(
          ticketId: ticketRef.id,
          orgId: orgId,
          projId: projId,
          title: ticket.title.trim(),
          description: ticket.description.trim(),
          priority: ticket.priority,
          dueDate: ticket.dueDate,
          assignedBy: ticket.assignedBy.id,
          assignedTo: [for (final user in ticket.assignedTo) user.id],
          isConfirmed: true,
          now: now,
        ),
      );
    }

    await batch.commit();
    for (final (index, ticket) in tickets.indexed) {
      ticket.ticketId = ids[index];
    }
    ticketsChanged.value++;
    await _projectService.recalculateProgression(orgId, projId);
  }

  static Map<String, dynamic> ticketData({
    required String ticketId,
    required String orgId,
    required String projId,
    required String title,
    required String description,
    required Priority priority,
    required DateTime? dueDate,
    required String assignedBy,
    required List<String> assignedTo,
    required bool isConfirmed,
    required DateTime now,
    String? meetingId,
  }) => {
    'ticketId': ticketId,
    'orgId': orgId,
    'projId': projId,
    'title': title,
    'description': description,
    'priority': priority.name,
    'status': 'todo', // todo -> inProgress -> done
    'dueDate': dueDate == null ? null : Timestamp.fromDate(dueDate),
    'creationDate': Timestamp.fromDate(now),
    'lastUpdated': Timestamp.fromDate(now),
    'assignedBy': assignedBy,
    'assignedToIds': assignedTo,
    'isConfirmed': isConfirmed,
    'meetingId': meetingId,
  };

  //---------------
  //gets every ticket assigned to this user from all the projects of the org
  //only confirmed tickets , the unconfirmed ones are still waiting for review
  //asks each project separately , a collectionGroup query would need
  //an index that has to be deployed to firestore first
  Future<List<Ticket>> getMyTickets(String orgId, String uid) async {
    final projects = await _projectService.getAllProjects(orgId);
    final results = await Future.wait(
      projects.map(
        (project) => _ticketsRef(orgId, project.projId)
            .where('assignedToIds', arrayContains: uid)
            .get(),
      ),
    );

    final usersCache = <String, UserModel>{};
    final List<Ticket> tickets = [];
    for (final (index, result) in results.indexed) {
      for (final doc in result.docs) {
        if (doc.data()['isConfirmed'] != true) continue;
        tickets.add(await _ticketFromDoc(doc, projects[index], usersCache));
      }
    }
    return tickets;
  }

  //counts the tickets of a project without downloading them
  Future<int> countProjectTickets(String orgId, String projId) async {
    final result = await _ticketsRef(orgId, projId).count().get();
    return result.count ?? 0;
  }

  //---------------
  //gets all the tickets of one project (confirmed and unconfirmed)
  Future<List<Ticket>> getProjectTickets(String orgId, String projId) async {
    final ticketsRef = _ticketsRef(orgId, projId);
    final result = await ticketsRef.get();

    final project = await _getProject(ticketsRef.parent!);
    final usersCache = <String, UserModel>{};

    final List<Ticket> tickets = [];
    for (final doc in result.docs) {
      tickets.add(await _ticketFromDoc(doc, project, usersCache));
    }
    return tickets;
  }

  //---------------
  //gets the tickets the ai made that nobody confirmed yet
  Future<List<Ticket>> getUnconfirmedTickets(
    String orgId,
    String projId,
  ) async {
    final ticketsRef = _ticketsRef(orgId, projId);
    final result = await ticketsRef
        .where('isConfirmed', isEqualTo: false)
        .get();

    final project = await _getProject(ticketsRef.parent!);
    final usersCache = <String, UserModel>{};

    final List<Ticket> tickets = [];
    for (final doc in result.docs) {
      tickets.add(await _ticketFromDoc(doc, project, usersCache));
    }
    return tickets;
  }

  //---------------
  //changes the status (todo , inProgress , done) then updates the project progression
  Future<void> updateStatus(
    String orgId,
    String projId,
    String ticketId,
    String status,
  ) async {
    await _ticketsRef(
      orgId,
      projId,
    ).doc(ticketId).update({'status': status, 'lastUpdated': Timestamp.now()});

    ticketsChanged.value++;
    await _projectService.recalculateProgression(orgId, projId);
  }

  //---------------
  //edits the main info of the ticket
  Future<void> updateTicket(
    String orgId,
    String projId,
    String ticketId,
    String title,
    String description,
    Priority priority,
    DateTime? dueDate,
  ) async {
    await _ticketsRef(orgId, projId).doc(ticketId).update({
      'title': title,
      'description': description,
      'priority': priority.name,
      'dueDate': dueDate == null ? null : Timestamp.fromDate(dueDate),
      'lastUpdated': Timestamp.now(),
    });

    ticketsChanged.value++;
  }

  //---------------
  //replaces the employees assigned to the ticket
  Future<void> reassign(
    String orgId,
    String projId,
    String ticketId,
    List<String> assignedTo,
  ) async {
    await _ticketsRef(orgId, projId).doc(ticketId).update({
      'assignedToIds': assignedTo,
      'lastUpdated': Timestamp.now(),
    });
    ticketsChanged.value++;
  }

  //---------------
  //confirms (or unconfirms) a ticket the ai made
  Future<void> confirmTicket(
    String orgId,
    String projId,
    String ticketId,
    bool isConfirmed,
  ) async {
    await _ticketsRef(orgId, projId).doc(ticketId).update({
      'isConfirmed': isConfirmed,
      'lastUpdated': Timestamp.now(),
    });
    ticketsChanged.value++;
  }

  //---------------
  //deletes the ticket then updates the project progression
  Future<void> deleteTicket(
    String orgId,
    String projId,
    String ticketId,
  ) async {
    await _ticketsRef(orgId, projId).doc(ticketId).delete();

    ticketsChanged.value++;
    await _projectService.recalculateProgression(orgId, projId);
  }
}
