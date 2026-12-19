import 'dart:convert';

import 'package:material_ui/material_ui.dart';

/// Vòng xoay chờ tải.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

/// Hiển thị khi danh sách rỗng hoặc có lỗi.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.message, this.icon = Icons.inbox});

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// Ảnh sản phẩm/ảnh đại diện: ưu tiên base64, sau đó URL, cuối cùng là icon.
class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    this.imageUrl,
    this.imageBase64,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  final String? imageUrl;
  final String? imageBase64;
  final BoxFit fit;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    Widget fallback() => Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Icon(Icons.image_not_supported_outlined),
    );

    if (imageBase64 != null && imageBase64!.isNotEmpty) {
      try {
        return Image.memory(
          base64Decode(imageBase64!),
          fit: fit,
          width: width,
          height: height,
        );
      } on FormatException {
        return fallback();
      }
    }
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (_, _, _) => fallback(),
      );
    }
    return fallback();
  }
}

/// Khung tạm cho màn hình chưa làm. Ghi rõ người phụ trách và việc cần làm
/// để cả nhóm (và thầy) biết chức năng nào CHƯA hoàn thiện.
class UnderConstruction extends StatelessWidget {
  const UnderConstruction({
    super.key,
    required this.screenName,
    required this.owner,
    this.todos = const [],
    this.actions = const [],
  });

  final String screenName;
  final String owner;
  final List<String> todos;

  /// Nút điều hướng tạm để đi qua các màn hình khi chưa có chức năng thật.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(Icons.construction, size: 56, color: theme.colorScheme.primary),
        const SizedBox(height: 12),
        Text(
          screenName,
          style: theme.textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        Text(
          'Chưa hoàn thiện · Phụ trách: $owner',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.error,
          ),
          textAlign: TextAlign.center,
        ),
        if (todos.isNotEmpty) ...[
          const SizedBox(height: 16),
          for (final t in todos)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text('• $t'),
            ),
        ],
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 24),
          for (final a in actions)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: a),
        ],
      ],
    );
  }
}
