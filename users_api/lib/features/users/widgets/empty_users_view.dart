import 'package:flutter/material.dart';

class EmptyUsersView extends StatelessWidget {
  const EmptyUsersView({super.key, required this.onRefresh});

  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: Text('No users here')),
          ),
        ],
      ),
    );
  }
}
