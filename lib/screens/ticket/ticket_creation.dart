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
import 'package:insync/services/user_service.dart';
import 'package:insync/widgets/common/button.dart';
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

  final TextEditingController generateFieldController = TextEditingController();

  final List<Ticket> _tickets = [];
  int ticketSize = 0;
  late final UserModel user;
  GlobalKey cancelKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    generateFieldController.addListener(() => setState(() {}));

    userService
        .getUserbyId(FirebaseAuth.instance.currentUser!.uid)
        .then(
          (retrievedUser) =>
              user = UserModel.fromMap(retrievedUser.toMap(), retrievedUser.id),
        );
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
                enabled: _tickets.isNotEmpty,
                onPressed: () {
                  // add the tickets to the project
                },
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
                              onPressed: () {
                                setState(() {
                                  _tickets.add(
                                    Ticket(null, widget.project, .undetermined, "New Ticket", "", .now().add(.new(days: 1)), .now(), .now(), user, [], false,),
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
                              onDeleteTap: () {
                                print(_tickets);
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
              child: ActionButton(label: "Generate", onPressed: generateFieldController.text.isEmpty ? null : () {
                // Generation logic
              }),
            ),
          ),
        ),
      ),
    );
  }
}
