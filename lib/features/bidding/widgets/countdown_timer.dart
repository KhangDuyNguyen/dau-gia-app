import 'package:material_ui/material_ui.dart';

import '../../../core/utils/formatters.dart';

/// Đồng hồ đếm ngược tới [endTime]. Phụ trách: Dương.
class CountdownTimer extends StatelessWidget {
  const CountdownTimer({super.key, required this.endTime, this.onEnded});

  final DateTime endTime;

  /// Gọi khi hết giờ -> dùng để gọi BidService.closeAuctionIfExpired.
  final VoidCallback? onEnded;

  @override
  Widget build(BuildContext context) {
    // TODO(duong): chuyển thành StatefulWidget + Timer.periodic(1 giây),
    // gọi onEnded một lần khi về 0, hủy Timer trong dispose().
    final left = endTime.difference(DateTime.now());
    return ListTile(
      leading: const Icon(Icons.timer_outlined),
      title: Text('Còn lại: ${Formatters.duration(left)}'),
      subtitle: const Text('Chưa hoàn thiện: chưa tự đếm ngược (Dương)'),
    );
  }
}
