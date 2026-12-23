import 'dart:async';

import 'package:cupertino_native_better/components/date_picker.dart';
import 'package:cupertino_native_better/components/pop_up_button.dart';
import 'package:cupertino_native_better/cupertino_native.dart'
    hide LiquidGlassContainer;
import 'package:flutter/material.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/screens/project/members/add_member.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/widgets/common/GlassSnackBar.dart';
import 'package:insync/widgets/common/insync_list.dart';
import 'package:insync/widgets/common/text_field.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:insync/model/user.dart';
import 'package:insync/screens/project/members/member_preview.dart'
    show profileImageProvider;
import 'package:insync/widgets/common/modal.dart' show showAdaptiveModalSheet;
import 'package:insync/widgets/profile_stack.dart';

class EditTicketSheet extends StatefulWidget {
  const EditTicketSheet({
    super.key,
    required this.ticket,
    required this.onSave,
    this.onRemove,
  });

  final Ticket ticket;

  //gets a copy with the edits , the sheet waits for it before closing
  //and the edits are applied to [ticket] only if it does not throw
  final FutureOr<void> Function(Ticket edited) onSave;

  //the sheet waits for it before closing , null disables the remove button
  final FutureOr<void> Function()? onRemove;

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
  bool _busy = false; // saving or removing

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  void _showError(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(GlassSnackBar(text: text, color: InSyncColors.red));
  }

  Future<void> _save() async {
    if (_busy) return;
    final title = _title.text.trim();
    if (title.isEmpty) {
      _showError("Please enter a ticket title.");
      return;
    }

    final t = widget.ticket;
    final edited = Ticket(t.ticketId, t.belongingProject, priority, title, _description.text.trim(), dueDate, DateTime.now(), t.creationDate, t.assignedBy, assignedTo, t.isConfirmed,);

    setState(() => _busy = true);
    try {
      await widget.onSave(edited);
    } catch (e) {
      debugPrint('Save ticket failed: $e');
      if (mounted) {
        setState(() => _busy = false);
        _showError("Couldn't save the ticket. Please try again.");
      }
      return;
    }

    t..title = edited.title
      ..description = edited.description
      ..dueDate = edited.dueDate
      ..priority = edited.priority
      ..lastUpdated = edited.lastUpdated
      ..assignedTo = edited.assignedTo;
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _remove() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onRemove?.call();
    } catch (e) {
      debugPrint('Remove ticket failed: $e');
      if (mounted) {
        setState(() => _busy = false);
        _showError("Couldn't remove the ticket. Please try again.");
      }
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  late List<UserModel> assignedTo = List.of(widget.ticket.assignedTo);

  Future<void> _pickAssignees() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('organizations')
          .doc(widget.ticket.assignedBy.orgId)
          .collection('projects')
          .doc(widget.ticket.belongingProject.projId)
          .get();
      if (!mounted) return;

      final selected = await showAdaptiveModalSheet(
        context,
        (_) => AddMemberSheet(
          title: "Assign To",
          onlyIds: Set<String>.from(doc.data()?['memberIds'] ?? []),
          initialSelectedIds: {for (final u in assignedTo) u.id},
        ),
      );
      if (selected is! List<UserModel> || !mounted) return;
      setState(() => assignedTo = selected);
    } catch (e) {
      debugPrint('Load project members failed: $e');
      if (mounted) _showError("Couldn't load the project members.");
    }
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = TextStyle(
      fontWeight: .bold,
      fontSize: 14,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return ConstrainedBox(
      constraints: widget.onRemove != null ? .tightForFinite(height: 685) : .tightForFinite(height: 590),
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
                  'Edit "${_title.text}"',
                  style: .new(fontWeight: .bold, fontSize: 23),
                ),
              ),
            ),
            actions: [
              NativeLiquidGlassUtils.supportsLiquidGlass
                  ? CNButton.icon(
                      icon: CNSymbol("checkmark", size: 18),
                      enabled: !_busy,
                      onPressed: _save,
                      config: .new(interaction: true, style: .prominentGlass),
                    )
                  : IconButton.filled(
                      tooltip: 'Save',
                      icon: const Icon(Icons.check, color: Colors.white),
                      onPressed: _busy ? null : _save,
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
            padding: const .symmetric(horizontal: 15),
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
                      minlines: 5,
                      maxlines: showMore ? 12 : 5,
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
                            top: 0,
                          ),
                          child: Text(
                            showMore ? "Show less" : "Show more",
                            style: labelStyle,
                          ),
                        ),
                      ),
                    ),

                    ExclusionFilter(
                      child: Divider(
                        height: 1,
                        thickness: 0.5,
                        color: Theme.of(context)
                            .colorScheme
                            .secondaryContainer,
                      ),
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
              Material(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(25),
                child: InkWell(
                  borderRadius: BorderRadius.circular(25),
                  onTap: _busy ? null : _pickAssignees,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      spacing: 5,
                      children: [
                        const Icon(Icons.add_circle, size: 22),
                        Expanded(
                          child: Text(
                            assignedTo.isEmpty
                                ? "Assign To"
                                : "${assignedTo.length} Assigned",
                            style: labelStyle,
                          ),
                        ),
                        ProfileStack(
                          children: [
                            for (final member in assignedTo)
                              Image(
                                image: profileImageProvider(
                                  member.profileImageUrl,
                                ),
                                fit: BoxFit.cover,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Remove button
              widget.onRemove != null ?
              Material(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(80),
                child: InkWell(
                  borderRadius: BorderRadius.circular(80),
                  onTap: widget.onRemove == null || _busy ? null : _remove,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                    child: Text(
                        "Remove",
                        style: TextStyle(
                          color: InSyncColors.red,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                    ),
                  ),
                ),
              ) : Container(),
            ],
          ),
        ),
      ),
    );
  }
}
