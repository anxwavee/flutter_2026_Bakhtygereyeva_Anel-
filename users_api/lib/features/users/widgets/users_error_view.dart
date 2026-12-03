import 'package:flutter/material.dart';

import '../../../core/api/api_exception.dart';
import 'status_view.dart';

class UsersErrorView extends StatelessWidget {
  const UsersErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) => switch (error) {
    NoConnectionException() => StatusView(
      icon: Icons.wifi_off,
      message: 'No internet connection',
      onRetry: onRetry,
    ),
    NotFoundException() || UnauthorizedException() => const StatusView(
      icon: Icons.block,
      message: 'This content is not available',
    ),
    ServerException(:final status) => StatusView(
      icon: Icons.cloud_off,
      message: 'Server error ($status). Try again later.',
      onRetry: onRetry,
    ),
    BadResponseException() => const StatusView(
      icon: Icons.bug_report,
      message: 'Something went wrong on our side',
    ),
  };
}
