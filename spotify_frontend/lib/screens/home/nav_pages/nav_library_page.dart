import 'package:flutter/material.dart';

import '../../../models/user_model.dart';

/// Ecran reserve a la bibliotheque.
///
/// Pour l'instant, cet ecran sert de squelette pour de futures evolutions.
class NavLibraryPage extends StatelessWidget {
  const NavLibraryPage({super.key, required this.usr});

  final UserModel? usr;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
      width: double.infinity,
      child: Text(
        "Library page",
        style: Theme.of(context).textTheme.headlineLarge,
      ),
    );
  }
}
