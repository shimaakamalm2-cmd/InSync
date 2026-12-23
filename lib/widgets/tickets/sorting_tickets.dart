import 'package:insync/model/ticket.dart';

class TicketSorting {
  // sorting class to handle the sorting of tickets to keep screen clean
  static List<Ticket> sortTickets(List<Ticket> tickets, String sortType) {
    final sortedTickets = List<Ticket>.from(tickets);

    switch (sortType) {
      case 'By priority':
        sortedTickets.sort(
          (a, b) => a.priority.index.compareTo(b.priority.index),
        );
        break;
      case 'Alphabetically':
        sortedTickets.sort(
          (a, b) => a.title.compareTo(b.title),
        );
        break;
      case 'By project':
        sortedTickets.sort(
          (a, b) => a.belongingProject.name.compareTo(
            b.belongingProject.name,
          ),
        );
        break;
    }

    return sortedTickets;
  }

  // Group tickets by priority so i can then display them in different sections
  static Map<Priority, List<Ticket>> groupByPriority(
    List<Ticket> tickets,
  ) {
    return {
      //.where() filters according to the condition but returns iterable , thats why i did toList
      Priority.high: tickets.where((ticket) => ticket.priority == Priority.high).toList(),
      Priority.medium: tickets.where((ticket) => ticket.priority == Priority.medium).toList(),
      Priority.low: tickets.where((ticket) => ticket.priority == Priority.low).toList(),
      Priority.undetermined: tickets.where((ticket) => ticket.priority == Priority.undetermined).toList(),
    };
  }

  // open tickets , highest priority first then the closest due date
  static List<Ticket> mostUrgent(List<Ticket> tickets) {
    return tickets.where((ticket) => !ticket.isDone).toList()
      ..sort((a, b) {
        final byPriority = a.priority.index.compareTo(b.priority.index);
        if (byPriority != 0) return byPriority;
        final dueA = a.dueDate, dueB = b.dueDate;
        if (dueA == null || dueB == null) {
          return (dueA == null ? 1 : 0) - (dueB == null ? 1 : 0);
        }
        return dueA.compareTo(dueB);
      });
  }

  // done tickets that were last updated after [since]
  static List<Ticket> closedSince(List<Ticket> tickets, DateTime since) {
    return tickets
        .where((ticket) => ticket.isDone && ticket.lastUpdated.isAfter(since))
        .toList();
  }

  // calendar days between [from] and the due date , negative when overdue
  // utc so a daylight saving change does not make a day shorter
  static int? daysUntilDue(Ticket ticket, DateTime from) {
    final due = ticket.dueDate;
    if (due == null) return null;
    return DateTime.utc(due.year, due.month, due.day)
        .difference(DateTime.utc(from.year, from.month, from.day))
        .inDays;
  }

  // Group tickets by project name
  static Map<String, List<Ticket>> groupByProjectName(
    List<Ticket> tickets,
  ) {
    final Map<String, List<Ticket>> groupedTickets = {};

    for (final ticket in tickets) {
      final projectName = ticket.belongingProject.name;

      groupedTickets.putIfAbsent(projectName, () => []);
      groupedTickets[projectName]!.add(ticket);
    }

    return groupedTickets;
  }
  
} 






