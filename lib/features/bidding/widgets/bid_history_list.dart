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
  final _scrollController = ScrollController();
  List<BidModel> _previousBids = [];

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _formatRelativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inHours < 1) return '${diff.inMinutes} phút trước';
    if (diff.inDays < 1) return '${diff.inHours} giờ trước';
    return '${diff.inDays} ngày trước';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<BidProvider>();
    final currentUserId = context.watch<AuthProvider>().user?.uid;

    return StreamBuilder<List<BidModel>>(
      stream: provider.watchBids(widget.auctionId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 8),
                  Text(
                    'Không tải được lịch sử đặt giá',
                    style: TextStyle(color: Colors.grey[600]),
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

        if (bids.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.gavel, color: Colors.grey[400], size: 48),
                  const SizedBox(height: 8),
                  Text(
                    'Chưa có lượt đặt giá nào',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
          );
        }

        // Auto-scroll to top when new bid arrives
        if (bids.length > _previousBids.length) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_scrollController.hasClients) {
              _scrollController.animateTo(
                0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
          });
        }
        _previousBids = bids;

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
            Expanded(
              child: ListView.separated(
                controller: _scrollController,
                itemCount: bids.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final bid = bids[index];
                  final isHighest = index == 0;
                  final isOwnBid = bid.bidderId == currentUserId;

                  return _BidCard(
                    bid: bid,
                    isHighest: isHighest,
                    isOwnBid: isOwnBid,
                    formatTime: _formatRelativeTime,
                  );
                },
              ),
            ),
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
    return Container(
      color: isHighest
          ? Colors.amber[50]
          : isOwnBid
              ? Colors.blue[50]
              : null,
      child: ListTile(
        leading: isHighest
            ? const Icon(Icons.emoji_events, color: Colors.orange)
            : isOwnBid
                ? const Icon(Icons.person, color: Colors.blue)
                : const Icon(Icons.gavel, color: Colors.grey),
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
                  color: Colors.orange,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Cao nhất',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          formatTime(bid.createdAt),
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
        trailing: Text(
          Formatters.currency(bid.amount),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isHighest ? Colors.orange[700] : Colors.black87,
          ),
        ),
      ),
    );
  }
}
