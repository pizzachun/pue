import '../models/pue_data.dart';

// Модель для пункта главы с поддержкой иерархии
class ChapterPoint {
  final String number;
  final String title;
  final String content;
  final int level;
  final List<ChapterPoint> subPoints;
  final String fullText;
  final bool hasSubPoints;

  ChapterPoint({
    required this.number,
    required this.title,
    required this.content,
    required this.level,
    this.subPoints = const [],
  }) : 
    fullText = '$number $content',
    hasSubPoints = subPoints.isNotEmpty;

  String? get parentNumber {
    final parts = number.split('.');
    if (parts.length <= 1) return null;
    return parts.sublist(0, parts.length - 1).join('.');
  }

  bool isSubPointOf(ChapterPoint other) {
    return number.startsWith(other.number) && 
           number != other.number &&
           number.split('.').length > other.number.split('.').length;
  }

  @override
  String toString() => 'ChapterPoint($number: level=$level, subPoints=${subPoints.length})';
}

class ParseResult {
  final List<ChapterPoint> points;
  final int totalPoints;
  final int maxLevel;
  final Map<int, int> pointsByLevel;
  final List<String> errors;

  ParseResult({
    required this.points,
    required this.totalPoints,
    required this.maxLevel,
    required this.pointsByLevel,
    this.errors = const [],
  });

  bool get hasErrors => errors.isNotEmpty;
}

class ChapterParser {
  
  static final List<RegExp> _numberPatterns = [
    RegExp(r'^(\d+)\.(\d+)\.(\d+)\.(\d+)\.(\d+)\.?\s+(.*)'), // 5 уровней
    RegExp(r'^(\d+)\.(\d+)\.(\d+)\.(\d+)\.?\s+(.*)'),         // 4 уровня
    RegExp(r'^(\d+)\.(\d+)\.(\d+)\.?\s+(.*)'),                 // 3 уровня
    RegExp(r'^(\d+)\.(\d+)\.?\s+(.*)'),                         // 2 уровня
    RegExp(r'^(\d+)\.?\s+(.*)'),                                 // 1 уровень
    RegExp(r'^п\.?\s*(\d+\.\d+\.\d+)\.?\s+(.*)'),               // п. 1.1.1
    RegExp(r'^пункт\s*(\d+\.\d+\.\d+)\.?\s+(.*)'),              // пункт 1.1.1
    RegExp(r'^подпункт\s*(\d+\.\d+\.\d+\.\d+)\.?\s+(.*)'),      // подпункт 1.1.1.1
    RegExp(r'^([а-я])\)\s*(.*)'),                                // а), б), в)
    RegExp(r'^(\d+)\)\s*(.*)'),                                  // 1), 2), 3)
  ];

  static ParseResult parseChapter(Chapter chapter) {
    final List<ChapterPoint> flatPoints = [];
    final List<String> errors = [];
    
    final lines = chapter.content.split('\n');
    StringBuffer currentContent = StringBuffer();
    String? currentNumber;
    int currentLevel = 0;
    String? currentTitle;
    
    for (int i = 0; i < lines.length; i++) {
      String line = lines[i].trim();
      if (line.isEmpty) continue;
      
      final pointMatch = _extractPointInfo(line);
      
      if (pointMatch != null) {
        if (currentNumber != null) {
          flatPoints.add(ChapterPoint(
            number: currentNumber,
            title: currentTitle ?? '',
            content: currentContent.toString().trim(),
            level: currentLevel,
          ));
        }
        
        currentNumber = pointMatch.number;
        currentLevel = pointMatch.level;
        currentTitle = pointMatch.title;
        currentContent = StringBuffer(pointMatch.content);
      } else {
        if (currentNumber != null) {
          currentContent.writeln(line);
        } else {
          errors.add('Строка без номера: "$line"');
        }
      }
    }
    
    if (currentNumber != null) {
      flatPoints.add(ChapterPoint(
        number: currentNumber,
        title: currentTitle ?? '',
        content: currentContent.toString().trim(),
        level: currentLevel,
      ));
    }
    
    if (flatPoints.isEmpty && chapter.content.isNotEmpty) {
      flatPoints.add(ChapterPoint(
        number: chapter.id,
        title: chapter.title,
        content: chapter.content,
        level: 1,
      ));
    }
    
    final hierarchicalPoints = _buildHierarchy(flatPoints);
    
    final pointsByLevel = <int, int>{};
    for (var point in hierarchicalPoints) {
      _countPointsByLevel(point, pointsByLevel);
    }
    
    return ParseResult(
      points: hierarchicalPoints,
      totalPoints: flatPoints.length,
      maxLevel: pointsByLevel.keys.isEmpty ? 0 : pointsByLevel.keys.reduce((a, b) => a > b ? a : b),
      pointsByLevel: pointsByLevel,
      errors: errors,
    );
  }
  
