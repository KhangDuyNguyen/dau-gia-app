import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formatters.dart';
import '../../../models/bid_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/bid_provider.dart';

/// Lịch sử đặt giá realtime của một phiên. Phụ trách: Dương.
class BidHistoryList extends StatefulWidget {
  const BidHistoryList({super.key, required this.auctionId});

  final String auctionId;

  @override
  State<BidHistoryList> createState() => _BidHistoryListState();
}

class _BidHistoryListState extends State<BidHistoryList> {
  /// Giữ stream trong State: gọi watchBids() trong build() sẽ mở lại listener
  /// Firestore mỗi lần BidProvider thông báo (2 lần cho mỗi lượt đặt giá).
  late final Stream<List<BidModel>> _bids;

  /// Số lượng bid trước đó để phát hiện bid mới
  int _previousBidCount = 0;

  /// Flag để bỏ qua âm thanh lần đầu load dữ liệu
  bool _isFirstLoad = true;

  /// ID của người dẫn đầu trước đó
  String? _previousLeaderId;

  @override
  void initState() {
    super.initState();
    _bids = context.read<BidProvider>().watchBids(widget.auctionId);
  }

  String _formatRelativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inHours < 1) return '${diff.inMinutes} phút trước';
    if (diff.inDays < 1) return '${diff.inHours} giờ trước';
    return '${diff.inDays} ngày trước';
  }

  /// Phát âm thanh thông báo khi có bid mới
  void _playNotificationSound() {
    // Sử dụng âm thanh hệ thống của Flutter
    SystemSound.play(SystemSoundType.alert);
  }

  /// Hiển thị SnackBar thông báo bị vượt giá
  void _showOutbidSnackBar(BuildContext context, BidModel newLeaderBid) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    '⚠ Bạn đã bị vượt giá!',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${newLeaderBid.bidderName} đặt giá ${Formatters.currency(newLeaderBid.amount)}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Colors.orange[700],
        duration: const Duration(seconds: 4),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Đặt giá',
          textColor: Colors.white,
          onPressed: () {
            // Scroll to bid panel (optional - nếu có ScrollController)
          },
        ),
      ),
    );
  }

  /// Kiểm tra xem user có đang tham gia đấu giá phiên này không
  bool _isUserParticipating(List<BidModel> bids, String? userId) {
    if (userId == null) return false;
    return bids.any((bid) => bid.bidderId == userId);
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = context.select<AuthProvider, String?>(
      (p) => p.user?.uid,
    );
    final scheme = Theme.of(context).colorScheme;

    return StreamBuilder<List<BidModel>>(
      stream: _bids,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, color: scheme.error, size: 48),
                  const SizedBox(height: 8),
                  Text(
                    'Không tải được lịch sử đặt giá',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final bids = snapshot.data!;
        final currentLeader = bids.firstOrNull;

        // Phát âm thanh + hiển thị SnackBar nếu:
        // 1. Không phải lần đầu load
        // 2. Có bid mới (số lượng tăng)
        // 3. User đã tham gia đấu giá phiên này (có ít nhất 1 bid)
        // 4. Người dẫn đầu thay đổi
        // 5. Người dẫn đầu mới không phải là mình (bị vượt giá)
        if (!_isFirstLoad && 
            bids.length > _previousBidCount &&
            _isUserParticipating(bids, currentUserId)) {
          // Kiểm tra người dẫn đầu có thay đổi không
          final leaderChanged = currentLeader != null && 
                                 currentLeader.bidderId != _previousLeaderId;
          
          // Phát âm + hiển thị SnackBar nếu người dẫn đầu thay đổi và không phải là mình
          if (leaderChanged && currentLeader.bidderId != currentUserId) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _playNotificationSound();
              _showOutbidSnackBar(context, currentLeader);
            });
          }
        }

        // Cập nhật state
        _previousBidCount = bids.length;
        _previousLeaderId = currentLeader?.bidderId;
        _isFirstLoad = false;

        if (bids.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.gavel, color: scheme.outline, size: 48),
                  const SizedBox(height: 8),
                  Text(
                    'Chưa có lượt đặt giá nào',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          );
        }

        // Danh sách nằm trong ListView của màn chi tiết nên không tự cuộn
        // riêng (Expanded ở đây làm vỡ layout). Tối đa 50 lượt, mới nhất ở đầu.
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Lịch sử đặt giá (${bids.length} lượt)',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            for (final (index, bid) in bids.indexed) ...[
              if (index > 0) const Divider(height: 1),
              _BidCard(
                bid: bid,
                isHighest: index == 0,
                isOwnBid: bid.bidderId == currentUserId,
                formatTime: _formatRelativeTime,
              ),
            ],
          ],
        );
      },
    );
  }
}

class _BidCard extends StatelessWidget {
  const _BidCard({
    required this.bid,
    required this.isHighest,
    required this.isOwnBid,
    required this.formatTime,
  });

  final BidModel bid;
  final bool isHighest;
  final bool isOwnBid;
  final String Function(DateTime) formatTime;

  @override
  Widget build(BuildContext context) {
    // Màu theo theme để đọc được ở cả giao diện sáng và tối.
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = isHighest
        ? (scheme.primaryContainer, scheme.onPrimaryContainer)
        : isOwnBid
            ? (scheme.secondaryContainer, scheme.onSecondaryContainer)
            : (null, scheme.onSurface);
    return Container(
      color: background,
      child: ListTile(
        textColor: foreground,
        iconColor: foreground,
        leading: Icon(
          isHighest
              ? Icons.emoji_events
              : isOwnBid
                  ? Icons.person
                  : Icons.gavel,
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                bid.bidderName,
                style: TextStyle(
                  fontWeight: isHighest ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (isHighest)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Cao nhất',
                  style: TextStyle(
                    color: scheme.onPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          formatTime(bid.createdAt),
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Text(
          Formatters.currency(bid.amount),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: foreground,
          ),
        ),
      ),
    );
  }
}
