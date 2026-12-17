import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';
import '../widgets/category_chips.dart';
import '../widgets/piano_keys_strip.dart';
import '../widgets/product_card.dart';
import '../widgets/search_field.dart';
import '../widgets/state_views.dart';
import '../widgets/theme_toggle_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'NOCTURNE',
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 4),
        ),
        actions: const <Widget>[ThemeToggleButton()],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: SearchField(),
              ),
              if (provider.status == LoadStatus.success &&
                  provider.categories.isNotEmpty)
                CategoryChips(
                  categories: provider.categories,
                  selected: provider.selectedCategory,
                  onSelected: (String? c) =>
                      context.read<ProductProvider>().selectCategory(c),
                ),
              Expanded(child: _buildBody(context, provider)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, ProductProvider provider) {
    return switch (provider.status) {
      // 1. Loading spinner
      LoadStatus.initial || LoadStatus.loading => const LoadingView(),
      // 3. Error + Retry
      LoadStatus.error => ErrorView(
          message: provider.errorMessage ?? 'Неизвестная ошибка',
          onRetry: () => context.read<ProductProvider>().fetchProducts(),
        ),
      // 2. Success feed
      LoadStatus.success => _ProductFeed(provider: provider),
    };
  }
}

class _ProductFeed extends StatelessWidget {
  const _ProductFeed({required this.provider});

  final ProductProvider provider;

  Future<void> _onRefresh(BuildContext context) async {
    final ok = await context.read<ProductProvider>().refresh();
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось обновить. Проверьте интернет.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final products = provider.visibleProducts;

    return RefreshIndicator(
      onRefresh: () => _onRefresh(context),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: products.isEmpty ? 2 : products.length + 1,
        separatorBuilder: (BuildContext context, int index) => const SizedBox(height: 12),
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) return const _IntroHeader();
          if (products.isEmpty) {
            return const Padding(
              padding: EdgeInsets.only(top: 24),
              child: EmptyView(
                icon: Icons.search_off,
                title: 'Ничего не найдено',
                message: 'Попробуйте изменить запрос или категорию.',
              ),
            );
          }
          final product = products[index - 1];
          return ProductCard(product: product, heroTag: 'home-${product.id}');
        },
      ),
    );
  }
}

class _IntroHeader extends StatelessWidget {
  const _IntroHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text('ШКОЛА ФОРТЕПИАНО', style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
        )),
        const SizedBox(height: 6),
        Text(
          'Живые занятия за настоящим инструментом',
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          'Только очно, в классах с роялями. Выберите курс и запишитесь — администратор подберёт время.',
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 14),
        const PianoKeysStrip(height: 26),
      ],
    );
  }
}
