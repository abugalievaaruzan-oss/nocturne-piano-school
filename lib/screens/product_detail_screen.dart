import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/product.dart';
import '../providers/cart_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/product_provider.dart';
import '../utils/formatters.dart';
import '../widgets/adaptive_back_button.dart';
import '../widgets/network_image_box.dart';
import '../widgets/photo_carousel.dart';
import '../widgets/piano_keys_strip.dart';
import '../widgets/state_views.dart';

/// Экран курса. Открывается из ленты (с Hero-анимацией) или по deep link
/// `narxoz://store/product/<id>`.
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.productId,
    required this.heroTag,
  });

  final int productId;
  final String heroTag;

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final cart = context.watch<CartProvider>();

    // Ищем курс в ленте, затем в офлайн-кэше (избранное / запись).
    final product = products.findById(productId) ??
        favorites.findById(productId) ??
        cart.findProduct(productId);

    if (product == null) {
      final Widget body = switch (products.status) {
        LoadStatus.initial ||
        LoadStatus.loading =>
          const LoadingView(message: 'Открываем курс…'),
        LoadStatus.error => ErrorView(
            message: products.errorMessage ?? 'Ошибка загрузки',
            onRetry: () => context.read<ProductProvider>().fetchProducts(),
          ),
        LoadStatus.success => EmptyView(
            icon: Icons.search_off,
            title: 'Курс не найден',
            message: 'Возможно, он больше не проводится.',
            action: FilledButton(
              onPressed: () => context.go('/'),
              child: const Text('Все курсы'),
            ),
          ),
      };
      return Scaffold(
        appBar: AppBar(leading: const AdaptiveBackButton()),
        body: body,
      );
    }

    return _DetailView(
      product: product,
      heroTag: heroTag,
      isFavorite: favorites.isFavorite(product.id),
      inCart: cart.contains(product.id),
      cartCount: cart.count,
    );
  }
}

class _DetailView extends StatelessWidget {
  const _DetailView({
    required this.product,
    required this.heroTag,
    required this.isFavorite,
    required this.inCart,
    required this.cartCount,
  });

  final Product product;
  final String heroTag;
  final bool isFavorite;
  final bool inCart;
  final int cartCount;

  void _toggleCart(BuildContext context) {
    final cart = context.read<CartProvider>();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    if (inCart) {
      cart.remove(product.id);
      messenger.showSnackBar(
        const SnackBar(content: Text('Курс убран из записи')),
      );
    } else {
      cart.add(product);
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Курс добавлен в «Мою запись»'),
          action: SnackBarAction(
            label: 'Открыть',
            onPressed: () {
              if (context.mounted) context.go('/cart');
            },
          ),
        ),
      );
    }
  }

  Future<void> _copyDeepLink(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(
      ClipboardData(text: 'narxoz://store/product/${product.id}'),
    );
    messenger.showSnackBar(
      const SnackBar(content: Text('Ссылка на курс скопирована')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: const AdaptiveBackButton(),
        title: Text(product.category, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: <Widget>[
          IconButton(
            tooltip: 'Скопировать ссылку',
            icon: const Icon(Icons.link),
            onPressed: () => _copyDeepLink(context),
          ),
          IconButton(
            tooltip: 'Избранное',
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: scheme.primary,
            ),
            onPressed: () => context.read<FavoritesProvider>().toggle(product),
          ),
          IconButton(
            tooltip: 'Моя запись',
            icon: Badge(
              isLabelVisible: cartCount > 0,
              label: Text('$cartCount'),
              child: const Icon(Icons.event_note_outlined),
            ),
            onPressed: () => context.go('/cart'),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Hero(
                  tag: heroTag,
                  // Во время полёта показываем только обложку,
                  // а не весь PageView.
                  flightShuttleBuilder: (
                    BuildContext flightContext,
                    Animation<double> animation,
                    HeroFlightDirection direction,
                    BuildContext fromContext,
                    BuildContext toContext,
                  ) =>
                      NetworkImageBox(url: product.coverImage),
                  child: PhotoCarousel(images: product.images),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        product.category.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(color: scheme.primary),
                      ),
                      const SizedBox(height: 6),
                      Text(product.title, style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          _InfoChip(icon: Icons.person_outline, text: product.teacher),
                          _InfoChip(icon: Icons.school_outlined, text: product.level),
                          _InfoChip(icon: Icons.groups_outlined, text: product.format),
                          _InfoChip(
                            icon: Icons.calendar_today_outlined,
                            text: '${product.lessonsPerMonth} занятий в месяц',
                          ),
                          _InfoChip(
                            icon: Icons.timer_outlined,
                            text: '${product.durationMinutes} мин',
                          ),
                          _InfoChip(
                            icon: Icons.star_rounded,
                            text: product.rating.toStringAsFixed(1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const PianoKeysStrip(height: 18),
                      const SizedBox(height: 22),
                      Text('О курсе', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(
                        product.description,
                        style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                      ),
                      const SizedBox(height: 20),
                      const _OfflineNotice(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('СТОИМОСТЬ', style: theme.textTheme.labelSmall),
                    Text(
                      '${formatPrice(product.price)} / мес',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                onPressed: () => _toggleCart(context),
                icon: Icon(inCart ? Icons.check : Icons.add),
                label: Text(inCart ? 'В записи' : 'Записаться'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 16, color: scheme.primary),
            const SizedBox(width: 6),
            Flexible(
              child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfflineNotice extends StatelessWidget {
  const _OfflineNotice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: theme.colorScheme.primary, width: 3)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 0, 4),
        child: Text(
          'Занятия проходят только очно — в классах школы, за акустическим '
          'фортепиано или роялем. Онлайн-формата нет.',
          style: theme.textTheme.bodyMedium,
        ),
      ),
    );
  }
}
