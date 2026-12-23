import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../models/auction_model.dart';
import '../../../providers/favorites_provider.dart';

/// Nút tim trên thẻ sản phẩm / màn hình chi tiết. Phụ trách: Hoàng.
///
/// [onImage] = true: nền tối tròn để nổi trên ảnh sản phẩm.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.auction,
    this.onImage = false,
  });

  final AuctionModel auction;
  final bool onImage;

  Future<void> _toggle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final added = await context.read<FavoritesProvider>().toggleFavorite(
        auction,
      );
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(added ? 'Đã thêm vào yêu thích' : 'Đã bỏ yêu thích'),
            duration: const Duration(seconds: 1),
          ),
        );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Không lưu được yêu thích')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorite = context.select<FavoritesProvider, bool>(
      (p) => p.isFavorite(auction.id),
    );
    final icon = Icon(
      favorite ? Icons.favorite : Icons.favorite_border,
      color: favorite ? Colors.redAccent : (onImage ? Colors.white : null),
      size: onImage ? 20 : null,
    );
    final tooltip = favorite ? 'Bỏ yêu thích' : 'Thêm vào yêu thích';
    if (!onImage) {
      return IconButton(
        tooltip: tooltip,
        icon: icon,
        onPressed: () => _toggle(context),
      );
    }
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _toggle(context),
        child: Tooltip(
          message: tooltip,
          child: Padding(padding: const EdgeInsets.all(8), child: icon),
        ),
      ),
    );
  }
}
