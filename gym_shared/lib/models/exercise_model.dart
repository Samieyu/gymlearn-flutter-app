class Exercise {
  final String id;
  final String title;
  final String description;
  final List<String> steps;
  final String imageUrl;
  final String? videoUrl;
  final String category;
  final String difficulty; // Beginner | Intermediate | Advanced
  final DateTime createdAt;
  final List<String> safetyTips;

  const Exercise({
    required this.id,
    required this.title,
    required this.description,
    required this.steps,
    required this.imageUrl,
    this.videoUrl,
    required this.category,
    required this.difficulty,
    required this.createdAt,
    this.safetyTips = const [],
  });

  factory Exercise.fromMap(Map<String, dynamic> map, {String id = ''}) {
    DateTime parsedDate;
    final rawCreated = map['createdAt'];
    if (rawCreated == null) {
      parsedDate = DateTime.now();
    } else if (rawCreated is DateTime) {
      parsedDate = rawCreated;
    } else if (rawCreated is int) {
      parsedDate = DateTime.fromMillisecondsSinceEpoch(rawCreated);
    } else if (rawCreated is String) {
      parsedDate = DateTime.tryParse(rawCreated) ?? DateTime.now();
    } else {
      // Handles Firestore Timestamp dynamically without hard SDK type lock
      try {
        parsedDate = (rawCreated as dynamic).toDate() as DateTime;
      } catch (_) {
        parsedDate = DateTime.now();
      }
    }

    final rawSteps = map['steps'];
    List<String> parsedSteps = [];
    if (rawSteps is List) {
      parsedSteps = rawSteps.map((e) => e.toString()).toList();
    }

    final rawSafety = map['safetyTips'];
    List<String> parsedSafety = [];
    if (rawSafety is List) {
      parsedSafety = rawSafety.map((e) => e.toString()).toList();
    }

    return Exercise(
      id: id.isNotEmpty ? id : (map['id'] as String? ?? ''),
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      steps: parsedSteps,
      imageUrl: map['imageUrl'] as String? ?? '',
      videoUrl: map['videoUrl'] as String?,
      category: map['category'] as String? ?? 'General',
      difficulty: map['difficulty'] as String? ?? 'Beginner',
      createdAt: parsedDate,
      safetyTips: parsedSafety,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'steps': steps,
      'imageUrl': imageUrl,
      'videoUrl': videoUrl,
      'category': category,
      'difficulty': difficulty,
      'createdAt': createdAt.toIso8601String(),
      'safetyTips': safetyTips,
    };
  }

  Exercise copyWith({
    String? id,
    String? title,
    String? description,
    List<String>? steps,
    String? imageUrl,
    String? videoUrl,
    String? category,
    String? difficulty,
    DateTime? createdAt,
    List<String>? safetyTips,
  }) {
    return Exercise(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      steps: steps ?? this.steps,
      imageUrl: imageUrl ?? this.imageUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      createdAt: createdAt ?? this.createdAt,
      safetyTips: safetyTips ?? this.safetyTips,
    );
  }
}
