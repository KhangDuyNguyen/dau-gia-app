import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/auction_model.dart';
import '../../../providers/auction_provider.dart';
import '../../../services/auction_service.dart';
import '../widgets/auction_card.dart';

/// Tab "Đấu giá" trên trang chủ: các phiên đang diễn ra, realtime.
class AuctionListScreen extends StatefulWidget {
  const AuctionListScreen({super.key});

  @override
  State<AuctionListScreen> createState() => _AuctionListScreenState();
}

class _AuctionListScreenState extends State<AuctionListScreen> {
  late Stream<List<AuctionModel>> _stream;

  /// Build lại định kỳ để phiên vừa hết giờ tự rời khỏi danh sách "đang
  /// diễn ra" ngay cả khi Firestore chưa có thay đổi nào.
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _stream = context.read<AuctionProvider>().activeAuctions;
    _ticker = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _retry() => setState(() {
    _stream = context.read<AuctionProvider>().activeAuctions;
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AuctionProvider>();
    final filter = provider.homeFilter;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đang đấu giá'),
        actions: [
          IconButton(
            tooltip: 'Tìm kiếm & lọc',
            icon: const Icon(Icons.search),
            onPressed: () => context.push(AppRoutes.search),
          ),
          PopupMenuButton<AuctionSort>(
            tooltip: 'Sắp xếp',
            icon: const Icon(Icons.sort),
            initialValue: filter.sort,
            onSelected: provider.setHomeSort,
            itemBuilder: (_) => [
              for (final s in AuctionSort.values)
                CheckedPopupMenuItem(
                  value: s,
                  checked: s == filter.sort,
                  child: Text(s.label),
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'create-auction',
        onPressed: () => context.push(AppRoutes.createAuction),
        icon: const Icon(Icons.add),
        label: const Text('Đăng sản phẩm'),
      ),
      body: Column(
        children: [
          CategoryChips(
            selected: filter.category,
            onSelected: provider.setHomeCategory,
          ),
          Expanded(
            child: StreamBuilder<List<AuctionModel>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const EmptyView(
                        message: 'Không tải được danh sách đấu giá.',
                        icon: Icons.cloud_off,
                      ),
                      OutlinedButton(
                        onPressed: _retry,
                        child: const Text('Thử lại'),
                      ),
                    ],
                  );
                }
                if (!snap.hasData) return const LoadingView();
                final items = filter.apply(snap.data!, DateTime.now());
                if (items.isEmpty) {
                  return EmptyView(
                    message: filter.category == null
                        ? 'Chưa có phiên đấu giá nào đang diễn ra.\n'
                              'Hãy đăng sản phẩm đầu tiên!'
                        : 'Không có phiên nào trong danh mục '
                              '"${filter.category}".',
                    icon: Icons.gavel,
                  );
                }
                return AuctionGrid(auctions: items);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Hàng chip chọn danh mục; null = tất cả.
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Tất cả'),
              selected: selected == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final c in AppConstants.categories)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(c),
                selected: selected == c,
                onSelected: (_) => onSelected(selected == c ? null : c),
              ),
            ),
        ],
      ),
    );
  }
}
