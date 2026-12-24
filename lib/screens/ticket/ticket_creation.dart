import 'package:cupertino_native_better/cupertino_native.dart'
    hide LiquidGlassContainer;
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:insync/model/project.dart';
import 'package:insync/model/ticket.dart';
import 'package:insync/model/user.dart';
import 'package:insync/screens/fallbacks/empty_fallback.dart';
import 'package:insync/screens/project/project_creation.dart';
import 'package:insync/screens/ticket/edit_ticket.dart';
import 'package:insync/services/meeting_analysis_service.dart';
import 'package:insync/services/ticket_service.dart';
import 'package:insync/services/user_service.dart';
import 'package:insync/theme/colors.dart';
import 'package:insync/widgets/common/GlassSnackBar.dart';
import 'package:insync/widgets/common/button.dart';
import 'package:insync/widgets/common/modal.dart';
import 'package:insync/widgets/common/text_field.dart';
import 'package:insync/widgets/tickets/ticket_stack_list.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';

class TicketCreationSheet extends StatefulWidget {
  final Project project;

  const TicketCreationSheet({super.key, required this.project});

  @override
  State<StatefulWidget> createState() => _TicketCreationSheetState();
}

class _TicketCreationSheetState extends State<TicketCreationSheet> {
  final UserService userService = UserService();
  final TicketService ticketService = TicketService();

  final TextEditingController generateFieldController = TextEditingController();

  final List<Ticket> _tickets = [];
  UserModel? user; // null until the signed in user is loaded
  bool _isSaving = false;
  bool _isGenerating = false;
  GlobalKey cancelKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    generateFieldController.addListener(() => setState(() {}));

