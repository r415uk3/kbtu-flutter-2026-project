import 'package:flutter/material.dart';

class UsersHeader extends StatelessWidget {
  const UsersHeader({super.key, required this.count, this.city});

  final int count;
  final String? city;

  @override
  Widget build(BuildContext context) {
    final where = city ?? 'all cities';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Text(
        '$count users · $where',
        style: Theme.of(context).textTheme.titleMedium,
      ),
    );
  }
}
