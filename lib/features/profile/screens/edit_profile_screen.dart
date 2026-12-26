import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/image_helper.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/common_widgets.dart';
import '../../../providers/auth_provider.dart';
import '../../../services/user_service.dart';
import '../profile_validators.dart';
import '../widgets/profile_avatar.dart';

/// Sửa tên, SĐT, địa chỉ, ảnh đại diện; ghi vào `users/{uid}`.
/// Phụ trách: Hoàng.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  /// Ảnh đại diện nén nhỏ hơn ảnh sản phẩm (100KB).
  static const int maxAvatarBytes = 100 * 1024;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();

  String? _email;
  String? _avatarBase64;
  String? _avatarUrl;
  bool _loading = true;
  bool _saving = false;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    try {
      final profile = await context.read<UserService>().getUser(user.uid);
      _name.text = profile?.displayName ?? user.displayName ?? '';
      _phone.text = profile?.phoneNumber ?? user.phoneNumber ?? '';
      _address.text = profile?.address ?? '';
      _email = profile?.email ?? user.email;
      _avatarBase64 = profile?.avatarBase64;
      _avatarUrl = profile?.avatarUrl;
    } catch (_) {
      _name.text = user.displayName ?? '';
      _phone.text = user.phoneNumber ?? '';
      _email = user.email;
      _snack('Không tải được hồ sơ, bạn vẫn có thể nhập và lưu.');
    }
    if (mounted) setState(() => _loading = false);
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _pickImage({required bool fromCamera}) async {
    setState(() => _picking = true);
    try {
      final b64 = await ImageHelper.pickAndCompressToBase64(
        fromCamera: fromCamera,
        maxBytes: EditProfileScreen.maxAvatarBytes,
      );
      if (b64 != null && mounted) {
        setState(() {
          _avatarBase64 = b64;
          _avatarUrl = null;
        });
      }
    } on ImageTooLargeException {
      _snack('Ảnh quá lớn, hãy chọn ảnh khác.');
    } catch (_) {
      _snack('Không chọn được ảnh.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _enterUrl() async {
    final controller = TextEditingController(text: _avatarUrl ?? '');
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final key = GlobalKey<FormState>();
        return AlertDialog(
          title: const Text('Ảnh từ đường dẫn'),
          content: Form(
            key: key,
            child: TextFormField(
              controller: controller,
              autofocus: true,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                hintText: 'https://...',
                border: OutlineInputBorder(),
              ),
              validator: ProfileValidators.avatarUrl,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () {
                if (key.currentState!.validate()) {
                  Navigator.pop(ctx, controller.text.trim());
                }
              },
              child: const Text('Dùng ảnh này'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (url != null && mounted) {
      setState(() {
        _avatarUrl = url;
        _avatarBase64 = null;
      });
    }
  }

  Future<void> _showAvatarOptions() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Chọn từ thư viện'),
              onTap: () => Navigator.pop(ctx, 'gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Chụp ảnh'),
              onTap: () => Navigator.pop(ctx, 'camera'),
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Nhập đường dẫn ảnh'),
              onTap: () => Navigator.pop(ctx, 'url'),
            ),
            if ((_avatarBase64 ?? '').isNotEmpty ||
                (_avatarUrl ?? '').isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Xóa ảnh đại diện'),
                onTap: () => Navigator.pop(ctx, 'remove'),
              ),
          ],
        ),
      ),
    );
    switch (choice) {
      case 'gallery':
        await _pickImage(fromCamera: false);
      case 'camera':
        await _pickImage(fromCamera: true);
      case 'url':
        await _enterUrl();
      case 'remove':
        setState(() {
          _avatarBase64 = null;
          _avatarUrl = null;
        });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final uid = context.read<AuthProvider>().user?.uid;
    if (uid == null) return;
    setState(() => _saving = true);
    final phone = _phone.text.trim();
    try {
      await context.read<UserService>().updateUser(uid, {
        'displayName': _name.text.trim(),
        'phoneNumber': phone.isEmpty ? null : Validators.normalizePhone(phone),
        'address': _address.text.trim().isEmpty ? null : _address.text.trim(),
        'avatarBase64': _avatarBase64,
        'avatarUrl': _avatarUrl,
        if (_email != null) 'email': _email,
      });
      if (!mounted) return;
      _snack('Đã lưu hồ sơ');
      context.pop();
    } catch (_) {
      _snack('Không lưu được hồ sơ. Kiểm tra mạng và thử lại.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sửa hồ sơ')),
      body: _loading
          ? const LoadingView()
          : Form(
              key: _formKey,
              // Ô đang báo lỗi thì kiểm tra lại ngay khi gõ, để chữ đỏ mất đi.
              autovalidateMode: AutovalidateMode.onUserInteractionIfError,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Center(
                    child: Stack(
                      children: [
                        ProfileAvatar(
                          name: _name.text,
                          avatarBase64: _avatarBase64,
                          avatarUrl: _avatarUrl,
                          radius: 52,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: IconButton.filled(
                            tooltip: 'Đổi ảnh đại diện',
                            onPressed: _picking || _saving
                                ? null
                                : _showAvatarOptions,
                            icon: _picking
                                ? const SizedBox.square(
                                    dimension: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.camera_alt_outlined),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ảnh được nén dưới 100KB và lưu trong hồ sơ.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Họ tên',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                    ),
                    validator: Validators.displayName,
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      labelText: 'Số điện thoại',
                      hintText: '0912345678',
                      prefixIcon: Icon(Icons.phone_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: ProfileValidators.optionalPhone,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _address,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Địa chỉ (không bắt buộc)',
                      prefixIcon: Icon(Icons.home_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: ProfileValidators.address,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: _email ?? '',
                    enabled: false,
                    decoration: const InputDecoration(
                      labelText: 'Email (không đổi được)',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _saving || _picking ? null : _save,
                    icon: _saving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save_outlined),
                    label: const Text('Lưu thay đổi'),
                  ),
                ],
              ),
            ),
    );
  }
}
