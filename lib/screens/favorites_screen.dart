import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';
import '../widgets/product_card.dart';
import '../widgets/state_views.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<FavoritesProvider>().items;

    return Scaffold(
      appBar: AppBar(title: const Text('Избранное')),
      body: favorites.isEmpty
          ? EmptyView(
              icon: Icons.favorite_border,
              title: 'Нет избранных курсов',
              message: 'Нажмите ♡ на карточке курса, чтобы сохранить его здесь.',
              action: OutlinedButton(
                onPressed: () => context.go('/'),
                child: const Text('К курсам'),
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: favorites.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (BuildContext context, int i) => ProductCard(
                    product: favorites[i],
                    heroTag: 'fav-${favorites[i].id}',
                  ),
                ),
              ),
            ),
    );
  }
}
