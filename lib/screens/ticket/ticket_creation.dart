import 'package:cupertino_native_better/cupertino_native.dart' hide LiquidGlassContainer;
import 'package:flutter/material.dart';
import 'package:insync/model/project.dart';
import 'package:insync/screens/project/project_creation.dart';
import 'package:insync/widgets/common/button.dart';
import 'package:insync/widgets/common/text_field.dart';
import 'package:native_liquid_glass/native_liquid_glass.dart';


class TicketCreationSheet extends StatefulWidget {

  final Project project;

  const TicketCreationSheet({super.key, required this.project});

  @override
  State<StatefulWidget> createState() => _TicketCreationSheetState();
}

class _TicketCreationSheetState extends State<TicketCreationSheet> {

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: .tightForFinite(height: MediaQuery.of(context).size.height - MediaQuery.of(context).viewPadding.top - 10),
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
                enabled: false,
                onPressed: () {
                  // save the project
                },
                config: .new(interaction: true, style: .prominentGlass),
              ),
              SizedBox(width: 10),
              GlassButton(
                SFSymbolName: "xmark",
                iconSize: 17,
                onPressed: () {
                  if (Navigator.canPop(context)) Navigator.of(context).pop();
                },
              ),
            ],
            actionsPadding: const EdgeInsetsDirectional.only(end: 15),
            titleSpacing: 25,
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            children: [
              Padding(
                padding: .only(top: 5),
                child: Column(
                  spacing: 15,
                  children: [
                    ActionTextField(
                      hint: "Describe what you want to create or Insert a previous meeting transcript.",
                      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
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
                          config: .new(
                            width: 30,
                            minHeight: 30
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              )
            ],
          ),
          bottomNavigationBar: Padding(
            padding: .symmetric(horizontal: 15),
            child: SafeArea(
              child: ActionButton(label: "Generate", onPressed: null),
            ),
          ),
        ),
      ),
    );
  }
}

