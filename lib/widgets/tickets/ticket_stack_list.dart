import 'package:cupertino_native_better/components/date_picker.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:insync/Theme/colors.dart';
import 'package:insync/model/ticket.dart';

class TicketStackList extends StatelessWidget {
  final List<TicketStackItem> items;

  const TicketStackList({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) const _TicketConnector(),
          items[i],
        ],
      ],
    );
  }
}

class TicketStackItem extends StatefulWidget {
  final Ticket ticket;
  final VoidCallback? onTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;
  final Color brandColor;

  const TicketStackItem({
    super.key,
    required this.ticket,
    this.onTap,
    this.brandColor = InSyncColors.primary,
    this.onEditTap,
    this.onDeleteTap,
  });

  @override
  State<TicketStackItem> createState() => _TicketStackItemState();
}

class _TicketStackItemState extends State<TicketStackItem>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;
  bool _removing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..forward();
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
  }

  Future<void> _remove() async {
    if (_removing || widget.onDeleteTap == null) return;
    _removing = true;
    await _controller.reverse();
    if (mounted) widget.onDeleteTap?.call();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final markerColor = switch (widget.ticket.priority) {
      Priority.high => Colors.red,
      Priority.medium => Colors.amber,
      Priority.low => Colors.green,
      Priority.undetermined => Colors.grey,
    };

    return SizeTransition(
      sizeFactor: _animation,
      child: FadeTransition(
        opacity: _animation,
        child: Slidable(
          closeOnScroll: true,
          endActionPane: .new(
            motion: ScrollMotion(),
            children: [
              SizedBox(width: 10),
              SlidableAction(
                spacing: 30,
                padding: .all(8),
                autoClose: true,
                backgroundColor: widget.brandColor,
                icon: CupertinoIcons.pencil,
                foregroundColor: Colors.white,
                iconSize: 24,
                borderRadius: .all(.circular(23)),
                onPressed: (_) => widget.onEditTap?.call(),
              ),
              SizedBox(width: 10),
              SlidableAction(
                spacing: 30,
                padding: .all(8),
                autoClose: true,
                backgroundColor: InSyncColors.red,
                icon: CupertinoIcons.trash_fill,
                iconSize: 24,
                borderRadius: .all(.circular(23)),
                onPressed: (_) => _remove(),
              ),
            ],
          ),
          child: Material(
            color: colors.secondaryContainer,
            borderRadius: BorderRadius.circular(23),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 68),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 27,
                            height: 21,
                            decoration: BoxDecoration(
                              border: .all(
                                color: markerColor.withAlpha(150),
                                width: 3,
                                strokeAlign: 0,
                              ),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                          Container(
                            width: 27,
                            height: 21,
                            decoration: BoxDecoration(
                              color: markerColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.ticket.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (widget.ticket.dueDate != null)
                        CNDatePicker(
                          style: .automatic,
                          mode: .date,
                          value: widget.ticket.dueDate!,
                          onChanged: (newDate) {
                            widget.ticket.dueDate = newDate;
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TicketConnector extends StatelessWidget {
  const _TicketConnector();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < 2; i++)
          Container(
            width: 4,
            height: 8,
            margin: const EdgeInsets.only(bottom: 2),
            color: Theme.of(context).colorScheme.secondaryContainer,
          ),
      ],
    );
  }
}
