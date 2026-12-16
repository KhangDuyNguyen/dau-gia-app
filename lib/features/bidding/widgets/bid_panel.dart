import 'package:material_ui/material_ui.dart';

/// Khu vực nhập giá và nút "Đặt giá". Phụ trách: Dương.
class BidPanel extends StatelessWidget {
  const BidPanel({super.key, required this.auctionId});

  final String auctionId;

  @override
  Widget build(BuildContext context) {
    // TODO(duong): nhận AuctionModel, gợi ý giá = auction.minNextBid,
    // nút +bước giá, gọi BidProvider.placeBid, hiện SnackBar lỗi/thành công,
    // khóa nút khi phiên đã kết thúc hoặc người xem là chủ phiên.
    return const Card(
      margin: EdgeInsets.all(16),
      child: ListTile(
        leading: Icon(Icons.gavel),
        title: Text('Đặt giá'),
        subtitle: Text('Chưa hoàn thiện (Dương)'),
      ),
    );
  }
}
