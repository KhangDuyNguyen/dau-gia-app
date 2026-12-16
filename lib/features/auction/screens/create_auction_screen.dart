import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common_widgets.dart';

class CreateAuctionScreen extends StatelessWidget {
  const CreateAuctionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đăng sản phẩm đấu giá')),
      body: const UnderConstruction(
        screenName: 'Tạo phiên đấu giá',
        owner: 'Đạt',
        todos: [
          'Form: tên, mô tả, danh mục, giá khởi điểm, bước giá, thời gian kết thúc',
          'Ảnh: nhập URL hoặc chọn ảnh -> ImageHelper nén < 300KB -> base64',
          'Gọi AuctionService.createAuction, quay về danh sách',
        ],
      ),
    );
  }
}
