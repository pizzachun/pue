class Section {
  final String id;
  final String title;
  final List<Chapter> chapters;

  Section({
    required this.id,
    required this.title,
    required this.chapters,
  });
}

class Chapter {
  final String title;
  final String content;

  Chapter({
    required this.title,
    required this.content,
  });
}