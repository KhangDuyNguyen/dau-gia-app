import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/auction_model.dart';
import '../../../providers/auction_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/favorites_provider.dart';
import '../../bidding/widgets/bid_history_list.dart';
import '../../profile/widgets/favorite_button.dart';
import '../../bidding/widgets/bid_panel.dart';
import '../../bidding/widgets/countdown_timer.dart';
import '../widgets/auction_info_widgets.dart';

/// Chi tiết phiên (realtime). Phần thông tin sản phẩm: Đạt.
/// Phần đặt giá (widget trong features/bidding): Dương — gắn ở
/// [AuctionBiddingSection] bên dưới.
class AuctionDetailScreen extends StatefulWidget {
  const AuctionDetailScreen({super.key, required this.auctionId});

  final String auctionId;

  @override
  State<AuctionDetailScreen> createState() => _AuctionDetailScreenState();
}

class _AuctionDetailScreenState extends State<AuctionDetailScreen> {
  late final Stream<AuctionModel?> _stream;

  /// Đã ghi vào "Xem gần đây" (module profile — Hoàng) chưa.
  bool _recordedView = false;

  void _recordViewOnce(AuctionModel a) {
    if (_recordedView) return;
    _recordedView = true;
    final favorites = context.read<FavoritesProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      favorites.recordView(a).catchError((_) {});
    });
  }

  @override
  void initState() {
    super.initState();
    _stream = context.read<AuctionProvider>().watchAuction(widget.auctionId);
  }

  Future<void> _confirmCancel(AuctionModel a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hủy phiên đấu giá?'),
        content: Text(
          'Phiên "${a.title}" sẽ chuyển sang trạng thái "Đã hủy" và không '
          'nhận giá nữa. Không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Không'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hủy phiên'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final provider = context.read<AuctionProvider>();
    final done = await provider.cancelAuction(a.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          done
              ? 'Đã hủy phiên đấu giá'
              : provider.errorMessage ?? 'Không hủy được phiên',
        ),
      ),
    );
  }

  Future<void> _confirmDelete(AuctionModel a) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa phiên đấu giá?'),
        content: Text(
          'Phiên "${a.title}" sẽ bị xóa hẳn khỏi hệ thống. Không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Không'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa phiên'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final provider = context.read<AuctionProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final done = await provider.deleteAuction(a.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          done
              ? 'Đã xóa phiên đấu giá'
              : provider.errorMessage ?? 'Không xóa được phiên',
        ),
      ),
    );
    if (done && mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.select<AuthProvider, String?>((p) => p.user?.uid);
    return StreamBuilder<AuctionModel?>(
      stream: _stream,
      builder: (context, snap) {
        final a = snap.data;
        Widget body;
        if (snap.hasError) {
          body = const EmptyView(
            message: 'Không tải được phiên đấu giá.',
            icon: Icons.cloud_off,
          );
        } else if (snap.connectionState == ConnectionState.waiting &&
            a == null) {
          body = const LoadingView();
        } else if (a == null) {
          body = const EmptyView(
            message: 'Phiên đấu giá không tồn tại hoặc đã bị xóa.',
            icon: Icons.search_off,
          );
        } else {
          body = _DetailBody(auction: a, isOwner: a.sellerId == uid);
          _recordViewOnce(a);
        }

        final canModify = a != null && a.canOwnerModify(uid, DateTime.now());
        // Xóa được cả phiên đã hủy/hết giờ, miễn là chưa ai đặt giá (giống rules).
        final canDelete = a != null && a.sellerId == uid && !a.hasBids;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Chi tiết đấu giá'),
            actions: [
              if (a != null) FavoriteButton(auction: a),
              if (canDelete)
                PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'edit') {
                      context.push(AppRoutes.editAuctionPath(a.id));
                    } else if (v == 'cancel') {
                      _confirmCancel(a);
                    } else if (v == 'delete') {
                      _confirmDelete(a);
                    }
                  },
                  itemBuilder: (_) => [
                    if (canModify) ...const [
                      PopupMenuItem(
                        value: 'edit',
                        child: ListTile(
                          leading: Icon(Icons.edit_outlined),
                          title: Text('Sửa phiên'),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'cancel',
                        child: ListTile(
                          leading: Icon(Icons.cancel_outlined),
                          title: Text('Hủy phiên'),
                        ),
                      ),
                    ],
                    const PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        leading: Icon(Icons.delete_outline),
                        title: Text('Xóa phiên'),
                      ),
                    ),
                  ],
                ),
            ],
          ),
          body: body,
        );
      },
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.auction, required this.isOwner});

  final AuctionModel auction;
  final bool isOwner;

  @override
  Widget build(BuildContext context) {
    final a = auction;
    final theme = Theme.of(context);
    final status = a.effectiveStatusAt(DateTime.now());
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        AspectRatio(
          aspectRatio: 4 / 3,
          child: Hero(
            tag: 'auction-image-${a.id}',
            child: GestureDetector(
              onTap: () => _openFullImage(context),
              child: AppImage(imageUrl: a.imageUrl, imageBase64: a.imageBase64),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  AuctionStatusChip(status: status),
                  Chip(
                    visualDensity: VisualDensity.compact,
                    avatar: const Icon(Icons.category_outlined, size: 16),
                    label: Text(a.category),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(a.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              _PriceBox(auction: a),
            ],
          ),
        ),
        if (isOwner && status == AuctionStatus.active)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(
              a.hasBids
                  ? 'Phiên đã có người đặt giá nên không thể sửa/hủy/xóa.'
                  : 'Bạn có thể sửa, hủy hoặc xóa phiên (menu ⋮) khi chưa '
                        'có ai đặt giá.',
              style: theme.textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: 8),
        ListTile(
          leading: CircleAvatar(
            child: Text(
              a.sellerName.isEmpty ? '?' : a.sellerName[0].toUpperCase(),
            ),
          ),
          title: Text(a.sellerName.isEmpty ? 'Người bán' : a.sellerName),
          subtitle: Text(isOwner ? 'Người bán (bạn)' : 'Người bán'),
        ),
        ListTile(
          dense: true,
          leading: const Icon(Icons.play_circle_outline),
          title: const Text('Bắt đầu'),
          trailing: Text(Formatters.dateTime(a.startTime)),
        ),
        ListTile(
          dense: true,
          leading: const Icon(Icons.flag_outlined),
          title: const Text('Kết thúc'),
          trailing: Text(Formatters.dateTime(a.endTime)),
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Text('Mô tả', style: theme.textTheme.titleMedium),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            a.description.isEmpty ? '(Không có mô tả)' : a.description,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: 12),
        const Divider(),
        AuctionBiddingSection(auction: a),
      ],
    );
  }

  void _openFullImage(BuildContext context) {
    if ((auction.imageBase64 ?? '').isEmpty &&
        (auction.imageUrl ?? '').isEmpty) {
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
          ),
          body: InteractiveViewer(
            child: Center(
              child: AppImage(
                imageUrl: auction.imageUrl,
                imageBase64: auction.imageBase64,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceBox extends StatelessWidget {
  const _PriceBox({required this.auction});

  final AuctionModel auction;

  @override
  Widget build(BuildContext context) {
    final a = auction;
    final theme = Theme.of(context);
    final ended = a.effectiveStatusAt(DateTime.now()) == AuctionStatus.ended;
    Widget cell(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.bodySmall),
          const SizedBox(height: 2),
          Text(value, style: theme.textTheme.titleSmall),
        ],
      ),
    );
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              a.hasBids ? 'Giá hiện tại' : 'Giá khởi điểm',
              style: theme.textTheme.bodySmall,
            ),
            PriceText(a.currentPrice, fontSize: 26),
            if (a.highestBidderName != null && a.highestBidderName!.isNotEmpty)
              Text(
                '${ended ? 'Người thắng' : 'Dẫn đầu'}: ${a.highestBidderName}',
                style: theme.textTheme.bodySmall,
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                cell('Khởi điểm', Formatters.currency(a.startingPrice)),
                cell('Bước giá', Formatters.currency(a.bidIncrement)),
                cell('Lượt đặt', '${a.bidCount}'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// CHỖ GẮN WIDGET ĐẶT GIÁ — phụ trách: Dương (module bidding).
///
/// Nhận [auction] realtime từ màn hình chi tiết. Dương có thể đổi tham số các
/// widget bên dưới (vd. truyền cả `auction` thay vì `auctionId`) mà không cần
/// sửa phần thông tin sản phẩm phía trên.
class AuctionBiddingSection extends StatelessWidget {
  const AuctionBiddingSection({super.key, required this.auction});

  final AuctionModel auction;

  @override
  Widget build(BuildContext context) {
    if (auction.isCancelled) {
      return const ListTile(
        leading: Icon(Icons.block),
        title: Text('Phiên đã bị người bán hủy'),
        subtitle: Text('Không nhận đặt giá.'),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CountdownTimer(auction: auction),
        BidPanel(auction: auction),
        BidHistoryList(auctionId: auction.id),
      ],
    );
  }
}
