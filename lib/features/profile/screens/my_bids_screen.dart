import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/auction_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/auction_service.dart';
import '../models/my_bid_summary.dart';
import '../services/my_bids_service.dart';

/// "Lịch sử đặt giá của tôi": các phiên đã tham gia và trạng thái
/// đang dẫn đầu / bị vượt / thắng / thua (realtime). Phụ trách: Hoàng.
class MyBidsScreen extends StatefulWidget {
  const MyBidsScreen({super.key});

  @override
  State<MyBidsScreen> createState() => _MyBidsScreenState();
}

class _MyBidsScreenState extends State<MyBidsScreen> {
  Stream<List<MyBidSummary>>? _stream;
  String? _uid;

  @override
  void initState() {
    super.initState();
    _uid = context.read<AuthProvider>().user?.uid;
    if (_uid != null) {
      _stream = context.read<MyBidsService>().watchMyBids(_uid!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lịch sử đặt giá của tôi')),
      body: StreamBuilder<List<MyBidSummary>>(
        stream: _stream,
        builder: (context, snap) {
          if (snap.hasError) {
            return EmptyView(
              message:
                  'Không tải được lịch sử đặt giá.\n'
                  'Nếu là lần đầu chạy: cần tạo index collection group '
                  '"bids.bidderId" (xem docs/FIREBASE_SETUP.md).\n\n'
                  '${snap.error}',
              icon: Icons.cloud_off,
            );
          }
          if (!snap.hasData) return const LoadingView();
          final items = snap.data!;
          if (items.isEmpty) {
            return const EmptyView(
              message: 'Bạn chưa đặt giá phiên nào.',
              icon: Icons.gavel,
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.only(bottom: 32),
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            // key theo mã phiên: danh sách đổi thứ tự khi có lượt đặt mới, thiếu
            // key thì dòng ở vị trí cũ vẫn theo dõi phiên cũ (sai tên, sai nhãn).
            itemBuilder: (context, i) => _MyBidTile(
              key: ValueKey(items[i].auctionId),
              summary: items[i],
              uid: _uid!,
            ),
          );
        },
      ),
    );
  }
}

/// Một dòng: theo dõi phiên realtime để trạng thái đổi ngay khi bị vượt giá.
class _MyBidTile extends StatefulWidget {
  const _MyBidTile({super.key, required this.summary, required this.uid});

  final MyBidSummary summary;
  final String uid;

  @override
  State<_MyBidTile> createState() => _MyBidTileState();
}

class _MyBidTileState extends State<_MyBidTile> {
  late final Stream<AuctionModel?> _auction = context
      .read<AuctionService>()
      .watchAuction(widget.summary.auctionId);

  @override
  Widget build(BuildContext context) {
    final s = widget.summary;
    return StreamBuilder<AuctionModel?>(
      stream: _auction,
      builder: (context, snap) {
        final a = snap.data;
        final status = a == null
            ? null
            : MyBidStatus.of(a, widget.uid, DateTime.now());
        return ListTile(
          onTap: () => context.push(AppRoutes.auctionDetailPath(s.auctionId)),
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AppImage(
              imageUrl: a?.imageUrl,
              imageBase64: a?.imageBase64,
              width: 64,
              height: 64,
            ),
          ),
          title: Text(
            a?.title ??
                (snap.connectionState == ConnectionState.waiting ||
                        snap.hasError
                    ? 'Đang tải...'
                    : 'Phiên đã bị xóa'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            'Giá của tôi: ${Formatters.currency(s.myHighestAmount)}'
            ' (${s.bidCount} lần)\n'
            '${a == null ? '' : 'Giá hiện tại: ${Formatters.currency(a.currentPrice)} · '}'
            'Lần cuối ${Formatters.dateTime(s.lastBidAt)}',
          ),
          isThreeLine: true,
          trailing: status == null ? null : MyBidStatusChip(status: status),
        );
      },
    );
  }
}

class MyBidStatusChip extends StatelessWidget {
  const MyBidStatusChip({super.key, required this.status});

  final MyBidStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg, icon) = switch (status) {
      MyBidStatus.leading => (
        Colors.green.shade100,
        Colors.green.shade900,
        Icons.trending_up,
      ),
      MyBidStatus.outbid => (
        Colors.orange.shade100,
        Colors.orange.shade900,
        Icons.trending_down,
      ),
      MyBidStatus.won => (
        Colors.amber.shade200,
        Colors.brown.shade900,
        Icons.emoji_events,
      ),
      MyBidStatus.lost => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
        Icons.close,
      ),
      MyBidStatus.cancelled => (
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
        Icons.block,
      ),
    };
    return Chip(
      visualDensity: VisualDensity.compact,
      backgroundColor: bg,
      side: BorderSide.none,
      avatar: Icon(icon, size: 16, color: fg),
      label: Text(status.label, style: TextStyle(color: fg, fontSize: 12)),
    );
  }
}
