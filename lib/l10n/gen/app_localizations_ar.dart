// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get courseRegistration => 'تسجيل المواد';

  @override
  String get supabaseSettingsAreMissingRun =>
      'إعدادات Supabase ناقصة.\nشغّل التطبيق بـ: flutter run --dart-define-from-file=dev.json';

  @override
  String get nameIsRequired => 'الاسم مطلوب';

  @override
  String get more => 'المزيد';

  @override
  String get available => 'متاحة';

  @override
  String get selected => 'مختارة';

  @override
  String get approved => 'معتمدة';

  @override
  String get locked => 'مقفولة';

  @override
  String get rejected => 'مرفوض';

  @override
  String get lecture => 'محاضرة';

  @override
  String get tutorial => 'تمارين';

  @override
  String get lab => 'معمل';

  @override
  String get noSpecificTerm => 'بدون ترم محدد';

  @override
  String get couldntLoadTheData => 'تعذر تحميل البيانات';

  @override
  String get checkYourInternetConnectionAnd =>
      'تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى';

  @override
  String get tryAgain => 'إعادة المحاولة';

  @override
  String get thisItemNoLongerExists => 'لم يعد هذا العنصر موجودًا، حدّث الصفحة';

  @override
  String get save => 'حفظ';

  @override
  String get confirmDeletion => 'تأكيد الحذف';

  @override
  String get areYouSure => 'هل أنت متأكد؟';

  @override
  String get couldntReachTheServerPlease =>
      'تعذر الاتصال بالخادم، حاول مرة أخرى';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get required => 'مطلوب';

  @override
  String get wholeNumbersOnly => 'رقم صحيح فقط';

  @override
  String get pickFromTheCalendar => 'اختيار من التقويم';

  @override
  String get dateFormat20261010 => 'التاريخ بصيغة 2026-10-10';

  @override
  String get current => ' (الحالي)';

  @override
  String get noCourses => 'لا توجد مواد';

  @override
  String get noCoursesHaveBeenAdded => 'لم تُضف مواد إلى النظام بعد';

  @override
  String get coursePrerequisites => 'متطلبات المادة';

  @override
  String get thisCourseDoesntExist => 'هذه المادة غير موجودة';

  @override
  String get searchByCourseCodeOr => 'ابحث بكود المادة أو اسمها';

  @override
  String get newCourse => 'مادة جديدة';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get tryADifferentSearch => 'جرّب كلمة بحث أخرى';

  @override
  String get noPrerequisites => 'بدون متطلبات';

  @override
  String prerequisites(Object length) {
    return 'المتطلبات: $length';
  }

  @override
  String get selectACourseToManage => 'اختر مادة لإدارة متطلباتها';

  @override
  String get prerequisites2 => 'المتطلبات السابقة';

  @override
  String get prereqs => 'المتطلبات';

  @override
  String get studentGrades => 'درجات الطلاب';

  @override
  String get grades => 'الدرجات';

  @override
  String get accounts => 'الحسابات';

  @override
  String get regulationsAndPlans => 'اللوائح والخطط';

  @override
  String get regulations => 'اللوائح';

  @override
  String get dataTransfer => 'نقل البيانات';

  @override
  String get data => 'البيانات';

  @override
  String get coursesAndPrerequisites => 'المواد والمتطلبات';

  @override
  String get courses => 'المواد';

  @override
  String get overview => 'نظرة عامة';

  @override
  String get approvalRequests => 'طلبات الاعتماد';

  @override
  String get approvals => 'الاعتماد';

  @override
  String get academicSemesters => 'الفصول الدراسية';

  @override
  String get semesters => 'الفصول';

  @override
  String get sections => 'الشعب';

  @override
  String get academicWarnings => 'الإنذارات الأكاديمية';

  @override
  String get warnings => 'الإنذارات';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get noStudents => 'لا يوجد طلاب';

  @override
  String get noStudentAccountsHaveBeen => 'لم تُضف حسابات طلاب إلى النظام بعد';

  @override
  String get searchByUniversityCodeOr => 'ابحث بالكود الجامعي أو الاسم';

  @override
  String ofCredits(Object earnedCredits, Object totalCredits) {
    return '$earnedCredits من $totalCredits ساعة';
  }

  @override
  String get gpa => 'المعدل';

  @override
  String get semester => 'الفصل الدراسي';

  @override
  String get newSection => 'شعبة جديدة';

  @override
  String get newSemester => 'فصل جديد';

  @override
  String get noSemesters => 'لا توجد فصول دراسية';

  @override
  String get addASemesterAndMark => 'أضف فصلًا وحدّده كفصل حالي لبدء التسجيل';

  @override
  String get current2 => 'الحالي';

  @override
  String registrationOpens(Object formatDate) {
    return 'فتح التسجيل: $formatDate';
  }

  @override
  String classesStart(Object formatDate) {
    return 'بداية الدراسة: $formatDate';
  }

  @override
  String addDeadline(Object formatDate) {
    return 'آخر موعد للإضافة: $formatDate';
  }

  @override
  String dropDeadline(Object formatDate) {
    return 'آخر موعد للحذف: $formatDate';
  }

  @override
  String withdrawDeadline(Object formatDate) {
    return 'آخر موعد للانسحاب: $formatDate';
  }

  @override
  String semesterEnds(Object formatDate) {
    return 'نهاية الفصل: $formatDate';
  }

  @override
  String get thisGradeNoLongerExists =>
      'هذه الدرجة لم تعد موجودة، تم تحديث الجدول';

  @override
  String get deleteGrade => 'حذف درجة';

  @override
  String theGradeInWillBe(Object code, Object label) {
    return 'سيتم حذف درجة $code في $label، وسيُعاد حساب معدل الطالب وساعاته.';
  }

  @override
  String deletedTheGrade(Object code) {
    return 'تم حذف درجة $code';
  }

  @override
  String recordedIn(Object grade, Object code) {
    return 'تم رصد $grade في $code';
  }

  @override
  String get studentGrades2 => 'درجات الطالب';

  @override
  String get thisStudentHasNoStudy => 'لا توجد خطة دراسية لهذا الطالب';

  @override
  String addAPrerequisiteFor(Object code) {
    return 'إضافة متطلب سابق لـ $code';
  }

  @override
  String get grade => 'التقدير';

  @override
  String get theGradeIsTheMinimum => 'التقدير هو أقل تقدير مطلوب في المتطلب';

  @override
  String get alreadyAPrerequisite => 'متطلب سابق بالفعل';

  @override
  String get dependsOnThisCourseCircular =>
      'تعتمد على هذه المادة (حلقة دائرية)';

  @override
  String get thisPrerequisiteNoLongerExists =>
      'هذا المتطلب لم يعد موجودًا، تم تحديث القائمة';

  @override
  String wasAddedAsAPrerequisite(Object code, Object code2) {
    return 'تمت إضافة $code كمتطلب سابق لـ $code2';
  }

  @override
  String theRequiredGradeInIs(Object code, Object grade) {
    return 'أصبح التقدير المطلوب في $code هو $grade';
  }

  @override
  String get deletePrerequisite => 'حذف متطلب سابق';

  @override
  String passingWillNoLongerBe(Object code, Object code2) {
    return 'لن يكون النجاح في $code شرطًا لتسجيل $code2.';
  }

  @override
  String wasRemovedFromThePrerequisites(Object code, Object code2) {
    return 'تم حذف $code من متطلبات $code2';
  }

  @override
  String get editCourse => 'تعديل المادة';

  @override
  String get elective => 'اختيارية';

  @override
  String get compulsory => 'إجبارية';

  @override
  String get addPrerequisite => 'إضافة متطلب';

  @override
  String get noPrerequisites2 => 'لا توجد متطلبات سابقة';

  @override
  String get minimumRequiredGrade => 'أقل تقدير مطلوب';

  @override
  String get deletePrerequisite2 => 'حذف المتطلب';

  @override
  String get coursesThatDependOnThis => 'مواد تعتمد على هذه المادة';

  @override
  String get noCoursesDependOnIt => 'لا توجد مواد تعتمد عليها';

  @override
  String get recordedGrades => 'الدرجات المرصودة';

  @override
  String get noGradesHaveBeenRecorded => 'لم تُرصد درجات لهذه المادة';

  @override
  String get notRecorded => 'لم تُرصد';

  @override
  String get deleteGrade2 => 'حذف الدرجة';

  @override
  String get recordAGrade => 'رصد درجة';

  @override
  String get aSectionWithRegisteredStudents =>
      'لا يمكن حذف شعبة فيها طلاب مسجلين أو درجات';

  @override
  String get editSection => 'تعديل شعبة';

  @override
  String get deleteSection => 'حذف شعبة';

  @override
  String sectionOfWillBeDeleted(Object widget, Object widget2) {
    return 'سيتم حذف شعبة $widget من $widget2 ومواعيدها وقائمة انتظارها. لا يمكن حذف شعبة فيها طلاب أو درجات.';
  }

  @override
  String get course => 'المادة';

  @override
  String get noCourseSelectedYet => 'لم تُختر مادة بعد';

  @override
  String get choose => 'اختيار';

  @override
  String get change => 'تغيير';

  @override
  String get chooseACourse => 'اختر المادة';

  @override
  String get sectionNumber => 'رقم الشعبة';

  @override
  String get capacity => 'السعة';

  @override
  String get instructor => 'المدرس';

  @override
  String get noInstructor => 'بدون مدرس';

  @override
  String get meetings => 'المواعيد';

  @override
  String get addAMeeting => 'إضافة ميعاد';

  @override
  String get noMeetingsAddedASection =>
      'لم تُضف مواعيد. الشعبة من غير مواعيد مبتتعارضش مع أي مادة.';

  @override
  String get day => 'اليوم';

  @override
  String get type => 'النوع';

  @override
  String get deleteMeeting => 'حذف الميعاد';

  @override
  String get from => 'من';

  @override
  String get to => 'إلى';

  @override
  String get room => 'القاعة';

  @override
  String get aSemesterWithSectionsRegistration =>
      'لا يمكن حذف فصل عليه شعب أو طلبات تسجيل أو درجات';

  @override
  String get editSemester => 'تعديل فصل دراسي';

  @override
  String get newSemester2 => 'فصل دراسي جديد';

  @override
  String get deleteSemester => 'حذف فصل';

  @override
  String semesterWillBeDeletedA(Object widget) {
    return 'سيتم حذف فصل $widget. لا يمكن حذف فصل عليه شعب أو طلبات أو درجات.';
  }

  @override
  String get academicYear => 'السنة الدراسية';

  @override
  String get term => 'الترم';

  @override
  String get classesStart2 => 'بداية الدراسة';

  @override
  String get fillInTheOtherDates => 'املا باقي المواعيد من بداية الدراسة';

  @override
  String get theDatesCanBeEdited =>
      'المواعيد بتتعدل بعد التعبئة. الداتابيز بتتأكد إنها مرتبة صح.';

  @override
  String get registrationOpens2 => 'فتح التسجيل';

  @override
  String get lateRegistrationEnds => 'نهاية التسجيل المتأخر';

  @override
  String get addDeadline2 => 'آخر موعد للإضافة';

  @override
  String get dropDeadline2 => 'آخر موعد للحذف';

  @override
  String get withdrawDeadline2 => 'آخر موعد للانسحاب';

  @override
  String get semesterEnds2 => 'نهاية الفصل';

  @override
  String get currentSemester => 'الفصل الحالي';

  @override
  String get onlyOneSemesterIsCurrent =>
      'فصل واحد بس هو الحالي، والتسجيل بيشتغل عليه';

  @override
  String get registrationRequests => 'طلبات التسجيل';

  @override
  String get myStudents => 'طلابي';

  @override
  String get requests => 'الطلبات';

  @override
  String get noRequests => 'لا توجد طلبات';

  @override
  String get noneOfYourStudentsHas =>
      'لم يرسل أحد من طلابك طلب تسجيل في هذا الفصل بعد';

  @override
  String get noRequestsAreWaitingFor => 'لا توجد طلبات بانتظار مراجعتك';

  @override
  String get youHaveReviewedAllThe => 'راجعت كل الطلبات المرسلة إليك';

  @override
  String get tryADifferentSearchOr => 'جرّب كلمة بحث أخرى أو غيّر الفلتر';

  @override
  String ofCredits2(Object totalCredits, Object maxCredits) {
    return '$totalCredits من $maxCredits ساعة';
  }

  @override
  String get overTheLimit => 'فوق الحد';

  @override
  String get selectARequestToReview => 'اختر طلبًا لمراجعته';

  @override
  String get reviewRequest => 'مراجعة الطلب';

  @override
  String get thisRequestDoesntExist => 'هذا الطلب غير موجود';

  @override
  String get noStudentsHaveBeenAssigned => 'لم يُعيَّن لك طلاب بعد';

  @override
  String gpa2(Object student) {
    return 'المعدل $student';
  }

  @override
  String ofCredits3(Object earnedCredits, Object programCredits) {
    return '$earnedCredits من $programCredits ساعة';
  }

  @override
  String academicWarning(Object warningsCount) {
    return 'إنذار أكاديمي × $warningsCount';
  }

  @override
  String get notActive => 'غير منتظم';

  @override
  String get studentPlan => 'خطة الطالب';

  @override
  String get approveTheRequest => 'الموافقة على الطلب';

  @override
  String sRequestCreditsWillBe(Object fullName, Object totalCredits) {
    return 'سيتم تحويل طلب $fullName ($totalCredits ساعة) إلى الكنترول للاعتماد النهائي.';
  }

  @override
  String get approve => 'موافقة';

  @override
  String get approvedAndSentToThe => 'تمت الموافقة وتحويل الطلب إلى الكنترول';

  @override
  String get writeTheReasonForRejection => 'اكتب سبب الرفض ليصل للطالب';

  @override
  String get rejectTheRequest => 'رفض الطلب';

  @override
  String sRequestWillBeRejected(Object fullName) {
    return 'سيتم رفض طلب $fullName وإرجاع الأماكن المحجوزة، وسيصل السبب للطالب ليعدّل طلبه.';
  }

  @override
  String get reject => 'رفض';

  @override
  String get theRequestWasRejectedAnd => 'تم رفض الطلب وإرجاع الأماكن';

  @override
  String get extraCourseForGraduation => 'مادة إضافية للتخرج';

  @override
  String willBeAllowedOneExtra(Object fullName) {
    return 'سيُسمح لـ $fullName بمادة إضافية فوق الحد الأقصى للساعات إذا كانت تؤدي للتخرج. لا يمكن التراجع عن هذا السماح.';
  }

  @override
  String get allow => 'سماح';

  @override
  String get anExtraCourseForGraduation => 'تم السماح بمادة إضافية للتخرج';

  @override
  String get requestedCourses => 'المواد المطلوبة';

  @override
  String get thereAreNoCoursesIn => 'لا توجد مواد في هذا الطلب';

  @override
  String get viewTheStudentsStudyPlan => 'عرض الخطة الدراسية للطالب';

  @override
  String get advisorsDecision => 'قرار المرشد';

  @override
  String get noteToTheStudent => 'ملاحظة للطالب';

  @override
  String get optionalWhenApprovingRequiredWhen =>
      'اختيارية عند الموافقة، ومطلوبة عند الرفض';

  @override
  String get iAllowedAnExtraCourse => 'سمحت بمادة إضافية للتخرج لهذا الطالب';

  @override
  String get allowAnExtraCourseFor => 'السماح بمادة إضافية للتخرج';

  @override
  String get yourNote => 'ملاحظتك';

  @override
  String get coordinatorsNote => 'ملاحظة الكنترول';

  @override
  String get waitingForMyReview => 'بانتظار مراجعتي';

  @override
  String get reviewed => 'تمت مراجعتها';

  @override
  String get all => 'الكل';

  @override
  String get waitingForYourReview => 'بانتظار مراجعتك';

  @override
  String get approvedByAdvisorWithCoordinator => 'وافقت — عند الكنترول';

  @override
  String get approved2 => 'معتمد';

  @override
  String get draft => 'مسودة';

  @override
  String get allProgramsAndRegulations => 'كل البرامج واللوائح';

  @override
  String get noPrograms => 'لا توجد برامج';

  @override
  String get academicAdvisor => 'المرشد الأكاديمي';

  @override
  String get theAccountIsNotActive => 'الحساب غير مفعّل، تواصل مع الإدارة';

  @override
  String get couldntReachTheServerCheck =>
      'تعذر الاتصال بالخادم، تأكد من الإنترنت وحاول مرة أخرى';

  @override
  String get theUniversityCodeOrPassword =>
      'الكود الجامعي أو كلمة المرور غير صحيحة';

  @override
  String get couldntSignInPleaseTry => 'تعذر تسجيل الدخول، حاول مرة أخرى';

  @override
  String get courseRegistrationSystem => 'نظام تسجيل المواد';

  @override
  String get facultyOfEngineeringModernUniversity =>
      'كلية الهندسة — الجامعة الحديثة للتكنولوجيا والمعلومات';

  @override
  String get universityCode => 'الكود الجامعي';

  @override
  String get enterTheUniversityCode => 'اكتب الكود الجامعي';

  @override
  String get enterTheCodeOnlyWithout => 'اكتب الكود فقط بدون @mti.edu.eg';

  @override
  String get password => 'كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get enterThePassword => 'اكتب كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get couldntReachTheServer => 'تعذر الاتصال بالخادم';

  @override
  String scope(Object summary) {
    return 'نطاق العمل: $summary';
  }

  @override
  String get yourProgramsRegulationHasntBeen =>
      'لائحة برنامجك لم تُنشر بعد، لذلك لا تظهر لك الخطة والمواد المتاحة ولا يمكنك التسجيل. سيظهر كل شيء بمجرد نشرها من الـ IT.';

  @override
  String get noApprovalRequestHasReached =>
      'لم يصل لك طلب اعتماد في هذا الفصل بعد';

  @override
  String get noRequestsAreWaitingFor2 => 'لا توجد طلبات بانتظار اعتمادك';

  @override
  String get youHaveMadeADecision => 'اتخذت قرارًا في كل الطلبات الواصلة إليك';

  @override
  String get students => 'الطلاب';

  @override
  String get sectionsAndCapacity => 'الشعب والسعة';

  @override
  String get waitingForApproval => 'بانتظار الاعتماد';

  @override
  String get withAdvisors => 'عند المرشدين';

  @override
  String get rejected2 => 'مرفوضة';

  @override
  String get unsubmittedDrafts => 'مسودات لم تُرسل';

  @override
  String get offeredSections => 'شعب مطروحة';

  @override
  String get full => 'ممتلئة';

  @override
  String get nearlyFull => 'قريبة من الامتلاء';

  @override
  String get onWaitlists => 'في قوائم الانتظار';

  @override
  String get totalStudents => 'إجمالي الطلاب';

  @override
  String get active => 'منتظمون';

  @override
  String get academicWarnings2 => 'إنذارات أكاديمية';

  @override
  String get thereIsNoCurrentSemester =>
      'لا يوجد فصل دراسي حالي. حدّد فصلًا من صفحة الفصول.';

  @override
  String theAddPeriodEndedOn(Object formatDate) {
    return 'انتهت فترة الإضافة في $formatDate';
  }

  @override
  String get todayIsTheLastDay => 'اليوم آخر موعد للإضافة';

  @override
  String leftUntilTheAddDeadline(Object daysLabel, Object formatDate) {
    return 'متبقي $daysLabel على آخر موعد للإضافة ($formatDate)';
  }

  @override
  String section(Object sectionNo, Object creditsLabel) {
    return 'شعبة $sectionNo · $creditsLabel';
  }

  @override
  String get notAssignedYet => 'لم يُعيَّن بعد';

  @override
  String get reserved => 'المحجوز';

  @override
  String approved3(Object enrolledCount, Object confirmedCount) {
    return '$enrolledCount (منهم $confirmedCount معتمد)';
  }

  @override
  String get waitlist => 'قائمة الانتظار';

  @override
  String get close => 'إغلاق';

  @override
  String get noStudentAccountsHaveBeen2 => 'لم تُضف حسابات طلاب بعد';

  @override
  String recordWarningsFor(Object label) {
    return 'تسجيل إنذارات $label';
  }

  @override
  String get anAcademicWarningWillBe =>
      'سيتم تسجيل إنذار أكاديمي لكل طالب معدله الفصلي أقل من 2.0 في هذا الفصل. نفّذ هذا بعد رصد كل الدرجات. الإنذار المسجل قبل كده مش بيتكرر.';

  @override
  String get record => 'تسجيل';

  @override
  String get noNewWarnings => 'لا توجد إنذارات جديدة';

  @override
  String newWarningsWereRecorded(Object count) {
    return 'تم تسجيل $count إنذار جديد';
  }

  @override
  String get couldntRecordTheWarningsPlease =>
      'تعذر تسجيل الإنذارات، حاول مرة أخرى';

  @override
  String get recordWarningsForTheCurrent => 'تسجيل إنذارات الفصل الحالي';

  @override
  String get noAcademicWarnings => 'لا توجد إنذارات أكاديمية';

  @override
  String get noWarningHasBeenRecorded => 'لم يُسجَّل إنذار لأي طالب حتى الآن';

  @override
  String get semesterGpa => 'المعدل الفصلي';

  @override
  String get approveRegistration => 'اعتماد التسجيل';

  @override
  String sRegistrationCoursesCreditsWill(
    Object fullName,
    Object length,
    Object totalCredits,
  ) {
    return 'سيتم اعتماد تسجيل $fullName ($length مواد، $totalCredits ساعة) نهائيًا وتسجيل المواد في جدوله.';
  }

  @override
  String get approve2 => 'اعتماد';

  @override
  String sRegistrationWasApproved(Object fullName) {
    return 'تم اعتماد تسجيل $fullName';
  }

  @override
  String get approvalDecision => 'قرار الاعتماد';

  @override
  String get optionalWhenApprovingRequiredWhen2 =>
      'اختيارية عند الاعتماد، ومطلوبة عند الرفض';

  @override
  String get yourNote2 => 'ملاحظتك: ';

  @override
  String academicAdvisor2(Object advisorName) {
    return 'المرشد الأكاديمي: $advisorName';
  }

  @override
  String theirNote(Object advisorNote) {
    return 'ملاحظته: $advisorNote';
  }

  @override
  String get searchByCourseCodeName => 'ابحث بكود المادة أو اسمها أو المدرس';

  @override
  String get noSectionsOffered => 'لا توجد شعب مطروحة';

  @override
  String get noSectionsHaveBeenOffered => 'لم تُطرح شعب في هذا الفصل بعد';

  @override
  String section2(Object sectionNo) {
    return 'شعبة $sectionNo';
  }

  @override
  String of2(Object enrolledCount, Object capacity) {
    return '$enrolledCount من $capacity';
  }

  @override
  String waitlist2(Object waitlistCount) {
    return 'انتظار: $waitlistCount';
  }

  @override
  String approved4(Object confirmedCount) {
    return 'معتمد: $confirmedCount';
  }

  @override
  String get waitingForMyApproval => 'بانتظار اعتمادي';

  @override
  String get decided => 'تم القرار فيها';

  @override
  String get withAWaitlist => 'عليها انتظار';

  @override
  String get withTheAdvisor => 'عند المرشد';

  @override
  String get waitingForYourApproval => 'بانتظار اعتمادك';

  @override
  String get conflict => 'تعارض';

  @override
  String get noCoursesOffered => 'لا توجد مواد مطروحة';

  @override
  String get noCoursesFromYourStudy =>
      'لم تُطرح مواد من خطتك الدراسية في الفصل الحالي بعد';

  @override
  String get clear => 'مسح';

  @override
  String get selectACourseToSee => 'اختر مادة لعرض تفاصيلها';

  @override
  String get courseDetails => 'تفاصيل المادة';

  @override
  String get thisCourseIsntAvailable => 'هذه المادة غير متاحة';

  @override
  String get noStudyPlan => 'لا توجد خطة دراسية';

  @override
  String get yourProgramsCoursesHaventBeen => 'لم تُحدد مواد برنامجك بعد';

  @override
  String get meetingsHaventBeenSetYet => 'لم تُحدد المواعيد بعد';

  @override
  String passed(Object course) {
    return 'ناجح · $course';
  }

  @override
  String get registeredThisTerm => 'مسجلة هذا الترم';

  @override
  String failed(Object course) {
    return 'راسب · $course';
  }

  @override
  String get availableToRegister => 'متاحة للتسجيل';

  @override
  String get remaining => 'متبقية';

  @override
  String get creditsEarned => 'الساعات المجتازة';

  @override
  String of3(Object earnedCredits, Object total) {
    return '$earnedCredits من $total';
  }

  @override
  String get creditsRemaining => 'الساعات المتبقية';

  @override
  String get cumulativeGpa => 'المعدل التراكمي';

  @override
  String get coursesPassed => 'مواد ناجحة';

  @override
  String get coursesRegisteredNow => 'مواد مسجلة حاليًا';

  @override
  String get coursesFailed => 'مواد راسبة';

  @override
  String get passed2 => 'تم اجتيازها';

  @override
  String get notPassed => 'لم تُجتز';

  @override
  String orHigher(Object minGrade) {
    return '$minGrade على الأقل';
  }

  @override
  String get notOfferedThisTerm => 'غير مطروحة في الترم الحالي';

  @override
  String get yourAttempts => 'محاولاتك';

  @override
  String section3(Object sectionNo) {
    return 'مجموعة $sectionNo';
  }

  @override
  String get noSeatsLeft => 'لا توجد أماكن';

  @override
  String left(Object seatsLabel) {
    return 'متبقي $seatsLabel';
  }

  @override
  String get improvement => 'تحسين';

  @override
  String get onTheWaitlist => 'في قائمة الانتظار';

  @override
  String get editASubmittedRequest => 'تعديل طلب مُرسل';

  @override
  String get addingACourseWillReturn =>
      'إضافة مادة ستعيد طلبك إلى مسودة، وستحتاج إلى إرساله للمرشد الأكاديمي مرة أخرى.';

  @override
  String get add => 'إضافة';

  @override
  String wasAddedToTheRegistration(Object code) {
    return 'تمت إضافة $code إلى طلب التسجيل';
  }

  @override
  String get youJoinedTheWaitlist => 'تم انضمامك إلى قائمة الانتظار';

  @override
  String wasRemovedFromTheRequest(Object code) {
    return 'تم حذف $code من الطلب';
  }

  @override
  String get youHaveAlreadyPassedThis =>
      'سبق لك النجاح في هذه المادة، وتسجيلها سيكون للتحسين (يُحتسب التقدير الأعلى).';

  @override
  String get seats => 'الأماكن';

  @override
  String theSectionIsFullOf(Object enrolledCount, Object capacity) {
    return 'المجموعة مكتملة ($enrolledCount من $capacity)';
  }

  @override
  String leftOf(Object seatsLabel, Object enrolledCount, Object capacity) {
    return 'متبقي $seatsLabel ($enrolledCount من $capacity)';
  }

  @override
  String get removeFromTheRequest => 'حذف من الطلب';

  @override
  String get addToTheRequest => 'أضف للطلب';

  @override
  String get youAreOnTheWaitlist => 'أنت في قائمة الانتظار';

  @override
  String get joinTheWaitlist => 'انضم لقائمة الانتظار';

  @override
  String get theCourseWillBeAdded =>
      'ستُضاف المادة إلى طلبك تلقائيًا عند توفر مكان';

  @override
  String get studentsAndStaff => 'الطلاب والموظفين';

  @override
  String get programPlans => 'خطط البرامج';

  @override
  String get code => 'الكود';

  @override
  String get name => 'الاسم';

  @override
  String get program => 'البرنامج';

  @override
  String get role => 'الدور';

  @override
  String get password2 => 'كلمة السر';

  @override
  String get courseName => 'اسم المادة';

  @override
  String get year => 'السنة';

  @override
  String get phase => 'المرحلة';

  @override
  String get row => 'صف';

  @override
  String get active2 => 'منتظم';

  @override
  String get postponed => 'مؤجل';

  @override
  String get withdrawn => 'منسحب';

  @override
  String get dismissed => 'مفصول';

  @override
  String get graduate => 'خريج';

  @override
  String get addAnAccount => 'إضافة حساب';

  @override
  String get importFromAFile => 'استيراد من ملف';

  @override
  String get noAccounts => 'لا توجد حسابات';

  @override
  String get addAnAccountOrImport => 'أضف حسابًا أو استورد ملفًا';

  @override
  String get accountCreated => 'تم إنشاء الحساب';

  @override
  String sDetailsWereSaved(Object fullName) {
    return 'تم حفظ بيانات $fullName';
  }

  @override
  String get allPrograms => 'كل البرامج';

  @override
  String advisor(Object advisorName) {
    return 'المرشد: $advisorName';
  }

  @override
  String wasSaved(Object fileName) {
    return 'تم حفظ $fileName';
  }

  @override
  String get exportFailedPleaseTryAgain => 'تعذر التصدير، حاول مرة أخرى';

  @override
  String get export => 'تصدير';

  @override
  String get theFullCopyContainsAll =>
      'النسخة الكاملة فيها كل بيانات الجامعة: اللوائح والبرامج والمواد والخطط والمتطلبات والفصول والحسابات والدرجات، وتنفع لنقلها لنسخة تانية من النظام أو كنسخة احتياطية. ملفات CSV تتفتح في Excel.';

  @override
  String get fullCopyJson => 'نسخة كاملة (JSON)';

  @override
  String get import => 'استيراد';

  @override
  String get everyImportIsCheckedFirst =>
      'كل استيراد بيتفحص الأول من غير ما يضيف حاجة، ولو فيه صف فيه مشكلة بتشوف رقمه وسببه وولا حاجة بتتضاف. الاستيراد بالأكواد، فنفس الملف ينفع يتستورد أكتر من مرة من غير تكرار.';

  @override
  String get importAFullCopy => 'استيراد نسخة كاملة';

  @override
  String get import2 => 'استيراد ';

  @override
  String get fromAFile => ' من ملف';

  @override
  String get goodToKnow => 'لازم تعرف';

  @override
  String get passwordsAreNeverExportedThey =>
      'كلمات السر مبتتصدّرش (محفوظة مشفرة ومينفعش ترجع). الحسابات الجديدة اللي بتتعمل عند الاستيراد بتاخد كلمات سر عشوائية بتظهر مرة واحدة، واحفظ ملفها وزعه.';

  @override
  String get systemManagerAccountsAreNot =>
      'حسابات الـ IT مبتتصدّرش؛ كل نسخة من النظام ليها حسابات IT بتاعتها.';

  @override
  String get sectionsMeetingsAndCurrentRegistration =>
      'الشعب والمواعيد وطلبات التسجيل الحالية مبتتنقلش؛ انقل البيانات بين الفصول أو سجّل الشعب في النسخة الجديدة.';

  @override
  String get importedGradesAutomaticallyDriveThe =>
      'الدرجات المستوردة بتتحسب بها المعدلات والساعات المجتازة والمواد المفتوحة للطالب تلقائيًا.';

  @override
  String get theRegulationWasCreatedAs =>
      'تم إنشاء اللائحة كمسودة. انشرها لتظهر لطلابها.';

  @override
  String get newRegulationWithAPlan => 'لائحة جديدة بخطتها';

  @override
  String get emptyRegulation => 'لائحة فاضية';

  @override
  String get noRegulations => 'لا توجد لوائح';

  @override
  String get createARegulationThenAdd => 'أنشئ لائحة ثم أضف لها برامجها';

  @override
  String get publishTheRegulation => 'نشر اللائحة';

  @override
  String get hideTheRegulation => 'إخفاء اللائحة';

  @override
  String studentsOfProgramsWillSee(Object nameAr) {
    return 'طلاب برامج $nameAr هيشوفوا خطتهم والمواد المتاحة ويقدروا يسجلوا.';
  }

  @override
  String studentsOfProgramsWontSee(Object nameAr) {
    return 'طلاب برامج $nameAr مش هيشوفوا خطتهم ولا مواد متاحة، ولا يقدروا يسجلوا لحد ما تنشرها تاني. تسجيلاتهم الحالية مش بتتأثر.';
  }

  @override
  String get publish => 'نشر';

  @override
  String get hide => 'إخفاء';

  @override
  String get theRegulationWasPublishedTo => 'تم نشر اللائحة للطلاب';

  @override
  String get theRegulationWasHiddenFrom => 'تم إخفاء اللائحة عن الطلاب';

  @override
  String get editTheRegulation => 'تعديل اللائحة';

  @override
  String get hideFromStudents => 'إخفاء عن الطلاب';

  @override
  String get publishToStudents => 'نشر للطلاب';

  @override
  String get thereAreNoProgramsIn => 'لا توجد برامج في هذه اللائحة';

  @override
  String get newProgram => 'برنامج جديد';

  @override
  String get publishedToStudents => 'منشورة للطلاب';

  @override
  String get draftHiddenFromStudents => 'مسودة (مخفية عن الطلاب)';

  @override
  String get selectAProgramToEdit => 'اختر برنامجًا لتعديل خطته';

  @override
  String get programPlan => 'خطة البرنامج';

  @override
  String get thisProgramDoesntExist => 'هذا البرنامج غير موجود';

  @override
  String get editCourse2 => 'تعديل مادة';

  @override
  String get deleteCourse => 'حذف مادة';

  @override
  String willBeRemovedFromEvery(Object widget) {
    return 'سيتم حذف $widget من كل الخطط والمتطلبات. لا يمكن حذف مادة عليها سكاشن أو درجات.';
  }

  @override
  String get courseCode => 'كود المادة';

  @override
  String get exampleMath101 => 'مثال: MATH 101';

  @override
  String get creditHours => 'الساعات المعتمدة';

  @override
  String get courseType => 'نوع المادة';

  @override
  String get countsTowardTheGpa => 'تدخل في حساب المعدل';

  @override
  String get chooseACourse2 => 'اختيار مادة';

  @override
  String get thePasswordIsShownOnly =>
      'انسخ كلمة السر وسلّمها لصاحب الحساب. النظام بيحتفظ بنسخة مشفرة يقدر الـ IT يعرضها لو اتنست، وصاحب الحساب يقدر يغيرها من زرار حسابه.';

  @override
  String get done => 'تم';

  @override
  String get copy => 'نسخ';

  @override
  String get copied => 'تم النسخ';

  @override
  String get electiveGroups => 'المجموعات الاختيارية';

  @override
  String get noGroups => 'لا توجد مجموعات';

  @override
  String get electiveCoursesMustBePlaced =>
      'المواد الاختيارية لازم تتحط في مجموعة';

  @override
  String atLeast(Object code, Object phaseLabel, Object creditsLabel) {
    return '$code · $phaseLabel · أقل $creditsLabel';
  }

  @override
  String get newGroup => 'مجموعة جديدة';

  @override
  String get editGroup => 'تعديل مجموعة';

  @override
  String get newElectiveGroup => 'مجموعة اختيارية جديدة';

  @override
  String get deleteGroup => 'حذف مجموعة';

  @override
  String theGroupWillBeDeleted(Object widget) {
    return 'سيتم حذف المجموعة $widget. لا يمكن حذف مجموعة فيها مواد.';
  }

  @override
  String get exampleBasicEl => 'مثال: BASIC_EL';

  @override
  String get minimumCreditsRequiredFromThe => 'أقل عدد ساعات مطلوب من المجموعة';

  @override
  String get aJsonFileExportedFrom =>
      'ملف JSON اتصدّر من \"نسخة كاملة\". بيتضاف أو يتحدّث كل شيء بالأكواد، فينفع تستورد نفس النسخة أكتر من مرة من غير تكرار. الحسابات الموجودة بتتسيب زي ما هي، والحسابات الجديدة بتاخد كلمات سر عشوائية بتظهر مرة واحدة. لو أي صف فيه مشكلة ولا حاجة بتتضاف.';

  @override
  String get theFileIsNotValid => 'الملف مش JSON صالح';

  @override
  String get thisIsNotAFull => 'ده مش ملف نسخة كاملة من النظام';

  @override
  String get theFileContainsNoData => 'الملف لا يحتوي على أي بيانات';

  @override
  String get programs => 'البرامج';

  @override
  String get planCourses => 'مواد الخطط';

  @override
  String get couldntOpenTheFile => 'تعذر فتح الملف';

  @override
  String get theTemplateWasSaved => 'تم حفظ النموذج';

  @override
  String get couldntSaveTheFile => 'تعذر حفظ الملف';

  @override
  String get theSignInDetailsWere => 'تم حفظ بيانات الدخول';

  @override
  String get chooseAFile => 'اختيار ملف';

  @override
  String get changeTheFile => 'تغيير الملف';

  @override
  String get downloadATemplate => 'تنزيل نموذج';

  @override
  String get checkTheFile => 'فحص الملف';

  @override
  String import3(Object total, Object unit) {
    return 'استيراد $total $unit';
  }

  @override
  String get saveSignInDetails => 'حفظ بيانات الدخول';

  @override
  String theFileIsValidReady(Object total, Object unit) {
    return 'الملف سليم: $total $unit جاهز للاستيراد.';
  }

  @override
  String ofRowsHaveProblemsFix(Object failed, Object total) {
    return '$failed صف فيه مشاكل من $total. صحّح الملف واختاره تاني، ولا حاجة اتضافت.';
  }

  @override
  String imported(Object total, Object unit) {
    return 'تم استيراد $total $unit.';
  }

  @override
  String get passwordsAreShownHereOnly =>
      'كلمات السر بتظهر هنا مرة واحدة فقط. احفظ ملف بيانات الدخول قبل الإغلاق.';

  @override
  String get chooseThePlanSheetFile => 'اختر ملف ورقة الخطة أولًا';

  @override
  String get addARegulationItsProgram =>
      'بتضيف لائحة وبرنامجها وكل موادها ومتطلباتها مرة واحدة من ملف. الملف بيتفحص الأول ولا حاجة بتتضاف لو فيه غلط. اللائحة بتتعمل مسودة ومش بتظهر للطلاب لحد ما تنشرها.';

  @override
  String get regulation => 'اللائحة';

  @override
  String get regulationCode => 'كود اللائحة';

  @override
  String get exampleR2022 => 'مثال: R2022';

  @override
  String get regulationName => 'اسم اللائحة';

  @override
  String get englishNameOptional => 'الاسم بالإنجليزية (اختياري)';

  @override
  String get yearOfEffectOptional => 'سنة التطبيق (اختياري)';

  @override
  String get creditLimitsPerTerm => 'حدود الساعات في الترم';

  @override
  String get normalMaximum => 'الحد الأقصى العادي';

  @override
  String get maximumForHighGpaStudents => 'الحد الأقصى لأصحاب المعدل العالي';

  @override
  String get gpaRequiredForTheHigher => 'المعدل المطلوب للحد الأعلى';

  @override
  String get maximumInTheSummerSemester => 'الحد الأقصى في الفصل الصيفي';

  @override
  String get maximumForLowGpaOptional => 'الحد الأقصى للمعدل المنخفض (اختياري)';

  @override
  String get gpaBelowWhichCountsAs => 'المعدل الأقل منه يُعتبر منخفضًا';

  @override
  String get summerMaximumForAGpa =>
      'الحد الأقصى في الصيفي للمعدل الأقل من العالي (اختياري)';

  @override
  String get programCode => 'كود البرنامج';

  @override
  String get exampleComm22 => 'مثال: COMM22';

  @override
  String get programName => 'اسم البرنامج';

  @override
  String get englishName => 'الاسم بالإنجليزية';

  @override
  String get totalGraduationCredits => 'إجمالي ساعات التخرج';

  @override
  String get mustEqualTheTotalCredits => 'لازم يساوي مجموع ساعات الخطة';

  @override
  String get planSheet => 'ورقة الخطة';

  @override
  String get createTheRegulation => 'إنشاء اللائحة';

  @override
  String get check => 'فحص';

  @override
  String get from0To4 => 'من 0 إلى 4';

  @override
  String get aNumberFrom0To => 'رقم من 0 إلى 4';

  @override
  String thePlanIsValidTotal(
    Object total,
    Object unit,
    Object planCredits,
    Object programCredits,
  ) {
    return 'الخطة سليمة: $total $unit، مجموع الساعات $planCredits من $programCredits. جاهزة للإنشاء.';
  }

  @override
  String problemsFixTheDataOr(Object failed) {
    return '$failed مشكلة. صحّح البيانات أو الملف وافحص تاني، ولا حاجة اتضافت.';
  }

  @override
  String get addACourseToThe => 'إضافة مادة للخطة';

  @override
  String get allMatchingCoursesAreAlready =>
      'كل المواد المطابقة موجودة في الخطة، أو أنشئ مادة جديدة';

  @override
  String get coursePlacementInThePlan => 'مكان المادة في الخطة';

  @override
  String add2(Object code) {
    return 'إضافة $code';
  }

  @override
  String get removeFromThePlan => 'إزالة من الخطة';

  @override
  String willBeRemovedFromThe(Object code) {
    return 'ستُزال $code من خطة البرنامج فقط، والمادة نفسها تفضل موجودة في الكتالوج.';
  }

  @override
  String get courseDetails2 => 'بيانات المادة';

  @override
  String get electiveGroup => 'المجموعة الاختيارية';

  @override
  String get thereAreNoGroupsCreate =>
      'لا توجد مجموعات، أنشئ مجموعة من زرار \"المجموعات الاختيارية\"';

  @override
  String get chooseTheGroup => 'اختر المجموعة';

  @override
  String get editProgram => 'تعديل برنامج';

  @override
  String get deleteProgram => 'حذف برنامج';

  @override
  String theProgramAndItsStudy(Object widget) {
    return 'سيتم حذف برنامج $widget وخطته الدراسية ومجموعاته الاختيارية. لا يمكن حذف برنامج فيه طلاب.';
  }

  @override
  String get chooseTheRegulation => 'اختر اللائحة';

  @override
  String get exampleComm => 'مثال: COMM';

  @override
  String get maximumNumberOfMainSemesters => 'أقصى عدد فصول رئيسية للدراسة';

  @override
  String get minimumCreditsPerTermOptional => 'أقل ساعات في الترم (اختياري)';

  @override
  String get leaveEmptyIfTheRegulation => 'سيبه فاضي لو اللائحة لم تحدده';

  @override
  String copy2(Object code) {
    return 'نسخ $code';
  }

  @override
  String get allPlanCoursesWithTheir =>
      'بتتنسخ كل مواد الخطة بأماكنها والمجموعات الاختيارية، وبعد كده تعدّل النسخة براحتك من غير ما تأثر على الأصل.';

  @override
  String get theNewRegulation => 'اللائحة الجديدة';

  @override
  String get newProgramCode => 'كود البرنامج الجديد';

  @override
  String graduation(Object creditsLabel) {
    return 'تخرج: $creditsLabel';
  }

  @override
  String compulsoryInThePlan(Object compulsory) {
    return 'إجباري في الخطة: $compulsory';
  }

  @override
  String electivesAvailable(Object elective) {
    return 'اختياري متاح: $elective';
  }

  @override
  String courses2(Object length) {
    return '$length مادة';
  }

  @override
  String get editProgram2 => 'تعديل البرنامج';

  @override
  String get copyProgram => 'نسخ البرنامج';

  @override
  String get editRegulation => 'تعديل لائحة';

  @override
  String get newRegulation => 'لائحة جديدة';

  @override
  String get deleteRegulation => 'حذف لائحة';

  @override
  String theRegulationWillBeDeleted(Object widget) {
    return 'سيتم حذف لائحة $widget. لا يمكن حذف لائحة لها برامج.';
  }

  @override
  String get exampleR2007 => 'مثال: R2007';

  @override
  String get extraLimitsOptional => 'حدود إضافية (اختيارية)';

  @override
  String get ifEmptyTheNormalLimits =>
      'لو فاضية بتتطبق الحدود العادية. مثال لائحة 2022: 14 ساعة لمعدل أقل من 2.0، و8 ساعات في الصيفي لمعدل أقل من 3.0.';

  @override
  String get maximumForLowGpa => 'الحد الأقصى للمعدل المنخفض';

  @override
  String get summerMaximumForAGpa2 =>
      'الحد الأقصى في الصيفي للمعدل الأقل من العالي';

  @override
  String get resetPassword => 'إعادة تعيين كلمة السر';

  @override
  String aNewPasswordWillBe(Object fullName) {
    return 'سيتم إنشاء كلمة سر جديدة لـ $fullName، ولن تعمل كلمة السر القديمة بعد ذلك.';
  }

  @override
  String get reset => 'إعادة تعيين';

  @override
  String get newPassword => 'كلمة سر جديدة';

  @override
  String get editAccount => 'تعديل حساب';

  @override
  String get itsTheSignInName => 'هو اسم الدخول، حروف إنجليزية وأرقام';

  @override
  String get theCodeIsRequired => 'الكود مطلوب';

  @override
  String get studyProgram => 'البرنامج الدراسي';

  @override
  String get cantBeChangedTheStudent =>
      'لا يمكن تغييره: الطالب لديه درجات أو تسجيلات';

  @override
  String get chooseTheProgram => 'اختر البرنامج';

  @override
  String get noAdvisor => 'بدون مرشد';

  @override
  String get programsTheyCoordinate => 'البرامج اللي بيراجع طلبات طلابها';

  @override
  String get ifNoneIsChosenThey => 'لو متحددش أي برنامج بيشوف كل البرامج.';

  @override
  String get studyStatus => 'الحالة الدراسية';

  @override
  String get phoneNumberOptional => 'رقم الهاتف (اختياري)';

  @override
  String get passwordOptional => 'كلمة السر (اختياري)';

  @override
  String get ifLeftEmptyARandom => 'لو سيبتها فاضية بتتولّد كلمة سر عشوائية';

  @override
  String get staff => 'الموظفين';

  @override
  String notificationsUnread(Object unread) {
    return 'الإشعارات ($unread غير مقروء)';
  }

  @override
  String get notifications => 'الإشعارات';

  @override
  String get markAllAsRead => 'تعليم الكل كمقروء';

  @override
  String get noNotifications => 'لا توجد إشعارات';

  @override
  String get advisorAndCoordinatorDecisionsAnd =>
      'هتظهر هنا قرارات المرشد والكنترول والدرجات الجديدة';

  @override
  String get notSentYet => 'لم يُرسل بعد';

  @override
  String get waitingForTheAcademicAdvisor => 'في انتظار المرشد الأكاديمي';

  @override
  String get waitingForTheProgramCoordinator => 'في انتظار اعتماد الكنترول';

  @override
  String get deleteAnApprovedCourse => 'حذف مادة معتمدة';

  @override
  String isAnApprovedCourseIn(Object title) {
    return '$title مادة معتمدة في تسجيلك. حذفها الآن سيُسجَّل كحذف أو كانسحاب حسب المواعيد الأكاديمية، ولا يمكن التراجع عنه.';
  }

  @override
  String willBeDeletedAndYour(Object title) {
    return 'سيتم حذف $title، وسيعود طلبك إلى مسودة وتحتاج إلى إرساله للمرشد مرة أخرى.';
  }

  @override
  String willBeRemovedFromThe2(Object title) {
    return 'سيتم حذف $title من الطلب وإتاحة مكانها لطالب آخر.';
  }

  @override
  String get sendTheRequestToThe => 'إرسال الطلب للمرشد';

  @override
  String coursesCreditsWillBeSent(Object length, Object totalCredits) {
    return 'سيتم إرسال $length مواد ($totalCredits ساعة) إلى المرشد الأكاديمي للمراجعة.';
  }

  @override
  String get send => 'إرسال';

  @override
  String get theRequestWasSentTo => 'تم إرسال الطلب إلى المرشد الأكاديمي';

  @override
  String get youHaventChosenCoursesYet => 'لم تختر مواد بعد';

  @override
  String get addTheCoursesYouWant =>
      'أضف المواد التي تريد تسجيلها من قائمة المواد المتاحة';

  @override
  String get browseCourses => 'تصفح المواد';

  @override
  String get yourRequestHasntBeenSent =>
      'طلبك لم يُرسل بعد. راجع المواد ثم أرسله للمرشد الأكاديمي.';

  @override
  String get yourRequestWasSentAnd =>
      'تم إرسال طلبك، وهو الآن عند المرشد الأكاديمي للمراجعة.';

  @override
  String get theAcademicAdvisorApprovedYour =>
      'وافق المرشد الأكاديمي على طلبك، وهو في انتظار اعتماد الكنترول.';

  @override
  String get yourRegistrationForThisSemester => 'تم اعتماد تسجيلك لهذا الفصل.';

  @override
  String get yourRequestWasRejectedYou =>
      'تم رفض طلبك. يمكنك تعديل المواد وإرسال طلب جديد.';

  @override
  String get advisorsNote => 'ملاحظة المرشد';

  @override
  String get deleteTheCourse => 'حذف المادة';

  @override
  String get totalCredits => 'إجمالي الساعات';

  @override
  String of4(Object total, Object max) {
    return '$total من $max';
  }

  @override
  String numberOfCourses(Object length) {
    return 'عدد المواد: $length';
  }

  @override
  String get youreAllowedOneExtraCourse =>
      'مسموح لك بمادة إضافية للتخرج بموافقة المرشد';

  @override
  String get sendToTheAdvisor => 'إرسال للمرشد';

  @override
  String get yourRegistrationIsApproved => 'تسجيلك معتمد';

  @override
  String get theRequestHasAlreadyBeen => 'تم إرسال الطلب بالفعل';

  @override
  String get welcome => 'مرحبًا بك';

  @override
  String welcome2(Object name) {
    return 'مرحبًا، $name';
  }

  @override
  String get noGpaYet => 'لا يوجد معدل بعد';

  @override
  String get outOf400 => 'من 4.00';

  @override
  String of5(Object earnedCredits, Object programTotalCredits) {
    return '$earnedCredits من $programTotalCredits';
  }

  @override
  String get academicLevel => 'المستوى الدراسي';

  @override
  String get thereIsNoOpenSemester => 'لا يوجد فصل دراسي مفتوح حاليًا';

  @override
  String get registrationStatus => 'حالة التسجيل';

  @override
  String get youHaventStartedRegistering => 'لم تبدأ التسجيل';

  @override
  String numberOfCoursesCredits(
    Object length,
    Object totalCredits,
    Object registration,
  ) {
    return 'عدد المواد: $length · $totalCredits$registration ساعة';
  }

  @override
  String get registerYourCourses => 'سجّل موادك';

  @override
  String get viewTheRegistrationRequest => 'عرض طلب التسجيل';

  @override
  String registrationOpensIn(Object daysLabel, Object formatDate) {
    return 'يفتح التسجيل بعد $daysLabel ($formatDate)';
  }

  @override
  String get theRegistrationDeadlineHasntBeen => 'لم يُحدد آخر موعد للتسجيل';

  @override
  String theRegistrationPeriodEndedOn(Object formatDate) {
    return 'انتهت فترة التسجيل في $formatDate';
  }

  @override
  String get todayIsTheLastDay2 => 'اليوم آخر موعد للتسجيل والإضافة';

  @override
  String leftUntilTheRegistrationDeadline(Object daysLabel, Object formatDate) {
    return 'متبقي $daysLabel على آخر موعد للتسجيل ($formatDate)';
  }

  @override
  String get home => 'الرئيسية';

  @override
  String get availableCourses => 'المواد المتاحة';

  @override
  String get registrationRequest => 'طلب التسجيل';

  @override
  String get studyPlan => 'الخطة الدراسية';

  @override
  String get myRequest => 'طلبي';

  @override
  String get myPlan => 'خطتي';

  @override
  String of6(Object earnedCredits, Object programCredits) {
    return '$earnedCredits من $programCredits';
  }

  @override
  String get level => 'المستوى';

  @override
  String semester2(Object semesterLabel) {
    return 'فصل $semesterLabel';
  }

  @override
  String sentOn(Object formatDate) {
    return 'أُرسل في $formatDate';
  }

  @override
  String addDeadline3(Object formatDate) {
    return 'آخر موعد للإضافة $formatDate';
  }

  @override
  String courses3(Object length) {
    return '$length مواد';
  }

  @override
  String get aboveTheMaximumAllowed => 'أعلى من الحد الأقصى المسموح';

  @override
  String get anExtraCourseForGraduation2 => 'مادة إضافية للتخرج مسموحة';

  @override
  String get mySections => 'شعبي';

  @override
  String get weeklySchedule => 'الجدول الأسبوعي';

  @override
  String get schedule => 'الجدول';

  @override
  String get noMeetings => 'لا توجد مواعيد';

  @override
  String get noMeetingsHaveBeenSet => 'لم تُحدد مواعيد لشعبك بعد';

  @override
  String get noSections => 'لا توجد شعب';

  @override
  String get youHaventBeenAssignedTo =>
      'لم تُعيَّن على شعب في الفصل الحالي بعد';

  @override
  String approvedStudents(Object confirmedCount) {
    return 'الطلاب المعتمدون: $confirmedCount';
  }

  @override
  String capacity2(Object capacity) {
    return 'السعة: $capacity';
  }

  @override
  String get selectASectionToRecord => 'اختر شعبة لرصد درجات طلابها';

  @override
  String get studentRoster => 'كشف الطلاب';

  @override
  String get thisSectionDoesntExist => 'هذه الشعبة غير موجودة';

  @override
  String get theStudentIsntRegisteredIn => 'الطالب غير مسجل في هذه الشعبة';

  @override
  String get thisGradeCantBeRecorded => 'هذا التقدير غير متاح للرصد';

  @override
  String theGradeOfWasCleared(Object universityCode) {
    return 'تم مسح درجة $universityCode';
  }

  @override
  String recordedFor(Object grade, Object universityCode) {
    return 'تم رصد $grade لـ $universityCode';
  }

  @override
  String registeredStudents(Object length) {
    return 'الطلاب المسجلون ($length)';
  }

  @override
  String ofRecorded(Object graded, Object length) {
    return 'رُصدت $graded من $length';
  }

  @override
  String get noRegisteredStudents => 'لا يوجد طلاب مسجلون';

  @override
  String get studentsAppearHereAfterTheir =>
      'الطلاب بيظهروا هنا بعد اعتماد تسجيلهم في الشعبة';

  @override
  String get noGrade => 'بدون درجة';

  @override
  String get unexpectedError => 'حدث خطأ غير متوقع';

  @override
  String get roleStudent => 'الطالب';

  @override
  String get roleAdvisor => 'المرشد الأكاديمي';

  @override
  String get roleAdmin => 'الكنترول';

  @override
  String get roleSystemManager => 'IT';

  @override
  String get statusUnavailable => 'غير متاحة';

  @override
  String get statusUnderReview => 'قيد المراجعة';

  @override
  String get daySunday => 'الأحد';

  @override
  String get dayMonday => 'الإثنين';

  @override
  String get dayTuesday => 'الثلاثاء';

  @override
  String get dayWednesday => 'الأربعاء';

  @override
  String get dayThursday => 'الخميس';

  @override
  String get dayFriday => 'الجمعة';

  @override
  String get daySaturday => 'السبت';

  @override
  String get phasePreparatory => 'المرحلة الإعدادية';

  @override
  String get phaseBasic => 'المرحلة الأساسية';

  @override
  String get phaseSpecialized => 'مرحلة التخصص';

  @override
  String get yearPreparatory => 'الإعدادي';

  @override
  String get yearFirstSpec => 'أولى تخصص';

  @override
  String get yearSecondSpec => 'ثانية تخصص';

  @override
  String get yearThirdSpec => 'ثالثة تخصص';

  @override
  String get yearFourthSpec => 'رابعة تخصص';

  @override
  String get yearOther => 'مواد أخرى';

  @override
  String get termFirst => 'الترم الأول';

  @override
  String get termSecond => 'الترم الثاني';

  @override
  String get outsideStudyPlan => 'خارج الخطة الدراسية';

  @override
  String get levelOne => 'المستوى الأول';

  @override
  String get levelTwo => 'المستوى الثاني';

  @override
  String get levelThree => 'المستوى الثالث';

  @override
  String get levelFour => 'المستوى الرابع';

  @override
  String get levelFive => 'المستوى الخامس';

  @override
  String get semesterFall => 'فصل الخريف';

  @override
  String get semesterSpring => 'فصل الربيع';

  @override
  String get semesterSummer => 'الفصل الصيفي';

  @override
  String creditsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ساعة',
      many: '$n ساعة',
      few: '$n ساعات',
      two: 'ساعتان',
      one: 'ساعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يومًا',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String seatsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مكانًا',
      many: '$n مكانًا',
      few: '$n أماكن',
      two: 'مكانان',
      one: 'مكان واحد',
    );
    return '$_temp0';
  }

  @override
  String get monthJanuary => 'يناير';

  @override
  String get monthFebruary => 'فبراير';

  @override
  String get monthMarch => 'مارس';

  @override
  String get monthApril => 'أبريل';

  @override
  String get monthMay => 'مايو';

  @override
  String get monthJune => 'يونيو';

  @override
  String get monthJuly => 'يوليو';

  @override
  String get monthAugust => 'أغسطس';

  @override
  String get monthSeptember => 'سبتمبر';

  @override
  String get monthOctober => 'أكتوبر';

  @override
  String get monthNovember => 'نوفمبر';

  @override
  String get monthDecember => 'ديسمبر';

  @override
  String get timeJustNow => 'الآن';

  @override
  String minutesAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'منذ $n دقيقة',
      many: 'منذ $n دقيقة',
      few: 'منذ $n دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'منذ $n ساعة',
      many: 'منذ $n ساعة',
      few: 'منذ $n ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'منذ $n يومًا',
      many: 'منذ $n يومًا',
      few: 'منذ $n أيام',
      two: 'منذ يومين',
      one: 'منذ يوم',
    );
    return '$_temp0';
  }

  @override
  String limitMax(Object count) {
    return 'الحد الأقصى $count ساعة';
  }

  @override
  String limitHigh(Object count, Object gpa) {
    return '$count لمعدل $gpa فأكثر';
  }

  @override
  String limitLow(Object count, Object gpa) {
    return '$count لمعدل أقل من $gpa';
  }

  @override
  String limitSummer(Object count) {
    return '$count صيفًا';
  }

  @override
  String limitSummerLow(Object count, Object low, Object gpa) {
    return '$count صيفًا ($low لمعدل أقل من $gpa)';
  }

  @override
  String get limitJoin => '، و';

  @override
  String get courseKindRegular => 'عادية';

  @override
  String get courseKindProject => 'مشروع تخرج';

  @override
  String get courseKindTraining => 'تدريب';

  @override
  String get courseKindZeroCredit => 'صفر ساعات';

  @override
  String get csvEmpty => 'الملف فارغ';

  @override
  String csvMissingColumns(Object missing) {
    return 'الملف ناقص أعمدة مطلوبة: $missing';
  }

  @override
  String get csvNoRows => 'الملف لا يحتوي على أي صفوف بعد الـ header';

  @override
  String get importUsersTitle => 'استيراد حسابات من ملف';

  @override
  String get importUsersUnit => 'حساب';

  @override
  String get importUsersHelp =>
      'أول صف فيه أسماء الأعمدة: code (الكود) و name (الاسم) مطلوبين، و program (كود البرنامج) و advisor (كود المرشد) و phone و role و password اختيارية. الطالب لازم يكون له program. لو سيبت password بتتولّد لكل حساب كلمة سر عشوائية.';

  @override
  String get importCoursesTitle => 'استيراد مواد من ملف';

  @override
  String get importCoursesUnit => 'مادة';

  @override
  String get importCoursesHelp =>
      'أعمدة مطلوبة: code (الكود) و title (الاسم) و credits (الساعات). اختيارية: lecture و exercise و lab (ساعات المحاضرة والتمارين والمعمل) و kind (regular / project / training / zero_credit) و counts_in_gpa (true / false). المادة الموجودة بنفس الكود بتتحدّث بياناتها.';

  @override
  String get importPlanTitle => 'استيراد خطة برنامج من ملف';

  @override
  String get importPlanUnit => 'مادة';

  @override
  String get importPlanHelp =>
      'أعمدة مطلوبة: program (كود البرنامج) و course (كود المادة، لازم تكون موجودة). اختيارية: year (0 = إعدادي، 1 إلى 4 = سنين التخصص) و term (1 أو 2)، لازم يتحددوا مع بعض. phase (preparatory / basic / specialized) و requirement (compulsory / elective) و group (كود المجموعة الاختيارية، لازم تكون موجودة). لو phase فاضي بيتحدد من السنة، و requirement بيبقى elective لو فيه group.';

  @override
  String get importPrerequisitesTitle => 'استيراد متطلبات سابقة من ملف';

  @override
  String get importPrerequisitesUnit => 'متطلب';

  @override
  String get importPrerequisitesHelp =>
      'أعمدة مطلوبة: course (المادة) و prerequisite (المتطلب السابق ليها). اختياري: min_grade (أقل تقدير للنجاح في المتطلب، الافتراضي D). الداتابيز بترفض أي متطلب دائري.';

  @override
  String get importGradesTitle => 'استيراد درجات الطلاب من ملف';

  @override
  String get importGradesUnit => 'درجة';

  @override
  String get importGradesHelp =>
      'أعمدة مطلوبة: student (الكود الجامعي) و course (كود المادة) و year (السنة الدراسية مثل 2024/2025، أو 2024-2025) و term (fall / spring / summer، أو 1 / 2 / 3) و grade (التقدير مثل A أو B+ أو F). اختياري: percent. المادة لازم تكون في خطة برنامج الطالب، والفصل بيتعمل لو مش موجود. المعدل والساعات بيتحسبوا تلقائيًا من الدرجات.';

  @override
  String get importPlanSheetTitle => 'ورقة خطة اللائحة';

  @override
  String get importPlanSheetUnit => 'صف';

  @override
  String get importPlanSheetHelp =>
      'صف لكل مادة، وأول صف أسماء الأعمدة. مطلوب: code و title و credits. year (0 = إعدادي، 1 إلى 4) و term (1 أو 2) مكان المادة في الخطة. kind (regular / project / training / zero_credit). prerequisites متطلبات المادة مفصولة بـ ; مع تقدير اختياري بعد : مثل ELE 111;EMP 012:C. min_earned_credits الحد الأدنى من الساعات المنجزة لتسجيل المادة (مثل مشروع التخرج). المجموعة الاختيارية صف type = group: code كودها و title اسمها و credits أقل ساعات مطلوبة منها، والمادة تنتمي لمجموعة بعمود group.';

  @override
  String get rejectRegistrationClosed => 'التسجيل مغلق حاليًا';

  @override
  String get rejectStudentNotActive =>
      'حالتك الدراسية لا تسمح بالتسجيل، يرجى مراجعة شئون الطلاب';

  @override
  String get rejectNotInStudyPlan =>
      'هذه المادة ليست ضمن الخطة الدراسية لبرنامجك';

  @override
  String get rejectAlreadyRegistered => 'هذه المادة مسجلة لديك بالفعل';

  @override
  String get rejectPrerequisitesNotMet =>
      'يجب النجاح في المتطلب السابق لهذه المادة بتقدير D على الأقل';

  @override
  String get rejectProjectNotInSummer =>
      'لا يمكن تسجيل مشروع التخرج في الفصل الصيفي';

  @override
  String get rejectCreditLimitExceeded =>
      'إضافة هذه المادة تتجاوز الحد الأقصى للساعات المسموح لك';

  @override
  String get rejectTimeConflict =>
      'موعد هذه المجموعة يتعارض مع مادة أخرى في جدولك';

  @override
  String get rejectSectionFull =>
      'هذه المجموعة مكتملة، يمكنك الانضمام إلى قائمة الانتظار';

  @override
  String get rejectSectionNotFound => 'هذه المجموعة غير موجودة';

  @override
  String get rejectBelowMinCredits =>
      'لا يمكن أن يقل عدد ساعاتك عن الحد الأدنى للفصل';

  @override
  String get rejectWithdrawDeadlinePassed =>
      'انتهى الموعد النهائي للانسحاب من المادة';

  @override
  String get rejectSectionNotFull =>
      'ما زالت هناك أماكن متاحة في هذه المجموعة، يمكنك التسجيل مباشرة';

  @override
  String get rejectNoDraftRequest => 'لا يوجد طلب تسجيل مفتوح لإرساله';

  @override
  String get rejectEmptyRequest => 'لم تختر مواد بعد، أضف مواد أولًا';

  @override
  String get rejectNotAllowed => 'غير مسموح لك بتنفيذ هذه العملية';

  @override
  String get rejectWrongStatus =>
      'تغيرت حالة الطلب، يرجى تحديث الصفحة والمحاولة مرة أخرى';

  @override
  String get rejectNotFound => 'هذه المادة غير موجودة في تسجيلك';

  @override
  String get rejectNotActive => 'هذه المادة لم تعد مسجلة لديك';

  @override
  String get rejectDropped => 'تم حذف المادة';

  @override
  String get rejectWithdrawn => 'تم الانسحاب من المادة';

  @override
  String get rejectSameCourse => 'لا يمكن أن تكون المادة متطلبًا لنفسها';

  @override
  String get rejectAlreadyExists => 'هذه المادة متطلب سابق بالفعل';

  @override
  String get rejectInvalidGrade =>
      'التقدير غير صالح؛ لازم يكون من جدول التقديرات، وللمتطلبات لازم يكون تقدير نجاح';

  @override
  String get rejectCycleDetected =>
      'غير مسموح: هذا المتطلب يسبب حلقة دائرية بين المواد';

  @override
  String get rejectInvalidCode =>
      'الكود الجامعي لازم يكون حروف إنجليزية وأرقام فقط (من 3 إلى 30)';

  @override
  String get rejectInvalidName => 'الاسم مطلوب';

  @override
  String get rejectInvalidRole => 'الدور غير معروف';

  @override
  String get rejectWeakPassword => 'كلمة السر لازم تكون 6 أحرف على الأقل';

  @override
  String get rejectProgramRequired => 'اختر البرنامج الدراسي للطالب';

  @override
  String get rejectProgramNotFound => 'هذا البرنامج الدراسي غير موجود';

  @override
  String get rejectAdvisorNotFound => 'هذا المرشد الأكاديمي غير موجود';

  @override
  String get rejectCodeExists => 'هذا الكود مستخدم بالفعل';

  @override
  String get rejectUserNotFound => 'هذا الحساب غير موجود';

  @override
  String get rejectInvalidStatus => 'الحالة الدراسية غير صالحة';

  @override
  String get rejectNotAStudent => 'هذا الحقل خاص بالطلاب فقط';

  @override
  String get rejectHasRecords =>
      'لا يمكن تغيير برنامج طالب لديه درجات أو تسجيلات';

  @override
  String get rejectEmpty => 'الملف لا يحتوي على أي صفوف';

  @override
  String get rejectTooMany => 'الملف كبير جدًا، الحد الأقصى 3000 صف في المرة';

  @override
  String get rejectInvalidValue => 'إحدى القيم المُدخلة غير صالحة';

  @override
  String get rejectInvalidKind => 'نوع المادة غير صالح';

  @override
  String get rejectInvalidPhase => 'المرحلة غير صالحة';

  @override
  String get rejectInvalidRequirement =>
      'نوع المادة (إجبارية / اختيارية) غير صالح';

  @override
  String get rejectInvalidSlot =>
      'السنة والترم لازم يتحددوا مع بعض أو يتسابوا فاضيين';

  @override
  String get rejectGroupRequired =>
      'المادة الاختيارية لازم تكون في مجموعة اختيارية';

  @override
  String get rejectGroupNotFound => 'هذه المجموعة الاختيارية ليست ضمن البرنامج';

  @override
  String get rejectRegulationNotFound => 'هذه اللائحة غير موجودة';

  @override
  String get rejectHasPrograms =>
      'لا يمكن حذف لائحة لها برامج، احذف برامجها أو انقلها للائحة أخرى';

  @override
  String get rejectHasStudents => 'لا يمكن حذف برنامج فيه طلاب';

  @override
  String get rejectHasCourses =>
      'لا يمكن حذف مجموعة فيها مواد، انقل موادها أولًا';

  @override
  String get rejectHasEnrollments =>
      'لا يمكن إزالة المادة: طلاب البرنامج مسجلينها في الفصل الحالي';

  @override
  String get rejectInUse => 'لا يمكن حذف مادة عليها سكاشن أو درجات';

  @override
  String get rejectInvalidDates =>
      'ترتيب المواعيد غير صحيح: فتح التسجيل ثم بداية الدراسة ثم الإضافة ثم الحذف ثم الانسحاب ثم نهاية الفصل';

  @override
  String get rejectSemesterExists => 'هذا الفصل موجود بالفعل لنفس السنة والترم';

  @override
  String get rejectSectionExists =>
      'رقم الشعبة هذا موجود بالفعل لنفس المادة في هذا الفصل';

  @override
  String get rejectCapacityBelowEnrolled =>
      'السعة أقل من عدد المسجلين حاليًا في الشعبة';

  @override
  String get rejectInstructorNotFound => 'هذا المدرس غير موجود';

  @override
  String get rejectInvalidMeeting =>
      'ميعاد غير صالح: تأكد من اليوم والوقت (النهاية بعد البداية) وإن المواعيد مش متداخلة';

  @override
  String get rejectInstructorConflict =>
      'مواعيد الشعبة بتتعارض مع شعبة أخرى لنفس المدرس';

  @override
  String get rejectRoomConflict => 'القاعة محجوزة في نفس الوقت لشعبة أخرى';

  @override
  String get rejectCourseNotFound => 'هذه المادة غير موجودة في الكتالوج';

  @override
  String get rejectInvalidSemester =>
      'السنة الدراسية أو الترم غير صالح (مثال: 2024/2025 و fall)';

  @override
  String get rejectInvalidPackage => 'هذا الملف ليس نسخة كاملة صالحة من النظام';

  @override
  String get rejectError => 'حدث خطأ غير متوقع في هذا الصف';

  @override
  String get rejectRegulationNotPublished =>
      'لائحة برنامجك لم تُنشر بعد، يرجى مراجعة الـ IT';

  @override
  String get rejectMinCreditsNotMet =>
      'لم تُنجز الحد الأدنى من الساعات اللازم لتسجيل هذه المادة';

  @override
  String get rejectEmptyPlan =>
      'لا يمكن نشر لائحة بدون خطة: أضف مواد لبرنامج واحد على الأقل';

  @override
  String get rejectCourseDiffers =>
      'هذا الكود لمادة موجودة باسم أو ساعات مختلفة؛ استخدم كودًا جديدًا أو عدّل المادة الموجودة أولًا';

  @override
  String get rejectCreditsMismatch =>
      'مجموع ساعات الخطة (الإجباري + الحد الأدنى للمجموعات الاختيارية) لا يساوي ساعات البرنامج';

  @override
  String get rejectNotACoordinator => 'الحساب ده مش معيد';

  @override
  String get rejectStudentNotFound => 'هذا الطالب غير موجود';

  @override
  String get rejectSemesterNotFound => 'هذا الفصل الدراسي غير موجود';

  @override
  String get language => 'اللغة';

  @override
  String get csvListJoin => ' و ';

  @override
  String sectionProblemsSuffix(Object failed) {
    return ' ($failed فيها مشاكل)';
  }

  @override
  String ofMaxSuffix(Object max) {
    return ' من $max';
  }

  @override
  String get transcriptTitle => 'كشف الدرجات';

  @override
  String get transcriptOpen => 'كشف الدرجات';

  @override
  String get transcriptPrint => 'طباعة';

  @override
  String get transcriptSavePdf => 'حفظ PDF';

  @override
  String get transcriptSaved => 'تم حفظ كشف الدرجات';

  @override
  String get transcriptPrintFailed => 'تعذر تجهيز ملف كشف الدرجات';

  @override
  String get transcriptUniversity =>
      'الجامعة الحديثة للتكنولوجيا والمعلومات — كلية الهندسة';

  @override
  String transcriptIssued(Object date) {
    return 'تاريخ الإصدار: $date';
  }

  @override
  String get transcriptDisclaimer =>
      'صادر من نظام تسجيل المواد، ولا يغني عن الشهادة الرسمية المختومة من شئون الطلاب.';

  @override
  String transcriptPage(Object page, Object pages) {
    return 'صفحة $page من $pages';
  }

  @override
  String get transcriptName => 'اسم الطالب';

  @override
  String get transcriptCode => 'الكود الجامعي';

  @override
  String get transcriptProgram => 'البرنامج';

  @override
  String get transcriptRegulation => 'اللائحة';

  @override
  String get transcriptAdmission => 'فصل الالتحاق';

  @override
  String get transcriptStatus => 'الحالة الدراسية';

  @override
  String get transcriptLevel => 'المستوى';

  @override
  String get transcriptGpa => 'المعدل التراكمي';

  @override
  String get transcriptEarned => 'الساعات المجتازة';

  @override
  String transcriptEarnedOf(Object earned, Object total) {
    return '$earned من $total';
  }

  @override
  String get transcriptCourseCode => 'الكود';

  @override
  String get transcriptCourseTitle => 'المادة';

  @override
  String get transcriptCredits => 'الساعات';

  @override
  String get transcriptGrade => 'التقدير';

  @override
  String get transcriptPoints => 'النقاط';

  @override
  String transcriptSemesterGpa(Object gpa) {
    return 'المعدل الفصلي: $gpa';
  }

  @override
  String transcriptCumulativeGpa(Object gpa) {
    return 'المعدل التراكمي: $gpa';
  }

  @override
  String transcriptSemesterCredits(Object earned, Object attempted) {
    return 'الساعات المجتازة: $earned من $attempted';
  }

  @override
  String get transcriptInProgress => 'لم تُرصد';

  @override
  String get transcriptImprovement => 'تحسين';

  @override
  String get transcriptEmpty => 'لا توجد درجات مرصودة بعد';

  @override
  String get regAcademicRules => 'القواعد الأكاديمية';

  @override
  String get regWarningThreshold => 'حد الإنذار الأكاديمي';

  @override
  String get regWarningHelp => 'المعدل الفصلي الأقل منه بيتسجل إنذار';

  @override
  String get regLevelThresholds => 'نسب الساعات المجتازة للمستويات';

  @override
  String regLevelUpTo(Object level) {
    return 'المستوى $level حتى %';
  }

  @override
  String get regLevelsHelp => 'المستوى الخامس هو أي نسبة أعلى من الرابع.';

  @override
  String get regLevelsInvalid => 'النسب لازم تكون تصاعدية بين 1 و 99';

  @override
  String regRulesLabel(Object gpa, Object levels) {
    return 'إنذار تحت $gpa · المستويات $levels%';
  }

  @override
  String get importXlsOld =>
      'ملفات .xls القديمة مش مدعومة. افتح الملف في Excel واحفظه بصيغة Excel Workbook (.xlsx) أو CSV.';

  @override
  String get importXlsxInvalid =>
      'تعذر قراءة ملف Excel. اتأكد إنه مش تالف ومحفوظ بصيغة .xlsx وجرّب تاني.';

  @override
  String get importSheet => 'الورقة';

  @override
  String importSheetRows(String name, int count) {
    return '$name ($count صف)';
  }

  @override
  String get importMatchColumns => 'مطابقة الأعمدة';

  @override
  String get importHideColumns => 'إخفاء مطابقة الأعمدة';

  @override
  String get importMatchHelp =>
      'اختار من ملفك العمود المقابل لكل حقل. الحقول اللي عليها * مطلوبة، والباقي اختياري.';

  @override
  String get importColumnNone => '— مش موجود في الملف —';

  @override
  String importColumnN(int n) {
    return 'عمود $n';
  }

  @override
  String get importFormatsHint =>
      'بيقبل ملف Excel (.xlsx) أو CSV، وأول صف فيه أسماء الأعمدة. لو أسماء الأعمدة مختلفة (زي ملف متصدّر من Oracle) اختارها من «مطابقة الأعمدة».';

  @override
  String get downloadExcelTemplate => 'تحميل نموذج Excel';

  @override
  String get rejectImprovementLimitReached =>
      'استنفدت عدد مرات التحسين المسموح بيها في لائحتك';

  @override
  String get rejectGradeNotInRegulation =>
      'التقدير ده مش موجود في لائحة الطالب';

  @override
  String get rejectRetakeGradeCapped =>
      'الطالب رسب في المادة دي قبل كده، ولائحته بتحدد أقصى تقدير للإعادة';

  @override
  String get regGradingRules => 'قواعد التقديرات';

  @override
  String get regGradeLetters => 'التقديرات المستخدمة في اللائحة';

  @override
  String get regGradeLettersHelp =>
      'الدرجة اللي مش هنا مش هتترصد لطلاب اللائحة دي';

  @override
  String get regGradeLettersInvalid =>
      'لازم تختار F وتقدير نجاح واحد على الأقل';

  @override
  String get regRetakeCap => 'أقصى تقدير للمادة المعادة بعد الرسوب';

  @override
  String get regNoCap => 'من غير حد';

  @override
  String get regMaxImprovements => 'أقصى عدد مرات تحسين خلال الدراسة';

  @override
  String get regMaxImprovementsHelp => 'فاضي = من غير حد';

  @override
  String regGradingLabel(Object cap, Object improvements) {
    return 'إعادة بعد الرسوب: $cap · مرات التحسين: $improvements';
  }

  @override
  String get regUnlimited => 'مفتوح';

  @override
  String get courseMinEarnedCredits => 'أقل ساعات منجزة لتسجيلها (اختياري)';

  @override
  String get courseMinEarnedCreditsHelp => 'زي مشروع التخرج. فاضي = مفيش شرط';

  @override
  String courseSharedWarning(Object programs) {
    return 'المادة دي في خطة: $programs. أي تعديل في بياناتها هيظهر في كل الخطط دي.';
  }

  @override
  String get semGradesButton => 'رصد فصل كامل';

  @override
  String get semGradesTitle => 'رصد درجات فصل كامل';

  @override
  String get semGradesHelp =>
      'اختار الفصل، وحط تقدير قدام كل مادة درسها الطالب فيه. المواد اللي من غير تقدير مش هتتسجل.';

  @override
  String get semGradesOnlyRemaining => 'اللي لسه ما نجحش فيها بس';

  @override
  String get semGradesAllPlan => 'كل الخطة';

  @override
  String get semGradesPlace => 'مكانها في الخطة';

  @override
  String get semGradesSearch => 'دور بكود المادة أو اسمها';

  @override
  String get semGradesNone => 'مفيش مواد بالشروط دي';

  @override
  String semGradesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'هيترصد $count مادة',
      few: 'هيترصد $count مواد',
      two: 'هيترصد مادتين',
      one: 'هتترصد مادة واحدة',
      zero: 'لسه ما اخترتش تقديرات',
    );
    return '$_temp0';
  }

  @override
  String semGradesSaved(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اترصدت $count مادة',
      few: 'اترصدت $count مواد',
      two: 'اترصدت مادتين',
      one: 'اترصدت مادة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get semGradesFailed =>
      'مفيش ولا درجة اتسجلت: صحح المواد اللي باللون الأحمر وجرب تاني';

  @override
  String semGradesExisting(Object grade) {
    return 'مرصود في الفصل ده: $grade';
  }

  @override
  String get semGradesNoGrade => '—';

  @override
  String get roleDescStudent => 'تسجيل المواد ومتابعة طلبك وخطتك ودرجاتك';

  @override
  String get roleDescAdvisor =>
      'مراجعة طلبات طلابك والموافقة عليها أو رفضها، وشعبك ورصد درجاتها';

  @override
  String get roleDescAdmin =>
      'تشغيل الفصل: الاعتماد النهائي للطلبات، والفصول والشعب والدرجات واللوائح';

  @override
  String get roleDescSystemManager => 'الحسابات واللوائح والخطط ونقل البيانات';

  @override
  String get youAreSignedInAs => 'داخل بحساب';

  @override
  String get treeNothingLinked => 'مفيش مواد مرتبطة ببعض في الخطة دي';

  @override
  String get treeTapHint => 'اضغط على أي مادة عشان تشوف سلسلتها';

  @override
  String treeUnlocksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بتفتح $count مادة',
      few: 'بتفتح $count مواد',
      two: 'بتفتح مادتين',
      one: 'بتفتح مادة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get treeSearchHint => 'دوّر على مادة بالكود أو الاسم';

  @override
  String get treeZoomOut => 'تصغير';

  @override
  String get treeZoomIn => 'تكبير';

  @override
  String get treeFit => 'الشجرة كلها في الشاشة';

  @override
  String get treeOnlyLinked => 'المواد المرتبطة بس';

  @override
  String get treeLegendBefore => 'لازم تتنجح قبلها';

  @override
  String get treeLegendAfter => 'بتفتحها';

  @override
  String get treeRequires => 'محتاجة قبلها';

  @override
  String get treeUnlocks => 'بتفتح المواد دي';

  @override
  String get treeDetails => 'التفاصيل';

  @override
  String get treeManage => 'إدارة المتطلبات';

  @override
  String get viewTree => 'شجرة المواد';

  @override
  String get viewGrid => 'جدول الخطة';

  @override
  String get viewList => 'قائمة';

  @override
  String get legendPassed => 'نجحت فيها';

  @override
  String get legendFailed => 'راسب';

  @override
  String get wizStepReview => 'المراجعة والإنشاء';

  @override
  String get wizRegulationHint =>
      'كود اللائحة واسمها ونظام الدراسة فيها وعدد موادها. اللائحة بتتعمل مسودة ومش بتظهر للطلاب لحد ما تنشرها.';

  @override
  String get wizLimitsHint =>
      'أقصى ساعات يسجلها الطالب في الترم حسب معدله. القيم جاهزة بالحدود المعتادة، والحقول الاختيارية الفاضية معناها الحد العادي.';

  @override
  String get wizProgramHint =>
      'أول برنامج في اللائحة، وإجمالي ساعات التخرج بتاعه. تقدر تضيف برامج تانية بعدين.';

  @override
  String get wizReviewHint =>
      'راجع البيانات، وبعدين اعمل فحص. الفحص مبيضيفش حاجة، والإنشاء بيحصل بعد ما الفحص ينجح.';

  @override
  String wizStepOf(int step, int total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get wizBack => 'السابق';

  @override
  String get wizNext => 'التالي';

  @override
  String get wizNoFile => 'لسه مختارتش ملف الخطة';

  @override
  String get wizEdit => 'تعديل';

  @override
  String get studySystem => 'نظام الدراسة';

  @override
  String get studySystemCreditHours => 'الساعات المعتمدة';

  @override
  String get studySystemSemesters => 'فصلي (مواد كل فصل محددة)';

  @override
  String get studySystemAnnual => 'سنوي';

  @override
  String get regulationCourseCount => 'عدد مواد اللائحة';

  @override
  String get regulationCourseCountHelp =>
      'عدد المواد في ورقة الخطة (من غير صفوف المجموعات)، والفحص بيتأكد إنه مطابق';

  @override
  String regulationCoursesN(Object count) {
    return '$count مادة';
  }

  @override
  String planCourseCountLine(Object count, Object expected) {
    return 'عدد المواد في الورقة $count من $expected';
  }

  @override
  String get rejectCourseCountMismatch =>
      'عدد المواد في ورقة الخطة مختلف عن عدد مواد اللائحة';

  @override
  String get rejectInvalidSystem => 'نظام الدراسة غير معروف';

  @override
  String get rejectInvalidCourseCount => 'عدد المواد لازم يكون من 1 لـ 500';

  @override
  String get backToList => 'رجوع للقائمة';

  @override
  String get browseList => 'القائمة';

  @override
  String get treeEditPlacement => 'تعديل مكانها في الخطة';

  @override
  String get planTreeCompulsory => 'إجباري';

  @override
  String planTreeElectiveIn(Object group) {
    return 'اختياري · $group';
  }

  @override
  String get planTreeNoPlace => 'من غير سنة في الخطة';

  @override
  String get sheetReviewTitle => 'مراجعة الورقة';

  @override
  String get sheetReviewClean => 'الورقة سليمة، مفيش أخطاء ولا لبس';

  @override
  String sheetReviewErrors(Object count) {
    return '$count أخطاء لازم تتصلح في الملف قبل ما تكمل';
  }

  @override
  String sheetReviewWarnings(Object count) {
    return '$count ملاحظات راجعها (مش بتمنعك تكمل)';
  }

  @override
  String sheetReviewSummary(Object courses, Object groups, Object credits) {
    return '$courses مادة · $groups مجموعة اختيارية · $credits ساعة تخرج';
  }

  @override
  String sheetReviewTrainings(Object count) {
    return '$count تدريب/مادة صفر ساعات (برا ساعات التخرج)';
  }

  @override
  String sheetReviewRow(Object row) {
    return 'صف $row';
  }

  @override
  String get sheetIssueMissingCode => 'صف من غير كود';

  @override
  String sheetIssueMissingTitle(Object code) {
    return '$code: من غير اسم';
  }

  @override
  String sheetIssueDuplicateCode(Object code, Object first) {
    return '$code متكرر (أول مرة في صف $first)';
  }

  @override
  String sheetIssueDuplicateGroup(Object code) {
    return 'المجموعة $code متكررة';
  }

  @override
  String sheetIssueBadCredits(Object code) {
    return '$code: الساعات مش رقم صحيح';
  }

  @override
  String sheetIssueBadYear(Object code) {
    return '$code: السنة لازم تبقى من 0 (إعدادي) لـ 4';
  }

  @override
  String sheetIssueBadTerm(Object code) {
    return '$code: الترم لازم يبقى 1 أو 2 (أو 3 للصيفي)';
  }

  @override
  String sheetIssueBadPhase(Object code) {
    return '$code: المرحلة لازم تبقى إعدادي أو أساسي أو تخصصي';
  }

  @override
  String sheetIssueUnknownGroup(Object code, Object group) {
    return '$code: المجموعة $group مش متعرّفة في الورقة';
  }

  @override
  String sheetIssueSelfPrerequisite(Object code) {
    return '$code متطلب لنفسه';
  }

  @override
  String sheetIssueCycle(Object chain) {
    return 'متطلبات دائرية: $chain';
  }

  @override
  String sheetIssuePrerequisiteOutside(Object code, Object prerequisite) {
    return '$code: المتطلب $prerequisite مش في الورقة (لازم يكون موجود قبل كده في النظام)';
  }

  @override
  String sheetIssuePrerequisiteNotEarlier(Object code, Object prerequisite) {
    return '$code: متطلبها $prerequisite في نفس الترم أو بعدها في الخطة';
  }

  @override
  String sheetIssueEmptyGroup(Object code) {
    return 'المجموعة $code مفيهاش مواد لسه';
  }

  @override
  String sheetIssueGroupShort(Object code, Object available, Object required) {
    return 'المجموعة الاختيارية $code: مجموع ساعات موادها في الورقة $available بس، والطالب لازم ياخد منها $required. ضيف مواد للمجموعة، أو صحح الحد الأدنى في صف المجموعة (عمود credits).';
  }

  @override
  String sheetIssuePlaceholderCode(Object code) {
    return '$code: الكود شكله مؤقت، اتأكد من الكود الحقيقي';
  }

  @override
  String sheetIssueNoPlace(Object count, Object examples) {
    return '$count مادة إجبارية من غير سنة في الخطة (زي $examples)';
  }

  @override
  String get wizFilledFromSheet => 'اتملى من الورقة، راجعه';

  @override
  String get wizSheetFirstHint =>
      'ابدأ بورقة الخطة (Excel أو CSV). هنراجعها على طول ونملالك منها عدد المواد وساعات التخرج، وبعدها تكمل بيانات اللائحة.';

  @override
  String get newProgramWithAPlan => 'برنامج جديد بخطته';

  @override
  String wizUnderRegulation(Object regulation) {
    return 'تحت لائحة $regulation';
  }

  @override
  String get wizProgramSheetHint =>
      'ارفع ورقة خطة البرنامج ده (Excel أو CSV). هنراجعها على طول ونملالك منها ساعات التخرج، وبعدها تكمل بيانات البرنامج. المواد الموجودة قبل كده بنفس الكود (في برنامج أو لائحة تانية) بتتعاد استخدامها.';

  @override
  String wizProgramUnderHint(Object regulation) {
    return 'البرنامج هيتضاف للائحة $regulation ويمشي على حدود ساعاتها وقواعدها. كل برنامج له خطته وساعات تخرجه.';
  }

  @override
  String get createTheProgram => 'إنشاء البرنامج';

  @override
  String get theProgramWasCreatedWithPlan => 'اتعمل البرنامج بخطته';

  @override
  String get sheetIssueSampleTemplate =>
      'الملف ده هو النموذج (مثال بيوضح شكل الأعمدة)، مش ورقة خطة برنامج. ارفع ورقة خطة البرنامج نفسها، زي الملفات الجاهزة في docs/regulations.';

  @override
  String prerequisitesOfProgram(Object program) {
    return 'متطلبات المادة في برنامج $program. نفس المادة ممكن متطلباتها تختلف في برنامج تاني.';
  }

  @override
  String get studentsNoteOnRequest => 'ملاحظة الطالب';

  @override
  String get notesOnTheRequest => 'ملاحظات على الطلب';

  @override
  String get noNotesOnTheRequest => 'مفيش ملاحظات: الطلب ماشي مع خطة الطالب';

  @override
  String requestNoteOverLimit(Object credits, Object limit) {
    return 'الساعات ($credits) أكتر من الحد المسموح ($limit)';
  }

  @override
  String requestNoteBelowMin(Object credits, Object minimum) {
    return 'الساعات ($credits) أقل من الحد الأدنى ($minimum)';
  }

  @override
  String requestNoteImprovement(Object codes) {
    return 'تحسين لمواد نجح فيها: $codes';
  }

  @override
  String requestNoteRetake(Object codes) {
    return 'إعادة لمواد رسب فيها: $codes';
  }

  @override
  String requestNoteFailedNotRegistered(Object codes) {
    return 'راسب في مواد متاحة الترم ده ومش في الطلب: $codes';
  }

  @override
  String requestNoteSkippedCompulsory(Object codes) {
    return 'مواد إجبارية من ترم أقدم متاحة ومتطلباتها مستوفاة ومش في الطلب: $codes';
  }

  @override
  String requestNoteLowGpa(Object gpa, Object threshold) {
    return 'المعدل ($gpa) أقل من حد الإنذار ($threshold)';
  }

  @override
  String requestNoteWarnings(Object count) {
    return 'عليه إنذارات أكاديمية: $count';
  }

  @override
  String requestNoteMayGraduate(Object credits, Object total) {
    return 'ممكن يتخرج بالطلب ده: $credits من $total ساعة';
  }

  @override
  String get noteToTheAdvisorOptional => 'ملاحظة للمرشد (اختياري)';

  @override
  String get noteToTheAdvisorHint => 'مثلًا: محتاج المادة دي عشان التخرج';

  @override
  String get rejectAdvisorFull => 'المرشد ده وصل لأقصى عدد طلاب في الإشراف';

  @override
  String get rejectCapacityBelowAssigned =>
      'العدد أقل من عدد الطلاب اللي معاه دلوقتي';

  @override
  String get rejectNotAnAdvisor => 'الحساب ده مش مرشد أكاديمي';

  @override
  String get advisingLoad => 'الإشراف الأكاديمي';

  @override
  String get advisingLoadHint =>
      'حدد كل دكتور يشرف على كام طالب. التوزيع التلقائي بيدي الطلاب اللي من غير مرشد للدكاترة اللي ليهم حد وعندهم مكان، والأولوية للي معاه طلاب من نفس البرنامج.';

  @override
  String advisorStudentsOfCapacity(Object students, Object capacity) {
    return '$students من $capacity';
  }

  @override
  String advisorStudentsNoCapacity(Object students) {
    return '$students طالب · من غير حد';
  }

  @override
  String get noAdvisors => 'مفيش مرشدين لسه';

  @override
  String get advisorCapacity => 'أقصى عدد طلاب';

  @override
  String get advisorCapacityHint =>
      'فاضي = من غير حد (ومش بياخد طلاب في التوزيع التلقائي)';

  @override
  String setAdvisorCapacityTitle(Object name) {
    return 'عدد طلاب $name';
  }

  @override
  String get advisorCapacitySaved => 'اتحفظ الحد';

  @override
  String get distributeAdvisees => 'توزيع الطلاب اللي من غير مرشد';

  @override
  String distributionPreview(Object assigned, Object remaining) {
    return 'هيتعين $assigned طالب، وهيفضل $remaining من غير مرشد';
  }

  @override
  String distributionDone(Object assigned) {
    return 'اتعين $assigned طالب لمرشدين';
  }

  @override
  String get distributionNothing =>
      'مفيش طلاب من غير مرشد، أو مفيش مرشد عنده مكان';

  @override
  String studentToAdvisor(Object student, Object advisor) {
    return '$student ← $advisor';
  }

  @override
  String get applyDistribution => 'تطبيق التوزيع';

  @override
  String adviseesOf(Object name) {
    return 'طلاب $name في الإشراف';
  }

  @override
  String get noAdvisees => 'مفيش طلاب مع الدكتور ده لسه';

  @override
  String get addStudents => 'إضافة طلاب';

  @override
  String get removeFromAdvising => 'شيل من إشرافه';

  @override
  String removeAdviseeTitle(Object name) {
    return 'شيل $name من الإشراف؟';
  }

  @override
  String get removeAdviseeMessage =>
      'الطالب هيبقى من غير مرشد لحد ما تعيّنه لدكتور تاني، ومش هيقدر يبعت طلب تسجيل يتراجع.';

  @override
  String get remove => 'شيل';

  @override
  String adviseeRemoved(Object code) {
    return '$code بقى من غير مرشد';
  }

  @override
  String pickStudents(Object name) {
    return 'اختيار طلاب لـ $name';
  }

  @override
  String get onlyWithoutAdvisor => 'اللي من غير مرشد بس';

  @override
  String get withoutAdvisor => 'من غير مرشد';

  @override
  String get pasteCodes => 'لصق أكواد';

  @override
  String get pasteCodesHint =>
      'الصق عمود الأكواد من Excel: كود في كل سطر، أو مفصولة بفاصلة أو مسافة';

  @override
  String get selectPastedCodes => 'تحديد الأكواد دي';

  @override
  String pastedCodesSelected(Object count) {
    return 'اتحدد $count كود';
  }

  @override
  String addSelectedCount(Object count) {
    return 'إضافة ($count)';
  }

  @override
  String assignPreview(Object assigned, Object moved, Object already) {
    return 'هيتعين $assigned طالب جديد (منهم $moved كانوا مع دكتور تاني)، و$already معاه بالفعل.';
  }

  @override
  String assignLoadAfter(Object load, Object capacity) {
    return 'عدد طلابه بعدها: $load من $capacity';
  }

  @override
  String assignDone(Object count) {
    return 'اتعين $count طالب للدكتور';
  }

  @override
  String assignUnknownCodes(Object codes) {
    return 'أكواد مش موجودة: $codes';
  }

  @override
  String assignNotStudents(Object codes) {
    return 'أكواد مش لطلاب: $codes';
  }

  @override
  String assignAdvisorFull(Object load, Object capacity) {
    return 'عدد طلابه هيبقى $load وحده $capacity. زوّد الحد أو قلّل الطلاب.';
  }

  @override
  String get assignNothingNew => 'كل الطلاب دول معاه بالفعل';

  @override
  String get assignAction => 'تعيين';

  @override
  String get editCapacity => 'تعديل الحد';

  @override
  String get roleAssistant => 'المعيد';

  @override
  String get roleDescAssistant =>
      'مراجعة طلبات التسجيل قبل المرشد: تبعتها له أو ترجّعها للطالب بملاحظاتك';

  @override
  String get waitingForTheAssistant => 'عند المعيد';

  @override
  String get yourRequestIsWithTheAssistant =>
      'طلبك عند المعيد بيراجعه، وبعدها هيروح للمرشد الأكاديمي.';

  @override
  String get returnedByTheAssistant =>
      'المعيد رجّعلك الطلب. عدّل اللي قالك عليه وابعته تاني.';

  @override
  String get assistantsNote => 'ملاحظة المعيد';

  @override
  String get sentToTheAdvisorByYou => 'بعته للمرشد';

  @override
  String get returnedToTheStudent => 'رجّعته للطالب';

  @override
  String get assistantsDecision => 'قرار المعيد';

  @override
  String get assistantNoteField => 'ملاحظة';

  @override
  String get assistantNoteHelper =>
      'اختيارية لو بعته للمرشد (بتظهر له)، ومطلوبة لو رجّعته للطالب';

  @override
  String get forwardToAdvisor => 'ابعته للمرشد';

  @override
  String get returnToStudent => 'رجّعه للطالب';

  @override
  String forwardConfirm(Object name) {
    return 'طلب $name هيروح للمرشد الأكاديمي بتاعه.';
  }

  @override
  String returnConfirm(Object name) {
    return '$name هيشوف ملاحظتك ويعدّل طلبه ويبعته تاني.';
  }

  @override
  String get forwardedToAdvisor => 'اتبعت الطلب للمرشد';

  @override
  String get returnedWithYourNote => 'اترجع الطلب للطالب بملاحظتك';

  @override
  String get writeWhatToFix => 'اكتب للطالب يعدّل إيه';

  @override
  String get assistantToReview => 'المعيد اللي هيراجع طلبك';

  @override
  String get chooseAnAssistant => 'اختار معيد';

  @override
  String get sendToTheAssistant => 'إرسال للمعيد';

  @override
  String requestNoteAssistant(Object name, Object text) {
    return 'ملاحظة المعيد ($name): $text';
  }

  @override
  String get rejectAssistantRequired => 'لازم تختار معيد يراجع طلبك';

  @override
  String get rejectAssistantNotFound => 'المعيد ده مش متاح لبرنامجك';

  @override
  String get rejectNoteRequired => 'اكتب ملاحظة للطالب';

  @override
  String get sectionsListView => 'قائمة';

  @override
  String get weeklyTimetable => 'الجدول الأسبوعي';

  @override
  String get chooseProgramForTimetable =>
      'اختار برنامج عشان تشوف جدول محاضراته وسكاشنه';

  @override
  String get timetableEmpty => 'مفيش شعب لمواد البرنامج ده في الفصل ده';

  @override
  String get allYears => 'كل السنين';

  @override
  String get allTerms => 'الترمين';

  @override
  String timetableConflicts(Object count) {
    return 'فيه $count تعارض بين مواد نفس السنة والترم (متعلّم باللون الأحمر)';
  }

  @override
  String conflictWith(Object codes) {
    return 'متعارضة مع $codes';
  }

  @override
  String get timetableEditHint =>
      'اضغط على أي ميعاد عشان تغيّر مادته أو يومه أو وقته أو قاعته';

  @override
  String sectionsWithoutMeetings(Object codes) {
    return 'شعب من غير مواعيد: $codes';
  }

  @override
  String get noDay => 'مفيش مواعيد اليوم ده';

  @override
  String get deleteAccount => 'حذف الحساب';

  @override
  String deleteAccountTitle(Object name) {
    return '⚠️ حذف حساب $name';
  }

  @override
  String get deleteAccountWarning =>
      'الحذف نهائي ومفيش رجوع فيه. الحساب هيتقفل وبياناته دي هتتمسح:';

  @override
  String deleteImpactGrades(Object count) {
    return '$count درجة في الكشف';
  }

  @override
  String deleteImpactEnrollments(Object count) {
    return '$count مادة محجوزة في الترم الحالي (أماكنها هترجع للشعب)';
  }

  @override
  String deleteImpactRequests(Object count) {
    return '$count طلب تسجيل';
  }

  @override
  String deleteImpactWarnings(Object count) {
    return '$count إنذار أكاديمي';
  }

  @override
  String deleteImpactAdvisees(Object count) {
    return '$count طالب في إشرافه هيبقوا من غير مرشد';
  }

  @override
  String deleteImpactSections(Object count) {
    return '$count شعبة بيدرّسها هتبقى من غير مدرس';
  }

  @override
  String deleteImpactPendingReview(Object count) {
    return '$count طلب مستني مراجعته هيروح للمرشد على طول';
  }

  @override
  String deleteImpactReviewed(Object count) {
    return '$count طلب راجعه هيفضل من غير اسمه';
  }

  @override
  String get deleteImpactNothing =>
      'مفيش بيانات مرتبطة بالحساب غير بياناته الأساسية.';

  @override
  String typeCodeToConfirm(Object code) {
    return 'للتأكيد اكتب كود الحساب: $code';
  }

  @override
  String get deleteForever => 'احذف نهائيًا';

  @override
  String accountDeleted(Object name) {
    return 'اتمسح حساب $name';
  }

  @override
  String get showSavedPassword => 'عرض كلمة السر';

  @override
  String showSavedPasswordConfirm(Object name) {
    return 'هتظهر كلمة سر $name المحفوظة. العرض بيتسجل باسمك، فاعرضها بس لو صاحب الحساب نسيها وطلبها بنفسه.';
  }

  @override
  String get savedPassword => 'كلمة السر المحفوظة';

  @override
  String get savedPasswordNote =>
      'سلّمها لصاحب الحساب بس، واطلب منه يغيرها من زرار حسابه.';

  @override
  String get changePassword => 'تغيير كلمة السر';

  @override
  String get currentPassword => 'كلمة السر الحالية';

  @override
  String get newPasswordField => 'كلمة السر الجديدة';

  @override
  String get confirmNewPassword => 'أكّد كلمة السر الجديدة';

  @override
  String get passwordMinLength => '6 حروف أو أرقام على الأقل';

  @override
  String get passwordsDontMatch => 'كلمتين السر مش زي بعض';

  @override
  String get passwordChanged => 'اتغيرت كلمة السر';

  @override
  String get changePasswordNote => 'لو نسيتها بعد كده، الـ IT يقدر يقولهالك.';

  @override
  String get rejectCannotDeleteSelf => 'مينفعش تحذف حسابك انت';

  @override
  String get rejectLastSystemManager => 'ده آخر حساب IT، ومينفعش يتحذف';

  @override
  String get rejectConfirmMismatch => 'الكود اللي اتكتب مش هو كود الحساب';

  @override
  String get rejectWrongPassword => 'كلمة السر الحالية غلط';

  @override
  String get rejectSamePassword => 'كلمة السر الجديدة هي نفس القديمة';

  @override
  String get rejectNoCopy =>
      'مفيش نسخة محفوظة لكلمة سر الحساب ده (اتعمل قبل التحديث ده). اعمل إعادة تعيين.';

  @override
  String get rejectAmbiguousCourse =>
      'الاسم ده بيطابق أكتر من مادة: اكتب كود المادة أو حدد البرنامج';

  @override
  String get rejectInvalidDay => 'اليوم مش مفهوم (اكتب Sunday أو الأحد مثلًا)';

  @override
  String get rejectInvalidTime =>
      'الوقت مش صالح: اكتب البداية والنهاية زي 09:00 و 10:30، والنهاية بعد البداية';

  @override
  String get rejectGroupMissing => 'اكتب المجموعة أو رقم الشعبة';

  @override
  String get noteCourseGuessed =>
      'اسم المادة مش مطابق بالظبط، واتعرف بالأقرب: راجعه';

  @override
  String get noteGroupConflict => 'المجموعة دي عندها مادتين في نفس الوقت';

  @override
  String get noteSkippedUnknown => 'المادة مش موجودة في النظام، والصف اتخطى';

  @override
  String get importTimetableTitle => 'رفع جدول المحاضرات والسكاشن';

  @override
  String get importTimetableUnit => 'ميعاد';

  @override
  String get importTimetableHelp =>
      'صف لكل ميعاد: المجموعة، المادة (الكود أو الاسم)، النوع (محاضرة / سكشن / معمل)، اليوم، البداية، النهاية، القاعة، والمحاضر. كل مجموعة بتبقى شعبة للمادة في الفصل المختار، ومواعيد الشعبة بتتبدل باللي في الملف. المحاضرة المشتركة بين مجموعتين (نفس المادة والقاعة والوقت) مش تعارض.';

  @override
  String get importTimetableButton => 'رفع جدول (Excel)';

  @override
  String importTimetableSemester(Object semester) {
    return 'هيتضاف على: $semester';
  }

  @override
  String get skipUnknownCourses =>
      'تخطي المواد اللي مش موجودة في النظام (لبرامج لسه خطتها مترفعتش)';

  @override
  String get importNotesTitle => 'ملاحظات (مش بتمنع الاستيراد):';

  @override
  String get importNewSections => 'شعب جديدة';

  @override
  String get importUpdatedSections => 'شعب اتحدثت';

  @override
  String get importMeetings => 'مواعيد';

  @override
  String get importSkippedRows => 'صفوف اتخطت';

  @override
  String conflictsWithCourses(Object codes) {
    return 'بتتعارض مع مواعيد $codes اللي في طلبك';
  }

  @override
  String get noConflictWithRequest => 'مفيش تعارض مع مواعيد طلبك';

  @override
  String sectionGroup(Object group) {
    return 'المجموعة $group';
  }

  @override
  String importSkipRowsAndCheck(Object count) {
    return 'تخطي الـ $count صف دول (مواد مش في النظام) وافحص تاني';
  }

  @override
  String timetablePeriod(Object n) {
    return 'الفترة $n';
  }

  @override
  String get timetableByGroup => 'حسب المجموعة';

  @override
  String get timetableByProgram => 'حسب البرنامج';

  @override
  String get timetableGroupLabel => 'المجموعة';

  @override
  String get timetableNoGroups =>
      'مفيش جداول مجموعات في الفصل ده لسه. ارفع جدول الكلية من زرار \"رفع جدول (Excel)\"';

  @override
  String timetableGroupConflicts(Object count) {
    return 'فيه $count ميعاد متداخل بين مواد المجموعة دي (متعلّم باللون الأحمر)';
  }

  @override
  String get editMeetingTitle => 'تعديل الميعاد';

  @override
  String get meetingCourseLabel => 'المادة';

  @override
  String get meetingChangeCourseHint =>
      'لو غيّرت المادة، الميعاد بيتنقل لشعبتها في نفس المجموعة (ولو مفيش بتتعمل)';

  @override
  String get meetingStaffLabel => 'المحاضر';

  @override
  String get meetingWarningsTitle => 'تحذيرات قبل الحفظ';

  @override
  String get saveAnyway => 'احفظ برضه';

  @override
  String get meetingHasWarnings =>
      'فيه تحذيرات فوق. راجعها واضغط \"احفظ برضه\" لو متأكد';

  @override
  String warnGroupConflict(Object codes) {
    return 'متداخل مع $codes في نفس المجموعة';
  }

  @override
  String warnStaffBusy(Object codes) {
    return 'المحاضر عنده ميعاد تاني في نفس الوقت ($codes)';
  }

  @override
  String warnStudentsClash(Object count, Object codes) {
    return '$count طالب مسجلين في الشعبة دي عندهم $codes في الوقت الجديد';
  }

  @override
  String warnSourceHasStudents(Object count) {
    return 'فيه $count طالب مسجلين في شعبة المادة القديمة، والميعاد ده هيتشال منها';
  }

  @override
  String takenBy(Object codes) {
    return 'واخدها: $codes';
  }

  @override
  String get rejectMeetingOverlap => 'الشعبة دي ليها ميعاد تاني في نفس الوقت';

  @override
  String get editWholeSection => 'تعديل الشعبة كلها';

  @override
  String get yourRequestHasntBeenSentToAssistant =>
      'طلبك لم يُرسل بعد. راجع المواد واختار المعيد وأرسله له؛ المعيد بيراجعه الأول وبعدين بيبعته لمرشدك.';

  @override
  String get courseEquivalentsButton => 'معادلة المواد';

  @override
  String get courseEquivalentsTitle => 'معادلة المواد بين اللوائح';

  @override
  String get courseEquivalentsHelp =>
      'المادة التابعة بتحضر مع شعب المادة الأصل في الجدول: نفس المجموعة والمواعيد والقاعات والدكاترة، وبتتحدث لوحدها مع أي تعديل أو رفع جدول. الطالب بيسجل في مادته هو ودرجته بتتحسب لها.';

  @override
  String get linkedCoursesTitle => 'المواد المربوطة';

  @override
  String get noCourseEquivalents => 'مفيش مواد مربوطة لسه';

  @override
  String get equivalenceSuggestionsTitle =>
      'اقتراحات بالاسم (راجع كل اقتراح قبل الربط)';

  @override
  String get noEquivalenceSuggestions => 'مفيش اقتراحات';

  @override
  String get taughtWithLabel => 'بتحضر مع';

  @override
  String get linkCoursesAction => 'ربط';

  @override
  String get unlinkCoursesAction => 'فك الربط';

  @override
  String get linkCoursesManually => 'ربط مادتين بإيدك';

  @override
  String get chooseLinkedCourse => 'اختار المادة اللي هتحضر (اللائحة القديمة)';

  @override
  String get chooseHostCourse => 'اختار المادة اللي ليها الشعب في الجدول';

  @override
  String linkedSectionsCount(Object count) {
    return '$count شعبة مربوطة';
  }

  @override
  String matchScore(Object score) {
    return 'تشابه $score%';
  }

  @override
  String get rejectChained =>
      'مينفعش: المادة الأصل تابعة لمادة تانية، أو المادة دي أصل لمواد تانية';

  @override
  String get rejectLinkedSection =>
      'الشعبة دي مربوطة بشعبة مادة تانية (معادلة المواد) ومواعيدها بتمشي وراها. عدّل الشعبة الأصل.';

  @override
  String alsoTaughtTo(Object codes) {
    return 'ومعاها: $codes';
  }

  @override
  String taughtWithCode(Object code) {
    return 'بتحضر مع $code';
  }

  @override
  String get accountActions => 'خيارات الحساب';

  @override
  String get department => 'القسم';

  @override
  String get noDepartment => 'من غير قسم';

  @override
  String get manageDepartments => 'إدارة الأقسام';

  @override
  String get departmentsTitle => 'الأقسام (التخصص الرئيسي)';

  @override
  String get departmentsHelp =>
      'القسم بيضم البرامج (التخصصات الفرعية)، والشعب والجدول بيتعرضوا قسم ← برنامج. قسم البرنامج بيتحدد من فورم البرنامج.';

  @override
  String get newDepartment => 'قسم جديد';

  @override
  String get editDepartment => 'تعديل قسم';

  @override
  String get departmentCode => 'كود القسم';

  @override
  String get departmentCodeHelp => 'مثال: ELEC';

  @override
  String get departmentNameAr => 'اسم القسم';

  @override
  String get departmentNameEn => 'الاسم بالإنجليزي';

  @override
  String get deleteDepartment => 'حذف القسم';

  @override
  String deleteDepartmentMessage(Object name) {
    return 'هيتمسح قسم $name، وبرامجه هتفضل زي ما هي من غير قسم.';
  }

  @override
  String get noDepartments => 'مفيش أقسام لسه';

  @override
  String departmentProgramsCount(Object count) {
    return '$count برنامج';
  }

  @override
  String get rejectDepartmentNotFound => 'القسم مش موجود';

  @override
  String get allDepartments => 'كل الأقسام';

  @override
  String get sectionsActions => 'إجراءات الشعب';

  @override
  String get sectionsScopeLabel => 'العرض';

  @override
  String get chooseSectionsScope => 'اختار القسم والبرنامج';

  @override
  String planYearTermHeading(Object year, Object term) {
    return '$year · $term';
  }

  @override
  String get notPlacedInPlan => 'من غير سنة في الخطة';

  @override
  String get noSectionsForProgram =>
      'مفيش شعب لمواد البرنامج ده في الاختيار ده';

  @override
  String sharedLectureGroups(Object groups) {
    return 'محاضرة مشتركة، والتعديل هيتطبق على المجموعات كلها: $groups';
  }

  @override
  String get exportApprovedRegistrations => 'تصدير التسجيل المعتمد';

  @override
  String get exportApprovedRegistrationsHelp =>
      'التسجيل المعتمد نهائيًا في الفصل الحالي، صف لكل مادة، لسيرفر الجامعة';

  @override
  String get exportAsExcel => 'ملف Excel (.xlsx)';

  @override
  String get exportAsCsv => 'ملف CSV';

  @override
  String get noApprovedRegistrationsToExport =>
      'مفيش تسجيل معتمد نهائيًا في الفصل الحالي لسه';

  @override
  String registrationsExported(Object students, Object courses) {
    return 'اتصدّر تسجيل $students طالب ($courses مادة)';
  }
}
