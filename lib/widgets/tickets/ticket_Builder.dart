import 'package:flutter/material.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/screens/ticket/ticket_detail.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/tickets/sorting_tickets.dart';
import 'package:insync/widgets/tickets/tag.dart';

// the class takes the ticket objects and puts displays it with appropriate UI
class TicketListItemBuilder {
  static List<InSyncListItem> build(BuildContext context, List<Ticket> tickets) {
    return tickets.map((ticket) {
      return InSyncListItem(
        title: ticket.title,
        trailingAccessory: ListChevronAccessory(),
        spacing: 12,
        leadingAccessory: Container(
            padding: .all(2),
            child: Image.asset("assets/images/logo.png", width: 46, height: 46)),
        bottomAccessory: Row(
          spacing: 5,
          children: [
            Flexible(
              child: Tag(
                text: ticket.belongingProject.name,
                backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
                textColor: Colors.white
              ),
            ),
            Flexible(
              child: Tag(
                text: _dueText(ticket),
                backgroundColor: Theme.of(context).colorScheme.tertiaryContainer,
                textColor: Colors.white,
              ),
            ),
            Flexible(
              child: Tag(
                text: ticket.priorityText,
                backgroundColor: ticket.priority.getPriorityColor(),
                textColor: ticket.priority == Priority.medium ||
                        ticket.priority == Priority.undetermined
                    ? Colors.black
                    : Colors.white,
              ),
            ),
          ],
        ),

        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (builder) => TicketDetailPage(ticket: ticket)));
        },
      );
    }).toList();
  }

  static String _dueText(Ticket ticket) {
    return switch (TicketSorting.daysUntilDue(ticket, DateTime.now())) {
      null => 'No due date',
      < 0 => 'Overdue',
      0 => 'Due today',
      final days => 'Due in ${days}d',
    };
  }
  
}
