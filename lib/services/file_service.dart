import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class FileService {
  Future<String?> savePdfBytes({
    required Uint8List bytes,
    required String suggestedFileName,
  }) async {
    final fileName = _sanitizeFileName(suggestedFileName.endsWith('.pdf')
        ? suggestedFileName
        : '$suggestedFileName.pdf');

    if (Platform.isWindows) {
      final folder = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Select folder to save transcript PDF',
      );
      if (folder == null) return null;
      final path = '$folder\\$fileName';
      final file = File(path);
      await file.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    }

    final baseDir = await _bestMobileDirectory();
    final folder = Directory('${baseDir.path}${Platform.pathSeparator}SDCT_Transcript_Check');
    if (!await folder.exists()) {
      await folder.create(recursive: true);
    }
    final file = File('${folder.path}${Platform.pathSeparator}$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<Directory> _bestMobileDirectory() async {
    if (Platform.isAndroid) {
      return (await getExternalStorageDirectory()) ??
          await getApplicationDocumentsDirectory();
    }
    return getApplicationDocumentsDirectory();
  }

  Future<void> openFile(String path) async {
    if (path.trim().isEmpty) return;
    await OpenFilex.open(path);
  }

  Future<void> shareFile(String path, {String? text}) async {
    if (path.trim().isEmpty) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path)],
        text: text,
        subject: 'SDCT Transcript Verification PDF',
      ),
    );
  }

  Future<void> printPdf(Uint8List bytes) async {
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  String _sanitizeFileName(String input) {
    final invalid = RegExp(r'[<>:"/\\|?*]+');
    return input.replaceAll(invalid, '_').replaceAll(RegExp(r'\s+'), '_');
  }
}

