import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../providers/settings_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        children: [
          const ListTile(title: Text('Giao diện')),
          RadioGroup<ThemeMode>(
            groupValue: settings.themeMode,
            onChanged: (mode) {
              if (mode != null) settings.setThemeMode(mode);
            },
            child: const Column(
              children: [
                RadioListTile(
                  value: ThemeMode.system,
                  title: Text('Theo hệ thống'),
                ),
                RadioListTile(value: ThemeMode.light, title: Text('Sáng')),
                RadioListTile(value: ThemeMode.dark, title: Text('Tối')),
              ],
            ),
          ),
          const ListTile(
            title: Text('Các cài đặt khác'),
            subtitle: Text('Chưa hoàn thiện (Hoàng)'),
          ),
        ],
      ),
    );
  }
}
