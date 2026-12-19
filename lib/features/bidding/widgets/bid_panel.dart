import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formatters.dart';
import '../../../models/auction_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/bid_provider.dart';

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

  void _onQuickBid() {
    final provider = context.read<BidProvider>();
    final authProvider = context.read<AuthProvider>();
    
    provider.clearError();
    
    final amount = widget.auction.currentPrice + widget.auction.bidIncrement;
    final user = authProvider.user;
    
    if (user == null) return;
    
    provider.placeBid(
      auctionId: widget.auction.id,
      amount: amount,
      bidderId: user.uid,
      bidderName: user.displayName ?? 'Người dùng',
    );
  }

  void _onManualBid() {
    if (!_formKey.currentState!.validate()) return;
    
    final amount = int.tryParse(_controller.text);
    if (amount == null) return;
    
    final provider = context.read<BidProvider>();
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.user;
    
    if (user == null) return;
    
    provider.clearError();
    
    provider.placeBid(
      auctionId: widget.auction.id,
      amount: amount,
      bidderId: user.uid,
      bidderName: user.displayName ?? 'Người dùng',
    ).then((_) {
      if (provider.errorMessage == null) {
        _controller.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BidProvider>(
      builder: (context, provider, _) {
        final minAmount = widget.auction.currentPrice + widget.auction.bidIncrement;
        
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
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),
                
                // Quick bid button
                ElevatedButton.icon(
                  onPressed: _canBid && !provider.isPlacing ? _onQuickBid : null,
                  icon: provider.isPlacing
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
                          enabled: _canBid && !provider.isPlacing,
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
                        onPressed: _canBid && !provider.isPlacing ? _onManualBid : null,
                        child: const Text('Đặt giá'),
                      ),
                    ],
                  ),
                ),
                
                // Error message display
                if (provider.errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      border: Border.all(color: Colors.red[300]!),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline, color: Colors.red[700], size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            provider.errorMessage!,
                            style: TextStyle(color: Colors.red[700]),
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
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.grey[700], size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _getDisabledReason(),
                            style: TextStyle(color: Colors.grey[700]),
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
