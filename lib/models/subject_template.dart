class TemplateSubject {
  const TemplateSubject({
    required this.id,
    required this.title,
    required this.creditHours,
    required this.includeInGpa,
    this.tag,
  });

  final String id;
  final String title;
  final int creditHours;
  final bool includeInGpa;
  final String? tag;

  TemplateSubject copyWith({
    String? id,
    String? title,
    int? creditHours,
    bool? includeInGpa,
    String? tag,
    bool clearTag = false,
  }) {
    return TemplateSubject(
      id: id ?? this.id,
      title: title ?? this.title,
      creditHours: creditHours ?? this.creditHours,
      includeInGpa: includeInGpa ?? this.includeInGpa,
      tag: clearTag ? null : (tag ?? this.tag),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'creditHours': creditHours,
        'includeInGpa': includeInGpa,
        'tag': tag,
      };

  factory TemplateSubject.fromJson(Map<String, dynamic> json) {
    return TemplateSubject(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      creditHours: (json['creditHours'] as num?)?.toInt() ?? 3,
      includeInGpa: json['includeInGpa'] as bool? ?? true,
      tag: json['tag'] as String?,
    );
  }
}

class SubjectTemplate {
  const SubjectTemplate({
    required this.id,
    required this.name,
    required this.subjects,
    this.builtIn = false,
  });

  final String id;
  final String name;
  final List<TemplateSubject> subjects;
  final bool builtIn;

  SubjectTemplate copyWith({
    String? id,
    String? name,
    List<TemplateSubject>? subjects,
    bool? builtIn,
  }) {
    return SubjectTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      subjects: subjects ?? this.subjects,
      builtIn: builtIn ?? this.builtIn,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'builtIn': builtIn,
        'subjects': subjects.map((e) => e.toJson()).toList(),
      };

  factory SubjectTemplate.fromJson(Map<String, dynamic> json) {
    final subjectList = (json['subjects'] as List<dynamic>? ?? [])
        .map((e) => TemplateSubject.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return SubjectTemplate(
      id: json['id'] as String,
      name: json['name'] as String? ?? '',
      builtIn: json['builtIn'] as bool? ?? false,
      subjects: subjectList,
    );
  }
}

