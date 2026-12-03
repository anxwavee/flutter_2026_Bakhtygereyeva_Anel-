import 'package:flutter/material.dart';

import '../user.dart';
import 'empty_users_view.dart';
import 'user_tile.dart';

class UserList extends StatelessWidget {
  const UserList({super.key, required this.users, required this.onRefresh});

  final List<User> users;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) return EmptyUsersView(onRefresh: onRefresh);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: users.length,
        separatorBuilder: (context, i) => const Divider(height: 1),
        itemBuilder: (context, i) => UserTile(user: users[i]),
      ),
    );
  }
}
