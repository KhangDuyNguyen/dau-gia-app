import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/image_helper.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../models/auction_model.dart';
import '../../../providers/auction_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/user_service.dart';
import '../auction_validators.dart';

/// Đăng sản phẩm đấu giá mới, hoặc sửa phiên của mình khi truyền [auctionId]
/// (chỉ khi phiên còn mở và chưa có ai đặt giá).
class CreateAuctionScreen extends StatelessWidget {
  const CreateAuctionScreen({super.key, this.auctionId});

  final String? auctionId;

  @override
  Widget build(BuildContext context) {
    final id = auctionId;
    if (id == null) return const _AuctionForm();
    return FutureBuilder<AuctionModel?>(
      future: context.read<AuctionProvider>().watchAuction(id).first,
      builder: (context, snap) {
        Widget body;
        if (snap.hasError) {
          body = const EmptyView(
            message: 'Không tải được phiên đấu giá.',
            icon: Icons.cloud_off,
          );
        } else if (snap.connectionState != ConnectionState.done) {
          body = const LoadingView();
        } else if (snap.data == null) {
          body = const EmptyView(message: 'Phiên đấu giá không tồn tại.');
        } else {
          final a = snap.data!;
          final uid = context.read<AuthProvider>().user?.uid;
          if (!a.canOwnerModify(uid, DateTime.now())) {
            body = const EmptyView(
              message:
                  'Chỉ sửa được phiên của bạn khi phiên còn mở '
                  'và chưa có ai đặt giá.',
              icon: Icons.lock_outline,
            );
          } else {
            return _AuctionForm(initial: a);
          }
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Sửa phiên đấu giá')),
          body: body,
        );
      },
    );
  }
}

enum _ImageSourceMode { upload, url }

class _AuctionForm extends StatefulWidget {
  const _AuctionForm({this.initial});

  /// null = tạo mới.
  final AuctionModel? initial;

  @override
  State<_AuctionForm> createState() => _AuctionFormState();
}

