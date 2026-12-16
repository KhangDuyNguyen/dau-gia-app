import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common_widgets.dart';

class AuctionSearchScreen extends StatelessWidget {
  const AuctionSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tìm kiếm & lọc')),
      body: const UnderConstruction(
        screenName: 'Tìm kiếm / lọc',
        owner: 'Đạt',
        todos: [
          'Ô tìm theo tên (titleLower, tìm theo tiền tố hoặc lọc phía client)',
          'Lọc: danh mục, trạng thái (đang diễn ra/đã kết thúc), khoảng giá',
          'Sắp xếp: sắp kết thúc, mới nhất, giá tăng/giảm',
        ],
      ),
    );
  }
}
