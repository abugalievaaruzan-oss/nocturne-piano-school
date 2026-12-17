import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../widgets/state_views.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key, required this.location});

  final String location;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: EmptyView(
        icon: Icons.music_off,
        title: 'Страница не найдена',
        message: location,
        action: FilledButton(
          onPressed: () => context.go('/'),
          child: const Text('На главную'),
        ),
      ),
    );
  }
}
