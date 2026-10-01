import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class PickedTextFile {
  const PickedTextFile({required this.name, required this.content});

  final String name;
  final String content;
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
    return PickedTextFile(name: file.name, content: decodeText(bytes));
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
    );
    return saved != null;
  }
}

/// UTF-8 بدون الـ BOM اللي Excel بيضيفه.
String decodeText(List<int> bytes) {
  final text = utf8.decode(bytes, allowMalformed: true);
  return text.startsWith('\u{FEFF}') ? text.substring(1) : text;
}

final fileGatewayProvider =
    Provider<FileGateway>((ref) => const FilePickerGateway());
