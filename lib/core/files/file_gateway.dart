import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PickedTextFile {
  const PickedTextFile({required this.name, required this.content, this.bytes});

  final String name;
  final String content;

  /// الملف زي ما هو (لازم لملفات Excel). ممكن يبقى null في الاختبارات للملفات النصية.
  final Uint8List? bytes;
}

/// فتح وحفظ الملفات النصية (CSV / JSON). ورا interface عشان الشاشات تتجرب من غير نافذة النظام.
abstract class FileGateway {
  /// null لو المستخدم لغى.
  Future<PickedTextFile?> pickTextFile({required List<String> extensions});

  /// بترجع true لو الملف اتحفظ، و false لو المستخدم لغى.
  /// [bom]: علامة UTF-8 اللي بتخلي Excel يفتح العربي صح؛ مناسبة لـ CSV ومش لـ JSON.
  Future<bool> saveTextFile({
    required String fileName,
    required String content,
    String mimeType = 'text/csv',
    bool bom = true,
  });

  /// حفظ ملف ثنائي (زي xlsx). true لو اتحفظ.
  Future<bool> saveBinaryFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  });
}

class FilePickerGateway implements FileGateway {
  const FilePickerGateway();

  @override
  Future<PickedTextFile?> pickTextFile({required List<String> extensions}) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: extensions,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    return PickedTextFile(
      name: file.name,
      content: decodeText(bytes),
      bytes: Uint8List.fromList(bytes),
    );
  }

  @override
  Future<bool> saveTextFile({
    required String fileName,
    required String content,
    String mimeType = 'text/csv',
    bool bom = true,
  }) async {
    final bytes = utf8.encode(bom ? '\u{FEFF}$content' : content);
    final saved = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
      type: FileType.custom,
      allowedExtensions: [_extension(fileName)],
    );
    return _keepExtension(saved, fileName);
  }

  @override
  Future<bool> saveBinaryFile({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
  }) async {
    final saved = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
      type: FileType.custom,
      allowedExtensions: [_extension(fileName)],
    );
    return _keepExtension(saved, fileName);
  }

  static String _extension(String fileName) => fileName.split('.').last.toLowerCase();

  /// نافذة الحفظ بتسمح تكتب أي اسم (زي `plan.pdf` لملف Excel)، فلو الامتداد اتغيّر بنرجّعه
  /// عشان الملف يفتح بالبرنامج الصح.
  static Future<bool> _keepExtension(Uri? saved, String fileName) async {
    if (saved == null) return false;
    if (kIsWeb || saved.scheme != 'file') return true;
    final ext = '.${_extension(fileName)}';
    final path = saved.toFilePath();
    if (path.toLowerCase().endsWith(ext)) return true;
    final file = File(path);
    if (!file.existsSync()) return true;
    final dot = path.lastIndexOf('.');
    final base = dot > path.lastIndexOf(Platform.pathSeparator) ? path.substring(0, dot) : path;
    file.renameSync('$base$ext');
    return true;
  }
}

/// UTF-8 بدون الـ BOM اللي Excel بيضيفه.
String decodeText(List<int> bytes) {
  final text = utf8.decode(bytes, allowMalformed: true);
  return text.startsWith('\u{FEFF}') ? text.substring(1) : text;
}

final fileGatewayProvider =
    Provider<FileGateway>((ref) => const FilePickerGateway());
