class ClinicalNote {
  final String id;
  final String type; // Consultation, Traitement, Suivi
  final String content;
  final String createdAt;

  ClinicalNote({
    required this.id,
    required this.type,
    required this.content,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'content': content,
        'createdAt': createdAt,
      };

  factory ClinicalNote.fromJson(Map<String, dynamic> json) => ClinicalNote(
        id: json['id'] as String,
        type: json['type'] as String,
        content: json['content'] as String,
        createdAt: json['createdAt'] as String,
      );
}