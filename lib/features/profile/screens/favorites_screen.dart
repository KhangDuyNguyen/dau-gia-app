import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../providers/favorites_provider.dart';
import '../../../services/local_db_service.dart';

/// Tab "Yêu thích" trên trang chủ: hai tab con Yêu thích / Xem gần đây,
/// dữ liệu lưu cục bộ bằng sqflite. Phụ trách: Hoàng.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, this.initialTab = 0});

  /// 0 = Yêu thích, 1 = Xem gần đây.
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Yêu thích'),
          actions: const [_ClearMenu()],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.favorite), text: 'Yêu thích'),
              Tab(icon: Icon(Icons.history), text: 'Xem gần đây'),
            ],
          ),
        ),
        body: const TabBarView(children: [_FavoritesTab(), _RecentTab()]),
      ),
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FavoritesProvider>();
    if (!provider.loaded) return const LoadingView();
    final items = provider.favorites;
    if (items.isEmpty) {
      return const EmptyView(
        message: 'Chưa có phiên yêu thích.\nBấm ♡ trên thẻ sản phẩm để lưu.',
        icon: Icons.favorite_border,
      );
    }
    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) => _SwipeToDelete(
          item: items[i],
          onDelete: () async {
            final item = items[i];
            final messenger = ScaffoldMessenger.of(context);
            await provider.removeFavorite(item.auctionId);
            messenger
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('Đã bỏ "${item.title}" khỏi yêu thích'),
                  action: SnackBarAction(
                    label: 'Hoàn tác',
                    onPressed: () => provider.restoreFavorite(item),
                  ),
                ),
              );
          },
          child: _LocalItemTile(
            item: items[i],
            subtitlePrefix: 'Lưu lúc',
            trailing: IconButton(
              tooltip: 'Bỏ yêu thích',
              icon: const Icon(Icons.favorite, color: Colors.redAccent),
              onPressed: () => provider.removeFavorite(items[i].auctionId),
            ),
          ),
        ),
      ),
    );
  }
}

class _RecentTab extends StatelessWidget {
  const _RecentTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FavoritesProvider>();
    if (!provider.loaded) return const LoadingView();
    final items = provider.recent;
    if (items.isEmpty) {
      return const EmptyView(
        message: 'Chưa xem phiên đấu giá nào.',
        icon: Icons.history,
      );
    }
    return RefreshIndicator(
      onRefresh: provider.load,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: items.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) => _SwipeToDelete(
          item: items[i],
          onDelete: () => provider.removeRecent(items[i].auctionId),
          child: _LocalItemTile(
            item: items[i],
            subtitlePrefix: 'Xem lúc',
            trailing: IconButton(
              tooltip: 'Xóa khỏi lịch sử xem',
              icon: const Icon(Icons.close),
              onPressed: () => provider.removeRecent(items[i].auctionId),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwipeToDelete extends StatelessWidget {
  const _SwipeToDelete({
    required this.item,
    required this.onDelete,
    required this.child,
  });

  final LocalAuctionItem item;
  final VoidCallback onDelete;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(item.auctionId),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete_outline),
      ),
      onDismissed: (_) => onDelete(),
      child: child,
    );
  }
}

class _LocalItemTile extends StatelessWidget {
  const _LocalItemTile({
    required this.item,
    required this.subtitlePrefix,
    required this.trailing,
  });

  final LocalAuctionItem item;
  final String subtitlePrefix;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final ended = !DateTime.now().isBefore(item.endTime);
    return ListTile(
      onTap: () => context.push(AppRoutes.auctionDetailPath(item.auctionId)),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AppImage(imageUrl: item.imageUrl, width: 56, height: 56),
      ),
      title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        '${Formatters.currency(item.currentPrice)} · '
        '${ended ? 'Đã hết giờ' : 'Kết thúc ${Formatters.dateTime(item.endTime)}'}\n'
        '$subtitlePrefix ${Formatters.dateTime(item.savedAt)}',
      ),
      isThreeLine: true,
      trailing: trailing,
    );
  }
}

class _ClearMenu extends StatelessWidget {
  const _ClearMenu();

  Future<void> _confirm(
    BuildContext context, {
    required String title,
    required Future<void> Function() action,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: const Text(
          'Dữ liệu chỉ lưu trên máy này và không khôi phục '
          'được sau khi xóa.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Không'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (ok == true) await action();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FavoritesProvider>();
    return PopupMenuButton<String>(
      tooltip: 'Tùy chọn',
      onSelected: (v) {
        if (v == 'favorites') {
          _confirm(
            context,
            title: 'Xóa toàn bộ yêu thích?',
            action: provider.clearFavorites,
          );
        } else {
          _confirm(
            context,
            title: 'Xóa lịch sử xem gần đây?',
            action: provider.clearRecent,
          );
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'favorites', child: Text('Xóa toàn bộ yêu thích')),
        PopupMenuItem(value: 'recent', child: Text('Xóa lịch sử xem')),
      ],
    );
  }
}
