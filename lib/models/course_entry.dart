enum CourseGradeType { normal, incomplete, withdraw, pass }

extension CourseGradeTypeX on CourseGradeType {
  String get key => switch (this) {
        CourseGradeType.normal => 'normal',
        CourseGradeType.incomplete => 'I',
        CourseGradeType.withdraw => 'W',
        CourseGradeType.pass => 'P',
      };

  String get label => switch (this) {
        CourseGradeType.normal => 'Normal',
        CourseGradeType.incomplete => 'I',
        CourseGradeType.withdraw => 'W',
        CourseGradeType.pass => 'P',
      };

  static CourseGradeType fromKey(String? raw) {
    return switch (raw) {
      'I' => CourseGradeType.incomplete,
      'W' => CourseGradeType.withdraw,
      'P' => CourseGradeType.pass,
      _ => CourseGradeType.normal,
    };
  }
}

class CourseEntry {
  const CourseEntry({
    required this.id,
    this.title = '',
    this.creditHours = 3,
    this.marks,
    this.gradeType = CourseGradeType.normal,
    this.ignoreInGpa = false,
    this.tag,
  });

  final String id;
  final String title;
  final int creditHours;
  final int? marks;
  final CourseGradeType gradeType;
  final bool ignoreInGpa;
  final String? tag;

  CourseEntry copyWith({
    String? id,
    String? title,
    int? creditHours,
    int? marks,
    bool clearMarks = false,
    CourseGradeType? gradeType,
    bool? ignoreInGpa,
    String? tag,
    bool clearTag = false,
  }) {
    return CourseEntry(
      id: id ?? this.id,
      title: title ?? this.title,
      creditHours: creditHours ?? this.creditHours,
      marks: clearMarks ? null : (marks ?? this.marks),
      gradeType: gradeType ?? this.gradeType,
      ignoreInGpa: ignoreInGpa ?? this.ignoreInGpa,
      tag: clearTag ? null : (tag ?? this.tag),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'creditHours': creditHours,
        'marks': marks,
        'gradeType': gradeType.key,
        'ignoreInGpa': ignoreInGpa,
        'tag': tag,
      };

  factory CourseEntry.fromJson(Map<String, dynamic> json) {
    return CourseEntry(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      creditHours: (json['creditHours'] as num?)?.toInt() ?? 3,
      marks: (json['marks'] as num?)?.toInt(),
      gradeType: CourseGradeTypeX.fromKey(json['gradeType'] as String?),
      ignoreInGpa: json['ignoreInGpa'] as bool? ?? false,
      tag: json['tag'] as String?,
    );
  }
}

