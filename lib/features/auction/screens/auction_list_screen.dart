import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';

/// Tab "Đấu giá" trên trang chủ.
class AuctionListScreen extends StatelessWidget {
  const AuctionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đấu giá'),
        actions: [
          IconButton(
            tooltip: 'Tìm kiếm',
            icon: const Icon(Icons.search),
            onPressed: () => context.push(AppRoutes.search),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.createAuction),
        icon: const Icon(Icons.add),
        label: const Text('Đăng sản phẩm'),
      ),
      body: UnderConstruction(
        screenName: 'Danh sách đấu giá',
        owner: 'Đạt',
        todos: const [
          'StreamBuilder từ AuctionProvider.auctions (realtime)',
          'Card: ảnh, tên, giá hiện tại, thời gian còn lại',
          'Lọc nhanh theo danh mục (chip)',
        ],
        actions: [
          OutlinedButton(
            onPressed: () => context.push(AppRoutes.auctionDetailPath('demo')),
            child: const Text('Xem màn hình chi tiết (mẫu)'),
          ),
        ],
      ),
    );
  }
}
