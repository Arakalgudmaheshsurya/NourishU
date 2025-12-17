import 'package:flutter/material.dart';
import 'package:nourishu_ai/features/pantry/presentation/pantry_view.dart';

class PantryComboView extends StatelessWidget {
  PantryComboView({super.key});
  // Instead of Navigator.push
  final widget = Navigator(
    onGenerateRoute: (_) {
      return MaterialPageRoute(
        settings: RouteSettings(
          name: PantryView.routeName,
          arguments: {'interactive': true},
        ),
        builder: (_) => PantryView(),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: PageView(children: [widget]));
  }
}
