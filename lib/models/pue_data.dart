class PUEData {
  final String version;
  final String edition;
  final String lastUpdated;
  final String description;
  final String status;
  final int totalChapters;
  final List<Section> sections;
  final List<Appendix> appendices;
  final Metadata metadata;

  PUEData({
    required this.version,
    required this.edition,
    required this.lastUpdated,
    required this.description,
    required this.status,
    required this.totalChapters,
    required this.sections,
    required this.appendices,
    required this.metadata,
  });

  factory PUEData.fromJson(Map<String, dynamic> json) {
    return PUEData(
      version: json['version'] ?? '7',
      edition: json['edition'] ?? '7-е издание',
      lastUpdated: json['last_updated'] ?? '2026-01-01',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      totalChapters: json['total_chapters'] ?? 0,
      sections: (json['sections'] as List? ?? [])
          .map((section) => Section.fromJson(section))
          .toList(),
      appendices: (json['appendices'] as List? ?? [])
          .map((appendix) => Appendix.fromJson(appendix))
          .toList(),
      metadata: Metadata.fromJson(json['metadata'] ?? {}),
    );
  }
}

class Section {
  final String id;
  final String title;
  final String icon;
  final String color;
  final int order;
  final List<Chapter> chapters;

  Section({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.order,
    required this.chapters,
  });

  factory Section.fromJson(Map<String, dynamic> json) {
    return Section(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      icon: json['icon'] ?? 'folder',
      color: json['color'] ?? '#2196F3',
      order: json['order'] ?? 0,
      chapters: (json['chapters'] as List? ?? [])
          .map((chapter) => Chapter.fromJson(chapter))
          .toList(),
    );
  }
}

class Chapter {
  final String id;
  final String title;
  final String subtitle;
  final String content;
  final List<String> keywords;
  final String version;
  final int pointsCount;
  final List<TableData>? tables;

  Chapter({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.content,
    required this.keywords,
    required this.version,
    required this.pointsCount,
    this.tables,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    return Chapter(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      subtitle: json['subtitle'] ?? '',
      content: json['content'] ?? '',
      keywords: List<String>.from(json['keywords'] ?? []),
      version: json['version'] ?? '7',
      pointsCount: json['points_count'] ?? 0,
      tables: json['tables'] != null
          ? (json['tables'] as List)
              .map((table) => TableData.fromJson(table))
              .toList()
          : null,
    );
  }
}

class TableData {
  final String title;
  final TableContent data;

  TableData({
    required this.title,
    required this.data,
  });

  factory TableData.fromJson(Map<String, dynamic> json) {
    return TableData(
      title: json['title'] ?? '',
      data: TableContent.fromJson(json['data'] ?? {}),
    );
  }
}

class TableContent {
  final List<String> columns;
  final List<List<String>> rows;

  TableContent({
    required this.columns,
    required this.rows,
  });

  factory TableContent.fromJson(Map<String, dynamic> json) {
    return TableContent(
      columns: List<String>.from(json['columns'] ?? []),
      rows: (json['rows'] as List? ?? [])
          .map((row) => List<String>.from(row))
          .toList(),
    );
  }
}

class Appendix {
  final String id;
  final String title;
  final String content;
  final String type;

  Appendix({
    required this.id,
    required this.title,
    required this.content,
    required this.type,
  });

  factory Appendix.fromJson(Map<String, dynamic> json) {
    return Appendix(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      type: json['type'] ?? 'appendix',
    );
  }
}

class Metadata {
  final String author;
  final String officialSource;
  final String approvedBy;
  final String effectiveDate;
  final String editions;
  final int totalPages;
  final String changes;

  Metadata({
    required this.author,
    required this.officialSource,
    required this.approvedBy,
    required this.effectiveDate,
    required this.editions,
    required this.totalPages,
    required this.changes,
  });

  factory Metadata.fromJson(Map<String, dynamic> json) {
    return Metadata(
      author: json['author'] ?? '',
      officialSource: json['official_source'] ?? '',
      approvedBy: json['approved_by'] ?? '',
      effectiveDate: json['effective_date'] ?? '',
      editions: json['editions'] ?? '',
      totalPages: json['total_pages'] ?? 0,
      changes: json['changes'] ?? '',
    );
  }
}