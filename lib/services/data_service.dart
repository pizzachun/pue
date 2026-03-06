import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/pue_data.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  PUEData? _cachedData;

  Future<PUEData> loadPUEData() async {
    if (_cachedData != null) return _cachedData!;
    
    try {
      final String jsonString = await rootBundle.loadString('assets/data/pue_data.json');
      
      if (jsonString.isEmpty) {
        throw Exception('Файл данных пуст');
      }
      
      final Map<String, dynamic> jsonData = jsonDecode(jsonString);
      
      if (!jsonData.containsKey('sections')) {
        throw Exception('Неверный формат данных: отсутствуют разделы');
      }
      
      _cachedData = PUEData.fromJson(jsonData);
      return _cachedData!;
      
    } catch (e) {
      print('❌ Ошибка загрузки данных: $e');
      throw Exception('Не удалось загрузить данные ПУЭ: $e');
    }
  }

  List<Chapter> searchChapters(PUEData data, String query) {
    final List<Chapter> results = [];
    final String lowerQuery = query.toLowerCase().trim();

    if (lowerQuery.isEmpty) return results;

    for (var section in data.sections) {
      for (var chapter in section.chapters) {
        if (chapter.title.toLowerCase().contains(lowerQuery) ||
            chapter.subtitle.toLowerCase().contains(lowerQuery) ||
            chapter.content.toLowerCase().contains(lowerQuery) ||
            chapter.keywords.any((keyword) => keyword.toLowerCase().contains(lowerQuery))) {
          results.add(chapter);
        }
      }
    }
    
    return results;
  }

  Section? findSectionByChapterId(PUEData data, String chapterId) {
    for (var section in data.sections) {
      if (section.chapters.any((c) => c.id == chapterId)) {
        return section;
      }
    }
    return null;
  }
}