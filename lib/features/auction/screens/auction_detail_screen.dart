import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common_widgets.dart';
import '../../bidding/widgets/bid_history_list.dart';
import '../../bidding/widgets/bid_panel.dart';
import '../../bidding/widgets/countdown_timer.dart';

/// Chi tiết phiên. Phần thông tin sản phẩm: Đạt. Phần đặt giá (widget trong
/// features/bidding): Dương.
class AuctionDetailScreen extends StatelessWidget {
  const AuctionDetailScreen({super.key, required this.auctionId});

  final String auctionId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết đấu giá')),
      body: ListView(
        children: [
          SizedBox(
            height: 260,
            child: UnderConstruction(
              screenName: 'Thông tin sản phẩm ($auctionId)',
              owner: 'Đạt',
              todos: const [
                'StreamBuilder AuctionService.watchAuction (realtime)',
                'Ảnh, tên, mô tả, người bán, giá hiện tại, người dẫn đầu',
                'Nút yêu thích (LocalDbService), lưu "đã xem gần đây"',
              ],
            ),
          ),
          const Divider(),
          // Các widget dưới đây do Dương làm, nhận auction từ stream ở trên.
          CountdownTimer(endTime: DateTime.now().add(const Duration(hours: 1))),
          BidPanel(auctionId: auctionId),
          BidHistoryList(auctionId: auctionId),
        ],
      ),
    );
  }
}