    userService
        .getUserbyId(FirebaseAuth.instance.currentUser!.uid)
        .then((retrievedUser) {
          if (mounted) setState(() => user = retrievedUser);
        })
        .catchError((Object e) {
          debugPrint('Load user failed: $e');
          if (mounted) _showError("Couldn't load your account. Please reopen.");
        });
  }

  @override
  void dispose() {
    generateFieldController.dispose();
    super.dispose();
  }

  void _showError(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      GlassSnackBar(text: text, color: InSyncColors.red),
    );
  }

  //asks the ai for tickets and adds them to the list , nothing is saved until
  //the user checks them and confirms the sheet
  Future<void> _generate() async {
    final user = this.user;
    final text = generateFieldController.text.trim();
    if (_isGenerating || user == null || text.isEmpty) return;

    setState(() => _isGenerating = true);
    try {
      final review = await MeetingAnalysisService().analyze(
        user.orgId,
        widget.project.projId,
        text,
      );
      final assignees = {
        for (final user in await userService.getUsersByIds(
          {for (final ticket in review.tickets) ?ticket.assigneeId}.toList(),
        ))
          user.id: user,
      };
      if (!mounted) return;
      if (review.tickets.isEmpty) {
        _showError(
          "No tickets were found in this text. Try adding more detail.",
        );
        return;
      }
      final now = DateTime.now();
      setState(() {
        _tickets.addAll([
          for (final ticket in review.tickets)
            Ticket(
              null,
              widget.project,
              ticket.priority,
              ticket.title,
              ticket.description,
              ticket.dueDate ?? .now().add(Duration(days: 1)),
              now,
              now,
              user,
              [?assignees[ticket.assigneeId]],
              true,
            ),
        ]);
      });
      generateFieldController
          .clear(); // so a second tap does not add them again
    } on StateError catch (e) {
      if (mounted) _showError(e.message); // worded for the user by the service
    } catch (e) {
      debugPrint('Generate tickets failed: $e');
      if (mounted) {
        _showError(e.toString());
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  //saves every ticket in the list to the project , then closes the sheet
  Future<void> _saveTickets() async {
    final user = this.user;
    if (_isSaving || user == null || _tickets.isEmpty) return;

    if (_tickets.any((ticket) => ticket.title.trim().isEmpty)) {
      _showError("Every ticket needs a title.");
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ticketService.createTickets(
        user.orgId,
        widget.project.projId,
        _tickets,
      );
      if (!mounted) return;
      if (Navigator.canPop(context)) Navigator.of(context).pop(true);
    } catch (e, st) {
      debugPrint('Create tickets failed: $e\n$st');
      if (mounted) _showError("Couldn't save the tickets. Please try again.");
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  //tickets are not in the db yet , so editing / removing only changes the list
  void _editTicket(Ticket ticket) {
    showAdaptiveModalSheet(
      context,
      (_) => EditTicketSheet(
        ticket: ticket,
        onSave: (_) {}, // the sheet copies the edits into the ticket
        onRemove: () => setState(() => _tickets.remove(ticket)),
      ),
    ).then((_) {
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: .tightForFinite(
        height:
            MediaQuery.of(context).size.height -
            MediaQuery.of(context).viewPadding.top -
            10,
      ),
      child: Container(
        decoration: BoxDecoration(borderRadius: .all(.circular(35))),
        clipBehavior: .hardEdge,
        child: Scaffold(
          backgroundColor: Theme.of(context).brightness == .dark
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
              child: LiquidGlassContainer(
                config: .new(
                  effect: .regular,
                  shape: .custom,
                  backgroundColor: Colors.transparent,
                  customPath: [.close()],
                  customPathSize: Size(10, 10),
                ),
                child: Column(
                  crossAxisAlignment: .start,
                  children: [
                    Text(
                      "Create Ticket",
                      style: .new(fontWeight: .bold, fontSize: 23),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              CNButton.icon(
                icon: CNSymbol("checkmark", size: 18),
                enabled: _tickets.isNotEmpty && user != null && !_isSaving,
                onPressed: _saveTickets,
                config: .new(interaction: true, style: .prominentGlass),
              ),
              SizedBox(width: 10),
              GlassButton(
                key: cancelKey,
                SFSymbolName: "xmark",
                iconSize: 17,
                onPressed: () async {
                  if (_tickets.isNotEmpty) {

                    final box = cancelKey.currentContext?.findRenderObject() as RenderBox?;
                    final anchorRect = box == null
                        ? null
                        : box.localToGlobal(Offset.zero) & box.size;

                    final result = await CNActionSheet.show<String>(
                        context: context,
                        title: 'Discard Tickets?',
                        message: 'Are you sure you want to discard these created tickets? This action cannot be undone.',
                        anchorRect: anchorRect,
                        actions: [
                          CNActionSheetAction(label: "Cancel"),
                          CNActionSheetAction(
                              label: "Discard",
                              isDestructive: true,
                              value: "confirm"
                          ),
                        ]
                    );

                    if (result  == "confirm") {
                      if (context.mounted) if (Navigator.canPop(context)) Navigator.of(context).pop();

                    }
                  } else {
                    if (Navigator.canPop(context)) Navigator.of(context).pop();
                  }
                },
              ),
            ],
            actionsPadding: const EdgeInsetsDirectional.only(end: 15),
            titleSpacing: 25,
          ),
          body: CustomScrollView(
            // padding: const EdgeInsets.symmetric(horizontal: 15),
            slivers: [
              SliverList.list(
                children: [
                  Padding(
                    padding: .symmetric(horizontal: 15),
                    child: Column(
                      spacing: 15,
                      children: [
                        ActionTextField(
                          hint: "Describe what you want to create or Insert a previous meeting transcript.",
                          controller: generateFieldController,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .secondaryContainer,
                          minlines: 6,
                          maxlines: 10,
                          glassEffect: false,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: .center,
                          children: [
                            Text(
                              'Edit',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            CNButton.icon(
                              icon: .new("plus", size: 12),
                              config: .new(width: 30, minHeight: 30),
                              onPressed: user == null || _isSaving
                                  ? null
                                  : () {
                                      setState(() {
                                        _tickets.add(
                                          Ticket(null, widget.project, .undetermined, "New Ticket", "", .now().add(.new(days: 1)), .now(), .now(), user!, [], false,),
                                        );
                                      });
                                    },
                            ),
                          ],
                        ),

                        TicketStackList(
                          items: _tickets.map((ticket) {
                            return TicketStackItem(
                              key: ObjectKey(ticket),
                              ticket: ticket,
                              onTap: () => _editTicket(ticket),
                              onEditTap: () => _editTicket(ticket),
                              onDeleteTap: () {
                                setState(() {
                                  _tickets.remove(ticket);
                                });
                              },
                            );
                          }).toList()
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (_tickets.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: .only(
                      bottom: MediaQuery.of(context).viewPadding.bottom,
                    ),
                    child: EmptyFallback(
                      spacing: 15,
                      icon: Icon(CupertinoIcons.add_circled, size: 78),
                      child: Column(
                        children: [
                          Text(
                            "Click to add a ticket",
                            style: TextStyle(
                              color: Colors.grey.withAlpha(150),
                              fontWeight: .bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            "or generate a set.",
                            style: TextStyle(
                              color: Colors.grey.withAlpha(150),
                              fontWeight: .bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: Padding(
            padding: .symmetric(horizontal: 15),
            child: SafeArea(
              child: ActionButton(
                label: "Generate",
                disabled: _isGenerating,
                onPressed: generateFieldController.text.isEmpty
                    ? null
                    : () {
                        _generate();
              }),
            ),
          ),
        ),
      ),
    );
  }
}
