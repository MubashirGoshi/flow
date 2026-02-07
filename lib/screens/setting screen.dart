import 'package:flutter/material.dart';
import 'package:noteflow/services/themeservice.dart';
import 'package:provider/provider.dart';


class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = Provider.of<ThemeService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle('Appearance'),
          _buildThemeToggle(themeService),
          const SizedBox(height: 16),
          _buildFontSizeSlider(themeService),
          const SizedBox(height: 16),
          _buildLineSpacingSlider(themeService),
          
          const SizedBox(height: 32),
          _buildSectionTitle('Daily Notes'),
          SwitchListTile(
            title: const Text('Auto-create daily notes'),
            subtitle: const Text('Create a new note every day at midnight'),
            value: true,
            onChanged: (value) {},
          ),
          
          const SizedBox(height: 32),
          _buildSectionTitle('About'),
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Version'),
            subtitle: const Text('1.0.0'),
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildThemeToggle(ThemeService themeService) {
    return ListTile(
      leading: const Icon(Icons.color_lens),
      title: const Text('Theme'),
      subtitle: Text(themeService.themeMode == ThemeMode.light ? 'Light' : 'Dark'),
      trailing: Switch(
        value: themeService.themeMode == ThemeMode.dark,
        onChanged: (value) => themeService.toggleThemeMode(),
      ),
    );
  }

  Widget _buildFontSizeSlider(ThemeService themeService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Font Size', style: TextStyle(fontSize: 16)),
            Text('${themeService.fontSize.toInt()}px'),
          ],
        ),
        Slider(
          value: themeService.fontSize,
          min: 12,
          max: 24,
          divisions: 12,
          onChanged: (value) => themeService.setFontSize(value),
        ),
      ],
    );
  }

  Widget _buildLineSpacingSlider(ThemeService themeService) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Line Spacing', style: TextStyle(fontSize: 16)),
            Text('${themeService.lineSpacing.toStringAsFixed(1)}x'),
          ],
        ),
        Slider(
          value: themeService.lineSpacing,
          min: 1.0,
          max: 2.0,
          divisions: 10,
          onChanged: (value) => themeService.setLineSpacing(value),
        ),
      ],
    );
  }
}