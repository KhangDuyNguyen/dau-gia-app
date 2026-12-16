import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common_widgets.dart';

class MyAuctionsScreen extends StatelessWidget {
  const MyAuctionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đấu giá của tôi')),
      body: const UnderConstruction(
        screenName: 'Đấu giá của tôi',
        owner: 'Hoàng',
        todos: [
          'Tab "Tôi đăng bán": AuctionService.watchAuctionsBySeller(uid)',
          'Hiện trạng thái: đang diễn ra / đã kết thúc + người thắng',
        ],
      ),
    );
  }
}
