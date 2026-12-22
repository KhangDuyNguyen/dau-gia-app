import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../models/auction_model.dart';
import '../../../providers/bid_provider.dart';

/// Đồng hồ đếm ngược tới [endTime]. Phụ trách: Dương.
class CountdownTimer extends StatefulWidget {
  const CountdownTimer({
    super.key,
    required this.auction,
  });

  final AuctionModel auction;

  @override
  State<CountdownTimer> createState() => _CountdownTimerState();
}

class _CountdownTimerState extends State<CountdownTimer> {
  Timer? _timer;
  Duration _remaining = Duration.zero;

  /// Số giây đã trôi qua kể từ khi hết giờ mà phiên vẫn chưa được đóng.
  int _secondsUnclosed = 0;

  @override
  void initState() {
    super.initState();
    _updateRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateRemaining();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateRemaining() {
    if (!mounted) return;
    
    setState(() {
      _remaining = widget.auction.timeLeftAt(DateTime.now());

      // Hết giờ: đóng phiên ngay, rồi thử lại mỗi 5 giây tới khi đóng được.
      // Server từ chối nếu đồng hồ máy này chạy nhanh hơn, hoặc đang mất mạng.
      if (_remaining == Duration.zero &&
          widget.auction.status == AuctionStatus.active) {
        if (_secondsUnclosed % 5 == 0) {
          context.read<BidProvider>().closeAuctionIfExpired(widget.auction.id);
        }
        _secondsUnclosed++;
      }
    });
  }

  String _formatDuration(Duration d) {
    final days = d.inDays;
    final hours = d.inHours % 24;
    final minutes = d.inMinutes % 60;
    final seconds = d.inSeconds % 60;

    if (days > 0) {
      return '$days ngày ${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:'
          '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    if (minutes > 0) {
      return '${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.auction.effectiveStatusAt(DateTime.now());
    final isClosed = status != AuctionStatus.active;
    final scheme = Theme.of(context).colorScheme;
    final (background, foreground) = isClosed
        ? (scheme.surfaceContainerHighest, scheme.onSurfaceVariant)
        : (scheme.primaryContainer, scheme.onPrimaryContainer);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isClosed ? Icons.lock_clock : Icons.timer,
            color: foreground,
            size: 32,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isClosed ? 'Phiên đấu giá' : 'Thời gian còn lại',
                style: TextStyle(
                  fontSize: 12,
                  color: foreground,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isClosed
                    ? AuctionStatus.label(status)
                    : _formatDuration(_remaining),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: foreground,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
