class Note {
  String id;
  String title;
  String content;
  DateTime createdAt;
  DateTime updatedAt;
  bool isPinned;
  bool isFavorite;
  bool isDailyNote;
  List<String> tags;
  List<ChecklistItem> checklistItems;
  String? dailyNoteDate;

  Note({
    String? id,
    required this.title,
    required this.content,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.isPinned = false,
    this.isFavorite = false,
    this.isDailyNote = false,
    this.tags = const [],
    this.checklistItems = const [],
    this.dailyNoteDate,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  factory Note.dailyNote(DateTime date) {
    final formattedDate = "${date.day} ${_getMonthName(date.month)}";
    return Note(
      title: "Today's Note - $formattedDate",
      content: "",
      isDailyNote: true,
      dailyNoteDate: _formatDate(date),
    );
  }

  static String _getMonthName(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  static String _formatDate(DateTime date) {
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isPinned': isPinned,
      'isFavorite': isFavorite,
      'isDailyNote': isDailyNote,
      'tags': tags,
      'checklistItems': checklistItems.map((item) => item.toJson()).toList(),
      'dailyNoteDate': dailyNoteDate,
    };
  }

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      id: json['id'],
      title: json['title'],
      content: json['content'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      isPinned: json['isPinned'] ?? false,
      isFavorite: json['isFavorite'] ?? false,
      isDailyNote: json['isDailyNote'] ?? false,
      tags: List<String>.from(json['tags'] ?? []),
      checklistItems: (json['checklistItems'] as List?)
          ?.map((item) => ChecklistItem.fromJson(item))
          .toList() ?? [],
      dailyNoteDate: json['dailyNoteDate'],
    );
  }
}

class ChecklistItem {
  String id;
  String text;
  bool isCompleted;
  DateTime createdAt;

  ChecklistItem({
    String? id,
    required this.text,
    this.isCompleted = false,
    DateTime? createdAt,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  void toggle() {
    isCompleted = !isCompleted;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ChecklistItem.fromJson(Map<String, dynamic> json) {
    return ChecklistItem(
      id: json['id'],
      text: json['text'],
      isCompleted: json['isCompleted'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}