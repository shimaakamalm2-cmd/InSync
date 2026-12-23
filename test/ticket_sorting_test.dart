import 'package:flutter_test/flutter_test.dart';
import 'package:insync/model/project.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/model/user.dart';
import 'package:insync/widgets/tickets/sorting_tickets.dart';

final _now = DateTime(2026, 1, 10, 15);
final _user = UserModel(
  id: 'u',
  name: 'User',
  email: 'u@example.com',
  role: UserRole.employee,
  orgId: 'o',
);

Ticket _ticket(
  String title,
  Priority priority, {
  DateTime? due,
  DateTime? updated,
  String status = 'todo',
}) => Ticket(
  title,
  Project('p', 'Project', '', '', _now, 0),
  priority,
  title,
  '',
  due,
  updated ?? _now,
  _now,
  _user,
  [_user],
  true,
  status: status,
);

List<String> _titles(List<Ticket> tickets) => [for (final t in tickets) t.title];

void main() {
  test('mostUrgent sorts open tickets by priority then due date', () {
    final tickets = [
      _ticket('low', Priority.low),
      _ticket('high no date', Priority.high),
      _ticket('high later', Priority.high, due: DateTime(2026, 1, 20)),
      _ticket('high soon', Priority.high, due: DateTime(2026, 1, 11)),
      _ticket('done', Priority.high, status: 'done'),
    ];
    expect(_titles(TicketSorting.mostUrgent(tickets)), [
      'high soon',
      'high later',
      'high no date',
      'low',
    ]);
  });

  test('closedSince keeps only recently done tickets', () {
    final tickets = [
      _ticket('open', Priority.low),
      _ticket('recent', Priority.low, status: 'done'),
      _ticket('old', Priority.low,
          status: 'done', updated: DateTime(2025, 12, 1)),
    ];
    expect(
      _titles(TicketSorting.closedSince(tickets, DateTime(2026, 1, 3))),
      ['recent'],
    );
  });

  test('due dates are compared by calendar day', () {
    final early = _ticket('early', Priority.low, due: DateTime(2026, 1, 10, 1));
    final next = _ticket('next', Priority.low, due: DateTime(2026, 1, 11, 1));
    final none = _ticket('none', Priority.low);
    expect(TicketSorting.daysUntilDue(early, _now), 0);
    expect(TicketSorting.daysUntilDue(none, _now), isNull);
    expect(TicketSorting.daysUntilDue(next, _now), 1);
    expect(TicketSorting.daysUntilDue(early, DateTime(2026, 1, 12)), -2);
  });

  test('priority sort and groups match the menu labels', () {
    final tickets = [
      _ticket('a', Priority.undetermined),
      _ticket('b', Priority.low),
      _ticket('c', Priority.high),
    ];
    expect(
      _titles(TicketSorting.sortTickets(tickets, 'By priority')),
      ['c', 'b', 'a'],
    );
    final groups = TicketSorting.groupByPriority(tickets);
    expect(_titles(groups[Priority.undetermined]!), ['a']);
    expect(_titles(groups[Priority.low]!), ['b']);
  });
}