class _AuctionFormState extends State<_AuctionForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _startPrice;
  late final TextEditingController _minStep;
  late final TextEditingController _imageUrl;

  String? _category;
  DateTime? _endTime;
  String? _imageBase64;
  _ImageSourceMode _imageMode = _ImageSourceMode.upload;
  bool _pickingImage = false;
  bool _submitted = false;

  bool get _isEdit => widget.initial != null;

  static const _presets = [
    (Duration(hours: 1), '1 giờ'),
    (Duration(hours: 6), '6 giờ'),
    (Duration(days: 1), '1 ngày'),
    (Duration(days: 3), '3 ngày'),
    (Duration(days: 7), '7 ngày'),
  ];

  @override
  void initState() {
    super.initState();
    final a = widget.initial;
    _title = TextEditingController(text: a?.title);
    _description = TextEditingController(text: a?.description);
    _startPrice = TextEditingController(
      text: a == null ? '' : a.startingPrice.toString(),
    );
    _minStep = TextEditingController(
      text: (a?.bidIncrement ?? AppConstants.defaultBidIncrement).toString(),
    );
    _imageUrl = TextEditingController(text: a?.imageUrl);
    _category = a?.category;
    if (_category != null && !AppConstants.categories.contains(_category)) {
      _category = null;
    }
    _endTime = a?.endTime;
    _imageBase64 = a?.imageBase64;
    if ((a?.imageBase64 ?? '').isEmpty && (a?.imageUrl ?? '').isNotEmpty) {
      _imageMode = _ImageSourceMode.url;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _startPrice.dispose();
    _minStep.dispose();
    _imageUrl.dispose();
    super.dispose();
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickImage({required bool fromCamera}) async {
    setState(() => _pickingImage = true);
    try {
      final b64 = await ImageHelper.pickAndCompressToBase64(
        fromCamera: fromCamera,
      );
      if (b64 != null && mounted) setState(() => _imageBase64 = b64);
    } on ImageTooLargeException catch (e) {
      _showSnack(e.toString());
    } catch (_) {
      _showSnack('Không chọn được ảnh. Hãy kiểm tra quyền truy cập ảnh/camera.');
    } finally {
      if (mounted) setState(() => _pickingImage = false);
    }
  }

  Future<void> _pickEndTime() async {
    final now = DateTime.now();
    final initial = _endTime ?? now.add(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(now) ? now : initial,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(AuctionValidators.maxDuration),
      helpText: 'Ngày kết thúc',
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      helpText: 'Giờ kết thúc',
    );
    if (time == null) return;
    setState(() {
      _endTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  String? _imageUrlValue() {
    final v = _imageUrl.text.trim();
    return v.isEmpty ? null : v;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() => _submitted = true);
    final formOk = _formKey.currentState!.validate();
    final endError = AuctionValidators.endTime(_endTime, DateTime.now());
    if (!formOk || endError != null) {
      if (endError != null) _showSnack(endError);
      return;
    }

    final provider = context.read<AuctionProvider>();
    final useUpload = _imageMode == _ImageSourceMode.upload;
    final imageBase64 = useUpload ? _imageBase64 : null;
    final imageUrl = useUpload ? null : _imageUrlValue();
    final startPrice = AuctionValidators.parseMoney(_startPrice.text)!;
    final minStep = AuctionValidators.parseMoney(_minStep.text)!;

    if (_isEdit) {
      final ok = await provider.updateAuction(widget.initial!.id, {
        'title': _title.text.trim(),
        'description': _description.text.trim(),
        'category': _category,
        'imageUrl': imageUrl,
        'imageBase64': imageBase64,
        'startingPrice': startPrice,
        'bidIncrement': minStep,
        'endTime': _endTime,
      });
      if (!mounted) return;
      if (ok) {
        _showSnack('Đã lưu thay đổi');
        context.pop();
      } else {
        _showSnack(provider.errorMessage ?? 'Không lưu được thay đổi');
      }
      return;
    }

    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) {
      _showSnack('Bạn cần đăng nhập để đăng sản phẩm');
      return;
    }
    final sellerName = await _sellerName();
    if (!mounted) return;

    final now = DateTime.now();
    final id = await provider.createAuction(
      AuctionModel(
        id: '',
        title: _title.text.trim(),
        description: _description.text.trim(),
        category: _category!,
        imageUrl: imageUrl,
        imageBase64: imageBase64,
        startingPrice: startPrice,
        currentPrice: startPrice,
        bidIncrement: minStep,
        sellerId: user.uid,
        sellerName: sellerName,
        startTime: now,
        endTime: _endTime!,
        createdAt: now,
      ),
    );
    if (!mounted) return;
    if (id != null) {
      _showSnack('Đã đăng sản phẩm đấu giá');
      context.pushReplacement(AppRoutes.auctionDetailPath(id));
    } else {
      _showSnack(provider.errorMessage ?? 'Không đăng được sản phẩm');
    }
  }

  /// Tên hiển thị: ưu tiên hồ sơ `users/{uid}`, sau đó tài khoản Firebase.
  Future<String> _sellerName() async {
    final user = context.read<AuthProvider>().user!;
    final userService = context.read<UserService>();
    try {
      final profile = await userService.getUser(user.uid);
      if (profile != null && profile.displayName.trim().isNotEmpty) {
        return profile.displayName.trim();
      }
    } catch (_) {
      // UserService chưa sẵn sàng / lỗi mạng: dùng thông tin tài khoản.
    }
    final candidates = [user.displayName, user.email, user.phoneNumber];
    for (final c in candidates) {
      if (c != null && c.trim().isNotEmpty) return c.trim();
    }
    return 'Người bán';
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<AuctionProvider>().isSaving;
    final theme = Theme.of(context);
    final now = DateTime.now();
    final endError = _submitted
        ? AuctionValidators.endTime(_endTime, now)
        : null;
    final startPrice = AuctionValidators.parseMoney(_startPrice.text);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Sửa phiên đấu giá' : 'Đăng sản phẩm đấu giá'),
      ),
      body: AbsorbPointer(
        absorbing: saving,
        child: Form(
          key: _formKey,
          autovalidateMode: _submitted
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              // ---------- Ảnh ----------
              Text('Ảnh sản phẩm', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SegmentedButton<_ImageSourceMode>(
                segments: const [
                  ButtonSegment(
                    value: _ImageSourceMode.upload,
                    icon: Icon(Icons.photo_library_outlined),
                    label: Text('Chọn ảnh'),
                  ),
                  ButtonSegment(
                    value: _ImageSourceMode.url,
                    icon: Icon(Icons.link),
                    label: Text('Dán URL'),
                  ),
                ],
                selected: {_imageMode},
                onSelectionChanged: (s) => setState(() => _imageMode = s.first),
              ),
              const SizedBox(height: 12),
              _buildImagePreview(theme),
              if (_imageMode == _ImageSourceMode.upload)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickingImage
                              ? null
                              : () => _pickImage(fromCamera: false),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Thư viện'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickingImage
                              ? null
                              : () => _pickImage(fromCamera: true),
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('Chụp ảnh'),
                        ),
                      ),
                      if (_imageBase64 != null) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Bỏ ảnh',
                          onPressed: () => setState(() => _imageBase64 = null),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextFormField(
                    controller: _imageUrl,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Đường dẫn ảnh (https://...)',
                      prefixIcon: Icon(Icons.link),
                    ),
                    validator: AuctionValidators.imageUrl,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Ảnh tải lên được nén dưới 300KB. Có thể bỏ trống.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              const SizedBox(height: 20),

              // ---------- Thông tin ----------
              TextFormField(
                controller: _title,
                maxLength: AuctionValidators.titleMax,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Tên sản phẩm *',
                  prefixIcon: Icon(Icons.label_outline),
                ),
                validator: AuctionValidators.title,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _description,
                minLines: 3,
                maxLines: 8,
                maxLength: AuctionValidators.descriptionMax,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Mô tả *',
                  alignLabelWithHint: true,
                  hintText: 'Tình trạng, xuất xứ, phụ kiện kèm theo...',
                ),
                validator: AuctionValidators.description,
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Danh mục *',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: [
                  for (final c in AppConstants.categories)
                    DropdownMenuItem(value: c, child: Text(c)),
                ],
                onChanged: (v) => setState(() => _category = v),
                validator: AuctionValidators.category,
              ),
              const SizedBox(height: 16),

              // ---------- Giá ----------
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _startPrice,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Giá khởi điểm (₫) *',
                        helperText: startPrice == null
                            ? null
                            : Formatters.currency(startPrice),
                      ),
                      validator: AuctionValidators.startPrice,
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _minStep,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Bước giá (₫) *',
                        helperText: _stepHelper(),
                      ),
                      validator: (v) =>
                          AuctionValidators.minStep(v, _startPrice.text),
                      onChanged: (_) => setState(() {}),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ---------- Thời gian kết thúc ----------
              Text('Thời gian kết thúc *', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final (d, label) in _presets)
                    ActionChip(
                      label: Text('+$label'),
                      onPressed: () => setState(
                        () => _endTime = DateTime.now().add(d),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickEndTime,
                icon: const Icon(Icons.event),
                label: Text(
                  _endTime == null
                      ? 'Chọn ngày giờ kết thúc'
                      : 'Kết thúc lúc ${Formatters.dateTime(_endTime!)}',
                ),
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  foregroundColor: endError != null ? theme.colorScheme.error : null,
                ),
              ),
              if (_endTime != null && endError == null)
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4),
                  child: Text(
                    'Thời lượng: ${Formatters.duration(_endTime!.difference(now))}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              if (endError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4, left: 4),
                  child: Text(
                    endError,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 28),
              FilledButton.icon(
                onPressed: saving ? null : _submit,
                icon: saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(_isEdit ? Icons.save_outlined : Icons.publish),
                label: Text(_isEdit ? 'Lưu thay đổi' : 'Đăng sản phẩm'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _stepHelper() {
    final step = AuctionValidators.parseMoney(_minStep.text);
    return step == null ? null : Formatters.currency(step);
  }

  Widget _buildImagePreview(ThemeData theme) {
    final hasUpload =
        _imageMode == _ImageSourceMode.upload && _imageBase64 != null;
    final url = _imageMode == _ImageSourceMode.url ? _imageUrlValue() : null;
    final validUrl = url != null && AuctionValidators.imageUrl(url) == null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: _pickingImage
            ? const LoadingView()
            : (hasUpload || validUrl)
            ? AppImage(
                imageBase64: hasUpload ? _imageBase64 : null,
                imageUrl: validUrl ? url : null,
              )
            : Container(
                color: theme.colorScheme.surfaceContainerHighest,
                child: Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 48,
                  color: theme.colorScheme.outline,
                ),
              ),
      ),
    );
  }
}
