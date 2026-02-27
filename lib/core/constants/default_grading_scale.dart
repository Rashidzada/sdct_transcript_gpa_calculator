import '../../models/grading_scale_row.dart';

class DefaultGradingScale {
  static List<GradingScaleRow> rows() {
    return [
      for (var score = 100; score >= 0; score--)
        GradingScaleRow(score: score, gradePoint: _gpForScore(score)),
    ];
  }

  static double _gpForScore(int score) {
    if (score >= 85) return 4.0;
    if (score < 50) return 0.0;
    const exact = <int, double>{
      84: 3.9,
      83: 3.8,
      82: 3.7,
      81: 3.6,
      80: 3.5,
      79: 3.4,
      78: 3.4,
      77: 3.3,
      76: 3.3,
      75: 3.2,
      74: 3.2,
      73: 3.1,
      72: 3.0,
      71: 2.9,
      70: 2.8,
      69: 2.7,
      68: 2.6,
      67: 2.5,
      66: 2.5,
      65: 2.4,
      64: 2.4,
      63: 2.3,
      62: 2.2,
      61: 2.1,
      60: 2.0,
      59: 1.9,
      58: 1.8,
      57: 1.7,
      56: 1.6,
      55: 1.5,
      54: 1.4,
      53: 1.3,
      52: 1.2,
      51: 1.1,
      50: 1.0,
    };
    return exact[score] ?? 0.0;
  }
}

