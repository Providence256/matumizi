import 'package:expense_tracker/common/widgets/skeleton.dart';
import 'package:flutter/material.dart';

/// Shown while the signed-in user's data is opened and synced: the shape of
/// the Home screen that comes next.
class SessionLoadingScreen extends StatelessWidget {
  const SessionLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: SkeletonHome(),
        ),
      ),
    );
  }
}
