/// ترجمة الأكواد اللي بترجعها الـ RPC functions لرسائل عربي.
/// قواعد التسجيل نفسها في الداتابيز (supabase/02_functions.sql)، والملف ده بيترجم بس.
const Map<String, String> rejectionMessagesAr = {
  // أكواد رفض الإضافة / الحذف
  'registration_closed': 'التسجيل مغلق حاليًا',
  'student_not_active': 'حالتك الدراسية لا تسمح بالتسجيل، يرجى مراجعة شئون الطلاب',
  'not_in_study_plan': 'هذه المادة ليست ضمن الخطة الدراسية لبرنامجك',
  'already_registered': 'هذه المادة مسجلة لديك بالفعل',
  'prerequisites_not_met':
      'يجب النجاح في المتطلب السابق لهذه المادة بتقدير D على الأقل',
  'project_not_in_summer': 'لا يمكن تسجيل مشروع التخرج في الفصل الصيفي',
  'credit_limit_exceeded': 'إضافة هذه المادة تتجاوز الحد الأقصى للساعات المسموح لك',
  'time_conflict': 'موعد هذه المجموعة يتعارض مع مادة أخرى في جدولك',
  'section_full': 'هذه المجموعة مكتملة، يمكنك الانضمام إلى قائمة الانتظار',
  'section_not_found': 'هذه المجموعة غير موجودة',
  'below_min_credits': 'لا يمكن أن يقل عدد ساعاتك عن الحد الأدنى للفصل',
  'withdraw_deadline_passed': 'انتهى الموعد النهائي للانسحاب من المادة',

  // نتايج تانية للـ functions محتاجة رسالة
  'section_not_full': 'ما زالت هناك أماكن متاحة في هذه المجموعة، يمكنك التسجيل مباشرة',
  'no_draft_request': 'لا يوجد طلب تسجيل مفتوح لإرساله',
  'empty_request': 'السلة فارغة، أضف مواد أولًا',
  'not_allowed': 'غير مسموح لك بتنفيذ هذه العملية',
  'wrong_status': 'تغيرت حالة الطلب، يرجى تحديث الصفحة والمحاولة مرة أخرى',
  'not_found': 'هذه المادة غير موجودة في تسجيلك',
  'not_active': 'هذه المادة لم تعد مسجلة لديك',
  'dropped': 'تم حذف المادة',
  'withdrawn': 'تم الانسحاب من المادة',
};

/// الأكواد اللي معناها إن العملية نجحت.
const successCodes = {'ok', 'dropped', 'withdrawn'};

/// الرسالة العربي لكود راجع من الداتابيز، أو رسالة عامة لو الكود مش معروف.
String rejectionMessage(String? code) {
  if (code == null || code.isEmpty) return 'حدث خطأ غير متوقع';
  return rejectionMessagesAr[code] ?? 'حدث خطأ غير متوقع ($code)';
}
