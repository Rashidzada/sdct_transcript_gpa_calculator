class StudentInfo {
  const StudentInfo({
    this.name = '',
    this.fatherName = '',
    this.rollNo = '',
    this.registrationNo = '',
    this.program = '',
    this.session = '',
    this.semesterTitle = '',
  });

  final String name;
  final String fatherName;
  final String rollNo;
  final String registrationNo;
  final String program;
  final String session;
  final String semesterTitle;

  StudentInfo copyWith({
    String? name,
    String? fatherName,
    String? rollNo,
    String? registrationNo,
    String? program,
    String? session,
    String? semesterTitle,
  }) {
    return StudentInfo(
      name: name ?? this.name,
      fatherName: fatherName ?? this.fatherName,
      rollNo: rollNo ?? this.rollNo,
      registrationNo: registrationNo ?? this.registrationNo,
      program: program ?? this.program,
      session: session ?? this.session,
      semesterTitle: semesterTitle ?? this.semesterTitle,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'fatherName': fatherName,
        'rollNo': rollNo,
        'registrationNo': registrationNo,
        'program': program,
        'session': session,
        'semesterTitle': semesterTitle,
      };

  factory StudentInfo.fromJson(Map<String, dynamic> json) {
    return StudentInfo(
      name: json['name'] as String? ?? '',
      fatherName: json['fatherName'] as String? ?? '',
      rollNo: json['rollNo'] as String? ?? '',
      registrationNo: json['registrationNo'] as String? ?? '',
      program: json['program'] as String? ?? '',
      session: json['session'] as String? ?? '',
      semesterTitle: json['semesterTitle'] as String? ?? '',
    );
  }
}

