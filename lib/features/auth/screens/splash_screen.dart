import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';

/// Hiện lúc mở app, trong khi Firebase khôi phục phiên đăng nhập.
/// Router tự chuyển sang Login / Xác minh email / Home khi có kết quả.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.gavel, size: 72, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(AppConstants.appName, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
