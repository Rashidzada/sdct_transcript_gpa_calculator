import '../../models/student_info.dart';

class PdfActions {
  static String buildFileName({
    required StudentInfo info,
    DateTime? at,
  }) {
    final now = at ?? DateTime.now();
    final name = _safe(info.name.isEmpty ? 'student' : info.name);
    final roll = _safe(info.rollNo.isEmpty ? 'roll' : info.rollNo);
    final stamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}';
    return 'SDCT_Verification_${name}_${roll}_$stamp.pdf';
  }

  static String _safe(String value) {
    return value.trim().replaceAll(RegExp(r'[<>:"/\\|?*]+'), '_');
  }
}

