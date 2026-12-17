import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Если экран открыт по deep link, истории нет — тогда "назад"
/// ведёт на главную, а не закрывает приложение.
class AdaptiveBackButton extends StatelessWidget {
  const AdaptiveBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Назад',
      icon: const BackButtonIcon(),
      onPressed: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/');
        }
      },
    );
  }
}
