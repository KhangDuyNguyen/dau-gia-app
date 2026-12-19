import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/common_widgets.dart';

/// Tab "Yêu thích" trên trang chủ (dữ liệu sqflite cục bộ).
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Yêu thích')),
      body: const UnderConstruction(
        screenName: 'Danh sách yêu thích',
        owner: 'Hoàng',
        todos: [
          'Đọc LocalDbService.getFavorites()',
          'Vuốt để xóa, chạm để mở chi tiết',
          'Mục "Đã xem gần đây" (getRecentlyViewed)',
        ],
      ),
    );
  }
}
