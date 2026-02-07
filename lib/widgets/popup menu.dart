import 'package:flutter/material.dart';

class CustomPopupMenu extends StatelessWidget {
  final Function(String) onSelected;

  const CustomPopupMenu({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      onSelected: onSelected,
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 'daily',
          child: Row(
            children: [
              Icon(Icons.today, size: 20),
              SizedBox(width: 12),
              Text('Daily Notes'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'theme',
          child: Row(
            children: [
              Icon(Icons.color_lens, size: 20),
              SizedBox(width: 12),
              Text('Toggle Theme'),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 'settings',
          child: Row(
            children: [
              Icon(Icons.settings, size: 20),
              SizedBox(width: 12),
              Text('Settings'),
            ],
          ),
        ),
      ],
    );
  }
}