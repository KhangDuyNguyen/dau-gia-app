import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/auction_model.dart';
import '../../../providers/auction_provider.dart';
import '../../../services/auction_service.dart';
import '../auction_validators.dart';
import '../widgets/auction_card.dart';

/// Tìm kiếm theo tên (không phân biệt hoa thường/dấu), lọc theo danh mục,
/// trạng thái, khoảng giá và sắp xếp. Bộ lọc giữ trong AuctionProvider.filter.
class AuctionSearchScreen extends StatefulWidget {
  const AuctionSearchScreen({super.key});

  @override
  State<AuctionSearchScreen> createState() => _AuctionSearchScreenState();
}

class _AuctionSearchScreenState extends State<AuctionSearchScreen> {
  late final TextEditingController _keyword;
  Timer? _debounce;

  late Stream<List<AuctionModel>> _stream;
  String? _streamStatus;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AuctionProvider>();
    _keyword = TextEditingController(text: provider.filter.keyword);
    _streamStatus = provider.filter.status;
    _stream = provider.watchByStatus(_streamStatus);
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _keyword.dispose();
    super.dispose();
  }

  AuctionProvider get _provider => context.read<AuctionProvider>();

  void _update(AuctionFilter f) {
    if (f.status != _streamStatus) {
      // Chỉ trạng thái được lọc ở Firestore -> đổi trạng thái mới mở listener mới.
      _streamStatus = f.status;
      _stream = _provider.watchByStatus(f.status);
    }
    _provider.updateFilter(f);
  }

  void _onKeywordChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _update(_provider.filter.copyWith(keyword: value));
    });
    setState(() {}); // hiện/ẩn nút xóa
  }

  Future<void> _pickPriceRange() async {
    final range = await showDialog<_PriceRange>(
      context: context,
      builder: (_) => _PriceRangeDialog(
        initial: (min: _provider.filter.minPrice, max: _provider.filter.maxPrice),
      ),
    );
    if (range == null || !mounted) return;
    _update(
      _provider.filter.copyWith(
        minPrice: range.min,
        maxPrice: range.max,
        clearMinPrice: range.min == null,
        clearMaxPrice: range.max == null,
      ),
    );
  }

  static String _priceLabel(int? min, int? max) {
    if (min != null && max != null) {
      return '${Formatters.currency(min)} – ${Formatters.currency(max)}';
    }
    if (min != null) return 'Từ ${Formatters.currency(min)}';
    if (max != null) return 'Đến ${Formatters.currency(max)}';
    return 'Mọi mức giá';
  }

  void _reset() {
    _keyword.clear();
    _update(const AuctionFilter());
  }

  @override
  Widget build(BuildContext context) {
    final filter = context.watch<AuctionProvider>().filter;
    final hasFilter = filter != const AuctionFilter();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _keyword,
          autofocus: filter.keyword.isEmpty,
          textInputAction: TextInputAction.search,
          onChanged: _onKeywordChanged,
          decoration: InputDecoration(
            hintText: 'Tìm theo tên sản phẩm...',
            border: InputBorder.none,
            suffixIcon: _keyword.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Xóa',
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _keyword.clear();
                      _onKeywordChanged('');
                    },
                  ),
          ),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _MenuChip<String?>(
                  icon: Icons.flag_outlined,
                  label: filter.status == null
                      ? 'Mọi trạng thái'
                      : AuctionStatus.label(filter.status!),
                  active: filter.status != null,
                  options: [
                    const (null, 'Mọi trạng thái'),
                    for (final s in AuctionStatus.values)
                      (s, AuctionStatus.label(s)),
                  ],
                  selected: filter.status,
                  onSelected: (s) => _update(
                    s == null
                        ? filter.copyWith(clearStatus: true)
                        : filter.copyWith(status: s),
                  ),
                ),
                _MenuChip<String?>(
                  icon: Icons.category_outlined,
                  label: filter.category ?? 'Mọi danh mục',
                  active: filter.category != null,
                  options: [
                    const (null, 'Mọi danh mục'),
                    for (final c in AppConstants.categories) (c, c),
                  ],
                  selected: filter.category,
                  onSelected: (c) => _update(
                    c == null
                        ? filter.copyWith(clearCategory: true)
                        : filter.copyWith(category: c),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    avatar: const Icon(Icons.payments_outlined, size: 18),
                    label: Text(_priceLabel(filter.minPrice, filter.maxPrice)),
                    backgroundColor:
                        filter.minPrice != null || filter.maxPrice != null
                        ? Theme.of(context).colorScheme.secondaryContainer
                        : null,
                    onPressed: _pickPriceRange,
                  ),
                ),
                _MenuChip<AuctionSort>(
                  icon: Icons.sort,
                  label: filter.sort.label,
                  active: filter.sort != AuctionSort.endingSoon,
                  options: [for (final s in AuctionSort.values) (s, s.label)],
                  selected: filter.sort,
                  onSelected: (s) => _update(filter.copyWith(sort: s)),
                ),
                if (hasFilter)
                  TextButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.filter_alt_off_outlined),
                    label: const Text('Xóa lọc'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<AuctionModel>>(
              stream: _stream,
              builder: (context, snap) {
                if (snap.hasError) {
                  return const EmptyView(
                    message: 'Không tải được dữ liệu. Kiểm tra kết nối mạng.',
                    icon: Icons.cloud_off,
                  );
                }
                if (!snap.hasData) return const LoadingView();
                final items = filter.apply(snap.data!, DateTime.now());
                if (items.isEmpty) {
                  return const EmptyView(
                    message: 'Không tìm thấy phiên đấu giá phù hợp.',
                    icon: Icons.search_off,
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Text(
                        'Tìm thấy ${items.length} phiên',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    Expanded(
                      child: AuctionGrid(
                        auctions: items,
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

typedef _PriceRange = ({int? min, int? max});

/// Hộp thoại nhập khoảng giá; ô bỏ trống = không giới hạn. Trả về null nếu
/// người dùng đóng mà không áp dụng.
class _PriceRangeDialog extends StatefulWidget {
  const _PriceRangeDialog({required this.initial});

  final _PriceRange initial;

  @override
  State<_PriceRangeDialog> createState() => _PriceRangeDialogState();
}

class _PriceRangeDialogState extends State<_PriceRangeDialog> {
  late final _min = TextEditingController(text: widget.initial.min?.toString());
  late final _max = TextEditingController(text: widget.initial.max?.toString());
  String? _error;

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  void _apply() {
    final error = AuctionValidators.priceRange(_min.text, _max.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.pop<_PriceRange>(context, (
      min: AuctionValidators.parseMoney(_min.text),
      max: AuctionValidators.parseMoney(_max.text),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Khoảng giá'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _min,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Từ (₫)'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _max,
            keyboardType: TextInputType.number,
            onSubmitted: (_) => _apply(),
            decoration: InputDecoration(
              labelText: 'Đến (₫)',
              helperText: 'Bỏ trống nếu không giới hạn',
              errorText: _error,
              errorMaxLines: 2,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () =>
              Navigator.pop<_PriceRange>(context, (min: null, max: null)),
          child: const Text('Mọi mức giá'),
        ),
        FilledButton(onPressed: _apply, child: const Text('Áp dụng')),
      ],
    );
  }
}

/// Chip mở menu chọn một giá trị.
class _MenuChip<T> extends StatelessWidget {
  const _MenuChip({
    required this.icon,
    required this.label,
    required this.active,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final IconData icon;
  final String label;
  final bool active;
  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: PopupMenuButton<int>(
        tooltip: label,
        onSelected: (i) => onSelected(options[i].$1),
        itemBuilder: (_) => [
          for (var i = 0; i < options.length; i++)
            CheckedPopupMenuItem(
              value: i,
              checked: options[i].$1 == selected,
              child: Text(options[i].$2),
            ),
        ],
        child: Chip(
          avatar: Icon(icon, size: 18),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [Text(label), const Icon(Icons.arrow_drop_down, size: 18)],
          ),
          backgroundColor: active ? scheme.secondaryContainer : null,
        ),
      ),
    );
  }
}
