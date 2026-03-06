import 'package:flutter/material.dart';
import '../models/pue_data.dart';
import '../services/chapter_parser.dart';
import 'package:flutter/services.dart';

class ChapterScreen extends StatefulWidget {
  final Chapter chapter;
  final String sectionTitle;

  const ChapterScreen({
    super.key,
    required this.chapter,
    required this.sectionTitle,
  });

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  bool _isBookmarked = false;
  double _fontSize = 16.0;
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTop = false;
  
  late ParseResult _parseResult;
  bool _showDebugInfo = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      setState(() {
        _showScrollToTop = _scrollController.offset > 200;
      });
    });
    
    _parseResult = ChapterParser.parseChapter(widget.chapter);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.chapter.title,
              style: const TextStyle(fontSize: 16),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              widget.sectionTitle,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          _buildFontSizeMenu(),
          IconButton(
            icon: Icon(_isBookmarked ? Icons.bookmark : Icons.bookmark_border),
            onPressed: _toggleBookmark,
          ),
          IconButton(
            icon: Icon(
              Icons.bug_report,
              color: _showDebugInfo ? Colors.amber : null,
            ),
            onPressed: () {
              setState(() => _showDebugInfo = !_showDebugInfo);
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _showShareDialog,
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                
                if (_showDebugInfo) _buildDebugInfo(),
                
                ..._parseResult.points.map((point) => _buildPointCard(point, level: 1)),
                
                const SizedBox(height: 24),
                
                if (widget.chapter.tables != null && widget.chapter.tables!.isNotEmpty)
                  ...widget.chapter.tables!.map((table) => _buildTable(table)),
                
                const SizedBox(height: 24),
                
                _buildKeywordsSection(),
                
                const SizedBox(height: 16),
                
                _buildVersionInfo(),
                
                const SizedBox(height: 80),
              ],
            ),
          ),
          
          if (_showScrollToTop)
            Positioned(
              bottom: 20,
              right: 20,
              child: FloatingActionButton.small(
                onPressed: () {
                  _scrollController.animateTo(
                    0,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeInOut,
                  );
                },
                child: const Icon(Icons.arrow_upward),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPointCard(ChapterPoint point, {required int level}) {
    final Color pointColor = _getColorForLevel(level);
    final double leftMargin = (level - 1) * 20.0;
    
    return Container(
      margin: EdgeInsets.only(
        left: leftMargin,
        bottom: point.subPoints.isEmpty ? 8 : 4,
      ),
      child: Card(
        elevation: point.hasSubPoints ? 2 : 1,
        shadowColor: pointColor.withOpacity(0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: pointColor.withOpacity(point.hasSubPoints ? 0.5 : 0.2),
            width: point.hasSubPoints ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: pointColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: pointColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getIconForLevel(level),
                          size: 14,
                          color: pointColor,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Пункт ${point.number}',
                          style: TextStyle(
                            color: pointColor,
                            fontWeight: FontWeight.bold,
                            fontSize: _fontSize - 2,
                          ),
                        ),
                        if (point.hasSubPoints) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: pointColor,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${point.subPoints.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.copy, size: 18),
                        onPressed: () => _copyPointToClipboard(point),
                        color: Colors.grey[600],
                      ),
                      IconButton(
                        icon: const Icon(Icons.share, size: 18),
                        onPressed: () => _sharePoint(point),
                        color: Colors.grey[600],
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              SelectableText(
                point.content,
                style: TextStyle(
                  fontSize: _fontSize,
                  height: 1.6,
                ),
              ),
              
              if (point.subPoints.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  margin: const EdgeInsets.only(left: 8),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: pointColor.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: Column(
                      children: point.subPoints.map((subPoint) => 
                        _buildPointCard(subPoint, level: level + 1)
                      ).toList(),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue[50]!, Colors.white],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue[100]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Глава ${widget.chapter.id}',
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${_parseResult.totalPoints} ${_getPointsWord(_parseResult.totalPoints)}',
                  style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.chapter.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: _fontSize + 4,
              color: Colors.blue[900],
            ),
          ),
          if (widget.chapter.subtitle.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              widget.chapter.subtitle,
              style: TextStyle(
                fontSize: _fontSize - 2,
                color: Colors.blue[700],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDebugInfo() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.amber[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.amber[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.bug_report, color: Colors.amber, size: 16),
              SizedBox(width: 8),
              Text('Отладочная информация', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          Text('Всего пунктов: ${_parseResult.totalPoints}'),
          Text('Максимальный уровень: ${_parseResult.maxLevel}'),
          Text('Распределение по уровням:'),
          ..._parseResult.pointsByLevel.entries.map((e) => 
            Text('  Уровень ${e.key}: ${e.value} пунктов')
          ),
          if (_parseResult.hasErrors) ...[
            const Text('Ошибки:', style: TextStyle(color: Colors.red)),
            ..._parseResult.errors.map((e) => Text('  • $e', style: const TextStyle(fontSize: 12))),
          ],
        ],
      ),
    );
  }

  Widget _buildTable(TableData table) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(table.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Table(
                border: TableBorder.all(color: Colors.grey[400]!),
                children: [
                  TableRow(
                    decoration: BoxDecoration(color: Colors.blue[50]),
                    children: table.data.columns.map((col) => 
                      Padding(padding: const EdgeInsets.all(8), child: Text(col, style: const TextStyle(fontWeight: FontWeight.bold)))
                    ).toList(),
                  ),
                  ...table.data.rows.map((row) => TableRow(
                    children: row.map((cell) => 
                      Padding(padding: const EdgeInsets.all(8), child: Text(cell))
                    ).toList(),
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeywordsSection() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Ключевые слова', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.chapter.keywords.map((keyword) => 
                Chip(
                  label: Text(keyword),
                  backgroundColor: Colors.blue[50],
                  onDeleted: () => ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Поиск: $keyword'))
                  ),
                  deleteIcon: const Icon(Icons.search, size: 16),
                )
              ).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVersionInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, size: 16, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Версия ПУЭ: ${widget.chapter.version} • ${_parseResult.maxLevel} уровней вложенности',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFontSizeMenu() {
    return PopupMenuButton<double>(
      icon: const Icon(Icons.text_fields),
      onSelected: (value) => setState(() => _fontSize = value),
      itemBuilder: (context) => [
        const PopupMenuItem(value: 14.0, child: Text('Маленький (14pt)')),
        const PopupMenuItem(value: 16.0, child: Text('Средний (16pt)')),
        const PopupMenuItem(value: 18.0, child: Text('Большой (18pt)')),
        const PopupMenuItem(value: 20.0, child: Text('Очень большой (20pt)')),
      ],
    );
  }

  Color _getColorForLevel(int level) {
    switch (level) {
      case 1: return Colors.blue;
      case 2: return Colors.green;
      case 3: return Colors.orange;
      case 4: return Colors.purple;
      case 5: return Colors.teal;
      default: return Colors.grey;
    }
  }

  IconData _getIconForLevel(int level) {
    switch (level) {
      case 1: return Icons.looks_one;
      case 2: return Icons.looks_two;
      case 3: return Icons.looks_3;
      case 4: return Icons.looks_4;
      case 5: return Icons.looks_5;
      default: return Icons.fiber_manual_record;
    }
  }

  String _getPointsWord(int count) {
    if (count % 10 == 1 && count % 100 != 11) return 'пункт';
    if ([2, 3, 4].contains(count % 10) && ![12, 13, 14].contains(count % 100)) return 'пункта';
    return 'пунктов';
  }

  void _copyPointToClipboard(ChapterPoint point) {
    final buffer = StringBuffer();
    buffer.writeln('${point.number} ${point.content}');
    if (point.subPoints.isNotEmpty) {
      buffer.writeln('\nПодпункты:');
      for (var sub in point.subPoints) {
        buffer.writeln('  ${sub.number} ${sub.content}');
      }
    }
    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Пункт ${point.number} скопирован'), duration: const Duration(seconds: 1)),
    );
  }

  void _sharePoint(ChapterPoint point) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Функция шаринга для пункта ${point.number} будет доступна позже')),
    );
  }

  void _toggleBookmark() {
    setState(() => _isBookmarked = !_isBookmarked);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isBookmarked ? 'Глава добавлена в закладки' : 'Глава удалена из закладок'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showShareDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Поделиться главой', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildShareOption(Icons.copy, 'Копировать', () {
                  Navigator.pop(context);
                  _copyChapterToClipboard();
                }),
                _buildShareOption(Icons.text_snippet, 'Текст', () {}),
                _buildShareOption(Icons.account_tree, 'Структура', () {
                  Navigator.pop(context);
                  _copyStructureToClipboard();
                }),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShareOption(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(radius: 25, backgroundColor: Colors.blue[50], child: Icon(icon, color: Colors.blue)),
          const SizedBox(height: 8),
          Text(label),
        ],
      ),
    );
  }

  void _copyChapterToClipboard() {
    String text = '${widget.chapter.title}\n\n';
    for (var point in ChapterParser.flattenPoints(_parseResult.points)) {
      text += '${point.fullText}\n\n';
    }
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Глава скопирована')));
  }

  void _copyStructureToClipboard() {
    final text = ChapterParser.exportToText(_parseResult.points);
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Структура скопирована')));
  }
}