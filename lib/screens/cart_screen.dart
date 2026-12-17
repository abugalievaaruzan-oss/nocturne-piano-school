import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/cart_item.dart';
import '../providers/cart_provider.dart';
import '../providers/profile_provider.dart';
import '../utils/formatters.dart';
import '../widgets/network_image_box.dart';
import '../widgets/profile_form_sheet.dart';
import '../widgets/state_views.dart';

/// "Моя запись" — корзина курсов. Сохраняется на диск.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: const Text('Очистить запись?'),
        content: const Text('Все выбранные курсы будут удалены из списка.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Отмена'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Очистить'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      context.read<CartProvider>().clear();
    }
  }

  Future<void> _checkout(BuildContext context) async {
    final profileProvider = context.read<ProfileProvider>();
    var profile = profileProvider.profile;

    if (!profile.isComplete) {
      final result = await ProfileFormSheet.show(context, profile);
      if (result == null) return;
      await profileProvider.save(result);
      profile = result;
    }
    if (!context.mounted) return;

    final cart = context.read<CartProvider>();
    final count = cart.count;
    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        icon: const Icon(Icons.check_circle_outline, size: 40),
        title: const Text('Заявка принята'),
        content: Text(
          '${profile.name}, мы получили вашу заявку (курсов: $count).\n'
          'Администратор позвонит на номер ${profile.phone}, чтобы '
          'согласовать расписание очных занятий.',
        ),
        actions: <Widget>[
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Отлично'),
          ),
        ],
      ),
    );
    if (context.mounted) context.read<CartProvider>().clear();
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Моя запись'),
        actions: <Widget>[
          if (!cart.isEmpty)
            IconButton(
              tooltip: 'Очистить',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmClear(context),
            ),
        ],
      ),
      body: cart.isEmpty
          ? EmptyView(
              icon: Icons.event_note_outlined,
              title: 'Пока пусто',
              message: 'Откройте курс и нажмите «Записаться». '
                  'Список сохранится, даже если закрыть приложение.',
              action: FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Выбрать курс'),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int i) =>
                      _CartTile(item: cart.items[i]),
                ),
              ),
            ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text('ИТОГО', style: theme.textTheme.labelSmall),
                        ),
                        Flexible(
                          child: Text(
                            formatPrice(cart.totalPrice),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    FilledButton(
                      onPressed: () => _checkout(context),
                      child: const Text('Отправить заявку'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final product = item.product;

    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/product/${product.id}', extra: 'cart-${product.id}'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: SizedBox(
                  width: 64,
                  height: 64,
                  child: NetworkImageBox(url: product.coverImage),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${formatPrice(product.price)} × ${pluralMonths(item.months)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 4,
                      children: <Widget>[
                        _StepButton(
                          icon: Icons.remove,
                          tooltip: 'Меньше месяцев',
                          onPressed: () => context.read<CartProvider>().decrement(product.id),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text('${item.months}', style: theme.textTheme.titleMedium),
                        ),
                        _StepButton(
                          icon: Icons.add,
                          tooltip: 'Больше месяцев',
                          onPressed: item.months >= CartItem.maxMonths
                              ? null
                              : () => context.read<CartProvider>().increment(product.id),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  IconButton(
                    tooltip: 'Удалить',
                    icon: const Icon(Icons.close),
                    onPressed: () => context.read<CartProvider>().remove(product.id),
                  ),
                  Text(
                    formatPrice(item.total),
                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.outlined(
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      iconSize: 18,
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}
