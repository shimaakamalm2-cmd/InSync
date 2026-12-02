import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

class SettingsPage extends StatelessWidget {

  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {

    return SafeArea(
      child: Container(
        color: MediaQuery.of(context).platformBrightness == .dark ? Theme.of(context).colorScheme.secondaryContainer
            .withValues(alpha: 1, red: 0.09, green: 0.09, blue: 0.09) : Theme.of(context).colorScheme.secondaryContainer
            .withValues(alpha: 1, red: 0.86, green: 0.86, blue: 0.86),

        child: Column(
          children: [
            Text('Jello')
          ],
        ),
      ),
    );
  }
}