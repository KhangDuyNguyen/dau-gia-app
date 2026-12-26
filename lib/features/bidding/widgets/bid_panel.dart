import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/utils/public_name.dart';
import '../../../models/auction_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/bid_provider.dart';
import '../../../services/user_service.dart';

/// Khu vực nhập giá và nút "Đặt giá". Phụ trách: Dương.
class BidPanel extends StatefulWidget {
  const BidPanel({super.key, required this.auction});

  final AuctionModel auction;

  @override
  State<BidPanel> createState() => _BidPanelState();
}

class _BidPanelState extends State<BidPanel> {
  final _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  /// Khóa nút từ lúc bấm tới lúc có kết quả, kể cả khi đang lấy tên.
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    // BidProvider dùng chung cho mọi phiên: bỏ lỗi còn lại của phiên vừa xem.
    final provider = context.read<BidProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) => provider.clearError());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canBid {
    final uid = context.read<AuthProvider>().user?.uid;
    final now = DateTime.now();
    return widget.auction.status == 'active' &&
        now.isBefore(widget.auction.endTime) &&
        uid != null &&
        uid != widget.auction.sellerId;
  }

  /// Trả về true nếu đặt được giá.
  Future<bool> _placeBid(int amount) async {
    final user = context.read<AuthProvider>().user;
    if (user == null || _sending) return false;
    final provider = context.read<BidProvider>();
    final users = context.read<UserService>();

    setState(() => _sending = true);
    await provider.placeBid(
      auctionId: widget.auction.id,
      amount: amount,
      bidderId: user.uid,
      bidderName: await publicNameOf(user, users),
    );
    if (mounted) setState(() => _sending = false);
    return provider.errorMessage == null;
  }

  void _onQuickBid() => _placeBid(widget.auction.minNextBid);

  Future<void> _onManualBid() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = int.tryParse(_controller.text);
    if (amount == null) return;

    if (await _placeBid(amount) && mounted) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BidProvider>(
      builder: (context, provider, _) {
        final minAmount = widget.auction.minNextBid;
        final scheme = Theme.of(context).colorScheme;
        final busy = _sending || provider.isPlacing;

        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Current price display
                Text(
                  'Giá hiện tại: ${Formatters.currency(widget.auction.currentPrice)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  'Giá đặt tối thiểu: ${Formatters.currency(minAmount)}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Quick bid button
                ElevatedButton.icon(
                  onPressed: _canBid && !busy ? _onQuickBid : null,
                  icon: busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.gavel),
                  label: Text('Đặt nhanh: +${Formatters.currency(widget.auction.bidIncrement)}'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Manual input section
                Text(
                  'Hoặc nhập giá tùy chỉnh:',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                
                Form(
                  key: _formKey,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _controller,
                          enabled: _canBid && !busy,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            hintText: 'Nhập số tiền',
                            border: const OutlineInputBorder(),
                            suffixText: '₫',
                            errorMaxLines: 2,
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Vui lòng nhập số tiền';
                            }
                            final amount = int.tryParse(value);
                            if (amount == null) {
                              return 'Số tiền không hợp lệ';
                            }
                            if (amount < minAmount) {
                              return 'Giá đặt tối thiểu: ${Formatters.currency(minAmount)}';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _canBid && !busy ? _onManualBid : null,
                        child: const Text('Đặt giá'),
                      ),
                    ],
                  ),
                ),
                
                // Error message display (hết giờ thì dòng lý do bên dưới là đủ)
                if (provider.errorMessage != null && _canBid) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.errorContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: scheme.onErrorContainer,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            provider.errorMessage!,
                            style: TextStyle(color: scheme.onErrorContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                // Disabled state message
                if (!_canBid) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: scheme.onSurfaceVariant,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _getDisabledReason(),
                            style: TextStyle(color: scheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  String _getDisabledReason() {
    final uid = context.read<AuthProvider>().user?.uid;
    
    if (uid == null) {
      return 'Vui lòng đăng nhập để đặt giá';
    }
    
    if (uid == widget.auction.sellerId) {
      return 'Chủ phiên không thể đặt giá';
    }
    
    final now = DateTime.now();
    if (!now.isBefore(widget.auction.endTime)) {
      return 'Phiên đấu giá đã hết hạn';
    }
    
    if (widget.auction.status != 'active') {
      return 'Phiên đấu giá đã kết thúc';
    }
    
    return 'Không thể đặt giá';
  }
}
