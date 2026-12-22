import 'package:cupertino_native_better/components/date_picker.dart';
import 'package:cupertino_native_better/components/pop_up_button.dart';
import 'package:cupertino_native_better/cupertino_native.dart'
    hide LiquidGlassContainer;
import 'package:flutter/material.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/screens/project/members/add_member.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/widgets/common/button.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/text_field.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';

class EditTicketSheet extends StatefulWidget {
  const EditTicketSheet({
    super.key,
    required this.ticket,
    required this.onSave,
    this.onRemove,
  });

  final Ticket ticket;
  final ValueChanged<Ticket> onSave;
  final VoidCallback? onRemove;

  @override
  State<EditTicketSheet> createState() => _EditTicketSheetState();
}

class _EditTicketSheetState extends State<EditTicketSheet> {
  late final _title = TextEditingController(text: widget.ticket.title);
  late final _description = TextEditingController(
    text: widget.ticket.description,
  );
  late DateTime dueDate = widget.ticket.dueDate ?? DateTime.now();
  late Priority priority = widget.ticket.priority;
  bool showMore = false;

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    final t = widget.ticket;
    t.title = _title.text.trim();
    t.description = _description.text.trim();
    t.dueDate = dueDate;
    t.priority = priority;
    t.lastUpdated = DateTime.now();

    widget.onSave(t);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(
      fontWeight: .bold,
      fontSize: 14,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return ConstrainedBox(
      constraints: .tightForFinite(height: 590),
      child: Container(
        decoration: BoxDecoration(borderRadius: .all(.circular(35))),
        clipBehavior: .hardEdge,
        child: Scaffold(
          backgroundColor: MediaQuery.of(context).platformBrightness == .dark
              ? Theme.of(context).colorScheme.secondaryContainer
                    .withValues(alpha: 1, red: 0.09, green: 0.09, blue: 0.09)
              : Theme.of(context).colorScheme.secondaryContainer
                    .withValues(alpha: 1, red: 0.86, green: 0.86, blue: 0.86),
          appBar: AppBar(
            centerTitle: false,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            toolbarHeight: 75,
            automaticallyImplyLeading: false,
            title: Padding(
              padding: .only(bottom: 2),
              child: GlassFriendlyBoundary(
                child: Text(
                  "Edit",
                  style: .new(fontWeight: .bold, fontSize: 23),
                ),
              ),
            ),
            actions: [
              NativeLiquidGlassUtils.supportsLiquidGlass
                  ? CNButton.icon(
                      icon: CNSymbol("checkmark", size: 18),
                      onPressed: _save,
                      config: .new(interaction: true, style: .prominentGlass),
                    )
                  : IconButton.filled(
                      tooltip: 'Save',
                      icon: const Icon(Icons.check, color: Colors.white),
                      onPressed: _save,
                    ),
              const SizedBox(width: 10),
              GlassButton(
                SFSymbolName: "xmark",
                fallbackIcon: Icons.close,
                size: 17,
                onPressed: () {
                  
                    Navigator.of(context).pop();
                  
                },
              ),
            ],
            actionsPadding: const EdgeInsetsDirectional.only(end: 15),
            titleSpacing: 25,
          ),

          body: ListView(
            padding: const EdgeInsets.fromLTRB(15, 5, 15, 20),
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 15, bottom: 5),
                child: Text("Title", style: labelStyle),
              ),

              SizedBox(
                height: 50,
                child: ActionTextField(
                  hint: "Title",
                  controller: _title,
                  glassEffect: false,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .secondaryContainer,
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.only(left: 15, bottom: 5),
                child: Text("Description", style: labelStyle),
              ),

              Container(
                decoration: BoxDecoration(
                  borderRadius: .all(.circular(25)),
                  color: Theme.of(context).colorScheme.secondaryContainer,
                ),
                child: Column(
                  children: [
                    ActionTextField(
                      hint: "Description",
                      controller: _description,
                      glassEffect: false,
                      minlines: 3,
                      maxlines: showMore ? 12 : 3,
                    ),

                    Align(
                      alignment: .centerRight,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            showMore = !showMore;
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(
                            right: 15,
                            bottom: 8,
                            top: 5,
                          ),
                          child: Text(
                            showMore ? "Show less" : "Show more",
                            style: labelStyle,
                          ),
                        ),
                      ),
                    ),

                    Divider(
                      indent: 15,
                      endIndent: 15,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 10,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Due Date",
                              style: .new(fontWeight: .w600, fontSize: 17),
                            ),
                          ),
                          CNDatePicker(
                            style: .automatic,
                            mode: .dateAndTime,
                            value: dueDate,
                            onChanged: (newDate) {
                              setState(() {
                                dueDate = newDate;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              GlassFriendlyBoundary(
                child: InSyncList(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  items: [
                    InSyncListItem(
                      title: "Priority",
                      trailingAccessory: CNPopUpButton<Priority>(
                        height: 16,
                        value: priority,
                        items: [
                          for (final p in Priority.values)
                            CNPopUpButtonItem(value: p, label: p.priorityText),
                        ],
                        onChanged: (Priority? newPriority) {
                          setState(() {
                            priority = newPriority ?? priority;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Remove button
              Material(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(80),
                child: InkWell(
                  borderRadius: BorderRadius.circular(80),
                  onTap: widget.onRemove == null
                      ? null
                      : () {
                          widget.onRemove?.call();
                          Navigator.of(context).pop();
                        },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        "Remove",
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
