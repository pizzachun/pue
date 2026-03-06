import 'package:flutter/material.dart';
import '../models/pue_data.dart';
import '../screens/chapter_screen.dart';
import '../widgets/drawer_menu.dart';
import '../services/data_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  PUEData? _pueData;
  Section? _selectedSection;
  bool _isSearching = false;
  bool _isLoading = true;
  String? _errorMessage;
  final TextEditingController _searchController = TextEditingController();
  final DataService _dataService = DataService();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final data = await _dataService.loadPUEData();
      if (mounted) {
        setState(() {
          _pueData = data;
          _selectedSection = data.sections.isNotEmpty ? data.sections.first : null;
          _isLoading = false;
          _errorMessage = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Ошибка загрузки данных: $e';
        });
      }
    }
  }

  List<Chapter> _searchChapters(String query) {
    if (_pueData == null || query.isEmpty) return [];
    return _dataService.searchChapters(_pueData!, query);
  }

  void _openChapter(Chapter chapter) {
    if (_pueData == null) return;
    
    final section = _dataService.findSectionByChapterId(_pueData!, chapter.id);
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChapterScreen(
          chapter: chapter,
          sectionTitle: section?.title ?? '',
        ),
      ),
    );
  }

  void _retryLoading() {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Загрузка ПУЭ...'),
            ],
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                const SizedBox(height: 16),
                Text(
                  _errorMessage!,
                  style: const TextStyle(fontSize: 16),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _retryLoading,
                  child: const Text('Повторить'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_pueData == null) {
      return const Scaffold(
        body: Center(child: Text('Нет данных')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Поиск по ПУЭ...',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.white70),
                ),
                style: const TextStyle(color: Colors.white),
                onChanged: (value) {
                  setState(() {});
                },
              )
            : const Text('ПУЭ - Правила Устройства Электроустановок'),
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                }
              });
            },
          ),
        ],
      ),
      drawer: DrawerMenu(
        sections: _pueData!.sections,
        selectedSection: _selectedSection,
        onSectionSelected: (section) {
          setState(() {
            _selectedSection = section;
          });
          Navigator.pop(context);
        },
      ),
      body: _isSearching
          ? _buildSearchResults()
          : _buildSectionContent(),
    );
  }

  Widget _buildSearchResults() {
    final results = _searchChapters(_searchController.text);
    
    if (_searchController.text.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Введите текст для поиска',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Ничего не найдено',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final chapter = results[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          elevation: 2,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue,
              child: Text(
                chapter.id,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            title: Text(chapter.title),
            subtitle: Text(chapter.subtitle),
            trailing: const Icon(Icons.open_in_new, color: Colors.blue),
            onTap: () => _openChapter(chapter),
          ),
        );
      },
    );
  }

  Widget _buildSectionContent() {
    if (_selectedSection == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.folder_open, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Выберите раздел из меню',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _getColorFromString(_selectedSection!.color).withOpacity(0.1),
                Colors.white,
              ],
            ),
            border: Border(
              bottom: BorderSide(
                color: _getColorFromString(_selectedSection!.color),
                width: 2,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _getIconForSection(_selectedSection!.icon),
                    color: _getColorFromString(_selectedSection!.color),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _selectedSection!.title,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _getColorFromString(_selectedSection!.color),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${_selectedSection!.chapters.length} глав • Версия ПУЭ ${_pueData?.version}',
                style: TextStyle(
                  color: _getColorFromString(_selectedSection!.color).withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
        
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: _selectedSection!.chapters.length,
            itemBuilder: (context, index) {
              final chapter = _selectedSection!.chapters[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _getColorFromString(_selectedSection!.color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        chapter.id,
                        style: TextStyle(
                          color: _getColorFromString(_selectedSection!.color),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    chapter.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      chapter.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _getColorFromString(_selectedSection!.color).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.arrow_forward,
                      color: _getColorFromString(_selectedSection!.color),
                    ),
                  ),
                  onTap: () => _openChapter(chapter),
                ),
              );
            },
          ),
        ),
      ],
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