  static PointMatch? _extractPointInfo(String line) {
    for (var pattern in _numberPatterns) {
      final match = pattern.firstMatch(line);
      if (match != null) {
        final patternStr = pattern.pattern;
        
        if (patternStr.contains(r'(\d+)\.(\d+)\.(\d+)\.(\d+)\.(\d+)')) {
          final number = '${match.group(1)}.${match.group(2)}.${match.group(3)}.${match.group(4)}.${match.group(5)}';
          final content = match.group(6)?.trim() ?? '';
          return PointMatch(number: number, level: 5, title: '', content: content);
        }
        else if (patternStr.contains(r'(\d+)\.(\d+)\.(\d+)\.(\d+)')) {
          final number = '${match.group(1)}.${match.group(2)}.${match.group(3)}.${match.group(4)}';
          final content = match.group(5)?.trim() ?? '';
          return PointMatch(number: number, level: 4, title: '', content: content);
        }
        else if (patternStr.contains(r'(\d+)\.(\d+)\.(\d+)')) {
          final number = '${match.group(1)}.${match.group(2)}.${match.group(3)}';
          final content = match.group(4)?.trim() ?? '';
          return PointMatch(number: number, level: 3, title: '', content: content);
        }
        else if (patternStr.contains(r'(\d+)\.(\d+)')) {
          final number = '${match.group(1)}.${match.group(2)}';
          final content = match.group(3)?.trim() ?? '';
          return PointMatch(number: number, level: 2, title: '', content: content);
        }
        else if (patternStr.contains(r'(\d+)\.?\s+(.*)')) {
          final number = match.group(1)!;
          final content = match.group(2)?.trim() ?? '';
          return PointMatch(number: number, level: 1, title: '', content: content);
        }
        else if (patternStr.contains(r'^([а-я])\)')) {
          final letter = match.group(1)!;
          final content = match.group(2)?.trim() ?? '';
          final number = _letterToNumber(letter);
          return PointMatch(number: number, level: 4, title: '', content: content);
        }
        else if (patternStr.contains(r'^(\d+)\)')) {
          final num = match.group(1)!;
          final content = match.group(2)?.trim() ?? '';
          return PointMatch(number: num, level: 3, title: '', content: content);
        }
        else {
          final number = match.group(1)!;
          final content = match.group(2)?.trim() ?? '';
          final level = number.split('.').length;
          return PointMatch(number: number, level: level, title: '', content: content);
        }
      }
    }
    
    return null;
  }

  static String _letterToNumber(String letter) {
    const letters = ['а', 'б', 'в', 'г', 'д', 'е', 'ж', 'з', 'и', 'к', 'л', 'м', 'н'];
    final index = letters.indexOf(letter) + 1;
    return index.toString();
  }

  static List<ChapterPoint> _buildHierarchy(List<ChapterPoint> flatPoints) {
    if (flatPoints.isEmpty) return [];
    
    flatPoints.sort((a, b) => _compareNumbers(a.number, b.number));
    
    final Map<String, ChapterPoint> pointMap = {};
    final List<ChapterPoint> result = [];
    
    for (var point in flatPoints) {
      pointMap[point.number] = point;
    }
    
    for (var point in flatPoints) {
      final parentNumber = point.parentNumber;
      
      if (parentNumber != null && pointMap.containsKey(parentNumber)) {
        pointMap[parentNumber]!.subPoints.add(point);
      } else {
        result.add(point);
      }
    }
    
    for (var point in result) {
      _sortSubPoints(point);
    }
    
    return result;
  }

  static void _sortSubPoints(ChapterPoint point) {
    if (point.subPoints.isNotEmpty) {
      point.subPoints.sort((a, b) => _compareNumbers(a.number, b.number));
      for (var subPoint in point.subPoints) {
        _sortSubPoints(subPoint);
      }
    }
  }

  static int _compareNumbers(String a, String b) {
    final partsA = a.split('.').map(int.tryParse).where((n) => n != null).cast<int>().toList();
    final partsB = b.split('.').map(int.tryParse).where((n) => n != null).cast<int>().toList();
    
    for (int i = 0; i < partsA.length && i < partsB.length; i++) {
      if (partsA[i] != partsB[i]) {
        return partsA[i].compareTo(partsB[i]);
      }
    }
    
    return partsA.length.compareTo(partsB.length);
  }

  static void _countPointsByLevel(ChapterPoint point, Map<int, int> counter) {
    counter[point.level] = (counter[point.level] ?? 0) + 1;
    for (var subPoint in point.subPoints) {
      _countPointsByLevel(subPoint, counter);
    }
  }

  static List<ChapterPoint> searchInPoints(List<ChapterPoint> points, String query) {
    final results = <ChapterPoint>[];
    final lowerQuery = query.toLowerCase();
    
    for (var point in points) {
      if (point.content.toLowerCase().contains(lowerQuery) ||
          point.number.contains(lowerQuery) ||
          point.title.toLowerCase().contains(lowerQuery)) {
        results.add(point);
      }
      
      if (point.subPoints.isNotEmpty) {
        results.addAll(searchInPoints(point.subPoints, query));
      }
    }
    
    return results;
  }

  static List<ChapterPoint> flattenPoints(List<ChapterPoint> points) {
    final result = <ChapterPoint>[];
    
    for (var point in points) {
      result.add(point);
      if (point.subPoints.isNotEmpty) {
        result.addAll(flattenPoints(point.subPoints));
      }
    }
    
    return result;
  }

  static String exportToText(List<ChapterPoint> points) {
    final buffer = StringBuffer();
    
    void writePoint(ChapterPoint point, int indent) {
      buffer.writeln('${' ' * indent}${point.number} ${point.content}');
      for (var subPoint in point.subPoints) {
        writePoint(subPoint, indent + 2);
      }
    }
    
    for (var point in points) {
      writePoint(point, 0);
    }
    
    return buffer.toString();
  }
}

class PointMatch {
  final String number;
  final int level;
  final String title;
  final String content;

  PointMatch({
    required this.number,
    required this.level,
    required this.title,
    required this.content,
  });
}