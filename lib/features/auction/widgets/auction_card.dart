import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/auction_model.dart';
import '../../profile/widgets/favorite_button.dart';
import 'auction_info_widgets.dart';

/// Thẻ sản phẩm dùng chung: ảnh, tên, giá hiện tại, thời gian còn lại.
///
/// Dùng ở Trang chủ, Tìm kiếm; Hoàng dùng lại cho "Đấu giá của tôi"/"Yêu thích".
/// Mặc định bấm vào sẽ mở màn hình chi tiết; truyền [onTap] để đổi hành vi.
class AuctionCard extends StatelessWidget {
  const AuctionCard({super.key, required this.auction, this.onTap});

  final AuctionModel auction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = auction.effectiveStatusAt(DateTime.now());
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap:
            onTap ??
            () => context.push(AppRoutes.auctionDetailPath(auction.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Ảnh lấy phần còn lại của ô lưới sau khi đủ chỗ cho chữ. Giữ tỉ lệ
            // cố định thì máy nhỏ hoặc để chữ to sẽ tràn mất dòng đếm giờ.
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'auction-image-${auction.id}',
                    child: AppImage(
                      imageUrl: auction.imageUrl,
                      imageBase64: auction.imageBase64,
                    ),
                  ),
                  Positioned(
                    left: 6,
                    top: 6,
                    child: _Badge(text: auction.category),
                  ),
                  if (status != AuctionStatus.active)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: AuctionStatusChip(status: status),
                    ),
                  // Nút tim yêu thích (module profile — Hoàng).
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: FavoriteButton(auction: auction, onImage: true),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    auction.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 4),
                  PriceText(auction.currentPrice),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.timer_outlined,
                        size: 14,
                        color: theme.colorScheme.outline,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: TimeLeftText(
                          auction: auction,
                          style: theme.textTheme.bodySmall,
                        ),
                      ),
                      Icon(
                        Icons.gavel,
                        size: 14,
                        color: theme.colorScheme.outline,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${auction.bidCount}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 11),
      ),
    );
  }
}

/// Lưới thẻ sản phẩm 2 cột (tự tăng số cột trên màn hình rộng).
class AuctionGrid extends StatelessWidget {
  const AuctionGrid({super.key, required this.auctions, this.padding});

  final List<AuctionModel> auctions;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: padding ?? const EdgeInsets.fromLTRB(12, 4, 12, 96),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.66,
      ),
      itemCount: auctions.length,
      itemBuilder: (context, i) => AuctionCard(auction: auctions[i]),
    );
  }
}
