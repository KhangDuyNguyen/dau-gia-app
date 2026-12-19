import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formatters.dart';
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
  bool _hasTriggeredClose = false;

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

      // Trigger auto-close when time expires
      if (_remaining == Duration.zero &&
          !_hasTriggeredClose &&
          widget.auction.status == 'active') {
        _hasTriggeredClose = true;
        context.read<BidProvider>().closeAuctionIfExpired(widget.auction.id);
      }
    });
  }

  String _formatDuration(Duration d) {
    if (d == Duration.zero) return 'Đã kết thúc';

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
    final isExpired = _remaining == Duration.zero;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isExpired ? Colors.red[50] : Colors.orange[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isExpired ? Colors.red[200]! : Colors.orange[200]!,
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isExpired ? Icons.lock_clock : Icons.timer,
            color: isExpired ? Colors.red[700] : Colors.orange[700],
            size: 32,
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isExpired ? 'Đã kết thúc' : 'Thời gian còn lại',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatDuration(_remaining),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isExpired ? Colors.red[700] : Colors.orange[800],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
