class GradingScaleRow {
  const GradingScaleRow({
    required this.score,
    required this.gradePoint,
  });

  final int score;
  final double gradePoint;

  GradingScaleRow copyWith({
    int? score,
    double? gradePoint,
  }) {
    return GradingScaleRow(
      score: score ?? this.score,
      gradePoint: gradePoint ?? this.gradePoint,
    );
  }

  Map<String, dynamic> toJson() => {
        'score': score,
        'gradePoint': gradePoint,
      };

  factory GradingScaleRow.fromJson(Map<String, dynamic> json) {
    return GradingScaleRow(
      score: (json['score'] as num).toInt(),
      gradePoint: (json['gradePoint'] as num).toDouble(),
    );
  }
}

