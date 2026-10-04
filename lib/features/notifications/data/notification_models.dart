import '../../../core/l10n/l10n.dart';
import '../../../core/utils/formatters.dart';

/// إشعار واحد من جدول `notifications` (بتكتبه الداتابيز لما يحصل حدث يخص المستخدم).
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.readAt,
    this.titleEn,
    this.bodyEn,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as int,
        title: json['title'] as String,
        body: json['body'] as String,
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
        titleEn: json['title_en'] as String?,
        bodyEn: json['body_en'] as String?,
        readAt: json['read_at'] == null
            ? null
            : DateTime.parse(json['read_at'] as String).toLocal(),
      );

  final int id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime? readAt;

  /// النسخة الإنجليزية من النص (الداتابيز بتخزن النسختين لأن المستلم هو اللي بيحدد اللغة).
  final String? titleEn;
  final String? bodyEn;

  bool get _english => currentLocale.languageCode == 'en';

  /// العنوان والنص بلغة التطبيق الحالية، والعربي لو مفيش إنجليزي.
  String get displayTitle => _english && (titleEn ?? '').isNotEmpty ? titleEn! : title;
  String get displayBody => _english && (bodyEn ?? '').isNotEmpty ? bodyEn! : body;

  bool get isRead => readAt != null;
}

/// "الآن" / "منذ 5 دقائق" / "منذ 3 ساعات" / "منذ يومين"، وبعد أسبوع التاريخ نفسه.
String relativeTimeLabel(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inMinutes < 1) return tr.timeJustNow;
  if (diff.inMinutes < 60) return tr.minutesAgo(diff.inMinutes);
  if (diff.inHours < 24) return tr.hoursAgo(diff.inHours);
  if (diff.inDays < 7) return tr.daysAgo(diff.inDays);
  return formatDate(time);
}
