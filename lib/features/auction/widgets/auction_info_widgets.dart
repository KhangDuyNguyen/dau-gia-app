import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/auction_model.dart';

/// Dòng "Còn lại: ..." tự cập nhật mỗi giây. Dùng trong card danh sách.
/// (Đồng hồ đếm ngược đầy đủ ở màn chi tiết là CountdownTimer của Dương.)
class TimeLeftText extends StatefulWidget {
  const TimeLeftText({super.key, required this.auction, this.style});

  final AuctionModel auction;
  final TextStyle? style;

  @override
  State<TimeLeftText> createState() => _TimeLeftTextState();
}

class _TimeLeftTextState extends State<TimeLeftText> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (widget.auction.isEndedAt(DateTime.now())) _timer?.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final a = widget.auction;
    final status = a.effectiveStatusAt(now);
    final scheme = Theme.of(context).colorScheme;
    if (status != AuctionStatus.active) {
      return Text(
        AuctionStatus.label(status),
        style: (widget.style ?? const TextStyle()).copyWith(
          color: scheme.outline,
        ),
      );
    }
    final left = a.timeLeftAt(now);
    final urgent = left < const Duration(hours: 1);
    return Text(
      Formatters.duration(left),
      style: (widget.style ?? const TextStyle()).copyWith(
        color: urgent ? scheme.error : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// Nhãn trạng thái phiên (Đang diễn ra / Đã kết thúc / Đã hủy).
class AuctionStatusChip extends StatelessWidget {
  const AuctionStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (bg, fg) = switch (status) {
      AuctionStatus.active => (scheme.primaryContainer, scheme.onPrimaryContainer),
      AuctionStatus.cancelled => (scheme.errorContainer, scheme.onErrorContainer),
      _ => (scheme.surfaceContainerHighest, scheme.onSurfaceVariant),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        AuctionStatus.label(status),
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// Hiện giá tiền đậm theo màu primary.
class PriceText extends StatelessWidget {
  const PriceText(this.value, {super.key, this.fontSize = 16});

  final int value;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text(
      Formatters.currency(value),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: fontSize,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
