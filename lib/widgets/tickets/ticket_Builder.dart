import 'package:flutter/material.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/screens/ticket/ticket_detail.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/placeholder_icon.dart';
import 'package:insync/widgets/tickets/sorting_tickets.dart';
import 'package:insync/widgets/tickets/tag.dart';

// the class takes the ticket objects and puts displays it with appropriate UI
class TicketListItemBuilder {
  static List<InSyncListItem> build(
    BuildContext context,
    List<Ticket> tickets, {
    void Function(Ticket)? onTap,
    bool showProjectName = true,
    bool showLeadingImage = true,
  }) {
    return tickets.map((ticket) {
      return InSyncListItem(
        title: ticket.title,
        trailingAccessory: ListChevronAccessory(),
        spacing: 12,
        leadingAccessory: showLeadingImage
            ? Container(
                padding: .all(2),
                child: ticket.belongingProject.imageUrl != null ? ClipOval(
                  child: Image.network(
                    ticket.belongingProject.imageUrl!,
                    width: 46,
                    height: 46,
                    fit: .cover,
                  ),
                ) : PlaceholderIcon(width: 26, height: 26,),
              )
            : null,
        bottomAccessory: Row(
          spacing: 5,
          children: [
            if (showProjectName)
              Flexible(
                child: Tag(
                  text: ticket.belongingProject.name,
                  backgroundColor:
                      Theme.of(context).colorScheme.tertiaryContainer,
                  textColor: Colors.white,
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

        onTap: onTap == null
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (builder) => TicketDetailPage(ticket: ticket),
                  ),
                );
              }
            : () => onTap(ticket),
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
