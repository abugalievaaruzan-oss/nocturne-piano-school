import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Картинка из сети с плейсхолдером на время загрузки и при ошибке —
/// приложение никогда не показывает "сломанное" изображение.
class NetworkImageBox extends StatelessWidget {
  const NetworkImageBox({super.key, required this.url, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const _Placeholder();
    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (BuildContext context, Widget child,
          ImageChunkEvent? progress) {
        if (progress == null) return child;
        return const _Placeholder(loading: true);
      },
      errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
          const _Placeholder(),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.loading = false});

  final bool loading;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.graphite,
      child: Center(
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.bordeauxLight,
                ),
              )
            : const Icon(Icons.piano, color: Colors.white54, size: 32),
      ),
    );
  }
}
