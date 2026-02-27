import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'file_service.dart';
import 'gpa_calculator_service.dart';
import 'pdf_generator_service.dart';

final gpaCalculatorServiceProvider = Provider<GpaCalculatorService>((ref) {
  return GpaCalculatorService();
});

final pdfGeneratorServiceProvider = Provider<PdfGeneratorService>((ref) {
  return PdfGeneratorService();
});

final fileServiceProvider = Provider<FileService>((ref) {
  return FileService();
});

