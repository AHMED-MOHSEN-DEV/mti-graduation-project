import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../core/supabase/supabase_provider.dart';
import '../../auth/providers/auth_providers.dart';
import '../data/transcript_models.dart';
import '../data/transcript_repository.dart';

final transcriptRepositoryProvider = Provider<TranscriptRepository>(
  (ref) => TranscriptRepository(ref.watch(supabaseClientProvider)),
);

/// كشف درجات طالب. `null` = الطالب الحالي (كشفه هو).
final transcriptProvider =
    FutureProvider.autoDispose.family<Transcript, String?>((ref, studentId) {
  ref.watch(dataScopeProvider);
  final repo = ref.watch(transcriptRepositoryProvider);
  return studentId == null ? repo.fetchMine() : repo.fetchFor(studentId);
});

/// طباعة وحفظ ملف الـ PDF. ورا interface عشان الشاشة تتجرب من غير نافذة الطباعة.
abstract class TranscriptPrinter {
  /// بيفتح نافذة الطباعة بتاعة النظام (فيها كمان "حفظ كـ PDF").
  Future<void> printPdf(Uint8List bytes, {required String name});

  /// بيحفظ الملف في مكان يختاره المستخدم. true لو اتحفظ.
  Future<bool> savePdf(Uint8List bytes, {required String name});
}

class SystemTranscriptPrinter implements TranscriptPrinter {
  const SystemTranscriptPrinter();

  @override
  Future<void> printPdf(Uint8List bytes, {required String name}) =>
      Printing.layoutPdf(onLayout: (_) async => bytes, name: name);

  @override
  Future<bool> savePdf(Uint8List bytes, {required String name}) async {
    final path = await FilePicker.saveFile(
      fileName: name,
      bytes: bytes,
      mimeType: 'application/pdf',
    );
    return path != null;
  }
}

final transcriptPrinterProvider =
    Provider<TranscriptPrinter>((ref) => const SystemTranscriptPrinter());
