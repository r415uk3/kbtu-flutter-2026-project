import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import '../user.dart';
import 'city_filter_row.dart';
import 'empty_view.dart';
import 'error_view.dart';
import 'loading_view.dart';
import 'offline_banner.dart';
import 'user_list.dart';
import 'users_header.dart';

class UsersBody extends StatelessWidget {
  const UsersBody({
    super.key,
    required this.loading,
    required this.error,
    required this.fromCache,
    required this.users,
    required this.cities,
    required this.city,
    required this.onRetry,
    required this.onCity,
  });

  final bool loading;
  final ApiException? error;
  final bool fromCache;
  final List<User> users;
  final List<String> cities;
  final String? city;
  final Future<void> Function() onRetry;
  final ValueChanged<String?> onCity;

  @override
  Widget build(BuildContext context) {
    if (loading) return const LoadingView();

    return switch (error) {
      null => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (fromCache) OfflineBanner(onRetry: onRetry),
          UsersHeader(count: users.length, city: city),
          CityFilterRow(cities: cities, selected: city, onSelected: onCity),
          Expanded(
            child: users.isEmpty
                ? const EmptyView(message: 'No users here')
                : UserList(users: users, onRefresh: onRetry),
          ),
        ],
      ),
      NoConnectionException() => ErrorView(
        icon: Icons.wifi_off,
        message: 'No connection',
        onRetry: onRetry,
      ),
      NotFoundException() || UnauthorizedException() => const ErrorView(
        icon: Icons.search_off,
        message: 'Users were not found',
      ),
      ServerException(:final status) => ErrorView(
        icon: Icons.cloud_off,
        message: 'Server error ($status). Try again later.',
        onRetry: onRetry,
      ),
      BadResponseException() => const ErrorView(
        icon: Icons.error_outline,
        message: 'Something went wrong. We are looking into it.',
      ),
    };
  }
}
