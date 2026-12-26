import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/auction_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auction_service.dart';
import '../../auction/widgets/auction_info_widgets.dart';

/// "Phiên đấu giá của tôi": các phiên người dùng đã đăng bán (realtime).
/// Phụ trách: Hoàng.
class MyAuctionsScreen extends StatefulWidget {
  const MyAuctionsScreen({super.key});

  @override
  State<MyAuctionsScreen> createState() => _MyAuctionsScreenState();
}

class _MyAuctionsScreenState extends State<MyAuctionsScreen> {
  Stream<List<AuctionModel>>? _stream;

  /// null = tất cả.
  String? _status;

  @override
  void initState() {
    super.initState();
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid != null) {
      _stream = context.read<AuctionService>().watchAuctionsBySeller(uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Phiên đấu giá của tôi')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createAuction),
        icon: const Icon(Icons.add),
        label: const Text('Đăng sản phẩm'),
      ),
      body: StreamBuilder<List<AuctionModel>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return const EmptyView(
              message: 'Không tải được danh sách phiên.',
              icon: Icons.cloud_off,
            );
          }
          if (!snap.hasData) return const LoadingView();
          final now = DateTime.now();
          final all = snap.data!;
          final items = _status == null
              ? all
              : all.where((a) => a.effectiveStatusAt(now) == _status).toList();
          int count(String s) =>
              all.where((a) => a.effectiveStatusAt(now) == s).length;

          return Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: Row(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text('Tất cả (${all.length})'),
                      selected: _status == null,
                      onSelected: (_) => setState(() => _status = null),
                    ),
                    for (final s in AuctionStatus.values)
                      ChoiceChip(
                        label: Text('${AuctionStatus.label(s)} (${count(s)})'),
                        selected: _status == s,
                        onSelected: (_) => setState(() => _status = s),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? EmptyView(
                        message: all.isEmpty
                            ? 'Bạn chưa đăng phiên đấu giá nào.'
                            : 'Không có phiên ở trạng thái này.',
                        icon: Icons.storefront_outlined,
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 96),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, i) =>
                            _MyAuctionTile(auction: items[i], now: now),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MyAuctionTile extends StatelessWidget {
  const _MyAuctionTile({required this.auction, required this.now});

  final AuctionModel auction;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final a = auction;
    final status = a.effectiveStatusAt(now);
    final theme = Theme.of(context);
    final String result;
    if (status == AuctionStatus.active) {
      result = a.hasBids
          ? '${a.bidCount} lượt đặt · dẫn đầu: ${a.highestBidderName ?? '—'}'
          : 'Chưa có lượt đặt giá';
    } else if (status == AuctionStatus.ended) {
      result = a.hasBids
          ? 'Người thắng: ${a.highestBidderName ?? '—'}'
          : 'Kết thúc, không có người đặt';
    } else {
      result = 'Đã hủy';
    }
    return ListTile(
      onTap: () => context.push(AppRoutes.auctionDetailPath(a.id)),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: AppImage(
          imageUrl: a.imageUrl,
          imageBase64: a.imageBase64,
          width: 64,
          height: 64,
        ),
      ),
      title: Text(a.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PriceText(a.currentPrice, fontSize: 14),
          Text(result, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(switch (status) {
            AuctionStatus.active =>
              'Kết thúc ${Formatters.dateTime(a.endTime)}',
            AuctionStatus.ended =>
              'Kết thúc lúc ${Formatters.dateTime(a.endTime)}',
            _ => 'Dự kiến kết thúc ${Formatters.dateTime(a.endTime)}',
          }, style: theme.textTheme.bodySmall),
        ],
      ),
      isThreeLine: true,
      trailing: AuctionStatusChip(status: status),
    );
  }
}
