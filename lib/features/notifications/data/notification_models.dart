import '../../../core/utils/formatters.dart';

/// إشعار واحد من جدول `notifications` (بتكتبه الداتابيز لما يحصل حدث يخص المستخدم).
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    this.readAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) => AppNotification(
        id: json['id'] as int,
        title: json['title'] as String,
        body: json['body'] as String,
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
        readAt: json['read_at'] == null
            ? null
            : DateTime.parse(json['read_at'] as String).toLocal(),
      );

  final int id;
  final String title;
  final String body;
  final DateTime createdAt;
  final DateTime? readAt;

  bool get isRead => readAt != null;
}

/// "الآن" / "منذ 5 دقائق" / "منذ 3 ساعات" / "منذ يومين"، وبعد أسبوع التاريخ نفسه.
String relativeTimeLabel(DateTime time, {DateTime? now}) {
  final diff = (now ?? DateTime.now()).difference(time);
  if (diff.inMinutes < 1) return 'الآن';
  if (diff.inMinutes < 60) return 'منذ ${_unit(diff.inMinutes, 'دقيقة', 'دقيقتين', 'دقائق')}';
  if (diff.inHours < 24) return 'منذ ${_unit(diff.inHours, 'ساعة', 'ساعتين', 'ساعات')}';
  if (diff.inDays < 7) return 'منذ ${_unit(diff.inDays, 'يوم', 'يومين', 'أيام')}';
  return formatDate(time);
}

String _unit(int n, String one, String two, String few) => switch (n) {
      1 => one,
      2 => two,
      _ => '$n $few',
    };
