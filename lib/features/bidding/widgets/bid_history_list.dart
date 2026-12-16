import 'package:material_ui/material_ui.dart';

/// Lịch sử đặt giá realtime của một phiên. Phụ trách: Dương.
class BidHistoryList extends StatelessWidget {
  const BidHistoryList({super.key, required this.auctionId});

  final String auctionId;

  @override
  Widget build(BuildContext context) {
    // TODO(duong): StreamBuilder<List<BidModel>> từ BidService.watchBids,
    // hiển thị tên người đặt, số tiền (Formatters.currency), thời gian.
    return const ListTile(
      leading: Icon(Icons.history),
      title: Text('Lịch sử đặt giá'),
      subtitle: Text('Chưa hoàn thiện (Dương)'),
    );
  }
}
