import 'package:flutter/material.dart';
import '../models/pue_data.dart';

class DrawerMenu extends StatelessWidget {
  final List<Section> sections;
  final Section? selectedSection;
  final Function(Section) onSectionSelected;

  const DrawerMenu({
    super.key,
    required this.sections,
    required this.selectedSection,
    required this.onSectionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue[800]!, Colors.blue[600]!],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.electrical_services, size: 48, color: Colors.white),
                const SizedBox(height: 10),
                Text('ПУЭ', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                Text('Правила Устройства Электроустановок', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white70)),
              ],
            ),
          ),
          
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: sections.length,
              itemBuilder: (context, index) {
                final section = sections[index];
                final isSelected = section.id == selectedSection?.id;
                
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isSelected ? _getColorFromString(section.color).withOpacity(0.1) : null,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ListTile(
                    leading: Icon(_getIconForSection(section.icon), color: _getColorFromString(section.color)),
                    title: Text(
                      section.title,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? _getColorFromString(section.color) : null,
                      ),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getColorFromString(section.color).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${section.chapters.length}',
                        style: TextStyle(color: _getColorFromString(section.color), fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                    onTap: () => onSectionSelected(section),
                  ),
                );
              },
            ),
          ),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey[300]!)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text('Версия ПУЭ 7', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.update, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text('Актуально на 2026 год', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconForSection(String iconName) {
    switch (iconName) {
      case 'folder': return Icons.folder;
      case 'bolt': return Icons.bolt;
      case 'transformer': return Icons.transform;
      case 'lightbulb': return Icons.lightbulb;
      case 'security': return Icons.security;
      case 'power': return Icons.power;
      case 'electrical_services': return Icons.electrical_services;
      default: return Icons.folder;
    }
  }

  Color _getColorFromString(String colorString) {
    switch (colorString) {
      case '#2196F3': return Colors.blue;
      case '#4CAF50': return Colors.green;
      case '#FF9800': return Colors.orange;
      case '#9C27B0': return Colors.purple;
      case '#F44336': return Colors.red;
      case '#FFC107': return Colors.amber;
      case '#795548': return Colors.brown;
      default: return Colors.blue;
    }
  }
}