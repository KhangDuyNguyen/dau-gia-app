import 'dart:convert';

import 'package:material_ui/material_ui.dart';

/// Ảnh đại diện tròn: ưu tiên base64, sau đó URL, cuối cùng chữ cái đầu tên.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    this.avatarBase64,
    this.avatarUrl,
    this.radius = 40,
  });

  final String name;
  final String? avatarBase64;
  final String? avatarUrl;
  final double radius;

  ImageProvider? _image() {
    final b64 = avatarBase64;
    if (b64 != null && b64.isNotEmpty) {
      try {
        return MemoryImage(base64Decode(b64));
      } on FormatException {
        return null;
      }
    }
    final url = avatarUrl;
    if (url != null && url.isNotEmpty) return NetworkImage(url);
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final image = _image();
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
    return CircleAvatar(
      radius: radius,
      foregroundImage: image,
      onForegroundImageError: image == null ? null : (_, _) {},
      child: Text(initial, style: TextStyle(fontSize: radius * 0.8)),
    );
  }
}
