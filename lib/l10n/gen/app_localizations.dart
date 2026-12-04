import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @courseRegistration.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل المواد'**
  String get courseRegistration;

  /// No description provided for @supabaseSettingsAreMissingRun.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات Supabase ناقصة.\nشغّل التطبيق بـ: flutter run --dart-define-from-file=dev.json'**
  String get supabaseSettingsAreMissingRun;

  /// No description provided for @nameIsRequired.
  ///
  /// In ar, this message translates to:
  /// **'الاسم مطلوب'**
  String get nameIsRequired;

  /// No description provided for @more.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get more;

  /// No description provided for @available.
  ///
  /// In ar, this message translates to:
  /// **'متاحة'**
  String get available;

  /// No description provided for @selected.
  ///
  /// In ar, this message translates to:
  /// **'مختارة'**
  String get selected;

  /// No description provided for @approved.
  ///
  /// In ar, this message translates to:
  /// **'معتمدة'**
  String get approved;

  /// No description provided for @locked.
  ///
  /// In ar, this message translates to:
  /// **'مقفولة'**
  String get locked;

  /// No description provided for @rejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get rejected;

  /// No description provided for @lecture.
  ///
  /// In ar, this message translates to:
  /// **'محاضرة'**
  String get lecture;

  /// No description provided for @tutorial.
  ///
  /// In ar, this message translates to:
  /// **'تمارين'**
  String get tutorial;

  /// No description provided for @lab.
  ///
  /// In ar, this message translates to:
  /// **'معمل'**
  String get lab;

  /// No description provided for @noSpecificTerm.
  ///
  /// In ar, this message translates to:
  /// **'بدون ترم محدد'**
  String get noSpecificTerm;

  /// No description provided for @couldntLoadTheData.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل البيانات'**
  String get couldntLoadTheData;

  /// No description provided for @checkYourInternetConnectionAnd.
  ///
  /// In ar, this message translates to:
  /// **'تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى'**
  String get checkYourInternetConnectionAnd;

  /// No description provided for @tryAgain.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get tryAgain;

  /// No description provided for @thisItemNoLongerExists.
  ///
  /// In ar, this message translates to:
  /// **'لم يعد هذا العنصر موجودًا، حدّث الصفحة'**
  String get thisItemNoLongerExists;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @confirmDeletion.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحذف'**
  String get confirmDeletion;

  /// No description provided for @areYouSure.
  ///
  /// In ar, this message translates to:
  /// **'هل أنت متأكد؟'**
  String get areYouSure;

  /// No description provided for @couldntReachTheServerPlease.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالخادم، حاول مرة أخرى'**
  String get couldntReachTheServerPlease;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @required.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب'**
  String get required;

  /// No description provided for @wholeNumbersOnly.
  ///
  /// In ar, this message translates to:
  /// **'رقم صحيح فقط'**
  String get wholeNumbersOnly;

  /// No description provided for @pickFromTheCalendar.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من التقويم'**
  String get pickFromTheCalendar;

  /// No description provided for @dateFormat20261010.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ بصيغة 2026-10-10'**
  String get dateFormat20261010;

  /// No description provided for @current.
  ///
  /// In ar, this message translates to:
  /// **' (الحالي)'**
  String get current;

  /// No description provided for @noCourses.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواد'**
  String get noCourses;

  /// No description provided for @noCoursesHaveBeenAdded.
  ///
  /// In ar, this message translates to:
  /// **'لم تُضف مواد إلى النظام بعد'**
  String get noCoursesHaveBeenAdded;

  /// No description provided for @coursePrerequisites.
  ///
  /// In ar, this message translates to:
  /// **'متطلبات المادة'**
  String get coursePrerequisites;

  /// No description provided for @thisCourseDoesntExist.
  ///
  /// In ar, this message translates to:
  /// **'هذه المادة غير موجودة'**
  String get thisCourseDoesntExist;

  /// No description provided for @searchByCourseCodeOr.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بكود المادة أو اسمها'**
  String get searchByCourseCodeOr;

  /// No description provided for @newCourse.
  ///
  /// In ar, this message translates to:
  /// **'مادة جديدة'**
  String get newCourse;

  /// No description provided for @noResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get noResults;

  /// No description provided for @tryADifferentSearch.
  ///
  /// In ar, this message translates to:
  /// **'جرّب كلمة بحث أخرى'**
  String get tryADifferentSearch;

  /// No description provided for @noPrerequisites.
  ///
  /// In ar, this message translates to:
  /// **'بدون متطلبات'**
  String get noPrerequisites;

  /// No description provided for @prerequisites.
  ///
  /// In ar, this message translates to:
  /// **'المتطلبات: {length}'**
  String prerequisites(Object length);

  /// No description provided for @selectACourseToManage.
  ///
  /// In ar, this message translates to:
  /// **'اختر مادة لإدارة متطلباتها'**
  String get selectACourseToManage;

  /// No description provided for @prerequisites2.
  ///
  /// In ar, this message translates to:
  /// **'المتطلبات السابقة'**
  String get prerequisites2;

  /// No description provided for @prereqs.
  ///
  /// In ar, this message translates to:
  /// **'المتطلبات'**
  String get prereqs;

  /// No description provided for @studentGrades.
  ///
  /// In ar, this message translates to:
  /// **'درجات الطلاب'**
  String get studentGrades;

  /// No description provided for @grades.
  ///
  /// In ar, this message translates to:
  /// **'الدرجات'**
  String get grades;

  /// No description provided for @accounts.
  ///
  /// In ar, this message translates to:
  /// **'الحسابات'**
  String get accounts;

  /// No description provided for @regulationsAndPlans.
  ///
  /// In ar, this message translates to:
  /// **'اللوائح والخطط'**
  String get regulationsAndPlans;

  /// No description provided for @regulations.
  ///
  /// In ar, this message translates to:
  /// **'اللوائح'**
  String get regulations;

  /// No description provided for @dataTransfer.
  ///
  /// In ar, this message translates to:
  /// **'نقل البيانات'**
  String get dataTransfer;

  /// No description provided for @data.
  ///
  /// In ar, this message translates to:
  /// **'البيانات'**
  String get data;

  /// No description provided for @coursesAndPrerequisites.
  ///
  /// In ar, this message translates to:
  /// **'المواد والمتطلبات'**
  String get coursesAndPrerequisites;

  /// No description provided for @courses.
  ///
  /// In ar, this message translates to:
  /// **'المواد'**
  String get courses;

  /// No description provided for @overview.
  ///
  /// In ar, this message translates to:
  /// **'نظرة عامة'**
  String get overview;

  /// No description provided for @approvalRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الاعتماد'**
  String get approvalRequests;

  /// No description provided for @approvals.
  ///
  /// In ar, this message translates to:
  /// **'الاعتماد'**
  String get approvals;

  /// No description provided for @academicSemesters.
  ///
  /// In ar, this message translates to:
  /// **'الفصول الدراسية'**
  String get academicSemesters;

  /// No description provided for @semesters.
  ///
  /// In ar, this message translates to:
  /// **'الفصول'**
  String get semesters;

  /// No description provided for @sections.
  ///
  /// In ar, this message translates to:
  /// **'الشعب'**
  String get sections;

  /// No description provided for @academicWarnings.
  ///
  /// In ar, this message translates to:
  /// **'الإنذارات الأكاديمية'**
  String get academicWarnings;

  /// No description provided for @warnings.
  ///
  /// In ar, this message translates to:
  /// **'الإنذارات'**
  String get warnings;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @noStudents.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلاب'**
  String get noStudents;

  /// No description provided for @noStudentAccountsHaveBeen.
  ///
  /// In ar, this message translates to:
  /// **'لم تُضف حسابات طلاب إلى النظام بعد'**
  String get noStudentAccountsHaveBeen;

  /// No description provided for @searchByUniversityCodeOr.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالكود الجامعي أو الاسم'**
  String get searchByUniversityCodeOr;

  /// No description provided for @ofCredits.
  ///
  /// In ar, this message translates to:
  /// **'{earnedCredits} من {totalCredits} ساعة'**
  String ofCredits(Object earnedCredits, Object totalCredits);

  /// No description provided for @gpa.
  ///
  /// In ar, this message translates to:
  /// **'المعدل'**
  String get gpa;

  /// No description provided for @semester.
  ///
  /// In ar, this message translates to:
  /// **'الفصل الدراسي'**
  String get semester;

  /// No description provided for @newSection.
  ///
  /// In ar, this message translates to:
  /// **'شعبة جديدة'**
  String get newSection;

  /// No description provided for @newSemester.
  ///
  /// In ar, this message translates to:
  /// **'فصل جديد'**
  String get newSemester;

  /// No description provided for @noSemesters.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فصول دراسية'**
  String get noSemesters;

  /// No description provided for @addASemesterAndMark.
  ///
  /// In ar, this message translates to:
  /// **'أضف فصلًا وحدّده كفصل حالي لبدء التسجيل'**
  String get addASemesterAndMark;

  /// No description provided for @current2.
  ///
  /// In ar, this message translates to:
  /// **'الحالي'**
  String get current2;

  /// No description provided for @registrationOpens.
  ///
  /// In ar, this message translates to:
  /// **'فتح التسجيل: {formatDate}'**
  String registrationOpens(Object formatDate);

  /// No description provided for @classesStart.
  ///
  /// In ar, this message translates to:
  /// **'بداية الدراسة: {formatDate}'**
  String classesStart(Object formatDate);

  /// No description provided for @addDeadline.
  ///
  /// In ar, this message translates to:
  /// **'آخر موعد للإضافة: {formatDate}'**
  String addDeadline(Object formatDate);

  /// No description provided for @dropDeadline.
  ///
  /// In ar, this message translates to:
  /// **'آخر موعد للحذف: {formatDate}'**
  String dropDeadline(Object formatDate);

  /// No description provided for @withdrawDeadline.
  ///
  /// In ar, this message translates to:
  /// **'آخر موعد للانسحاب: {formatDate}'**
  String withdrawDeadline(Object formatDate);

  /// No description provided for @semesterEnds.
  ///
  /// In ar, this message translates to:
  /// **'نهاية الفصل: {formatDate}'**
  String semesterEnds(Object formatDate);

  /// No description provided for @thisGradeNoLongerExists.
  ///
  /// In ar, this message translates to:
  /// **'هذه الدرجة لم تعد موجودة، تم تحديث الجدول'**
  String get thisGradeNoLongerExists;

  /// No description provided for @deleteGrade.
  ///
  /// In ar, this message translates to:
  /// **'حذف درجة'**
  String get deleteGrade;

  /// No description provided for @theGradeInWillBe.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف درجة {code} في {label}، وسيُعاد حساب معدل الطالب وساعاته.'**
  String theGradeInWillBe(Object code, Object label);

  /// No description provided for @deletedTheGrade.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف درجة {code}'**
  String deletedTheGrade(Object code);

  /// No description provided for @recordedIn.
  ///
  /// In ar, this message translates to:
  /// **'تم رصد {grade} في {code}'**
  String recordedIn(Object grade, Object code);

  /// No description provided for @studentGrades2.
  ///
  /// In ar, this message translates to:
  /// **'درجات الطالب'**
  String get studentGrades2;

  /// No description provided for @thisStudentHasNoStudy.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خطة دراسية لهذا الطالب'**
  String get thisStudentHasNoStudy;

  /// No description provided for @addAPrerequisiteFor.
  ///
  /// In ar, this message translates to:
  /// **'إضافة متطلب سابق لـ {code}'**
  String addAPrerequisiteFor(Object code);

  /// No description provided for @grade.
  ///
  /// In ar, this message translates to:
  /// **'التقدير'**
  String get grade;

  /// No description provided for @theGradeIsTheMinimum.
  ///
  /// In ar, this message translates to:
  /// **'التقدير هو أقل تقدير مطلوب في المتطلب'**
  String get theGradeIsTheMinimum;

  /// No description provided for @alreadyAPrerequisite.
  ///
  /// In ar, this message translates to:
  /// **'متطلب سابق بالفعل'**
  String get alreadyAPrerequisite;

  /// No description provided for @dependsOnThisCourseCircular.
  ///
  /// In ar, this message translates to:
  /// **'تعتمد على هذه المادة (حلقة دائرية)'**
  String get dependsOnThisCourseCircular;

  /// No description provided for @thisPrerequisiteNoLongerExists.
  ///
  /// In ar, this message translates to:
  /// **'هذا المتطلب لم يعد موجودًا، تم تحديث القائمة'**
  String get thisPrerequisiteNoLongerExists;

  /// No description provided for @wasAddedAsAPrerequisite.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة {code} كمتطلب سابق لـ {code2}'**
  String wasAddedAsAPrerequisite(Object code, Object code2);

  /// No description provided for @theRequiredGradeInIs.
  ///
  /// In ar, this message translates to:
  /// **'أصبح التقدير المطلوب في {code} هو {grade}'**
  String theRequiredGradeInIs(Object code, Object grade);

  /// No description provided for @deletePrerequisite.
  ///
  /// In ar, this message translates to:
  /// **'حذف متطلب سابق'**
  String get deletePrerequisite;

  /// No description provided for @passingWillNoLongerBe.
  ///
  /// In ar, this message translates to:
  /// **'لن يكون النجاح في {code} شرطًا لتسجيل {code2}.'**
  String passingWillNoLongerBe(Object code, Object code2);

  /// No description provided for @wasRemovedFromThePrerequisites.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف {code} من متطلبات {code2}'**
  String wasRemovedFromThePrerequisites(Object code, Object code2);

  /// No description provided for @editCourse.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المادة'**
  String get editCourse;

  /// No description provided for @elective.
  ///
  /// In ar, this message translates to:
  /// **'اختيارية'**
  String get elective;

  /// No description provided for @compulsory.
  ///
  /// In ar, this message translates to:
  /// **'إجبارية'**
  String get compulsory;

  /// No description provided for @addPrerequisite.
  ///
  /// In ar, this message translates to:
  /// **'إضافة متطلب'**
  String get addPrerequisite;

  /// No description provided for @noPrerequisites2.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد متطلبات سابقة'**
  String get noPrerequisites2;

  /// No description provided for @minimumRequiredGrade.
  ///
  /// In ar, this message translates to:
  /// **'أقل تقدير مطلوب'**
  String get minimumRequiredGrade;

  /// No description provided for @deletePrerequisite2.
  ///
  /// In ar, this message translates to:
  /// **'حذف المتطلب'**
  String get deletePrerequisite2;

  /// No description provided for @coursesThatDependOnThis.
  ///
  /// In ar, this message translates to:
  /// **'مواد تعتمد على هذه المادة'**
  String get coursesThatDependOnThis;

  /// No description provided for @noCoursesDependOnIt.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواد تعتمد عليها'**
  String get noCoursesDependOnIt;

  /// No description provided for @recordedGrades.
  ///
  /// In ar, this message translates to:
  /// **'الدرجات المرصودة'**
  String get recordedGrades;

  /// No description provided for @noGradesHaveBeenRecorded.
  ///
  /// In ar, this message translates to:
  /// **'لم تُرصد درجات لهذه المادة'**
  String get noGradesHaveBeenRecorded;

  /// No description provided for @notRecorded.
  ///
  /// In ar, this message translates to:
  /// **'لم تُرصد'**
  String get notRecorded;

  /// No description provided for @deleteGrade2.
  ///
  /// In ar, this message translates to:
  /// **'حذف الدرجة'**
  String get deleteGrade2;

  /// No description provided for @recordAGrade.
  ///
  /// In ar, this message translates to:
  /// **'رصد درجة'**
  String get recordAGrade;

  /// No description provided for @aSectionWithRegisteredStudents.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن حذف شعبة فيها طلاب مسجلين أو درجات'**
  String get aSectionWithRegisteredStudents;

  /// No description provided for @editSection.
  ///
  /// In ar, this message translates to:
  /// **'تعديل شعبة'**
  String get editSection;

  /// No description provided for @deleteSection.
  ///
  /// In ar, this message translates to:
  /// **'حذف شعبة'**
  String get deleteSection;

  /// No description provided for @sectionOfWillBeDeleted.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف شعبة {widget} من {widget2} ومواعيدها وقائمة انتظارها. لا يمكن حذف شعبة فيها طلاب أو درجات.'**
  String sectionOfWillBeDeleted(Object widget, Object widget2);

  /// No description provided for @course.
  ///
  /// In ar, this message translates to:
  /// **'المادة'**
  String get course;

  /// No description provided for @noCourseSelectedYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تُختر مادة بعد'**
  String get noCourseSelectedYet;

  /// No description provided for @choose.
  ///
  /// In ar, this message translates to:
  /// **'اختيار'**
  String get choose;

  /// No description provided for @change.
  ///
  /// In ar, this message translates to:
  /// **'تغيير'**
  String get change;

  /// No description provided for @chooseACourse.
  ///
  /// In ar, this message translates to:
  /// **'اختر المادة'**
  String get chooseACourse;

  /// No description provided for @sectionNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الشعبة'**
  String get sectionNumber;

  /// No description provided for @capacity.
  ///
  /// In ar, this message translates to:
  /// **'السعة'**
  String get capacity;

  /// No description provided for @instructor.
  ///
  /// In ar, this message translates to:
  /// **'المدرس'**
  String get instructor;

  /// No description provided for @noInstructor.
  ///
  /// In ar, this message translates to:
  /// **'بدون مدرس'**
  String get noInstructor;

  /// No description provided for @meetings.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد'**
  String get meetings;

  /// No description provided for @addAMeeting.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ميعاد'**
  String get addAMeeting;

  /// No description provided for @noMeetingsAddedASection.
  ///
  /// In ar, this message translates to:
  /// **'لم تُضف مواعيد. الشعبة من غير مواعيد مبتتعارضش مع أي مادة.'**
  String get noMeetingsAddedASection;

  /// No description provided for @day.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get day;

  /// No description provided for @type.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get type;

  /// No description provided for @deleteMeeting.
  ///
  /// In ar, this message translates to:
  /// **'حذف الميعاد'**
  String get deleteMeeting;

  /// No description provided for @from.
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get from;

  /// No description provided for @to.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get to;

  /// No description provided for @room.
  ///
  /// In ar, this message translates to:
  /// **'القاعة'**
  String get room;

  /// No description provided for @aSemesterWithSectionsRegistration.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن حذف فصل عليه شعب أو طلبات تسجيل أو درجات'**
  String get aSemesterWithSectionsRegistration;

  /// No description provided for @editSemester.
  ///
  /// In ar, this message translates to:
  /// **'تعديل فصل دراسي'**
  String get editSemester;

  /// No description provided for @newSemester2.
  ///
  /// In ar, this message translates to:
  /// **'فصل دراسي جديد'**
  String get newSemester2;

  /// No description provided for @deleteSemester.
  ///
  /// In ar, this message translates to:
  /// **'حذف فصل'**
  String get deleteSemester;

  /// No description provided for @semesterWillBeDeletedA.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف فصل {widget}. لا يمكن حذف فصل عليه شعب أو طلبات أو درجات.'**
  String semesterWillBeDeletedA(Object widget);

  /// No description provided for @academicYear.
  ///
  /// In ar, this message translates to:
  /// **'السنة الدراسية'**
  String get academicYear;

  /// No description provided for @term.
  ///
  /// In ar, this message translates to:
  /// **'الترم'**
  String get term;

  /// No description provided for @classesStart2.
  ///
  /// In ar, this message translates to:
  /// **'بداية الدراسة'**
  String get classesStart2;

  /// No description provided for @fillInTheOtherDates.
  ///
  /// In ar, this message translates to:
  /// **'املا باقي المواعيد من بداية الدراسة'**
  String get fillInTheOtherDates;

  /// No description provided for @theDatesCanBeEdited.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد بتتعدل بعد التعبئة. الداتابيز بتتأكد إنها مرتبة صح.'**
  String get theDatesCanBeEdited;

  /// No description provided for @registrationOpens2.
  ///
  /// In ar, this message translates to:
  /// **'فتح التسجيل'**
  String get registrationOpens2;

  /// No description provided for @lateRegistrationEnds.
  ///
  /// In ar, this message translates to:
  /// **'نهاية التسجيل المتأخر'**
  String get lateRegistrationEnds;

  /// No description provided for @addDeadline2.
  ///
  /// In ar, this message translates to:
  /// **'آخر موعد للإضافة'**
  String get addDeadline2;

  /// No description provided for @dropDeadline2.
  ///
  /// In ar, this message translates to:
  /// **'آخر موعد للحذف'**
  String get dropDeadline2;

  /// No description provided for @withdrawDeadline2.
  ///
  /// In ar, this message translates to:
  /// **'آخر موعد للانسحاب'**
  String get withdrawDeadline2;

  /// No description provided for @semesterEnds2.
  ///
  /// In ar, this message translates to:
  /// **'نهاية الفصل'**
  String get semesterEnds2;

  /// No description provided for @currentSemester.
  ///
  /// In ar, this message translates to:
  /// **'الفصل الحالي'**
  String get currentSemester;

  /// No description provided for @onlyOneSemesterIsCurrent.
  ///
  /// In ar, this message translates to:
  /// **'فصل واحد بس هو الحالي، والتسجيل بيشتغل عليه'**
  String get onlyOneSemesterIsCurrent;

  /// No description provided for @registrationRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات التسجيل'**
  String get registrationRequests;

  /// No description provided for @myStudents.
  ///
  /// In ar, this message translates to:
  /// **'طلابي'**
  String get myStudents;

  /// No description provided for @requests.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get requests;

  /// No description provided for @noRequests.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات'**
  String get noRequests;

  /// No description provided for @noneOfYourStudentsHas.
  ///
  /// In ar, this message translates to:
  /// **'لم يرسل أحد من طلابك طلب تسجيل في هذا الفصل بعد'**
  String get noneOfYourStudentsHas;

  /// No description provided for @noRequestsAreWaitingFor.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات بانتظار مراجعتك'**
  String get noRequestsAreWaitingFor;

  /// No description provided for @youHaveReviewedAllThe.
  ///
  /// In ar, this message translates to:
  /// **'راجعت كل الطلبات المرسلة إليك'**
  String get youHaveReviewedAllThe;

  /// No description provided for @tryADifferentSearchOr.
  ///
  /// In ar, this message translates to:
  /// **'جرّب كلمة بحث أخرى أو غيّر الفلتر'**
  String get tryADifferentSearchOr;

  /// No description provided for @ofCredits2.
  ///
  /// In ar, this message translates to:
  /// **'{totalCredits} من {maxCredits} ساعة'**
  String ofCredits2(Object totalCredits, Object maxCredits);

  /// No description provided for @overTheLimit.
  ///
  /// In ar, this message translates to:
  /// **'فوق الحد'**
  String get overTheLimit;

  /// No description provided for @selectARequestToReview.
  ///
  /// In ar, this message translates to:
  /// **'اختر طلبًا لمراجعته'**
  String get selectARequestToReview;

  /// No description provided for @reviewRequest.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الطلب'**
  String get reviewRequest;

  /// No description provided for @thisRequestDoesntExist.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطلب غير موجود'**
  String get thisRequestDoesntExist;

  /// No description provided for @noStudentsHaveBeenAssigned.
  ///
  /// In ar, this message translates to:
  /// **'لم يُعيَّن لك طلاب بعد'**
  String get noStudentsHaveBeenAssigned;

  /// No description provided for @gpa2.
  ///
  /// In ar, this message translates to:
  /// **'المعدل {student}'**
  String gpa2(Object student);

  /// No description provided for @ofCredits3.
  ///
  /// In ar, this message translates to:
  /// **'{earnedCredits} من {programCredits} ساعة'**
  String ofCredits3(Object earnedCredits, Object programCredits);

  /// No description provided for @academicWarning.
  ///
  /// In ar, this message translates to:
  /// **'إنذار أكاديمي × {warningsCount}'**
  String academicWarning(Object warningsCount);

  /// No description provided for @notActive.
  ///
  /// In ar, this message translates to:
  /// **'غير منتظم'**
  String get notActive;

  /// No description provided for @studentPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطة الطالب'**
  String get studentPlan;

  /// No description provided for @approveTheRequest.
  ///
  /// In ar, this message translates to:
  /// **'الموافقة على الطلب'**
  String get approveTheRequest;

  /// No description provided for @sRequestCreditsWillBe.
  ///
  /// In ar, this message translates to:
  /// **'سيتم تحويل طلب {fullName} ({totalCredits} ساعة) إلى الكنترول للاعتماد النهائي.'**
  String sRequestCreditsWillBe(Object fullName, Object totalCredits);

  /// No description provided for @approve.
  ///
  /// In ar, this message translates to:
  /// **'موافقة'**
  String get approve;

  /// No description provided for @approvedAndSentToThe.
  ///
  /// In ar, this message translates to:
  /// **'تمت الموافقة وتحويل الطلب إلى الكنترول'**
  String get approvedAndSentToThe;

  /// No description provided for @writeTheReasonForRejection.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سبب الرفض ليصل للطالب'**
  String get writeTheReasonForRejection;

  /// No description provided for @rejectTheRequest.
  ///
  /// In ar, this message translates to:
  /// **'رفض الطلب'**
  String get rejectTheRequest;

  /// No description provided for @sRequestWillBeRejected.
  ///
  /// In ar, this message translates to:
  /// **'سيتم رفض طلب {fullName} وإرجاع الأماكن المحجوزة، وسيصل السبب للطالب ليعدّل طلبه.'**
  String sRequestWillBeRejected(Object fullName);

  /// No description provided for @reject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get reject;

  /// No description provided for @theRequestWasRejectedAnd.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض الطلب وإرجاع الأماكن'**
  String get theRequestWasRejectedAnd;

  /// No description provided for @extraCourseForGraduation.
  ///
  /// In ar, this message translates to:
  /// **'مادة إضافية للتخرج'**
  String get extraCourseForGraduation;

  /// No description provided for @willBeAllowedOneExtra.
  ///
  /// In ar, this message translates to:
  /// **'سيُسمح لـ {fullName} بمادة إضافية فوق الحد الأقصى للساعات إذا كانت تؤدي للتخرج. لا يمكن التراجع عن هذا السماح.'**
  String willBeAllowedOneExtra(Object fullName);

  /// No description provided for @allow.
  ///
  /// In ar, this message translates to:
  /// **'سماح'**
  String get allow;

  /// No description provided for @anExtraCourseForGraduation.
  ///
  /// In ar, this message translates to:
  /// **'تم السماح بمادة إضافية للتخرج'**
  String get anExtraCourseForGraduation;

  /// No description provided for @requestedCourses.
  ///
  /// In ar, this message translates to:
  /// **'المواد المطلوبة'**
  String get requestedCourses;

  /// No description provided for @thereAreNoCoursesIn.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواد في هذا الطلب'**
  String get thereAreNoCoursesIn;

  /// No description provided for @viewTheStudentsStudyPlan.
  ///
  /// In ar, this message translates to:
  /// **'عرض الخطة الدراسية للطالب'**
  String get viewTheStudentsStudyPlan;

  /// No description provided for @advisorsDecision.
  ///
  /// In ar, this message translates to:
  /// **'قرار المرشد'**
  String get advisorsDecision;

  /// No description provided for @noteToTheStudent.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة للطالب'**
  String get noteToTheStudent;

  /// No description provided for @optionalWhenApprovingRequiredWhen.
  ///
  /// In ar, this message translates to:
  /// **'اختيارية عند الموافقة، ومطلوبة عند الرفض'**
  String get optionalWhenApprovingRequiredWhen;

  /// No description provided for @iAllowedAnExtraCourse.
  ///
  /// In ar, this message translates to:
  /// **'سمحت بمادة إضافية للتخرج لهذا الطالب'**
  String get iAllowedAnExtraCourse;

  /// No description provided for @allowAnExtraCourseFor.
  ///
  /// In ar, this message translates to:
  /// **'السماح بمادة إضافية للتخرج'**
  String get allowAnExtraCourseFor;

  /// No description provided for @yourNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظتك'**
  String get yourNote;

  /// No description provided for @coordinatorsNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة الكنترول'**
  String get coordinatorsNote;

  /// No description provided for @waitingForMyReview.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار مراجعتي'**
  String get waitingForMyReview;

  /// No description provided for @reviewed.
  ///
  /// In ar, this message translates to:
  /// **'تمت مراجعتها'**
  String get reviewed;

  /// No description provided for @all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all;

  /// No description provided for @waitingForYourReview.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار مراجعتك'**
  String get waitingForYourReview;

  /// No description provided for @approvedByAdvisorWithCoordinator.
  ///
  /// In ar, this message translates to:
  /// **'وافقت — عند الكنترول'**
  String get approvedByAdvisorWithCoordinator;

  /// No description provided for @approved2.
  ///
  /// In ar, this message translates to:
  /// **'معتمد'**
  String get approved2;

  /// No description provided for @draft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get draft;

  /// No description provided for @allProgramsAndRegulations.
  ///
  /// In ar, this message translates to:
  /// **'كل البرامج واللوائح'**
  String get allProgramsAndRegulations;

  /// No description provided for @noPrograms.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد برامج'**
  String get noPrograms;

  /// No description provided for @academicAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'المرشد الأكاديمي'**
  String get academicAdvisor;

  /// No description provided for @theAccountIsNotActive.
  ///
  /// In ar, this message translates to:
  /// **'الحساب غير مفعّل، تواصل مع الإدارة'**
  String get theAccountIsNotActive;

  /// No description provided for @couldntReachTheServerCheck.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالخادم، تأكد من الإنترنت وحاول مرة أخرى'**
  String get couldntReachTheServerCheck;

  /// No description provided for @theUniversityCodeOrPassword.
  ///
  /// In ar, this message translates to:
  /// **'الكود الجامعي أو كلمة المرور غير صحيحة'**
  String get theUniversityCodeOrPassword;

  /// No description provided for @couldntSignInPleaseTry.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تسجيل الدخول، حاول مرة أخرى'**
  String get couldntSignInPleaseTry;

  /// No description provided for @courseRegistrationSystem.
  ///
  /// In ar, this message translates to:
  /// **'نظام تسجيل المواد'**
  String get courseRegistrationSystem;

  /// No description provided for @facultyOfEngineeringModernUniversity.
  ///
  /// In ar, this message translates to:
  /// **'كلية الهندسة — الجامعة الحديثة للتكنولوجيا والمعلومات'**
  String get facultyOfEngineeringModernUniversity;

  /// No description provided for @universityCode.
  ///
  /// In ar, this message translates to:
  /// **'الكود الجامعي'**
  String get universityCode;

  /// No description provided for @enterTheUniversityCode.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الكود الجامعي'**
  String get enterTheUniversityCode;

  /// No description provided for @enterTheCodeOnlyWithout.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الكود فقط بدون @mti.edu.eg'**
  String get enterTheCodeOnlyWithout;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة المرور'**
  String get hidePassword;

  /// No description provided for @enterThePassword.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة المرور'**
  String get enterThePassword;

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get signIn;

  /// No description provided for @couldntReachTheServer.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالخادم'**
  String get couldntReachTheServer;

  /// No description provided for @scope.
  ///
  /// In ar, this message translates to:
  /// **'نطاق العمل: {summary}'**
  String scope(Object summary);

  /// No description provided for @yourProgramsRegulationHasntBeen.
  ///
  /// In ar, this message translates to:
  /// **'لائحة برنامجك لم تُنشر بعد، لذلك لا تظهر لك الخطة والمواد المتاحة ولا يمكنك التسجيل. سيظهر كل شيء بمجرد نشرها من الـ IT.'**
  String get yourProgramsRegulationHasntBeen;

  /// No description provided for @noApprovalRequestHasReached.
  ///
  /// In ar, this message translates to:
  /// **'لم يصل لك طلب اعتماد في هذا الفصل بعد'**
  String get noApprovalRequestHasReached;

  /// No description provided for @noRequestsAreWaitingFor2.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات بانتظار اعتمادك'**
  String get noRequestsAreWaitingFor2;

  /// No description provided for @youHaveMadeADecision.
  ///
  /// In ar, this message translates to:
  /// **'اتخذت قرارًا في كل الطلبات الواصلة إليك'**
  String get youHaveMadeADecision;

  /// No description provided for @students.
  ///
  /// In ar, this message translates to:
  /// **'الطلاب'**
  String get students;

  /// No description provided for @sectionsAndCapacity.
  ///
  /// In ar, this message translates to:
  /// **'الشعب والسعة'**
  String get sectionsAndCapacity;

  /// No description provided for @waitingForApproval.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الاعتماد'**
  String get waitingForApproval;

  /// No description provided for @withAdvisors.
  ///
  /// In ar, this message translates to:
  /// **'عند المرشدين'**
  String get withAdvisors;

  /// No description provided for @rejected2.
  ///
  /// In ar, this message translates to:
  /// **'مرفوضة'**
  String get rejected2;

  /// No description provided for @unsubmittedDrafts.
  ///
  /// In ar, this message translates to:
  /// **'مسودات لم تُرسل'**
  String get unsubmittedDrafts;

  /// No description provided for @offeredSections.
  ///
  /// In ar, this message translates to:
  /// **'شعب مطروحة'**
  String get offeredSections;

  /// No description provided for @full.
  ///
  /// In ar, this message translates to:
  /// **'ممتلئة'**
  String get full;

  /// No description provided for @nearlyFull.
  ///
  /// In ar, this message translates to:
  /// **'قريبة من الامتلاء'**
  String get nearlyFull;

  /// No description provided for @onWaitlists.
  ///
  /// In ar, this message translates to:
  /// **'في قوائم الانتظار'**
  String get onWaitlists;

  /// No description provided for @totalStudents.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الطلاب'**
  String get totalStudents;

  /// No description provided for @active.
  ///
  /// In ar, this message translates to:
  /// **'منتظمون'**
  String get active;

  /// No description provided for @academicWarnings2.
  ///
  /// In ar, this message translates to:
  /// **'إنذارات أكاديمية'**
  String get academicWarnings2;

  /// No description provided for @thereIsNoCurrentSemester.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد فصل دراسي حالي. حدّد فصلًا من صفحة الفصول.'**
  String get thereIsNoCurrentSemester;

  /// No description provided for @theAddPeriodEndedOn.
  ///
  /// In ar, this message translates to:
  /// **'انتهت فترة الإضافة في {formatDate}'**
  String theAddPeriodEndedOn(Object formatDate);

  /// No description provided for @todayIsTheLastDay.
  ///
  /// In ar, this message translates to:
  /// **'اليوم آخر موعد للإضافة'**
  String get todayIsTheLastDay;

  /// No description provided for @leftUntilTheAddDeadline.
  ///
  /// In ar, this message translates to:
  /// **'متبقي {daysLabel} على آخر موعد للإضافة ({formatDate})'**
  String leftUntilTheAddDeadline(Object daysLabel, Object formatDate);

  /// No description provided for @section.
  ///
  /// In ar, this message translates to:
  /// **'شعبة {sectionNo} · {creditsLabel}'**
  String section(Object sectionNo, Object creditsLabel);

  /// No description provided for @notAssignedYet.
  ///
  /// In ar, this message translates to:
  /// **'لم يُعيَّن بعد'**
  String get notAssignedYet;

  /// No description provided for @reserved.
  ///
  /// In ar, this message translates to:
  /// **'المحجوز'**
  String get reserved;

  /// No description provided for @approved3.
  ///
  /// In ar, this message translates to:
  /// **'{enrolledCount} (منهم {confirmedCount} معتمد)'**
  String approved3(Object enrolledCount, Object confirmedCount);

  /// No description provided for @waitlist.
  ///
  /// In ar, this message translates to:
  /// **'قائمة الانتظار'**
  String get waitlist;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @noStudentAccountsHaveBeen2.
  ///
  /// In ar, this message translates to:
  /// **'لم تُضف حسابات طلاب بعد'**
  String get noStudentAccountsHaveBeen2;

  /// No description provided for @recordWarningsFor.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل إنذارات {label}'**
  String recordWarningsFor(Object label);

  /// No description provided for @anAcademicWarningWillBe.
  ///
  /// In ar, this message translates to:
  /// **'سيتم تسجيل إنذار أكاديمي لكل طالب معدله الفصلي أقل من 2.0 في هذا الفصل. نفّذ هذا بعد رصد كل الدرجات. الإنذار المسجل قبل كده مش بيتكرر.'**
  String get anAcademicWarningWillBe;

  /// No description provided for @record.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل'**
  String get record;

  /// No description provided for @noNewWarnings.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إنذارات جديدة'**
  String get noNewWarnings;

  /// No description provided for @newWarningsWereRecorded.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل {count} إنذار جديد'**
  String newWarningsWereRecorded(Object count);

  /// No description provided for @couldntRecordTheWarningsPlease.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تسجيل الإنذارات، حاول مرة أخرى'**
  String get couldntRecordTheWarningsPlease;

  /// No description provided for @recordWarningsForTheCurrent.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل إنذارات الفصل الحالي'**
  String get recordWarningsForTheCurrent;

  /// No description provided for @noAcademicWarnings.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إنذارات أكاديمية'**
  String get noAcademicWarnings;

  /// No description provided for @noWarningHasBeenRecorded.
  ///
  /// In ar, this message translates to:
  /// **'لم يُسجَّل إنذار لأي طالب حتى الآن'**
  String get noWarningHasBeenRecorded;

  /// No description provided for @semesterGpa.
  ///
  /// In ar, this message translates to:
  /// **'المعدل الفصلي'**
  String get semesterGpa;

  /// No description provided for @approveRegistration.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد التسجيل'**
  String get approveRegistration;

  /// No description provided for @sRegistrationCoursesCreditsWill.
  ///
  /// In ar, this message translates to:
  /// **'سيتم اعتماد تسجيل {fullName} ({length} مواد، {totalCredits} ساعة) نهائيًا وتسجيل المواد في جدوله.'**
  String sRegistrationCoursesCreditsWill(
    Object fullName,
    Object length,
    Object totalCredits,
  );

  /// No description provided for @approve2.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد'**
  String get approve2;

  /// No description provided for @sRegistrationWasApproved.
  ///
  /// In ar, this message translates to:
  /// **'تم اعتماد تسجيل {fullName}'**
  String sRegistrationWasApproved(Object fullName);

  /// No description provided for @approvalDecision.
  ///
  /// In ar, this message translates to:
  /// **'قرار الاعتماد'**
  String get approvalDecision;

  /// No description provided for @optionalWhenApprovingRequiredWhen2.
  ///
  /// In ar, this message translates to:
  /// **'اختيارية عند الاعتماد، ومطلوبة عند الرفض'**
  String get optionalWhenApprovingRequiredWhen2;

  /// No description provided for @yourNote2.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظتك: '**
  String get yourNote2;

  /// No description provided for @academicAdvisor2.
  ///
  /// In ar, this message translates to:
  /// **'المرشد الأكاديمي: {advisorName}'**
  String academicAdvisor2(Object advisorName);

  /// No description provided for @theirNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظته: {advisorNote}'**
  String theirNote(Object advisorNote);

  /// No description provided for @searchByCourseCodeName.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بكود المادة أو اسمها أو المدرس'**
  String get searchByCourseCodeName;

  /// No description provided for @noSectionsOffered.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شعب مطروحة'**
  String get noSectionsOffered;

  /// No description provided for @noSectionsHaveBeenOffered.
  ///
  /// In ar, this message translates to:
  /// **'لم تُطرح شعب في هذا الفصل بعد'**
  String get noSectionsHaveBeenOffered;

  /// No description provided for @section2.
  ///
  /// In ar, this message translates to:
  /// **'شعبة {sectionNo}'**
  String section2(Object sectionNo);

  /// No description provided for @of2.
  ///
  /// In ar, this message translates to:
  /// **'{enrolledCount} من {capacity}'**
  String of2(Object enrolledCount, Object capacity);

  /// No description provided for @waitlist2.
  ///
  /// In ar, this message translates to:
  /// **'انتظار: {waitlistCount}'**
  String waitlist2(Object waitlistCount);

  /// No description provided for @approved4.
  ///
  /// In ar, this message translates to:
  /// **'معتمد: {confirmedCount}'**
  String approved4(Object confirmedCount);

  /// No description provided for @waitingForMyApproval.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار اعتمادي'**
  String get waitingForMyApproval;

  /// No description provided for @decided.
  ///
  /// In ar, this message translates to:
  /// **'تم القرار فيها'**
  String get decided;

  /// No description provided for @withAWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'عليها انتظار'**
  String get withAWaitlist;

  /// No description provided for @withTheAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'عند المرشد'**
  String get withTheAdvisor;

  /// No description provided for @waitingForYourApproval.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار اعتمادك'**
  String get waitingForYourApproval;

  /// No description provided for @conflict.
  ///
  /// In ar, this message translates to:
  /// **'تعارض'**
  String get conflict;

  /// No description provided for @noCoursesOffered.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواد مطروحة'**
  String get noCoursesOffered;

  /// No description provided for @noCoursesFromYourStudy.
  ///
  /// In ar, this message translates to:
  /// **'لم تُطرح مواد من خطتك الدراسية في الفصل الحالي بعد'**
  String get noCoursesFromYourStudy;

  /// No description provided for @clear.
  ///
  /// In ar, this message translates to:
  /// **'مسح'**
  String get clear;

  /// No description provided for @selectACourseToSee.
  ///
  /// In ar, this message translates to:
  /// **'اختر مادة لعرض تفاصيلها'**
  String get selectACourseToSee;

  /// No description provided for @courseDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل المادة'**
  String get courseDetails;

  /// No description provided for @thisCourseIsntAvailable.
  ///
  /// In ar, this message translates to:
  /// **'هذه المادة غير متاحة'**
  String get thisCourseIsntAvailable;

  /// No description provided for @noStudyPlan.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد خطة دراسية'**
  String get noStudyPlan;

  /// No description provided for @yourProgramsCoursesHaventBeen.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحدد مواد برنامجك بعد'**
  String get yourProgramsCoursesHaventBeen;

  /// No description provided for @meetingsHaventBeenSetYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحدد المواعيد بعد'**
  String get meetingsHaventBeenSetYet;

  /// No description provided for @passed.
  ///
  /// In ar, this message translates to:
  /// **'ناجح · {course}'**
  String passed(Object course);

  /// No description provided for @registeredThisTerm.
  ///
  /// In ar, this message translates to:
  /// **'مسجلة هذا الترم'**
  String get registeredThisTerm;

  /// No description provided for @failed.
  ///
  /// In ar, this message translates to:
  /// **'راسب · {course}'**
  String failed(Object course);

  /// No description provided for @availableToRegister.
  ///
  /// In ar, this message translates to:
  /// **'متاحة للتسجيل'**
  String get availableToRegister;

  /// No description provided for @remaining.
  ///
  /// In ar, this message translates to:
  /// **'متبقية'**
  String get remaining;

  /// No description provided for @creditsEarned.
  ///
  /// In ar, this message translates to:
  /// **'الساعات المجتازة'**
  String get creditsEarned;

  /// No description provided for @of3.
  ///
  /// In ar, this message translates to:
  /// **'{earnedCredits} من {total}'**
  String of3(Object earnedCredits, Object total);

  /// No description provided for @creditsRemaining.
  ///
  /// In ar, this message translates to:
  /// **'الساعات المتبقية'**
  String get creditsRemaining;

  /// No description provided for @cumulativeGpa.
  ///
  /// In ar, this message translates to:
  /// **'المعدل التراكمي'**
  String get cumulativeGpa;

  /// No description provided for @coursesPassed.
  ///
  /// In ar, this message translates to:
  /// **'مواد ناجحة'**
  String get coursesPassed;

  /// No description provided for @coursesRegisteredNow.
  ///
  /// In ar, this message translates to:
  /// **'مواد مسجلة حاليًا'**
  String get coursesRegisteredNow;

  /// No description provided for @coursesFailed.
  ///
  /// In ar, this message translates to:
  /// **'مواد راسبة'**
  String get coursesFailed;

  /// No description provided for @passed2.
  ///
  /// In ar, this message translates to:
  /// **'تم اجتيازها'**
  String get passed2;

  /// No description provided for @notPassed.
  ///
  /// In ar, this message translates to:
  /// **'لم تُجتز'**
  String get notPassed;

  /// No description provided for @orHigher.
  ///
  /// In ar, this message translates to:
  /// **'{minGrade} على الأقل'**
  String orHigher(Object minGrade);

  /// No description provided for @notOfferedThisTerm.
  ///
  /// In ar, this message translates to:
  /// **'غير مطروحة في الترم الحالي'**
  String get notOfferedThisTerm;

  /// No description provided for @yourAttempts.
  ///
  /// In ar, this message translates to:
  /// **'محاولاتك'**
  String get yourAttempts;

  /// No description provided for @section3.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة {sectionNo}'**
  String section3(Object sectionNo);

  /// No description provided for @noSeatsLeft.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أماكن'**
  String get noSeatsLeft;

  /// No description provided for @left.
  ///
  /// In ar, this message translates to:
  /// **'متبقي {seatsLabel}'**
  String left(Object seatsLabel);

  /// No description provided for @improvement.
  ///
  /// In ar, this message translates to:
  /// **'تحسين'**
  String get improvement;

  /// No description provided for @onTheWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'في قائمة الانتظار'**
  String get onTheWaitlist;

  /// No description provided for @editASubmittedRequest.
  ///
  /// In ar, this message translates to:
  /// **'تعديل طلب مُرسل'**
  String get editASubmittedRequest;

  /// No description provided for @addingACourseWillReturn.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مادة ستعيد طلبك إلى مسودة، وستحتاج إلى إرساله للمرشد الأكاديمي مرة أخرى.'**
  String get addingACourseWillReturn;

  /// No description provided for @add.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get add;

  /// No description provided for @wasAddedToTheRegistration.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة {code} إلى طلب التسجيل'**
  String wasAddedToTheRegistration(Object code);

  /// No description provided for @youJoinedTheWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'تم انضمامك إلى قائمة الانتظار'**
  String get youJoinedTheWaitlist;

  /// No description provided for @wasRemovedFromTheRequest.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف {code} من الطلب'**
  String wasRemovedFromTheRequest(Object code);

  /// No description provided for @youHaveAlreadyPassedThis.
  ///
  /// In ar, this message translates to:
  /// **'سبق لك النجاح في هذه المادة، وتسجيلها سيكون للتحسين (يُحتسب التقدير الأعلى).'**
  String get youHaveAlreadyPassedThis;

  /// No description provided for @seats.
  ///
  /// In ar, this message translates to:
  /// **'الأماكن'**
  String get seats;

  /// No description provided for @theSectionIsFullOf.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة مكتملة ({enrolledCount} من {capacity})'**
  String theSectionIsFullOf(Object enrolledCount, Object capacity);

  /// No description provided for @leftOf.
  ///
  /// In ar, this message translates to:
  /// **'متبقي {seatsLabel} ({enrolledCount} من {capacity})'**
  String leftOf(Object seatsLabel, Object enrolledCount, Object capacity);

  /// No description provided for @removeFromTheRequest.
  ///
  /// In ar, this message translates to:
  /// **'حذف من الطلب'**
  String get removeFromTheRequest;

  /// No description provided for @addToTheRequest.
  ///
  /// In ar, this message translates to:
  /// **'أضف للطلب'**
  String get addToTheRequest;

  /// No description provided for @youAreOnTheWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'أنت في قائمة الانتظار'**
  String get youAreOnTheWaitlist;

  /// No description provided for @joinTheWaitlist.
  ///
  /// In ar, this message translates to:
  /// **'انضم لقائمة الانتظار'**
  String get joinTheWaitlist;

  /// No description provided for @theCourseWillBeAdded.
  ///
  /// In ar, this message translates to:
  /// **'ستُضاف المادة إلى طلبك تلقائيًا عند توفر مكان'**
  String get theCourseWillBeAdded;

  /// No description provided for @studentsAndStaff.
  ///
  /// In ar, this message translates to:
  /// **'الطلاب والموظفين'**
  String get studentsAndStaff;

  /// No description provided for @programPlans.
  ///
  /// In ar, this message translates to:
  /// **'خطط البرامج'**
  String get programPlans;

  /// No description provided for @code.
  ///
  /// In ar, this message translates to:
  /// **'الكود'**
  String get code;

  /// No description provided for @name.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get name;

  /// No description provided for @program.
  ///
  /// In ar, this message translates to:
  /// **'البرنامج'**
  String get program;

  /// No description provided for @role.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get role;

  /// No description provided for @password2.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر'**
  String get password2;

  /// No description provided for @courseName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المادة'**
  String get courseName;

  /// No description provided for @year.
  ///
  /// In ar, this message translates to:
  /// **'السنة'**
  String get year;

  /// No description provided for @phase.
  ///
  /// In ar, this message translates to:
  /// **'المرحلة'**
  String get phase;

  /// No description provided for @row.
  ///
  /// In ar, this message translates to:
  /// **'صف'**
  String get row;

  /// No description provided for @active2.
  ///
  /// In ar, this message translates to:
  /// **'منتظم'**
  String get active2;

  /// No description provided for @postponed.
  ///
  /// In ar, this message translates to:
  /// **'مؤجل'**
  String get postponed;

  /// No description provided for @withdrawn.
  ///
  /// In ar, this message translates to:
  /// **'منسحب'**
  String get withdrawn;

  /// No description provided for @dismissed.
  ///
  /// In ar, this message translates to:
  /// **'مفصول'**
  String get dismissed;

  /// No description provided for @graduate.
  ///
  /// In ar, this message translates to:
  /// **'خريج'**
  String get graduate;

  /// No description provided for @addAnAccount.
  ///
  /// In ar, this message translates to:
  /// **'إضافة حساب'**
  String get addAnAccount;

  /// No description provided for @importFromAFile.
  ///
  /// In ar, this message translates to:
  /// **'استيراد من ملف'**
  String get importFromAFile;

  /// No description provided for @noAccounts.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حسابات'**
  String get noAccounts;

  /// No description provided for @addAnAccountOrImport.
  ///
  /// In ar, this message translates to:
  /// **'أضف حسابًا أو استورد ملفًا'**
  String get addAnAccountOrImport;

  /// No description provided for @accountCreated.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الحساب'**
  String get accountCreated;

  /// No description provided for @sDetailsWereSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ بيانات {fullName}'**
  String sDetailsWereSaved(Object fullName);

  /// No description provided for @allPrograms.
  ///
  /// In ar, this message translates to:
  /// **'كل البرامج'**
  String get allPrograms;

  /// No description provided for @advisor.
  ///
  /// In ar, this message translates to:
  /// **'المرشد: {advisorName}'**
  String advisor(Object advisorName);

  /// No description provided for @wasSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ {fileName}'**
  String wasSaved(Object fileName);

  /// No description provided for @exportFailedPleaseTryAgain.
  ///
  /// In ar, this message translates to:
  /// **'تعذر التصدير، حاول مرة أخرى'**
  String get exportFailedPleaseTryAgain;

  /// No description provided for @export.
  ///
  /// In ar, this message translates to:
  /// **'تصدير'**
  String get export;

  /// No description provided for @theFullCopyContainsAll.
  ///
  /// In ar, this message translates to:
  /// **'النسخة الكاملة فيها كل بيانات الجامعة: اللوائح والبرامج والمواد والخطط والمتطلبات والفصول والحسابات والدرجات، وتنفع لنقلها لنسخة تانية من النظام أو كنسخة احتياطية. ملفات CSV تتفتح في Excel.'**
  String get theFullCopyContainsAll;

  /// No description provided for @fullCopyJson.
  ///
  /// In ar, this message translates to:
  /// **'نسخة كاملة (JSON)'**
  String get fullCopyJson;

  /// No description provided for @import.
  ///
  /// In ar, this message translates to:
  /// **'استيراد'**
  String get import;

  /// No description provided for @everyImportIsCheckedFirst.
  ///
  /// In ar, this message translates to:
  /// **'كل استيراد بيتفحص الأول من غير ما يضيف حاجة، ولو فيه صف فيه مشكلة بتشوف رقمه وسببه وولا حاجة بتتضاف. الاستيراد بالأكواد، فنفس الملف ينفع يتستورد أكتر من مرة من غير تكرار.'**
  String get everyImportIsCheckedFirst;

  /// No description provided for @importAFullCopy.
  ///
  /// In ar, this message translates to:
  /// **'استيراد نسخة كاملة'**
  String get importAFullCopy;

  /// No description provided for @import2.
  ///
  /// In ar, this message translates to:
  /// **'استيراد '**
  String get import2;

  /// No description provided for @fromAFile.
  ///
  /// In ar, this message translates to:
  /// **' من ملف'**
  String get fromAFile;

  /// No description provided for @goodToKnow.
  ///
  /// In ar, this message translates to:
  /// **'لازم تعرف'**
  String get goodToKnow;

  /// No description provided for @passwordsAreNeverExportedThey.
  ///
  /// In ar, this message translates to:
  /// **'كلمات السر مبتتصدّرش (محفوظة مشفرة ومينفعش ترجع). الحسابات الجديدة اللي بتتعمل عند الاستيراد بتاخد كلمات سر عشوائية بتظهر مرة واحدة، واحفظ ملفها وزعه.'**
  String get passwordsAreNeverExportedThey;

  /// No description provided for @systemManagerAccountsAreNot.
  ///
  /// In ar, this message translates to:
  /// **'حسابات الـ IT مبتتصدّرش؛ كل نسخة من النظام ليها حسابات IT بتاعتها.'**
  String get systemManagerAccountsAreNot;

  /// No description provided for @sectionsMeetingsAndCurrentRegistration.
  ///
  /// In ar, this message translates to:
  /// **'الشعب والمواعيد وطلبات التسجيل الحالية مبتتنقلش؛ انقل البيانات بين الفصول أو سجّل الشعب في النسخة الجديدة.'**
  String get sectionsMeetingsAndCurrentRegistration;

  /// No description provided for @importedGradesAutomaticallyDriveThe.
  ///
  /// In ar, this message translates to:
  /// **'الدرجات المستوردة بتتحسب بها المعدلات والساعات المجتازة والمواد المفتوحة للطالب تلقائيًا.'**
  String get importedGradesAutomaticallyDriveThe;

  /// No description provided for @theRegulationWasCreatedAs.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء اللائحة كمسودة. انشرها لتظهر لطلابها.'**
  String get theRegulationWasCreatedAs;

  /// No description provided for @newRegulationWithAPlan.
  ///
  /// In ar, this message translates to:
  /// **'لائحة جديدة بخطتها'**
  String get newRegulationWithAPlan;

  /// No description provided for @emptyRegulation.
  ///
  /// In ar, this message translates to:
  /// **'لائحة فاضية'**
  String get emptyRegulation;

  /// No description provided for @noRegulations.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد لوائح'**
  String get noRegulations;

  /// No description provided for @createARegulationThenAdd.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ لائحة ثم أضف لها برامجها'**
  String get createARegulationThenAdd;

  /// No description provided for @publishTheRegulation.
  ///
  /// In ar, this message translates to:
  /// **'نشر اللائحة'**
  String get publishTheRegulation;

  /// No description provided for @hideTheRegulation.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء اللائحة'**
  String get hideTheRegulation;

  /// No description provided for @studentsOfProgramsWillSee.
  ///
  /// In ar, this message translates to:
  /// **'طلاب برامج {nameAr} هيشوفوا خطتهم والمواد المتاحة ويقدروا يسجلوا.'**
  String studentsOfProgramsWillSee(Object nameAr);

  /// No description provided for @studentsOfProgramsWontSee.
  ///
  /// In ar, this message translates to:
  /// **'طلاب برامج {nameAr} مش هيشوفوا خطتهم ولا مواد متاحة، ولا يقدروا يسجلوا لحد ما تنشرها تاني. تسجيلاتهم الحالية مش بتتأثر.'**
  String studentsOfProgramsWontSee(Object nameAr);

  /// No description provided for @publish.
  ///
  /// In ar, this message translates to:
  /// **'نشر'**
  String get publish;

  /// No description provided for @hide.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء'**
  String get hide;

  /// No description provided for @theRegulationWasPublishedTo.
  ///
  /// In ar, this message translates to:
  /// **'تم نشر اللائحة للطلاب'**
  String get theRegulationWasPublishedTo;

  /// No description provided for @theRegulationWasHiddenFrom.
  ///
  /// In ar, this message translates to:
  /// **'تم إخفاء اللائحة عن الطلاب'**
  String get theRegulationWasHiddenFrom;

  /// No description provided for @editTheRegulation.
  ///
  /// In ar, this message translates to:
  /// **'تعديل اللائحة'**
  String get editTheRegulation;

  /// No description provided for @hideFromStudents.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء عن الطلاب'**
  String get hideFromStudents;

  /// No description provided for @publishToStudents.
  ///
  /// In ar, this message translates to:
  /// **'نشر للطلاب'**
  String get publishToStudents;

  /// No description provided for @thereAreNoProgramsIn.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد برامج في هذه اللائحة'**
  String get thereAreNoProgramsIn;

  /// No description provided for @newProgram.
  ///
  /// In ar, this message translates to:
  /// **'برنامج جديد'**
  String get newProgram;

  /// No description provided for @publishedToStudents.
  ///
  /// In ar, this message translates to:
  /// **'منشورة للطلاب'**
  String get publishedToStudents;

  /// No description provided for @draftHiddenFromStudents.
  ///
  /// In ar, this message translates to:
  /// **'مسودة (مخفية عن الطلاب)'**
  String get draftHiddenFromStudents;

  /// No description provided for @selectAProgramToEdit.
  ///
  /// In ar, this message translates to:
  /// **'اختر برنامجًا لتعديل خطته'**
  String get selectAProgramToEdit;

  /// No description provided for @programPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطة البرنامج'**
  String get programPlan;

  /// No description provided for @thisProgramDoesntExist.
  ///
  /// In ar, this message translates to:
  /// **'هذا البرنامج غير موجود'**
  String get thisProgramDoesntExist;

  /// No description provided for @editCourse2.
  ///
  /// In ar, this message translates to:
  /// **'تعديل مادة'**
  String get editCourse2;

  /// No description provided for @deleteCourse.
  ///
  /// In ar, this message translates to:
  /// **'حذف مادة'**
  String get deleteCourse;

  /// No description provided for @willBeRemovedFromEvery.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف {widget} من كل الخطط والمتطلبات. لا يمكن حذف مادة عليها سكاشن أو درجات.'**
  String willBeRemovedFromEvery(Object widget);

  /// No description provided for @courseCode.
  ///
  /// In ar, this message translates to:
  /// **'كود المادة'**
  String get courseCode;

  /// No description provided for @exampleMath101.
  ///
  /// In ar, this message translates to:
  /// **'مثال: MATH 101'**
  String get exampleMath101;

  /// No description provided for @creditHours.
  ///
  /// In ar, this message translates to:
  /// **'الساعات المعتمدة'**
  String get creditHours;

  /// No description provided for @courseType.
  ///
  /// In ar, this message translates to:
  /// **'نوع المادة'**
  String get courseType;

  /// No description provided for @countsTowardTheGpa.
  ///
  /// In ar, this message translates to:
  /// **'تدخل في حساب المعدل'**
  String get countsTowardTheGpa;

  /// No description provided for @chooseACourse2.
  ///
  /// In ar, this message translates to:
  /// **'اختيار مادة'**
  String get chooseACourse2;

  /// No description provided for @thePasswordIsShownOnly.
  ///
  /// In ar, this message translates to:
  /// **'انسخ كلمة السر وسلّمها لصاحب الحساب. النظام بيحتفظ بنسخة مشفرة يقدر الـ IT يعرضها لو اتنست، وصاحب الحساب يقدر يغيرها من زرار حسابه.'**
  String get thePasswordIsShownOnly;

  /// No description provided for @done.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get done;

  /// No description provided for @copy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In ar, this message translates to:
  /// **'تم النسخ'**
  String get copied;

  /// No description provided for @electiveGroups.
  ///
  /// In ar, this message translates to:
  /// **'المجموعات الاختيارية'**
  String get electiveGroups;

  /// No description provided for @noGroups.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مجموعات'**
  String get noGroups;

  /// No description provided for @electiveCoursesMustBePlaced.
  ///
  /// In ar, this message translates to:
  /// **'المواد الاختيارية لازم تتحط في مجموعة'**
  String get electiveCoursesMustBePlaced;

  /// No description provided for @atLeast.
  ///
  /// In ar, this message translates to:
  /// **'{code} · {phaseLabel} · أقل {creditsLabel}'**
  String atLeast(Object code, Object phaseLabel, Object creditsLabel);

  /// No description provided for @newGroup.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة جديدة'**
  String get newGroup;

  /// No description provided for @editGroup.
  ///
  /// In ar, this message translates to:
  /// **'تعديل مجموعة'**
  String get editGroup;

  /// No description provided for @newElectiveGroup.
  ///
  /// In ar, this message translates to:
  /// **'مجموعة اختيارية جديدة'**
  String get newElectiveGroup;

  /// No description provided for @deleteGroup.
  ///
  /// In ar, this message translates to:
  /// **'حذف مجموعة'**
  String get deleteGroup;

  /// No description provided for @theGroupWillBeDeleted.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف المجموعة {widget}. لا يمكن حذف مجموعة فيها مواد.'**
  String theGroupWillBeDeleted(Object widget);

  /// No description provided for @exampleBasicEl.
  ///
  /// In ar, this message translates to:
  /// **'مثال: BASIC_EL'**
  String get exampleBasicEl;

  /// No description provided for @minimumCreditsRequiredFromThe.
  ///
  /// In ar, this message translates to:
  /// **'أقل عدد ساعات مطلوب من المجموعة'**
  String get minimumCreditsRequiredFromThe;

  /// No description provided for @aJsonFileExportedFrom.
  ///
  /// In ar, this message translates to:
  /// **'ملف JSON اتصدّر من \"نسخة كاملة\". بيتضاف أو يتحدّث كل شيء بالأكواد، فينفع تستورد نفس النسخة أكتر من مرة من غير تكرار. الحسابات الموجودة بتتسيب زي ما هي، والحسابات الجديدة بتاخد كلمات سر عشوائية بتظهر مرة واحدة. لو أي صف فيه مشكلة ولا حاجة بتتضاف.'**
  String get aJsonFileExportedFrom;

  /// No description provided for @theFileIsNotValid.
  ///
  /// In ar, this message translates to:
  /// **'الملف مش JSON صالح'**
  String get theFileIsNotValid;

  /// No description provided for @thisIsNotAFull.
  ///
  /// In ar, this message translates to:
  /// **'ده مش ملف نسخة كاملة من النظام'**
  String get thisIsNotAFull;

  /// No description provided for @theFileContainsNoData.
  ///
  /// In ar, this message translates to:
  /// **'الملف لا يحتوي على أي بيانات'**
  String get theFileContainsNoData;

  /// No description provided for @programs.
  ///
  /// In ar, this message translates to:
  /// **'البرامج'**
  String get programs;

  /// No description provided for @planCourses.
  ///
  /// In ar, this message translates to:
  /// **'مواد الخطط'**
  String get planCourses;

  /// No description provided for @couldntOpenTheFile.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح الملف'**
  String get couldntOpenTheFile;

  /// No description provided for @theTemplateWasSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ النموذج'**
  String get theTemplateWasSaved;

  /// No description provided for @couldntSaveTheFile.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ الملف'**
  String get couldntSaveTheFile;

  /// No description provided for @theSignInDetailsWere.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ بيانات الدخول'**
  String get theSignInDetailsWere;

  /// No description provided for @chooseAFile.
  ///
  /// In ar, this message translates to:
  /// **'اختيار ملف'**
  String get chooseAFile;

  /// No description provided for @changeTheFile.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الملف'**
  String get changeTheFile;

  /// No description provided for @downloadATemplate.
  ///
  /// In ar, this message translates to:
  /// **'تنزيل نموذج'**
  String get downloadATemplate;

  /// No description provided for @checkTheFile.
  ///
  /// In ar, this message translates to:
  /// **'فحص الملف'**
  String get checkTheFile;

  /// No description provided for @import3.
  ///
  /// In ar, this message translates to:
  /// **'استيراد {total} {unit}'**
  String import3(Object total, Object unit);

  /// No description provided for @saveSignInDetails.
  ///
  /// In ar, this message translates to:
  /// **'حفظ بيانات الدخول'**
  String get saveSignInDetails;

  /// No description provided for @theFileIsValidReady.
  ///
  /// In ar, this message translates to:
  /// **'الملف سليم: {total} {unit} جاهز للاستيراد.'**
  String theFileIsValidReady(Object total, Object unit);

  /// No description provided for @ofRowsHaveProblemsFix.
  ///
  /// In ar, this message translates to:
  /// **'{failed} صف فيه مشاكل من {total}. صحّح الملف واختاره تاني، ولا حاجة اتضافت.'**
  String ofRowsHaveProblemsFix(Object failed, Object total);

  /// No description provided for @imported.
  ///
  /// In ar, this message translates to:
  /// **'تم استيراد {total} {unit}.'**
  String imported(Object total, Object unit);

  /// No description provided for @passwordsAreShownHereOnly.
  ///
  /// In ar, this message translates to:
  /// **'كلمات السر بتظهر هنا مرة واحدة فقط. احفظ ملف بيانات الدخول قبل الإغلاق.'**
  String get passwordsAreShownHereOnly;

  /// No description provided for @chooseThePlanSheetFile.
  ///
  /// In ar, this message translates to:
  /// **'اختر ملف ورقة الخطة أولًا'**
  String get chooseThePlanSheetFile;

  /// No description provided for @addARegulationItsProgram.
  ///
  /// In ar, this message translates to:
  /// **'بتضيف لائحة وبرنامجها وكل موادها ومتطلباتها مرة واحدة من ملف. الملف بيتفحص الأول ولا حاجة بتتضاف لو فيه غلط. اللائحة بتتعمل مسودة ومش بتظهر للطلاب لحد ما تنشرها.'**
  String get addARegulationItsProgram;

  /// No description provided for @regulation.
  ///
  /// In ar, this message translates to:
  /// **'اللائحة'**
  String get regulation;

  /// No description provided for @regulationCode.
  ///
  /// In ar, this message translates to:
  /// **'كود اللائحة'**
  String get regulationCode;

  /// No description provided for @exampleR2022.
  ///
  /// In ar, this message translates to:
  /// **'مثال: R2022'**
  String get exampleR2022;

  /// No description provided for @regulationName.
  ///
  /// In ar, this message translates to:
  /// **'اسم اللائحة'**
  String get regulationName;

  /// No description provided for @englishNameOptional.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالإنجليزية (اختياري)'**
  String get englishNameOptional;

  /// No description provided for @yearOfEffectOptional.
  ///
  /// In ar, this message translates to:
  /// **'سنة التطبيق (اختياري)'**
  String get yearOfEffectOptional;

  /// No description provided for @creditLimitsPerTerm.
  ///
  /// In ar, this message translates to:
  /// **'حدود الساعات في الترم'**
  String get creditLimitsPerTerm;

  /// No description provided for @normalMaximum.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى العادي'**
  String get normalMaximum;

  /// No description provided for @maximumForHighGpaStudents.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى لأصحاب المعدل العالي'**
  String get maximumForHighGpaStudents;

  /// No description provided for @gpaRequiredForTheHigher.
  ///
  /// In ar, this message translates to:
  /// **'المعدل المطلوب للحد الأعلى'**
  String get gpaRequiredForTheHigher;

  /// No description provided for @maximumInTheSummerSemester.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى في الفصل الصيفي'**
  String get maximumInTheSummerSemester;

  /// No description provided for @maximumForLowGpaOptional.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى للمعدل المنخفض (اختياري)'**
  String get maximumForLowGpaOptional;

  /// No description provided for @gpaBelowWhichCountsAs.
  ///
  /// In ar, this message translates to:
  /// **'المعدل الأقل منه يُعتبر منخفضًا'**
  String get gpaBelowWhichCountsAs;

  /// No description provided for @summerMaximumForAGpa.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى في الصيفي للمعدل الأقل من العالي (اختياري)'**
  String get summerMaximumForAGpa;

  /// No description provided for @programCode.
  ///
  /// In ar, this message translates to:
  /// **'كود البرنامج'**
  String get programCode;

  /// No description provided for @exampleComm22.
  ///
  /// In ar, this message translates to:
  /// **'مثال: COMM22'**
  String get exampleComm22;

  /// No description provided for @programName.
  ///
  /// In ar, this message translates to:
  /// **'اسم البرنامج'**
  String get programName;

  /// No description provided for @englishName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالإنجليزية'**
  String get englishName;

  /// No description provided for @totalGraduationCredits.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي ساعات التخرج'**
  String get totalGraduationCredits;

  /// No description provided for @mustEqualTheTotalCredits.
  ///
  /// In ar, this message translates to:
  /// **'لازم يساوي مجموع ساعات الخطة'**
  String get mustEqualTheTotalCredits;

  /// No description provided for @planSheet.
  ///
  /// In ar, this message translates to:
  /// **'ورقة الخطة'**
  String get planSheet;

  /// No description provided for @createTheRegulation.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء اللائحة'**
  String get createTheRegulation;

  /// No description provided for @check.
  ///
  /// In ar, this message translates to:
  /// **'فحص'**
  String get check;

  /// No description provided for @from0To4.
  ///
  /// In ar, this message translates to:
  /// **'من 0 إلى 4'**
  String get from0To4;

  /// No description provided for @aNumberFrom0To.
  ///
  /// In ar, this message translates to:
  /// **'رقم من 0 إلى 4'**
  String get aNumberFrom0To;

  /// No description provided for @thePlanIsValidTotal.
  ///
  /// In ar, this message translates to:
  /// **'الخطة سليمة: {total} {unit}، مجموع الساعات {planCredits} من {programCredits}. جاهزة للإنشاء.'**
  String thePlanIsValidTotal(
    Object total,
    Object unit,
    Object planCredits,
    Object programCredits,
  );

  /// No description provided for @problemsFixTheDataOr.
  ///
  /// In ar, this message translates to:
  /// **'{failed} مشكلة. صحّح البيانات أو الملف وافحص تاني، ولا حاجة اتضافت.'**
  String problemsFixTheDataOr(Object failed);

  /// No description provided for @addACourseToThe.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مادة للخطة'**
  String get addACourseToThe;

  /// No description provided for @allMatchingCoursesAreAlready.
  ///
  /// In ar, this message translates to:
  /// **'كل المواد المطابقة موجودة في الخطة، أو أنشئ مادة جديدة'**
  String get allMatchingCoursesAreAlready;

  /// No description provided for @coursePlacementInThePlan.
  ///
  /// In ar, this message translates to:
  /// **'مكان المادة في الخطة'**
  String get coursePlacementInThePlan;

  /// No description provided for @add2.
  ///
  /// In ar, this message translates to:
  /// **'إضافة {code}'**
  String add2(Object code);

  /// No description provided for @removeFromThePlan.
  ///
  /// In ar, this message translates to:
  /// **'إزالة من الخطة'**
  String get removeFromThePlan;

  /// No description provided for @willBeRemovedFromThe.
  ///
  /// In ar, this message translates to:
  /// **'ستُزال {code} من خطة البرنامج فقط، والمادة نفسها تفضل موجودة في الكتالوج.'**
  String willBeRemovedFromThe(Object code);

  /// No description provided for @courseDetails2.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المادة'**
  String get courseDetails2;

  /// No description provided for @electiveGroup.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة الاختيارية'**
  String get electiveGroup;

  /// No description provided for @thereAreNoGroupsCreate.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مجموعات، أنشئ مجموعة من زرار \"المجموعات الاختيارية\"'**
  String get thereAreNoGroupsCreate;

  /// No description provided for @chooseTheGroup.
  ///
  /// In ar, this message translates to:
  /// **'اختر المجموعة'**
  String get chooseTheGroup;

  /// No description provided for @editProgram.
  ///
  /// In ar, this message translates to:
  /// **'تعديل برنامج'**
  String get editProgram;

  /// No description provided for @deleteProgram.
  ///
  /// In ar, this message translates to:
  /// **'حذف برنامج'**
  String get deleteProgram;

  /// No description provided for @theProgramAndItsStudy.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف برنامج {widget} وخطته الدراسية ومجموعاته الاختيارية. لا يمكن حذف برنامج فيه طلاب.'**
  String theProgramAndItsStudy(Object widget);

  /// No description provided for @chooseTheRegulation.
  ///
  /// In ar, this message translates to:
  /// **'اختر اللائحة'**
  String get chooseTheRegulation;

  /// No description provided for @exampleComm.
  ///
  /// In ar, this message translates to:
  /// **'مثال: COMM'**
  String get exampleComm;

  /// No description provided for @maximumNumberOfMainSemesters.
  ///
  /// In ar, this message translates to:
  /// **'أقصى عدد فصول رئيسية للدراسة'**
  String get maximumNumberOfMainSemesters;

  /// No description provided for @minimumCreditsPerTermOptional.
  ///
  /// In ar, this message translates to:
  /// **'أقل ساعات في الترم (اختياري)'**
  String get minimumCreditsPerTermOptional;

  /// No description provided for @leaveEmptyIfTheRegulation.
  ///
  /// In ar, this message translates to:
  /// **'سيبه فاضي لو اللائحة لم تحدده'**
  String get leaveEmptyIfTheRegulation;

  /// No description provided for @copy2.
  ///
  /// In ar, this message translates to:
  /// **'نسخ {code}'**
  String copy2(Object code);

  /// No description provided for @allPlanCoursesWithTheir.
  ///
  /// In ar, this message translates to:
  /// **'بتتنسخ كل مواد الخطة بأماكنها والمجموعات الاختيارية، وبعد كده تعدّل النسخة براحتك من غير ما تأثر على الأصل.'**
  String get allPlanCoursesWithTheir;

  /// No description provided for @theNewRegulation.
  ///
  /// In ar, this message translates to:
  /// **'اللائحة الجديدة'**
  String get theNewRegulation;

  /// No description provided for @newProgramCode.
  ///
  /// In ar, this message translates to:
  /// **'كود البرنامج الجديد'**
  String get newProgramCode;

  /// No description provided for @graduation.
  ///
  /// In ar, this message translates to:
  /// **'تخرج: {creditsLabel}'**
  String graduation(Object creditsLabel);

  /// No description provided for @compulsoryInThePlan.
  ///
  /// In ar, this message translates to:
  /// **'إجباري في الخطة: {compulsory}'**
  String compulsoryInThePlan(Object compulsory);

  /// No description provided for @electivesAvailable.
  ///
  /// In ar, this message translates to:
  /// **'اختياري متاح: {elective}'**
  String electivesAvailable(Object elective);

  /// No description provided for @courses2.
  ///
  /// In ar, this message translates to:
  /// **'{length} مادة'**
  String courses2(Object length);

  /// No description provided for @editProgram2.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البرنامج'**
  String get editProgram2;

  /// No description provided for @copyProgram.
  ///
  /// In ar, this message translates to:
  /// **'نسخ البرنامج'**
  String get copyProgram;

  /// No description provided for @editRegulation.
  ///
  /// In ar, this message translates to:
  /// **'تعديل لائحة'**
  String get editRegulation;

  /// No description provided for @newRegulation.
  ///
  /// In ar, this message translates to:
  /// **'لائحة جديدة'**
  String get newRegulation;

  /// No description provided for @deleteRegulation.
  ///
  /// In ar, this message translates to:
  /// **'حذف لائحة'**
  String get deleteRegulation;

  /// No description provided for @theRegulationWillBeDeleted.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف لائحة {widget}. لا يمكن حذف لائحة لها برامج.'**
  String theRegulationWillBeDeleted(Object widget);

  /// No description provided for @exampleR2007.
  ///
  /// In ar, this message translates to:
  /// **'مثال: R2007'**
  String get exampleR2007;

  /// No description provided for @extraLimitsOptional.
  ///
  /// In ar, this message translates to:
  /// **'حدود إضافية (اختيارية)'**
  String get extraLimitsOptional;

  /// No description provided for @ifEmptyTheNormalLimits.
  ///
  /// In ar, this message translates to:
  /// **'لو فاضية بتتطبق الحدود العادية. مثال لائحة 2022: 14 ساعة لمعدل أقل من 2.0، و8 ساعات في الصيفي لمعدل أقل من 3.0.'**
  String get ifEmptyTheNormalLimits;

  /// No description provided for @maximumForLowGpa.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى للمعدل المنخفض'**
  String get maximumForLowGpa;

  /// No description provided for @summerMaximumForAGpa2.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى في الصيفي للمعدل الأقل من العالي'**
  String get summerMaximumForAGpa2;

  /// No description provided for @resetPassword.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تعيين كلمة السر'**
  String get resetPassword;

  /// No description provided for @aNewPasswordWillBe.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إنشاء كلمة سر جديدة لـ {fullName}، ولن تعمل كلمة السر القديمة بعد ذلك.'**
  String aNewPasswordWillBe(Object fullName);

  /// No description provided for @reset.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تعيين'**
  String get reset;

  /// No description provided for @newPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة سر جديدة'**
  String get newPassword;

  /// No description provided for @editAccount.
  ///
  /// In ar, this message translates to:
  /// **'تعديل حساب'**
  String get editAccount;

  /// No description provided for @itsTheSignInName.
  ///
  /// In ar, this message translates to:
  /// **'هو اسم الدخول، حروف إنجليزية وأرقام'**
  String get itsTheSignInName;

  /// No description provided for @theCodeIsRequired.
  ///
  /// In ar, this message translates to:
  /// **'الكود مطلوب'**
  String get theCodeIsRequired;

  /// No description provided for @studyProgram.
  ///
  /// In ar, this message translates to:
  /// **'البرنامج الدراسي'**
  String get studyProgram;

  /// No description provided for @cantBeChangedTheStudent.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغييره: الطالب لديه درجات أو تسجيلات'**
  String get cantBeChangedTheStudent;

  /// No description provided for @chooseTheProgram.
  ///
  /// In ar, this message translates to:
  /// **'اختر البرنامج'**
  String get chooseTheProgram;

  /// No description provided for @noAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'بدون مرشد'**
  String get noAdvisor;

  /// No description provided for @programsTheyCoordinate.
  ///
  /// In ar, this message translates to:
  /// **'البرامج اللي بيراجع طلبات طلابها'**
  String get programsTheyCoordinate;

  /// No description provided for @ifNoneIsChosenThey.
  ///
  /// In ar, this message translates to:
  /// **'لو متحددش أي برنامج بيشوف كل البرامج.'**
  String get ifNoneIsChosenThey;

  /// No description provided for @studyStatus.
  ///
  /// In ar, this message translates to:
  /// **'الحالة الدراسية'**
  String get studyStatus;

  /// No description provided for @phoneNumberOptional.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف (اختياري)'**
  String get phoneNumberOptional;

  /// No description provided for @passwordOptional.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر (اختياري)'**
  String get passwordOptional;

  /// No description provided for @ifLeftEmptyARandom.
  ///
  /// In ar, this message translates to:
  /// **'لو سيبتها فاضية بتتولّد كلمة سر عشوائية'**
  String get ifLeftEmptyARandom;

  /// No description provided for @staff.
  ///
  /// In ar, this message translates to:
  /// **'الموظفين'**
  String get staff;

  /// No description provided for @notificationsUnread.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات ({unread} غير مقروء)'**
  String notificationsUnread(Object unread);

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @markAllAsRead.
  ///
  /// In ar, this message translates to:
  /// **'تعليم الكل كمقروء'**
  String get markAllAsRead;

  /// No description provided for @noNotifications.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إشعارات'**
  String get noNotifications;

  /// No description provided for @advisorAndCoordinatorDecisionsAnd.
  ///
  /// In ar, this message translates to:
  /// **'هتظهر هنا قرارات المرشد والكنترول والدرجات الجديدة'**
  String get advisorAndCoordinatorDecisionsAnd;

  /// No description provided for @notSentYet.
  ///
  /// In ar, this message translates to:
  /// **'لم يُرسل بعد'**
  String get notSentYet;

  /// No description provided for @waitingForTheAcademicAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار المرشد الأكاديمي'**
  String get waitingForTheAcademicAdvisor;

  /// No description provided for @waitingForTheProgramCoordinator.
  ///
  /// In ar, this message translates to:
  /// **'في انتظار اعتماد الكنترول'**
  String get waitingForTheProgramCoordinator;

  /// No description provided for @deleteAnApprovedCourse.
  ///
  /// In ar, this message translates to:
  /// **'حذف مادة معتمدة'**
  String get deleteAnApprovedCourse;

  /// No description provided for @isAnApprovedCourseIn.
  ///
  /// In ar, this message translates to:
  /// **'{title} مادة معتمدة في تسجيلك. حذفها الآن سيُسجَّل كحذف أو كانسحاب حسب المواعيد الأكاديمية، ولا يمكن التراجع عنه.'**
  String isAnApprovedCourseIn(Object title);

  /// No description provided for @willBeDeletedAndYour.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف {title}، وسيعود طلبك إلى مسودة وتحتاج إلى إرساله للمرشد مرة أخرى.'**
  String willBeDeletedAndYour(Object title);

  /// No description provided for @willBeRemovedFromThe2.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف {title} من الطلب وإتاحة مكانها لطالب آخر.'**
  String willBeRemovedFromThe2(Object title);

  /// No description provided for @sendTheRequestToThe.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الطلب للمرشد'**
  String get sendTheRequestToThe;

  /// No description provided for @coursesCreditsWillBeSent.
  ///
  /// In ar, this message translates to:
  /// **'سيتم إرسال {length} مواد ({totalCredits} ساعة) إلى المرشد الأكاديمي للمراجعة.'**
  String coursesCreditsWillBeSent(Object length, Object totalCredits);

  /// No description provided for @send.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get send;

  /// No description provided for @theRequestWasSentTo.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الطلب إلى المرشد الأكاديمي'**
  String get theRequestWasSentTo;

  /// No description provided for @youHaventChosenCoursesYet.
  ///
  /// In ar, this message translates to:
  /// **'لم تختر مواد بعد'**
  String get youHaventChosenCoursesYet;

  /// No description provided for @addTheCoursesYouWant.
  ///
  /// In ar, this message translates to:
  /// **'أضف المواد التي تريد تسجيلها من قائمة المواد المتاحة'**
  String get addTheCoursesYouWant;

  /// No description provided for @browseCourses.
  ///
  /// In ar, this message translates to:
  /// **'تصفح المواد'**
  String get browseCourses;

  /// No description provided for @yourRequestHasntBeenSent.
  ///
  /// In ar, this message translates to:
  /// **'طلبك لم يُرسل بعد. راجع المواد ثم أرسله للمرشد الأكاديمي.'**
  String get yourRequestHasntBeenSent;

  /// No description provided for @yourRequestWasSentAnd.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلبك، وهو الآن عند المرشد الأكاديمي للمراجعة.'**
  String get yourRequestWasSentAnd;

  /// No description provided for @theAcademicAdvisorApprovedYour.
  ///
  /// In ar, this message translates to:
  /// **'وافق المرشد الأكاديمي على طلبك، وهو في انتظار اعتماد الكنترول.'**
  String get theAcademicAdvisorApprovedYour;

  /// No description provided for @yourRegistrationForThisSemester.
  ///
  /// In ar, this message translates to:
  /// **'تم اعتماد تسجيلك لهذا الفصل.'**
  String get yourRegistrationForThisSemester;

  /// No description provided for @yourRequestWasRejectedYou.
  ///
  /// In ar, this message translates to:
  /// **'تم رفض طلبك. يمكنك تعديل المواد وإرسال طلب جديد.'**
  String get yourRequestWasRejectedYou;

  /// No description provided for @advisorsNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة المرشد'**
  String get advisorsNote;

  /// No description provided for @deleteTheCourse.
  ///
  /// In ar, this message translates to:
  /// **'حذف المادة'**
  String get deleteTheCourse;

  /// No description provided for @totalCredits.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الساعات'**
  String get totalCredits;

  /// No description provided for @of4.
  ///
  /// In ar, this message translates to:
  /// **'{total} من {max}'**
  String of4(Object total, Object max);

  /// No description provided for @numberOfCourses.
  ///
  /// In ar, this message translates to:
  /// **'عدد المواد: {length}'**
  String numberOfCourses(Object length);

  /// No description provided for @youreAllowedOneExtraCourse.
  ///
  /// In ar, this message translates to:
  /// **'مسموح لك بمادة إضافية للتخرج بموافقة المرشد'**
  String get youreAllowedOneExtraCourse;

  /// No description provided for @sendToTheAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'إرسال للمرشد'**
  String get sendToTheAdvisor;

  /// No description provided for @yourRegistrationIsApproved.
  ///
  /// In ar, this message translates to:
  /// **'تسجيلك معتمد'**
  String get yourRegistrationIsApproved;

  /// No description provided for @theRequestHasAlreadyBeen.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الطلب بالفعل'**
  String get theRequestHasAlreadyBeen;

  /// No description provided for @welcome.
  ///
  /// In ar, this message translates to:
  /// **'مرحبًا بك'**
  String get welcome;

  /// No description provided for @welcome2.
  ///
  /// In ar, this message translates to:
  /// **'مرحبًا، {name}'**
  String welcome2(Object name);

  /// No description provided for @noGpaYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد معدل بعد'**
  String get noGpaYet;

  /// No description provided for @outOf400.
  ///
  /// In ar, this message translates to:
  /// **'من 4.00'**
  String get outOf400;

  /// No description provided for @of5.
  ///
  /// In ar, this message translates to:
  /// **'{earnedCredits} من {programTotalCredits}'**
  String of5(Object earnedCredits, Object programTotalCredits);

  /// No description provided for @academicLevel.
  ///
  /// In ar, this message translates to:
  /// **'المستوى الدراسي'**
  String get academicLevel;

  /// No description provided for @thereIsNoOpenSemester.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد فصل دراسي مفتوح حاليًا'**
  String get thereIsNoOpenSemester;

  /// No description provided for @registrationStatus.
  ///
  /// In ar, this message translates to:
  /// **'حالة التسجيل'**
  String get registrationStatus;

  /// No description provided for @youHaventStartedRegistering.
  ///
  /// In ar, this message translates to:
  /// **'لم تبدأ التسجيل'**
  String get youHaventStartedRegistering;

  /// No description provided for @numberOfCoursesCredits.
  ///
  /// In ar, this message translates to:
  /// **'عدد المواد: {length} · {totalCredits}{registration} ساعة'**
  String numberOfCoursesCredits(
    Object length,
    Object totalCredits,
    Object registration,
  );

  /// No description provided for @registerYourCourses.
  ///
  /// In ar, this message translates to:
  /// **'سجّل موادك'**
  String get registerYourCourses;

  /// No description provided for @viewTheRegistrationRequest.
  ///
  /// In ar, this message translates to:
  /// **'عرض طلب التسجيل'**
  String get viewTheRegistrationRequest;

  /// No description provided for @registrationOpensIn.
  ///
  /// In ar, this message translates to:
  /// **'يفتح التسجيل بعد {daysLabel} ({formatDate})'**
  String registrationOpensIn(Object daysLabel, Object formatDate);

  /// No description provided for @theRegistrationDeadlineHasntBeen.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحدد آخر موعد للتسجيل'**
  String get theRegistrationDeadlineHasntBeen;

  /// No description provided for @theRegistrationPeriodEndedOn.
  ///
  /// In ar, this message translates to:
  /// **'انتهت فترة التسجيل في {formatDate}'**
  String theRegistrationPeriodEndedOn(Object formatDate);

  /// No description provided for @todayIsTheLastDay2.
  ///
  /// In ar, this message translates to:
  /// **'اليوم آخر موعد للتسجيل والإضافة'**
  String get todayIsTheLastDay2;

  /// No description provided for @leftUntilTheRegistrationDeadline.
  ///
  /// In ar, this message translates to:
  /// **'متبقي {daysLabel} على آخر موعد للتسجيل ({formatDate})'**
  String leftUntilTheRegistrationDeadline(Object daysLabel, Object formatDate);

  /// No description provided for @home.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get home;

  /// No description provided for @availableCourses.
  ///
  /// In ar, this message translates to:
  /// **'المواد المتاحة'**
  String get availableCourses;

  /// No description provided for @registrationRequest.
  ///
  /// In ar, this message translates to:
  /// **'طلب التسجيل'**
  String get registrationRequest;

  /// No description provided for @studyPlan.
  ///
  /// In ar, this message translates to:
  /// **'الخطة الدراسية'**
  String get studyPlan;

  /// No description provided for @myRequest.
  ///
  /// In ar, this message translates to:
  /// **'طلبي'**
  String get myRequest;

  /// No description provided for @myPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطتي'**
  String get myPlan;

  /// No description provided for @of6.
  ///
  /// In ar, this message translates to:
  /// **'{earnedCredits} من {programCredits}'**
  String of6(Object earnedCredits, Object programCredits);

  /// No description provided for @level.
  ///
  /// In ar, this message translates to:
  /// **'المستوى'**
  String get level;

  /// No description provided for @semester2.
  ///
  /// In ar, this message translates to:
  /// **'فصل {semesterLabel}'**
  String semester2(Object semesterLabel);

  /// No description provided for @sentOn.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل في {formatDate}'**
  String sentOn(Object formatDate);

  /// No description provided for @addDeadline3.
  ///
  /// In ar, this message translates to:
  /// **'آخر موعد للإضافة {formatDate}'**
  String addDeadline3(Object formatDate);

  /// No description provided for @courses3.
  ///
  /// In ar, this message translates to:
  /// **'{length} مواد'**
  String courses3(Object length);

  /// No description provided for @aboveTheMaximumAllowed.
  ///
  /// In ar, this message translates to:
  /// **'أعلى من الحد الأقصى المسموح'**
  String get aboveTheMaximumAllowed;

  /// No description provided for @anExtraCourseForGraduation2.
  ///
  /// In ar, this message translates to:
  /// **'مادة إضافية للتخرج مسموحة'**
  String get anExtraCourseForGraduation2;

  /// No description provided for @mySections.
  ///
  /// In ar, this message translates to:
  /// **'شعبي'**
  String get mySections;

  /// No description provided for @weeklySchedule.
  ///
  /// In ar, this message translates to:
  /// **'الجدول الأسبوعي'**
  String get weeklySchedule;

  /// No description provided for @schedule.
  ///
  /// In ar, this message translates to:
  /// **'الجدول'**
  String get schedule;

  /// No description provided for @noMeetings.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواعيد'**
  String get noMeetings;

  /// No description provided for @noMeetingsHaveBeenSet.
  ///
  /// In ar, this message translates to:
  /// **'لم تُحدد مواعيد لشعبك بعد'**
  String get noMeetingsHaveBeenSet;

  /// No description provided for @noSections.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد شعب'**
  String get noSections;

  /// No description provided for @youHaventBeenAssignedTo.
  ///
  /// In ar, this message translates to:
  /// **'لم تُعيَّن على شعب في الفصل الحالي بعد'**
  String get youHaventBeenAssignedTo;

  /// No description provided for @approvedStudents.
  ///
  /// In ar, this message translates to:
  /// **'الطلاب المعتمدون: {confirmedCount}'**
  String approvedStudents(Object confirmedCount);

  /// No description provided for @capacity2.
  ///
  /// In ar, this message translates to:
  /// **'السعة: {capacity}'**
  String capacity2(Object capacity);

  /// No description provided for @selectASectionToRecord.
  ///
  /// In ar, this message translates to:
  /// **'اختر شعبة لرصد درجات طلابها'**
  String get selectASectionToRecord;

  /// No description provided for @studentRoster.
  ///
  /// In ar, this message translates to:
  /// **'كشف الطلاب'**
  String get studentRoster;

  /// No description provided for @thisSectionDoesntExist.
  ///
  /// In ar, this message translates to:
  /// **'هذه الشعبة غير موجودة'**
  String get thisSectionDoesntExist;

  /// No description provided for @theStudentIsntRegisteredIn.
  ///
  /// In ar, this message translates to:
  /// **'الطالب غير مسجل في هذه الشعبة'**
  String get theStudentIsntRegisteredIn;

  /// No description provided for @thisGradeCantBeRecorded.
  ///
  /// In ar, this message translates to:
  /// **'هذا التقدير غير متاح للرصد'**
  String get thisGradeCantBeRecorded;

  /// No description provided for @theGradeOfWasCleared.
  ///
  /// In ar, this message translates to:
  /// **'تم مسح درجة {universityCode}'**
  String theGradeOfWasCleared(Object universityCode);

  /// No description provided for @recordedFor.
  ///
  /// In ar, this message translates to:
  /// **'تم رصد {grade} لـ {universityCode}'**
  String recordedFor(Object grade, Object universityCode);

  /// No description provided for @registeredStudents.
  ///
  /// In ar, this message translates to:
  /// **'الطلاب المسجلون ({length})'**
  String registeredStudents(Object length);

  /// No description provided for @ofRecorded.
  ///
  /// In ar, this message translates to:
  /// **'رُصدت {graded} من {length}'**
  String ofRecorded(Object graded, Object length);

  /// No description provided for @noRegisteredStudents.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلاب مسجلون'**
  String get noRegisteredStudents;

  /// No description provided for @studentsAppearHereAfterTheir.
  ///
  /// In ar, this message translates to:
  /// **'الطلاب بيظهروا هنا بعد اعتماد تسجيلهم في الشعبة'**
  String get studentsAppearHereAfterTheir;

  /// No description provided for @noGrade.
  ///
  /// In ar, this message translates to:
  /// **'بدون درجة'**
  String get noGrade;

  /// No description provided for @unexpectedError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع'**
  String get unexpectedError;

  /// No description provided for @roleStudent.
  ///
  /// In ar, this message translates to:
  /// **'الطالب'**
  String get roleStudent;

  /// No description provided for @roleAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'المرشد الأكاديمي'**
  String get roleAdvisor;

  /// No description provided for @roleAdmin.
  ///
  /// In ar, this message translates to:
  /// **'الكنترول'**
  String get roleAdmin;

  /// No description provided for @roleSystemManager.
  ///
  /// In ar, this message translates to:
  /// **'IT'**
  String get roleSystemManager;

  /// No description provided for @statusUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'غير متاحة'**
  String get statusUnavailable;

  /// No description provided for @statusUnderReview.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get statusUnderReview;

  /// No description provided for @daySunday.
  ///
  /// In ar, this message translates to:
  /// **'الأحد'**
  String get daySunday;

  /// No description provided for @dayMonday.
  ///
  /// In ar, this message translates to:
  /// **'الإثنين'**
  String get dayMonday;

  /// No description provided for @dayTuesday.
  ///
  /// In ar, this message translates to:
  /// **'الثلاثاء'**
  String get dayTuesday;

  /// No description provided for @dayWednesday.
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء'**
  String get dayWednesday;

  /// No description provided for @dayThursday.
  ///
  /// In ar, this message translates to:
  /// **'الخميس'**
  String get dayThursday;

  /// No description provided for @dayFriday.
  ///
  /// In ar, this message translates to:
  /// **'الجمعة'**
  String get dayFriday;

  /// No description provided for @daySaturday.
  ///
  /// In ar, this message translates to:
  /// **'السبت'**
  String get daySaturday;

  /// No description provided for @phasePreparatory.
  ///
  /// In ar, this message translates to:
  /// **'المرحلة الإعدادية'**
  String get phasePreparatory;

  /// No description provided for @phaseBasic.
  ///
  /// In ar, this message translates to:
  /// **'المرحلة الأساسية'**
  String get phaseBasic;

  /// No description provided for @phaseSpecialized.
  ///
  /// In ar, this message translates to:
  /// **'مرحلة التخصص'**
  String get phaseSpecialized;

  /// No description provided for @yearPreparatory.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادي'**
  String get yearPreparatory;

  /// No description provided for @yearFirstSpec.
  ///
  /// In ar, this message translates to:
  /// **'أولى تخصص'**
  String get yearFirstSpec;

  /// No description provided for @yearSecondSpec.
  ///
  /// In ar, this message translates to:
  /// **'ثانية تخصص'**
  String get yearSecondSpec;

  /// No description provided for @yearThirdSpec.
  ///
  /// In ar, this message translates to:
  /// **'ثالثة تخصص'**
  String get yearThirdSpec;

  /// No description provided for @yearFourthSpec.
  ///
  /// In ar, this message translates to:
  /// **'رابعة تخصص'**
  String get yearFourthSpec;

  /// No description provided for @yearOther.
  ///
  /// In ar, this message translates to:
  /// **'مواد أخرى'**
  String get yearOther;

  /// No description provided for @termFirst.
  ///
  /// In ar, this message translates to:
  /// **'الترم الأول'**
  String get termFirst;

  /// No description provided for @termSecond.
  ///
  /// In ar, this message translates to:
  /// **'الترم الثاني'**
  String get termSecond;

  /// No description provided for @outsideStudyPlan.
  ///
  /// In ar, this message translates to:
  /// **'خارج الخطة الدراسية'**
  String get outsideStudyPlan;

  /// No description provided for @levelOne.
  ///
  /// In ar, this message translates to:
  /// **'المستوى الأول'**
  String get levelOne;

  /// No description provided for @levelTwo.
  ///
  /// In ar, this message translates to:
  /// **'المستوى الثاني'**
  String get levelTwo;

  /// No description provided for @levelThree.
  ///
  /// In ar, this message translates to:
  /// **'المستوى الثالث'**
  String get levelThree;

  /// No description provided for @levelFour.
  ///
  /// In ar, this message translates to:
  /// **'المستوى الرابع'**
  String get levelFour;

  /// No description provided for @levelFive.
  ///
  /// In ar, this message translates to:
  /// **'المستوى الخامس'**
  String get levelFive;

  /// No description provided for @semesterFall.
  ///
  /// In ar, this message translates to:
  /// **'فصل الخريف'**
  String get semesterFall;

  /// No description provided for @semesterSpring.
  ///
  /// In ar, this message translates to:
  /// **'فصل الربيع'**
  String get semesterSpring;

  /// No description provided for @semesterSummer.
  ///
  /// In ar, this message translates to:
  /// **'الفصل الصيفي'**
  String get semesterSummer;

  /// No description provided for @creditsCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{ساعة واحدة} =2{ساعتان} few{{n} ساعات} many{{n} ساعة} other{{n} ساعة}}'**
  String creditsCount(int n);

  /// No description provided for @daysCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{يوم واحد} =2{يومان} few{{n} أيام} many{{n} يومًا} other{{n} يومًا}}'**
  String daysCount(int n);

  /// No description provided for @seatsCount.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{مكان واحد} =2{مكانان} few{{n} أماكن} many{{n} مكانًا} other{{n} مكانًا}}'**
  String seatsCount(int n);

  /// No description provided for @monthJanuary.
  ///
  /// In ar, this message translates to:
  /// **'يناير'**
  String get monthJanuary;

  /// No description provided for @monthFebruary.
  ///
  /// In ar, this message translates to:
  /// **'فبراير'**
  String get monthFebruary;

  /// No description provided for @monthMarch.
  ///
  /// In ar, this message translates to:
  /// **'مارس'**
  String get monthMarch;

  /// No description provided for @monthApril.
  ///
  /// In ar, this message translates to:
  /// **'أبريل'**
  String get monthApril;

  /// No description provided for @monthMay.
  ///
  /// In ar, this message translates to:
  /// **'مايو'**
  String get monthMay;

  /// No description provided for @monthJune.
  ///
  /// In ar, this message translates to:
  /// **'يونيو'**
  String get monthJune;

  /// No description provided for @monthJuly.
  ///
  /// In ar, this message translates to:
  /// **'يوليو'**
  String get monthJuly;

  /// No description provided for @monthAugust.
  ///
  /// In ar, this message translates to:
  /// **'أغسطس'**
  String get monthAugust;

  /// No description provided for @monthSeptember.
  ///
  /// In ar, this message translates to:
  /// **'سبتمبر'**
  String get monthSeptember;

  /// No description provided for @monthOctober.
  ///
  /// In ar, this message translates to:
  /// **'أكتوبر'**
  String get monthOctober;

  /// No description provided for @monthNovember.
  ///
  /// In ar, this message translates to:
  /// **'نوفمبر'**
  String get monthNovember;

  /// No description provided for @monthDecember.
  ///
  /// In ar, this message translates to:
  /// **'ديسمبر'**
  String get monthDecember;

  /// No description provided for @timeJustNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get timeJustNow;

  /// No description provided for @minutesAgo.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{منذ دقيقة} =2{منذ دقيقتين} few{منذ {n} دقائق} many{منذ {n} دقيقة} other{منذ {n} دقيقة}}'**
  String minutesAgo(int n);

  /// No description provided for @hoursAgo.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{منذ ساعة} =2{منذ ساعتين} few{منذ {n} ساعات} many{منذ {n} ساعة} other{منذ {n} ساعة}}'**
  String hoursAgo(int n);

  /// No description provided for @daysAgo.
  ///
  /// In ar, this message translates to:
  /// **'{n, plural, =1{منذ يوم} =2{منذ يومين} few{منذ {n} أيام} many{منذ {n} يومًا} other{منذ {n} يومًا}}'**
  String daysAgo(int n);

  /// No description provided for @limitMax.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأقصى {count} ساعة'**
  String limitMax(Object count);

  /// No description provided for @limitHigh.
  ///
  /// In ar, this message translates to:
  /// **'{count} لمعدل {gpa} فأكثر'**
  String limitHigh(Object count, Object gpa);

  /// No description provided for @limitLow.
  ///
  /// In ar, this message translates to:
  /// **'{count} لمعدل أقل من {gpa}'**
  String limitLow(Object count, Object gpa);

  /// No description provided for @limitSummer.
  ///
  /// In ar, this message translates to:
  /// **'{count} صيفًا'**
  String limitSummer(Object count);

  /// No description provided for @limitSummerLow.
  ///
  /// In ar, this message translates to:
  /// **'{count} صيفًا ({low} لمعدل أقل من {gpa})'**
  String limitSummerLow(Object count, Object low, Object gpa);

  /// No description provided for @limitJoin.
  ///
  /// In ar, this message translates to:
  /// **'، و'**
  String get limitJoin;

  /// No description provided for @courseKindRegular.
  ///
  /// In ar, this message translates to:
  /// **'عادية'**
  String get courseKindRegular;

  /// No description provided for @courseKindProject.
  ///
  /// In ar, this message translates to:
  /// **'مشروع تخرج'**
  String get courseKindProject;

  /// No description provided for @courseKindTraining.
  ///
  /// In ar, this message translates to:
  /// **'تدريب'**
  String get courseKindTraining;

  /// No description provided for @courseKindZeroCredit.
  ///
  /// In ar, this message translates to:
  /// **'صفر ساعات'**
  String get courseKindZeroCredit;

  /// No description provided for @csvEmpty.
  ///
  /// In ar, this message translates to:
  /// **'الملف فارغ'**
  String get csvEmpty;

  /// No description provided for @csvMissingColumns.
  ///
  /// In ar, this message translates to:
  /// **'الملف ناقص أعمدة مطلوبة: {missing}'**
  String csvMissingColumns(Object missing);

  /// No description provided for @csvNoRows.
  ///
  /// In ar, this message translates to:
  /// **'الملف لا يحتوي على أي صفوف بعد الـ header'**
  String get csvNoRows;

  /// No description provided for @importUsersTitle.
  ///
  /// In ar, this message translates to:
  /// **'استيراد حسابات من ملف'**
  String get importUsersTitle;

  /// No description provided for @importUsersUnit.
  ///
  /// In ar, this message translates to:
  /// **'حساب'**
  String get importUsersUnit;

  /// No description provided for @importUsersHelp.
  ///
  /// In ar, this message translates to:
  /// **'أول صف فيه أسماء الأعمدة: code (الكود) و name (الاسم) مطلوبين، و program (كود البرنامج) و advisor (كود المرشد) و phone و role و password اختيارية. الطالب لازم يكون له program. لو سيبت password بتتولّد لكل حساب كلمة سر عشوائية.'**
  String get importUsersHelp;

  /// No description provided for @importCoursesTitle.
  ///
  /// In ar, this message translates to:
  /// **'استيراد مواد من ملف'**
  String get importCoursesTitle;

  /// No description provided for @importCoursesUnit.
  ///
  /// In ar, this message translates to:
  /// **'مادة'**
  String get importCoursesUnit;

  /// No description provided for @importCoursesHelp.
  ///
  /// In ar, this message translates to:
  /// **'أعمدة مطلوبة: code (الكود) و title (الاسم) و credits (الساعات). اختيارية: lecture و exercise و lab (ساعات المحاضرة والتمارين والمعمل) و kind (regular / project / training / zero_credit) و counts_in_gpa (true / false). المادة الموجودة بنفس الكود بتتحدّث بياناتها.'**
  String get importCoursesHelp;

  /// No description provided for @importPlanTitle.
  ///
  /// In ar, this message translates to:
  /// **'استيراد خطة برنامج من ملف'**
  String get importPlanTitle;

  /// No description provided for @importPlanUnit.
  ///
  /// In ar, this message translates to:
  /// **'مادة'**
  String get importPlanUnit;

  /// No description provided for @importPlanHelp.
  ///
  /// In ar, this message translates to:
  /// **'أعمدة مطلوبة: program (كود البرنامج) و course (كود المادة، لازم تكون موجودة). اختيارية: year (0 = إعدادي، 1 إلى 4 = سنين التخصص) و term (1 أو 2)، لازم يتحددوا مع بعض. phase (preparatory / basic / specialized) و requirement (compulsory / elective) و group (كود المجموعة الاختيارية، لازم تكون موجودة). لو phase فاضي بيتحدد من السنة، و requirement بيبقى elective لو فيه group.'**
  String get importPlanHelp;

  /// No description provided for @importPrerequisitesTitle.
  ///
  /// In ar, this message translates to:
  /// **'استيراد متطلبات سابقة من ملف'**
  String get importPrerequisitesTitle;

  /// No description provided for @importPrerequisitesUnit.
  ///
  /// In ar, this message translates to:
  /// **'متطلب'**
  String get importPrerequisitesUnit;

  /// No description provided for @importPrerequisitesHelp.
  ///
  /// In ar, this message translates to:
  /// **'أعمدة مطلوبة: course (المادة) و prerequisite (المتطلب السابق ليها). اختياري: min_grade (أقل تقدير للنجاح في المتطلب، الافتراضي D). الداتابيز بترفض أي متطلب دائري.'**
  String get importPrerequisitesHelp;

  /// No description provided for @importGradesTitle.
  ///
  /// In ar, this message translates to:
  /// **'استيراد درجات الطلاب من ملف'**
  String get importGradesTitle;

  /// No description provided for @importGradesUnit.
  ///
  /// In ar, this message translates to:
  /// **'درجة'**
  String get importGradesUnit;

  /// No description provided for @importGradesHelp.
  ///
  /// In ar, this message translates to:
  /// **'أعمدة مطلوبة: student (الكود الجامعي) و course (كود المادة) و year (السنة الدراسية مثل 2024/2025، أو 2024-2025) و term (fall / spring / summer، أو 1 / 2 / 3) و grade (التقدير مثل A أو B+ أو F). اختياري: percent. المادة لازم تكون في خطة برنامج الطالب، والفصل بيتعمل لو مش موجود. المعدل والساعات بيتحسبوا تلقائيًا من الدرجات.'**
  String get importGradesHelp;

  /// No description provided for @importPlanSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'ورقة خطة اللائحة'**
  String get importPlanSheetTitle;

  /// No description provided for @importPlanSheetUnit.
  ///
  /// In ar, this message translates to:
  /// **'صف'**
  String get importPlanSheetUnit;

  /// No description provided for @importPlanSheetHelp.
  ///
  /// In ar, this message translates to:
  /// **'صف لكل مادة، وأول صف أسماء الأعمدة. مطلوب: code و title و credits. year (0 = إعدادي، 1 إلى 4) و term (1 أو 2) مكان المادة في الخطة. kind (regular / project / training / zero_credit). prerequisites متطلبات المادة مفصولة بـ ; مع تقدير اختياري بعد : مثل ELE 111;EMP 012:C. min_earned_credits الحد الأدنى من الساعات المنجزة لتسجيل المادة (مثل مشروع التخرج). المجموعة الاختيارية صف type = group: code كودها و title اسمها و credits أقل ساعات مطلوبة منها، والمادة تنتمي لمجموعة بعمود group.'**
  String get importPlanSheetHelp;

  /// No description provided for @rejectRegistrationClosed.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل مغلق حاليًا'**
  String get rejectRegistrationClosed;

  /// No description provided for @rejectStudentNotActive.
  ///
  /// In ar, this message translates to:
  /// **'حالتك الدراسية لا تسمح بالتسجيل، يرجى مراجعة شئون الطلاب'**
  String get rejectStudentNotActive;

  /// No description provided for @rejectNotInStudyPlan.
  ///
  /// In ar, this message translates to:
  /// **'هذه المادة ليست ضمن الخطة الدراسية لبرنامجك'**
  String get rejectNotInStudyPlan;

  /// No description provided for @rejectAlreadyRegistered.
  ///
  /// In ar, this message translates to:
  /// **'هذه المادة مسجلة لديك بالفعل'**
  String get rejectAlreadyRegistered;

  /// No description provided for @rejectPrerequisitesNotMet.
  ///
  /// In ar, this message translates to:
  /// **'يجب النجاح في المتطلب السابق لهذه المادة بتقدير D على الأقل'**
  String get rejectPrerequisitesNotMet;

  /// No description provided for @rejectProjectNotInSummer.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تسجيل مشروع التخرج في الفصل الصيفي'**
  String get rejectProjectNotInSummer;

  /// No description provided for @rejectCreditLimitExceeded.
  ///
  /// In ar, this message translates to:
  /// **'إضافة هذه المادة تتجاوز الحد الأقصى للساعات المسموح لك'**
  String get rejectCreditLimitExceeded;

  /// No description provided for @rejectTimeConflict.
  ///
  /// In ar, this message translates to:
  /// **'موعد هذه المجموعة يتعارض مع مادة أخرى في جدولك'**
  String get rejectTimeConflict;

  /// No description provided for @rejectSectionFull.
  ///
  /// In ar, this message translates to:
  /// **'هذه المجموعة مكتملة، يمكنك الانضمام إلى قائمة الانتظار'**
  String get rejectSectionFull;

  /// No description provided for @rejectSectionNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذه المجموعة غير موجودة'**
  String get rejectSectionNotFound;

  /// No description provided for @rejectBelowMinCredits.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن أن يقل عدد ساعاتك عن الحد الأدنى للفصل'**
  String get rejectBelowMinCredits;

  /// No description provided for @rejectWithdrawDeadlinePassed.
  ///
  /// In ar, this message translates to:
  /// **'انتهى الموعد النهائي للانسحاب من المادة'**
  String get rejectWithdrawDeadlinePassed;

  /// No description provided for @rejectSectionNotFull.
  ///
  /// In ar, this message translates to:
  /// **'ما زالت هناك أماكن متاحة في هذه المجموعة، يمكنك التسجيل مباشرة'**
  String get rejectSectionNotFull;

  /// No description provided for @rejectNoDraftRequest.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلب تسجيل مفتوح لإرساله'**
  String get rejectNoDraftRequest;

  /// No description provided for @rejectEmptyRequest.
  ///
  /// In ar, this message translates to:
  /// **'لم تختر مواد بعد، أضف مواد أولًا'**
  String get rejectEmptyRequest;

  /// No description provided for @rejectNotAllowed.
  ///
  /// In ar, this message translates to:
  /// **'غير مسموح لك بتنفيذ هذه العملية'**
  String get rejectNotAllowed;

  /// No description provided for @rejectWrongStatus.
  ///
  /// In ar, this message translates to:
  /// **'تغيرت حالة الطلب، يرجى تحديث الصفحة والمحاولة مرة أخرى'**
  String get rejectWrongStatus;

  /// No description provided for @rejectNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذه المادة غير موجودة في تسجيلك'**
  String get rejectNotFound;

  /// No description provided for @rejectNotActive.
  ///
  /// In ar, this message translates to:
  /// **'هذه المادة لم تعد مسجلة لديك'**
  String get rejectNotActive;

  /// No description provided for @rejectDropped.
  ///
  /// In ar, this message translates to:
  /// **'تم حذف المادة'**
  String get rejectDropped;

  /// No description provided for @rejectWithdrawn.
  ///
  /// In ar, this message translates to:
  /// **'تم الانسحاب من المادة'**
  String get rejectWithdrawn;

  /// No description provided for @rejectSameCourse.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن أن تكون المادة متطلبًا لنفسها'**
  String get rejectSameCourse;

  /// No description provided for @rejectAlreadyExists.
  ///
  /// In ar, this message translates to:
  /// **'هذه المادة متطلب سابق بالفعل'**
  String get rejectAlreadyExists;

  /// No description provided for @rejectInvalidGrade.
  ///
  /// In ar, this message translates to:
  /// **'التقدير غير صالح؛ لازم يكون من جدول التقديرات، وللمتطلبات لازم يكون تقدير نجاح'**
  String get rejectInvalidGrade;

  /// No description provided for @rejectCycleDetected.
  ///
  /// In ar, this message translates to:
  /// **'غير مسموح: هذا المتطلب يسبب حلقة دائرية بين المواد'**
  String get rejectCycleDetected;

  /// No description provided for @rejectInvalidCode.
  ///
  /// In ar, this message translates to:
  /// **'الكود الجامعي لازم يكون حروف إنجليزية وأرقام فقط (من 3 إلى 30)'**
  String get rejectInvalidCode;

  /// No description provided for @rejectInvalidName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم مطلوب'**
  String get rejectInvalidName;

  /// No description provided for @rejectInvalidRole.
  ///
  /// In ar, this message translates to:
  /// **'الدور غير معروف'**
  String get rejectInvalidRole;

  /// No description provided for @rejectWeakPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر لازم تكون 6 أحرف على الأقل'**
  String get rejectWeakPassword;

  /// No description provided for @rejectProgramRequired.
  ///
  /// In ar, this message translates to:
  /// **'اختر البرنامج الدراسي للطالب'**
  String get rejectProgramRequired;

  /// No description provided for @rejectProgramNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذا البرنامج الدراسي غير موجود'**
  String get rejectProgramNotFound;

  /// No description provided for @rejectAdvisorNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذا المرشد الأكاديمي غير موجود'**
  String get rejectAdvisorNotFound;

  /// No description provided for @rejectCodeExists.
  ///
  /// In ar, this message translates to:
  /// **'هذا الكود مستخدم بالفعل'**
  String get rejectCodeExists;

  /// No description provided for @rejectUserNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحساب غير موجود'**
  String get rejectUserNotFound;

  /// No description provided for @rejectInvalidStatus.
  ///
  /// In ar, this message translates to:
  /// **'الحالة الدراسية غير صالحة'**
  String get rejectInvalidStatus;

  /// No description provided for @rejectNotAStudent.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل خاص بالطلاب فقط'**
  String get rejectNotAStudent;

  /// No description provided for @rejectHasRecords.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير برنامج طالب لديه درجات أو تسجيلات'**
  String get rejectHasRecords;

  /// No description provided for @rejectEmpty.
  ///
  /// In ar, this message translates to:
  /// **'الملف لا يحتوي على أي صفوف'**
  String get rejectEmpty;

  /// No description provided for @rejectTooMany.
  ///
  /// In ar, this message translates to:
  /// **'الملف كبير جدًا، الحد الأقصى 3000 صف في المرة'**
  String get rejectTooMany;

  /// No description provided for @rejectInvalidValue.
  ///
  /// In ar, this message translates to:
  /// **'إحدى القيم المُدخلة غير صالحة'**
  String get rejectInvalidValue;

  /// No description provided for @rejectInvalidKind.
  ///
  /// In ar, this message translates to:
  /// **'نوع المادة غير صالح'**
  String get rejectInvalidKind;

  /// No description provided for @rejectInvalidPhase.
  ///
  /// In ar, this message translates to:
  /// **'المرحلة غير صالحة'**
  String get rejectInvalidPhase;

  /// No description provided for @rejectInvalidRequirement.
  ///
  /// In ar, this message translates to:
  /// **'نوع المادة (إجبارية / اختيارية) غير صالح'**
  String get rejectInvalidRequirement;

  /// No description provided for @rejectInvalidSlot.
  ///
  /// In ar, this message translates to:
  /// **'السنة والترم لازم يتحددوا مع بعض أو يتسابوا فاضيين'**
  String get rejectInvalidSlot;

  /// No description provided for @rejectGroupRequired.
  ///
  /// In ar, this message translates to:
  /// **'المادة الاختيارية لازم تكون في مجموعة اختيارية'**
  String get rejectGroupRequired;

  /// No description provided for @rejectGroupNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذه المجموعة الاختيارية ليست ضمن البرنامج'**
  String get rejectGroupNotFound;

  /// No description provided for @rejectRegulationNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذه اللائحة غير موجودة'**
  String get rejectRegulationNotFound;

  /// No description provided for @rejectHasPrograms.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن حذف لائحة لها برامج، احذف برامجها أو انقلها للائحة أخرى'**
  String get rejectHasPrograms;

  /// No description provided for @rejectHasStudents.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن حذف برنامج فيه طلاب'**
  String get rejectHasStudents;

  /// No description provided for @rejectHasCourses.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن حذف مجموعة فيها مواد، انقل موادها أولًا'**
  String get rejectHasCourses;

  /// No description provided for @rejectHasEnrollments.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن إزالة المادة: طلاب البرنامج مسجلينها في الفصل الحالي'**
  String get rejectHasEnrollments;

  /// No description provided for @rejectInUse.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن حذف مادة عليها سكاشن أو درجات'**
  String get rejectInUse;

  /// No description provided for @rejectInvalidDates.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب المواعيد غير صحيح: فتح التسجيل ثم بداية الدراسة ثم الإضافة ثم الحذف ثم الانسحاب ثم نهاية الفصل'**
  String get rejectInvalidDates;

  /// No description provided for @rejectSemesterExists.
  ///
  /// In ar, this message translates to:
  /// **'هذا الفصل موجود بالفعل لنفس السنة والترم'**
  String get rejectSemesterExists;

  /// No description provided for @rejectSectionExists.
  ///
  /// In ar, this message translates to:
  /// **'رقم الشعبة هذا موجود بالفعل لنفس المادة في هذا الفصل'**
  String get rejectSectionExists;

  /// No description provided for @rejectCapacityBelowEnrolled.
  ///
  /// In ar, this message translates to:
  /// **'السعة أقل من عدد المسجلين حاليًا في الشعبة'**
  String get rejectCapacityBelowEnrolled;

  /// No description provided for @rejectInstructorNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذا المدرس غير موجود'**
  String get rejectInstructorNotFound;

  /// No description provided for @rejectInvalidMeeting.
  ///
  /// In ar, this message translates to:
  /// **'ميعاد غير صالح: تأكد من اليوم والوقت (النهاية بعد البداية) وإن المواعيد مش متداخلة'**
  String get rejectInvalidMeeting;

  /// No description provided for @rejectInstructorConflict.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد الشعبة بتتعارض مع شعبة أخرى لنفس المدرس'**
  String get rejectInstructorConflict;

  /// No description provided for @rejectRoomConflict.
  ///
  /// In ar, this message translates to:
  /// **'القاعة محجوزة في نفس الوقت لشعبة أخرى'**
  String get rejectRoomConflict;

  /// No description provided for @rejectCourseNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذه المادة غير موجودة في الكتالوج'**
  String get rejectCourseNotFound;

  /// No description provided for @rejectInvalidSemester.
  ///
  /// In ar, this message translates to:
  /// **'السنة الدراسية أو الترم غير صالح (مثال: 2024/2025 و fall)'**
  String get rejectInvalidSemester;

  /// No description provided for @rejectInvalidPackage.
  ///
  /// In ar, this message translates to:
  /// **'هذا الملف ليس نسخة كاملة صالحة من النظام'**
  String get rejectInvalidPackage;

  /// No description provided for @rejectError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع في هذا الصف'**
  String get rejectError;

  /// No description provided for @rejectRegulationNotPublished.
  ///
  /// In ar, this message translates to:
  /// **'لائحة برنامجك لم تُنشر بعد، يرجى مراجعة الـ IT'**
  String get rejectRegulationNotPublished;

  /// No description provided for @rejectMinCreditsNotMet.
  ///
  /// In ar, this message translates to:
  /// **'لم تُنجز الحد الأدنى من الساعات اللازم لتسجيل هذه المادة'**
  String get rejectMinCreditsNotMet;

  /// No description provided for @rejectEmptyPlan.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن نشر لائحة بدون خطة: أضف مواد لبرنامج واحد على الأقل'**
  String get rejectEmptyPlan;

  /// No description provided for @rejectCourseDiffers.
  ///
  /// In ar, this message translates to:
  /// **'هذا الكود لمادة موجودة باسم أو ساعات مختلفة؛ استخدم كودًا جديدًا أو عدّل المادة الموجودة أولًا'**
  String get rejectCourseDiffers;

  /// No description provided for @rejectCreditsMismatch.
  ///
  /// In ar, this message translates to:
  /// **'مجموع ساعات الخطة (الإجباري + الحد الأدنى للمجموعات الاختيارية) لا يساوي ساعات البرنامج'**
  String get rejectCreditsMismatch;

  /// No description provided for @rejectNotACoordinator.
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده مش معيد'**
  String get rejectNotACoordinator;

  /// No description provided for @rejectStudentNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذا الطالب غير موجود'**
  String get rejectStudentNotFound;

  /// No description provided for @rejectSemesterNotFound.
  ///
  /// In ar, this message translates to:
  /// **'هذا الفصل الدراسي غير موجود'**
  String get rejectSemesterNotFound;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @csvListJoin.
  ///
  /// In ar, this message translates to:
  /// **' و '**
  String get csvListJoin;

  /// No description provided for @sectionProblemsSuffix.
  ///
  /// In ar, this message translates to:
  /// **' ({failed} فيها مشاكل)'**
  String sectionProblemsSuffix(Object failed);

  /// No description provided for @ofMaxSuffix.
  ///
  /// In ar, this message translates to:
  /// **' من {max}'**
  String ofMaxSuffix(Object max);

  /// No description provided for @transcriptTitle.
  ///
  /// In ar, this message translates to:
  /// **'كشف الدرجات'**
  String get transcriptTitle;

  /// No description provided for @transcriptOpen.
  ///
  /// In ar, this message translates to:
  /// **'كشف الدرجات'**
  String get transcriptOpen;

  /// No description provided for @transcriptPrint.
  ///
  /// In ar, this message translates to:
  /// **'طباعة'**
  String get transcriptPrint;

  /// No description provided for @transcriptSavePdf.
  ///
  /// In ar, this message translates to:
  /// **'حفظ PDF'**
  String get transcriptSavePdf;

  /// No description provided for @transcriptSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ كشف الدرجات'**
  String get transcriptSaved;

  /// No description provided for @transcriptPrintFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تجهيز ملف كشف الدرجات'**
  String get transcriptPrintFailed;

  /// No description provided for @transcriptUniversity.
  ///
  /// In ar, this message translates to:
  /// **'الجامعة الحديثة للتكنولوجيا والمعلومات — كلية الهندسة'**
  String get transcriptUniversity;

  /// No description provided for @transcriptIssued.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإصدار: {date}'**
  String transcriptIssued(Object date);

  /// No description provided for @transcriptDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'صادر من نظام تسجيل المواد، ولا يغني عن الشهادة الرسمية المختومة من شئون الطلاب.'**
  String get transcriptDisclaimer;

  /// No description provided for @transcriptPage.
  ///
  /// In ar, this message translates to:
  /// **'صفحة {page} من {pages}'**
  String transcriptPage(Object page, Object pages);

  /// No description provided for @transcriptName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الطالب'**
  String get transcriptName;

  /// No description provided for @transcriptCode.
  ///
  /// In ar, this message translates to:
  /// **'الكود الجامعي'**
  String get transcriptCode;

  /// No description provided for @transcriptProgram.
  ///
  /// In ar, this message translates to:
  /// **'البرنامج'**
  String get transcriptProgram;

  /// No description provided for @transcriptRegulation.
  ///
  /// In ar, this message translates to:
  /// **'اللائحة'**
  String get transcriptRegulation;

  /// No description provided for @transcriptAdmission.
  ///
  /// In ar, this message translates to:
  /// **'فصل الالتحاق'**
  String get transcriptAdmission;

  /// No description provided for @transcriptStatus.
  ///
  /// In ar, this message translates to:
  /// **'الحالة الدراسية'**
  String get transcriptStatus;

  /// No description provided for @transcriptLevel.
  ///
  /// In ar, this message translates to:
  /// **'المستوى'**
  String get transcriptLevel;

  /// No description provided for @transcriptGpa.
  ///
  /// In ar, this message translates to:
  /// **'المعدل التراكمي'**
  String get transcriptGpa;

  /// No description provided for @transcriptEarned.
  ///
  /// In ar, this message translates to:
  /// **'الساعات المجتازة'**
  String get transcriptEarned;

  /// No description provided for @transcriptEarnedOf.
  ///
  /// In ar, this message translates to:
  /// **'{earned} من {total}'**
  String transcriptEarnedOf(Object earned, Object total);

  /// No description provided for @transcriptCourseCode.
  ///
  /// In ar, this message translates to:
  /// **'الكود'**
  String get transcriptCourseCode;

  /// No description provided for @transcriptCourseTitle.
  ///
  /// In ar, this message translates to:
  /// **'المادة'**
  String get transcriptCourseTitle;

  /// No description provided for @transcriptCredits.
  ///
  /// In ar, this message translates to:
  /// **'الساعات'**
  String get transcriptCredits;

  /// No description provided for @transcriptGrade.
  ///
  /// In ar, this message translates to:
  /// **'التقدير'**
  String get transcriptGrade;

  /// No description provided for @transcriptPoints.
  ///
  /// In ar, this message translates to:
  /// **'النقاط'**
  String get transcriptPoints;

  /// No description provided for @transcriptSemesterGpa.
  ///
  /// In ar, this message translates to:
  /// **'المعدل الفصلي: {gpa}'**
  String transcriptSemesterGpa(Object gpa);

  /// No description provided for @transcriptCumulativeGpa.
  ///
  /// In ar, this message translates to:
  /// **'المعدل التراكمي: {gpa}'**
  String transcriptCumulativeGpa(Object gpa);

  /// No description provided for @transcriptSemesterCredits.
  ///
  /// In ar, this message translates to:
  /// **'الساعات المجتازة: {earned} من {attempted}'**
  String transcriptSemesterCredits(Object earned, Object attempted);

  /// No description provided for @transcriptInProgress.
  ///
  /// In ar, this message translates to:
  /// **'لم تُرصد'**
  String get transcriptInProgress;

  /// No description provided for @transcriptImprovement.
  ///
  /// In ar, this message translates to:
  /// **'تحسين'**
  String get transcriptImprovement;

  /// No description provided for @transcriptEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد درجات مرصودة بعد'**
  String get transcriptEmpty;

  /// No description provided for @regAcademicRules.
  ///
  /// In ar, this message translates to:
  /// **'القواعد الأكاديمية'**
  String get regAcademicRules;

  /// No description provided for @regWarningThreshold.
  ///
  /// In ar, this message translates to:
  /// **'حد الإنذار الأكاديمي'**
  String get regWarningThreshold;

  /// No description provided for @regWarningHelp.
  ///
  /// In ar, this message translates to:
  /// **'المعدل الفصلي الأقل منه بيتسجل إنذار'**
  String get regWarningHelp;

  /// No description provided for @regLevelThresholds.
  ///
  /// In ar, this message translates to:
  /// **'نسب الساعات المجتازة للمستويات'**
  String get regLevelThresholds;

  /// No description provided for @regLevelUpTo.
  ///
  /// In ar, this message translates to:
  /// **'المستوى {level} حتى %'**
  String regLevelUpTo(Object level);

  /// No description provided for @regLevelsHelp.
  ///
  /// In ar, this message translates to:
  /// **'المستوى الخامس هو أي نسبة أعلى من الرابع.'**
  String get regLevelsHelp;

  /// No description provided for @regLevelsInvalid.
  ///
  /// In ar, this message translates to:
  /// **'النسب لازم تكون تصاعدية بين 1 و 99'**
  String get regLevelsInvalid;

  /// No description provided for @regRulesLabel.
  ///
  /// In ar, this message translates to:
  /// **'إنذار تحت {gpa} · المستويات {levels}%'**
  String regRulesLabel(Object gpa, Object levels);

  /// No description provided for @importXlsOld.
  ///
  /// In ar, this message translates to:
  /// **'ملفات .xls القديمة مش مدعومة. افتح الملف في Excel واحفظه بصيغة Excel Workbook (.xlsx) أو CSV.'**
  String get importXlsOld;

  /// No description provided for @importXlsxInvalid.
  ///
  /// In ar, this message translates to:
  /// **'تعذر قراءة ملف Excel. اتأكد إنه مش تالف ومحفوظ بصيغة .xlsx وجرّب تاني.'**
  String get importXlsxInvalid;

  /// No description provided for @importSheet.
  ///
  /// In ar, this message translates to:
  /// **'الورقة'**
  String get importSheet;

  /// No description provided for @importSheetRows.
  ///
  /// In ar, this message translates to:
  /// **'{name} ({count} صف)'**
  String importSheetRows(String name, int count);

  /// No description provided for @importMatchColumns.
  ///
  /// In ar, this message translates to:
  /// **'مطابقة الأعمدة'**
  String get importMatchColumns;

  /// No description provided for @importHideColumns.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء مطابقة الأعمدة'**
  String get importHideColumns;

  /// No description provided for @importMatchHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختار من ملفك العمود المقابل لكل حقل. الحقول اللي عليها * مطلوبة، والباقي اختياري.'**
  String get importMatchHelp;

  /// No description provided for @importColumnNone.
  ///
  /// In ar, this message translates to:
  /// **'— مش موجود في الملف —'**
  String get importColumnNone;

  /// No description provided for @importColumnN.
  ///
  /// In ar, this message translates to:
  /// **'عمود {n}'**
  String importColumnN(int n);

  /// No description provided for @importFormatsHint.
  ///
  /// In ar, this message translates to:
  /// **'بيقبل ملف Excel (.xlsx) أو CSV، وأول صف فيه أسماء الأعمدة. لو أسماء الأعمدة مختلفة (زي ملف متصدّر من Oracle) اختارها من «مطابقة الأعمدة».'**
  String get importFormatsHint;

  /// No description provided for @downloadExcelTemplate.
  ///
  /// In ar, this message translates to:
  /// **'تحميل نموذج Excel'**
  String get downloadExcelTemplate;

  /// No description provided for @rejectImprovementLimitReached.
  ///
  /// In ar, this message translates to:
  /// **'استنفدت عدد مرات التحسين المسموح بيها في لائحتك'**
  String get rejectImprovementLimitReached;

  /// No description provided for @rejectGradeNotInRegulation.
  ///
  /// In ar, this message translates to:
  /// **'التقدير ده مش موجود في لائحة الطالب'**
  String get rejectGradeNotInRegulation;

  /// No description provided for @rejectRetakeGradeCapped.
  ///
  /// In ar, this message translates to:
  /// **'الطالب رسب في المادة دي قبل كده، ولائحته بتحدد أقصى تقدير للإعادة'**
  String get rejectRetakeGradeCapped;

  /// No description provided for @regGradingRules.
  ///
  /// In ar, this message translates to:
  /// **'قواعد التقديرات'**
  String get regGradingRules;

  /// No description provided for @regGradeLetters.
  ///
  /// In ar, this message translates to:
  /// **'التقديرات المستخدمة في اللائحة'**
  String get regGradeLetters;

  /// No description provided for @regGradeLettersHelp.
  ///
  /// In ar, this message translates to:
  /// **'الدرجة اللي مش هنا مش هتترصد لطلاب اللائحة دي'**
  String get regGradeLettersHelp;

  /// No description provided for @regGradeLettersInvalid.
  ///
  /// In ar, this message translates to:
  /// **'لازم تختار F وتقدير نجاح واحد على الأقل'**
  String get regGradeLettersInvalid;

  /// No description provided for @regRetakeCap.
  ///
  /// In ar, this message translates to:
  /// **'أقصى تقدير للمادة المعادة بعد الرسوب'**
  String get regRetakeCap;

  /// No description provided for @regNoCap.
  ///
  /// In ar, this message translates to:
  /// **'من غير حد'**
  String get regNoCap;

  /// No description provided for @regMaxImprovements.
  ///
  /// In ar, this message translates to:
  /// **'أقصى عدد مرات تحسين خلال الدراسة'**
  String get regMaxImprovements;

  /// No description provided for @regMaxImprovementsHelp.
  ///
  /// In ar, this message translates to:
  /// **'فاضي = من غير حد'**
  String get regMaxImprovementsHelp;

  /// No description provided for @regGradingLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعادة بعد الرسوب: {cap} · مرات التحسين: {improvements}'**
  String regGradingLabel(Object cap, Object improvements);

  /// No description provided for @regUnlimited.
  ///
  /// In ar, this message translates to:
  /// **'مفتوح'**
  String get regUnlimited;

  /// No description provided for @courseMinEarnedCredits.
  ///
  /// In ar, this message translates to:
  /// **'أقل ساعات منجزة لتسجيلها (اختياري)'**
  String get courseMinEarnedCredits;

  /// No description provided for @courseMinEarnedCreditsHelp.
  ///
  /// In ar, this message translates to:
  /// **'زي مشروع التخرج. فاضي = مفيش شرط'**
  String get courseMinEarnedCreditsHelp;

  /// No description provided for @courseSharedWarning.
  ///
  /// In ar, this message translates to:
  /// **'المادة دي في خطة: {programs}. أي تعديل في بياناتها هيظهر في كل الخطط دي.'**
  String courseSharedWarning(Object programs);

  /// No description provided for @semGradesButton.
  ///
  /// In ar, this message translates to:
  /// **'رصد فصل كامل'**
  String get semGradesButton;

  /// No description provided for @semGradesTitle.
  ///
  /// In ar, this message translates to:
  /// **'رصد درجات فصل كامل'**
  String get semGradesTitle;

  /// No description provided for @semGradesHelp.
  ///
  /// In ar, this message translates to:
  /// **'اختار الفصل، وحط تقدير قدام كل مادة درسها الطالب فيه. المواد اللي من غير تقدير مش هتتسجل.'**
  String get semGradesHelp;

  /// No description provided for @semGradesOnlyRemaining.
  ///
  /// In ar, this message translates to:
  /// **'اللي لسه ما نجحش فيها بس'**
  String get semGradesOnlyRemaining;

  /// No description provided for @semGradesAllPlan.
  ///
  /// In ar, this message translates to:
  /// **'كل الخطة'**
  String get semGradesAllPlan;

  /// No description provided for @semGradesPlace.
  ///
  /// In ar, this message translates to:
  /// **'مكانها في الخطة'**
  String get semGradesPlace;

  /// No description provided for @semGradesSearch.
  ///
  /// In ar, this message translates to:
  /// **'دور بكود المادة أو اسمها'**
  String get semGradesSearch;

  /// No description provided for @semGradesNone.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مواد بالشروط دي'**
  String get semGradesNone;

  /// No description provided for @semGradesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{لسه ما اخترتش تقديرات} =1{هتترصد مادة واحدة} =2{هيترصد مادتين} few{هيترصد {count} مواد} other{هيترصد {count} مادة}}'**
  String semGradesCount(num count);

  /// No description provided for @semGradesSaved.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{اترصدت مادة واحدة} =2{اترصدت مادتين} few{اترصدت {count} مواد} other{اترصدت {count} مادة}}'**
  String semGradesSaved(num count);

  /// No description provided for @semGradesFailed.
  ///
  /// In ar, this message translates to:
  /// **'مفيش ولا درجة اتسجلت: صحح المواد اللي باللون الأحمر وجرب تاني'**
  String get semGradesFailed;

  /// No description provided for @semGradesExisting.
  ///
  /// In ar, this message translates to:
  /// **'مرصود في الفصل ده: {grade}'**
  String semGradesExisting(Object grade);

  /// No description provided for @semGradesNoGrade.
  ///
  /// In ar, this message translates to:
  /// **'—'**
  String get semGradesNoGrade;

  /// No description provided for @roleDescStudent.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل المواد ومتابعة طلبك وخطتك ودرجاتك'**
  String get roleDescStudent;

  /// No description provided for @roleDescAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة طلبات طلابك والموافقة عليها أو رفضها، وشعبك ورصد درجاتها'**
  String get roleDescAdvisor;

  /// No description provided for @roleDescAdmin.
  ///
  /// In ar, this message translates to:
  /// **'تشغيل الفصل: الاعتماد النهائي للطلبات، والفصول والشعب والدرجات واللوائح'**
  String get roleDescAdmin;

  /// No description provided for @roleDescSystemManager.
  ///
  /// In ar, this message translates to:
  /// **'الحسابات واللوائح والخطط ونقل البيانات'**
  String get roleDescSystemManager;

  /// No description provided for @youAreSignedInAs.
  ///
  /// In ar, this message translates to:
  /// **'داخل بحساب'**
  String get youAreSignedInAs;

  /// No description provided for @treeNothingLinked.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مواد مرتبطة ببعض في الخطة دي'**
  String get treeNothingLinked;

  /// No description provided for @treeTapHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على أي مادة عشان تشوف سلسلتها'**
  String get treeTapHint;

  /// No description provided for @treeUnlocksCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{بتفتح مادة واحدة} =2{بتفتح مادتين} few{بتفتح {count} مواد} other{بتفتح {count} مادة}}'**
  String treeUnlocksCount(int count);

  /// No description provided for @treeSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'دوّر على مادة بالكود أو الاسم'**
  String get treeSearchHint;

  /// No description provided for @treeZoomOut.
  ///
  /// In ar, this message translates to:
  /// **'تصغير'**
  String get treeZoomOut;

  /// No description provided for @treeZoomIn.
  ///
  /// In ar, this message translates to:
  /// **'تكبير'**
  String get treeZoomIn;

  /// No description provided for @treeFit.
  ///
  /// In ar, this message translates to:
  /// **'الشجرة كلها في الشاشة'**
  String get treeFit;

  /// No description provided for @treeOnlyLinked.
  ///
  /// In ar, this message translates to:
  /// **'المواد المرتبطة بس'**
  String get treeOnlyLinked;

  /// No description provided for @treeLegendBefore.
  ///
  /// In ar, this message translates to:
  /// **'لازم تتنجح قبلها'**
  String get treeLegendBefore;

  /// No description provided for @treeLegendAfter.
  ///
  /// In ar, this message translates to:
  /// **'بتفتحها'**
  String get treeLegendAfter;

  /// No description provided for @treeRequires.
  ///
  /// In ar, this message translates to:
  /// **'محتاجة قبلها'**
  String get treeRequires;

  /// No description provided for @treeUnlocks.
  ///
  /// In ar, this message translates to:
  /// **'بتفتح المواد دي'**
  String get treeUnlocks;

  /// No description provided for @treeDetails.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get treeDetails;

  /// No description provided for @treeManage.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المتطلبات'**
  String get treeManage;

  /// No description provided for @viewTree.
  ///
  /// In ar, this message translates to:
  /// **'شجرة المواد'**
  String get viewTree;

  /// No description provided for @viewGrid.
  ///
  /// In ar, this message translates to:
  /// **'جدول الخطة'**
  String get viewGrid;

  /// No description provided for @viewList.
  ///
  /// In ar, this message translates to:
  /// **'قائمة'**
  String get viewList;

  /// No description provided for @legendPassed.
  ///
  /// In ar, this message translates to:
  /// **'نجحت فيها'**
  String get legendPassed;

  /// No description provided for @legendFailed.
  ///
  /// In ar, this message translates to:
  /// **'راسب'**
  String get legendFailed;

  /// No description provided for @wizStepReview.
  ///
  /// In ar, this message translates to:
  /// **'المراجعة والإنشاء'**
  String get wizStepReview;

  /// No description provided for @wizRegulationHint.
  ///
  /// In ar, this message translates to:
  /// **'كود اللائحة واسمها ونظام الدراسة فيها وعدد موادها. اللائحة بتتعمل مسودة ومش بتظهر للطلاب لحد ما تنشرها.'**
  String get wizRegulationHint;

  /// No description provided for @wizLimitsHint.
  ///
  /// In ar, this message translates to:
  /// **'أقصى ساعات يسجلها الطالب في الترم حسب معدله. القيم جاهزة بالحدود المعتادة، والحقول الاختيارية الفاضية معناها الحد العادي.'**
  String get wizLimitsHint;

  /// No description provided for @wizProgramHint.
  ///
  /// In ar, this message translates to:
  /// **'أول برنامج في اللائحة، وإجمالي ساعات التخرج بتاعه. تقدر تضيف برامج تانية بعدين.'**
  String get wizProgramHint;

  /// No description provided for @wizReviewHint.
  ///
  /// In ar, this message translates to:
  /// **'راجع البيانات، وبعدين اعمل فحص. الفحص مبيضيفش حاجة، والإنشاء بيحصل بعد ما الفحص ينجح.'**
  String get wizReviewHint;

  /// No description provided for @wizStepOf.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {step} من {total}'**
  String wizStepOf(int step, int total);

  /// No description provided for @wizBack.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get wizBack;

  /// No description provided for @wizNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get wizNext;

  /// No description provided for @wizNoFile.
  ///
  /// In ar, this message translates to:
  /// **'لسه مختارتش ملف الخطة'**
  String get wizNoFile;

  /// No description provided for @wizEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get wizEdit;

  /// No description provided for @studySystem.
  ///
  /// In ar, this message translates to:
  /// **'نظام الدراسة'**
  String get studySystem;

  /// No description provided for @studySystemCreditHours.
  ///
  /// In ar, this message translates to:
  /// **'الساعات المعتمدة'**
  String get studySystemCreditHours;

  /// No description provided for @studySystemSemesters.
  ///
  /// In ar, this message translates to:
  /// **'فصلي (مواد كل فصل محددة)'**
  String get studySystemSemesters;

  /// No description provided for @studySystemAnnual.
  ///
  /// In ar, this message translates to:
  /// **'سنوي'**
  String get studySystemAnnual;

  /// No description provided for @regulationCourseCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد مواد اللائحة'**
  String get regulationCourseCount;

  /// No description provided for @regulationCourseCountHelp.
  ///
  /// In ar, this message translates to:
  /// **'عدد المواد في ورقة الخطة (من غير صفوف المجموعات)، والفحص بيتأكد إنه مطابق'**
  String get regulationCourseCountHelp;

  /// No description provided for @regulationCoursesN.
  ///
  /// In ar, this message translates to:
  /// **'{count} مادة'**
  String regulationCoursesN(Object count);

  /// No description provided for @planCourseCountLine.
  ///
  /// In ar, this message translates to:
  /// **'عدد المواد في الورقة {count} من {expected}'**
  String planCourseCountLine(Object count, Object expected);

  /// No description provided for @rejectCourseCountMismatch.
  ///
  /// In ar, this message translates to:
  /// **'عدد المواد في ورقة الخطة مختلف عن عدد مواد اللائحة'**
  String get rejectCourseCountMismatch;

  /// No description provided for @rejectInvalidSystem.
  ///
  /// In ar, this message translates to:
  /// **'نظام الدراسة غير معروف'**
  String get rejectInvalidSystem;

  /// No description provided for @rejectInvalidCourseCount.
  ///
  /// In ar, this message translates to:
  /// **'عدد المواد لازم يكون من 1 لـ 500'**
  String get rejectInvalidCourseCount;

  /// No description provided for @backToList.
  ///
  /// In ar, this message translates to:
  /// **'رجوع للقائمة'**
  String get backToList;

  /// No description provided for @browseList.
  ///
  /// In ar, this message translates to:
  /// **'القائمة'**
  String get browseList;

  /// No description provided for @treeEditPlacement.
  ///
  /// In ar, this message translates to:
  /// **'تعديل مكانها في الخطة'**
  String get treeEditPlacement;

  /// No description provided for @planTreeCompulsory.
  ///
  /// In ar, this message translates to:
  /// **'إجباري'**
  String get planTreeCompulsory;

  /// No description provided for @planTreeElectiveIn.
  ///
  /// In ar, this message translates to:
  /// **'اختياري · {group}'**
  String planTreeElectiveIn(Object group);

  /// No description provided for @planTreeNoPlace.
  ///
  /// In ar, this message translates to:
  /// **'من غير سنة في الخطة'**
  String get planTreeNoPlace;

  /// No description provided for @sheetReviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الورقة'**
  String get sheetReviewTitle;

  /// No description provided for @sheetReviewClean.
  ///
  /// In ar, this message translates to:
  /// **'الورقة سليمة، مفيش أخطاء ولا لبس'**
  String get sheetReviewClean;

  /// No description provided for @sheetReviewErrors.
  ///
  /// In ar, this message translates to:
  /// **'{count} أخطاء لازم تتصلح في الملف قبل ما تكمل'**
  String sheetReviewErrors(Object count);

  /// No description provided for @sheetReviewWarnings.
  ///
  /// In ar, this message translates to:
  /// **'{count} ملاحظات راجعها (مش بتمنعك تكمل)'**
  String sheetReviewWarnings(Object count);

  /// No description provided for @sheetReviewSummary.
  ///
  /// In ar, this message translates to:
  /// **'{courses} مادة · {groups} مجموعة اختيارية · {credits} ساعة تخرج'**
  String sheetReviewSummary(Object courses, Object groups, Object credits);

  /// No description provided for @sheetReviewTrainings.
  ///
  /// In ar, this message translates to:
  /// **'{count} تدريب/مادة صفر ساعات (برا ساعات التخرج)'**
  String sheetReviewTrainings(Object count);

  /// No description provided for @sheetReviewRow.
  ///
  /// In ar, this message translates to:
  /// **'صف {row}'**
  String sheetReviewRow(Object row);

  /// No description provided for @sheetIssueMissingCode.
  ///
  /// In ar, this message translates to:
  /// **'صف من غير كود'**
  String get sheetIssueMissingCode;

  /// No description provided for @sheetIssueMissingTitle.
  ///
  /// In ar, this message translates to:
  /// **'{code}: من غير اسم'**
  String sheetIssueMissingTitle(Object code);

  /// No description provided for @sheetIssueDuplicateCode.
  ///
  /// In ar, this message translates to:
  /// **'{code} متكرر (أول مرة في صف {first})'**
  String sheetIssueDuplicateCode(Object code, Object first);

  /// No description provided for @sheetIssueDuplicateGroup.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة {code} متكررة'**
  String sheetIssueDuplicateGroup(Object code);

  /// No description provided for @sheetIssueBadCredits.
  ///
  /// In ar, this message translates to:
  /// **'{code}: الساعات مش رقم صحيح'**
  String sheetIssueBadCredits(Object code);

  /// No description provided for @sheetIssueBadYear.
  ///
  /// In ar, this message translates to:
  /// **'{code}: السنة لازم تبقى من 0 (إعدادي) لـ 4'**
  String sheetIssueBadYear(Object code);

  /// No description provided for @sheetIssueBadTerm.
  ///
  /// In ar, this message translates to:
  /// **'{code}: الترم لازم يبقى 1 أو 2 (أو 3 للصيفي)'**
  String sheetIssueBadTerm(Object code);

  /// No description provided for @sheetIssueBadPhase.
  ///
  /// In ar, this message translates to:
  /// **'{code}: المرحلة لازم تبقى إعدادي أو أساسي أو تخصصي'**
  String sheetIssueBadPhase(Object code);

  /// No description provided for @sheetIssueUnknownGroup.
  ///
  /// In ar, this message translates to:
  /// **'{code}: المجموعة {group} مش متعرّفة في الورقة'**
  String sheetIssueUnknownGroup(Object code, Object group);

  /// No description provided for @sheetIssueSelfPrerequisite.
  ///
  /// In ar, this message translates to:
  /// **'{code} متطلب لنفسه'**
  String sheetIssueSelfPrerequisite(Object code);

  /// No description provided for @sheetIssueCycle.
  ///
  /// In ar, this message translates to:
  /// **'متطلبات دائرية: {chain}'**
  String sheetIssueCycle(Object chain);

  /// No description provided for @sheetIssuePrerequisiteOutside.
  ///
  /// In ar, this message translates to:
  /// **'{code}: المتطلب {prerequisite} مش في الورقة (لازم يكون موجود قبل كده في النظام)'**
  String sheetIssuePrerequisiteOutside(Object code, Object prerequisite);

  /// No description provided for @sheetIssuePrerequisiteNotEarlier.
  ///
  /// In ar, this message translates to:
  /// **'{code}: متطلبها {prerequisite} في نفس الترم أو بعدها في الخطة'**
  String sheetIssuePrerequisiteNotEarlier(Object code, Object prerequisite);

  /// No description provided for @sheetIssueEmptyGroup.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة {code} مفيهاش مواد لسه'**
  String sheetIssueEmptyGroup(Object code);

  /// No description provided for @sheetIssueGroupShort.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة الاختيارية {code}: مجموع ساعات موادها في الورقة {available} بس، والطالب لازم ياخد منها {required}. ضيف مواد للمجموعة، أو صحح الحد الأدنى في صف المجموعة (عمود credits).'**
  String sheetIssueGroupShort(Object code, Object available, Object required);

  /// No description provided for @sheetIssuePlaceholderCode.
  ///
  /// In ar, this message translates to:
  /// **'{code}: الكود شكله مؤقت، اتأكد من الكود الحقيقي'**
  String sheetIssuePlaceholderCode(Object code);

  /// No description provided for @sheetIssueNoPlace.
  ///
  /// In ar, this message translates to:
  /// **'{count} مادة إجبارية من غير سنة في الخطة (زي {examples})'**
  String sheetIssueNoPlace(Object count, Object examples);

  /// No description provided for @wizFilledFromSheet.
  ///
  /// In ar, this message translates to:
  /// **'اتملى من الورقة، راجعه'**
  String get wizFilledFromSheet;

  /// No description provided for @wizSheetFirstHint.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بورقة الخطة (Excel أو CSV). هنراجعها على طول ونملالك منها عدد المواد وساعات التخرج، وبعدها تكمل بيانات اللائحة.'**
  String get wizSheetFirstHint;

  /// No description provided for @newProgramWithAPlan.
  ///
  /// In ar, this message translates to:
  /// **'برنامج جديد بخطته'**
  String get newProgramWithAPlan;

  /// No description provided for @wizUnderRegulation.
  ///
  /// In ar, this message translates to:
  /// **'تحت لائحة {regulation}'**
  String wizUnderRegulation(Object regulation);

  /// No description provided for @wizProgramSheetHint.
  ///
  /// In ar, this message translates to:
  /// **'ارفع ورقة خطة البرنامج ده (Excel أو CSV). هنراجعها على طول ونملالك منها ساعات التخرج، وبعدها تكمل بيانات البرنامج. المواد الموجودة قبل كده بنفس الكود (في برنامج أو لائحة تانية) بتتعاد استخدامها.'**
  String get wizProgramSheetHint;

  /// No description provided for @wizProgramUnderHint.
  ///
  /// In ar, this message translates to:
  /// **'البرنامج هيتضاف للائحة {regulation} ويمشي على حدود ساعاتها وقواعدها. كل برنامج له خطته وساعات تخرجه.'**
  String wizProgramUnderHint(Object regulation);

  /// No description provided for @createTheProgram.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء البرنامج'**
  String get createTheProgram;

  /// No description provided for @theProgramWasCreatedWithPlan.
  ///
  /// In ar, this message translates to:
  /// **'اتعمل البرنامج بخطته'**
  String get theProgramWasCreatedWithPlan;

  /// No description provided for @sheetIssueSampleTemplate.
  ///
  /// In ar, this message translates to:
  /// **'الملف ده هو النموذج (مثال بيوضح شكل الأعمدة)، مش ورقة خطة برنامج. ارفع ورقة خطة البرنامج نفسها، زي الملفات الجاهزة في docs/regulations.'**
  String get sheetIssueSampleTemplate;

  /// No description provided for @prerequisitesOfProgram.
  ///
  /// In ar, this message translates to:
  /// **'متطلبات المادة في برنامج {program}. نفس المادة ممكن متطلباتها تختلف في برنامج تاني.'**
  String prerequisitesOfProgram(Object program);

  /// No description provided for @studentsNoteOnRequest.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة الطالب'**
  String get studentsNoteOnRequest;

  /// No description provided for @notesOnTheRequest.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات على الطلب'**
  String get notesOnTheRequest;

  /// No description provided for @noNotesOnTheRequest.
  ///
  /// In ar, this message translates to:
  /// **'مفيش ملاحظات: الطلب ماشي مع خطة الطالب'**
  String get noNotesOnTheRequest;

  /// No description provided for @requestNoteOverLimit.
  ///
  /// In ar, this message translates to:
  /// **'الساعات ({credits}) أكتر من الحد المسموح ({limit})'**
  String requestNoteOverLimit(Object credits, Object limit);

  /// No description provided for @requestNoteBelowMin.
  ///
  /// In ar, this message translates to:
  /// **'الساعات ({credits}) أقل من الحد الأدنى ({minimum})'**
  String requestNoteBelowMin(Object credits, Object minimum);

  /// No description provided for @requestNoteImprovement.
  ///
  /// In ar, this message translates to:
  /// **'تحسين لمواد نجح فيها: {codes}'**
  String requestNoteImprovement(Object codes);

  /// No description provided for @requestNoteRetake.
  ///
  /// In ar, this message translates to:
  /// **'إعادة لمواد رسب فيها: {codes}'**
  String requestNoteRetake(Object codes);

  /// No description provided for @requestNoteFailedNotRegistered.
  ///
  /// In ar, this message translates to:
  /// **'راسب في مواد متاحة الترم ده ومش في الطلب: {codes}'**
  String requestNoteFailedNotRegistered(Object codes);

  /// No description provided for @requestNoteSkippedCompulsory.
  ///
  /// In ar, this message translates to:
  /// **'مواد إجبارية من ترم أقدم متاحة ومتطلباتها مستوفاة ومش في الطلب: {codes}'**
  String requestNoteSkippedCompulsory(Object codes);

  /// No description provided for @requestNoteLowGpa.
  ///
  /// In ar, this message translates to:
  /// **'المعدل ({gpa}) أقل من حد الإنذار ({threshold})'**
  String requestNoteLowGpa(Object gpa, Object threshold);

  /// No description provided for @requestNoteWarnings.
  ///
  /// In ar, this message translates to:
  /// **'عليه إنذارات أكاديمية: {count}'**
  String requestNoteWarnings(Object count);

  /// No description provided for @requestNoteMayGraduate.
  ///
  /// In ar, this message translates to:
  /// **'ممكن يتخرج بالطلب ده: {credits} من {total} ساعة'**
  String requestNoteMayGraduate(Object credits, Object total);

  /// No description provided for @noteToTheAdvisorOptional.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة للمرشد (اختياري)'**
  String get noteToTheAdvisorOptional;

  /// No description provided for @noteToTheAdvisorHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلًا: محتاج المادة دي عشان التخرج'**
  String get noteToTheAdvisorHint;

  /// No description provided for @rejectAdvisorFull.
  ///
  /// In ar, this message translates to:
  /// **'المرشد ده وصل لأقصى عدد طلاب في الإشراف'**
  String get rejectAdvisorFull;

  /// No description provided for @rejectCapacityBelowAssigned.
  ///
  /// In ar, this message translates to:
  /// **'العدد أقل من عدد الطلاب اللي معاه دلوقتي'**
  String get rejectCapacityBelowAssigned;

  /// No description provided for @rejectNotAnAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'الحساب ده مش مرشد أكاديمي'**
  String get rejectNotAnAdvisor;

  /// No description provided for @advisingLoad.
  ///
  /// In ar, this message translates to:
  /// **'الإشراف الأكاديمي'**
  String get advisingLoad;

  /// No description provided for @advisingLoadHint.
  ///
  /// In ar, this message translates to:
  /// **'حدد كل دكتور يشرف على كام طالب. التوزيع التلقائي بيدي الطلاب اللي من غير مرشد للدكاترة اللي ليهم حد وعندهم مكان، والأولوية للي معاه طلاب من نفس البرنامج.'**
  String get advisingLoadHint;

  /// No description provided for @advisorStudentsOfCapacity.
  ///
  /// In ar, this message translates to:
  /// **'{students} من {capacity}'**
  String advisorStudentsOfCapacity(Object students, Object capacity);

  /// No description provided for @advisorStudentsNoCapacity.
  ///
  /// In ar, this message translates to:
  /// **'{students} طالب · من غير حد'**
  String advisorStudentsNoCapacity(Object students);

  /// No description provided for @noAdvisors.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مرشدين لسه'**
  String get noAdvisors;

  /// No description provided for @advisorCapacity.
  ///
  /// In ar, this message translates to:
  /// **'أقصى عدد طلاب'**
  String get advisorCapacity;

  /// No description provided for @advisorCapacityHint.
  ///
  /// In ar, this message translates to:
  /// **'فاضي = من غير حد (ومش بياخد طلاب في التوزيع التلقائي)'**
  String get advisorCapacityHint;

  /// No description provided for @setAdvisorCapacityTitle.
  ///
  /// In ar, this message translates to:
  /// **'عدد طلاب {name}'**
  String setAdvisorCapacityTitle(Object name);

  /// No description provided for @advisorCapacitySaved.
  ///
  /// In ar, this message translates to:
  /// **'اتحفظ الحد'**
  String get advisorCapacitySaved;

  /// No description provided for @distributeAdvisees.
  ///
  /// In ar, this message translates to:
  /// **'توزيع الطلاب اللي من غير مرشد'**
  String get distributeAdvisees;

  /// No description provided for @distributionPreview.
  ///
  /// In ar, this message translates to:
  /// **'هيتعين {assigned} طالب، وهيفضل {remaining} من غير مرشد'**
  String distributionPreview(Object assigned, Object remaining);

  /// No description provided for @distributionDone.
  ///
  /// In ar, this message translates to:
  /// **'اتعين {assigned} طالب لمرشدين'**
  String distributionDone(Object assigned);

  /// No description provided for @distributionNothing.
  ///
  /// In ar, this message translates to:
  /// **'مفيش طلاب من غير مرشد، أو مفيش مرشد عنده مكان'**
  String get distributionNothing;

  /// No description provided for @studentToAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'{student} ← {advisor}'**
  String studentToAdvisor(Object student, Object advisor);

  /// No description provided for @applyDistribution.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق التوزيع'**
  String get applyDistribution;

  /// No description provided for @adviseesOf.
  ///
  /// In ar, this message translates to:
  /// **'طلاب {name} في الإشراف'**
  String adviseesOf(Object name);

  /// No description provided for @noAdvisees.
  ///
  /// In ar, this message translates to:
  /// **'مفيش طلاب مع الدكتور ده لسه'**
  String get noAdvisees;

  /// No description provided for @addStudents.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طلاب'**
  String get addStudents;

  /// No description provided for @removeFromAdvising.
  ///
  /// In ar, this message translates to:
  /// **'شيل من إشرافه'**
  String get removeFromAdvising;

  /// No description provided for @removeAdviseeTitle.
  ///
  /// In ar, this message translates to:
  /// **'شيل {name} من الإشراف؟'**
  String removeAdviseeTitle(Object name);

  /// No description provided for @removeAdviseeMessage.
  ///
  /// In ar, this message translates to:
  /// **'الطالب هيبقى من غير مرشد لحد ما تعيّنه لدكتور تاني، ومش هيقدر يبعت طلب تسجيل يتراجع.'**
  String get removeAdviseeMessage;

  /// No description provided for @remove.
  ///
  /// In ar, this message translates to:
  /// **'شيل'**
  String get remove;

  /// No description provided for @adviseeRemoved.
  ///
  /// In ar, this message translates to:
  /// **'{code} بقى من غير مرشد'**
  String adviseeRemoved(Object code);

  /// No description provided for @pickStudents.
  ///
  /// In ar, this message translates to:
  /// **'اختيار طلاب لـ {name}'**
  String pickStudents(Object name);

  /// No description provided for @onlyWithoutAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'اللي من غير مرشد بس'**
  String get onlyWithoutAdvisor;

  /// No description provided for @withoutAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'من غير مرشد'**
  String get withoutAdvisor;

  /// No description provided for @pasteCodes.
  ///
  /// In ar, this message translates to:
  /// **'لصق أكواد'**
  String get pasteCodes;

  /// No description provided for @pasteCodesHint.
  ///
  /// In ar, this message translates to:
  /// **'الصق عمود الأكواد من Excel: كود في كل سطر، أو مفصولة بفاصلة أو مسافة'**
  String get pasteCodesHint;

  /// No description provided for @selectPastedCodes.
  ///
  /// In ar, this message translates to:
  /// **'تحديد الأكواد دي'**
  String get selectPastedCodes;

  /// No description provided for @pastedCodesSelected.
  ///
  /// In ar, this message translates to:
  /// **'اتحدد {count} كود'**
  String pastedCodesSelected(Object count);

  /// No description provided for @addSelectedCount.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ({count})'**
  String addSelectedCount(Object count);

  /// No description provided for @assignPreview.
  ///
  /// In ar, this message translates to:
  /// **'هيتعين {assigned} طالب جديد (منهم {moved} كانوا مع دكتور تاني)، و{already} معاه بالفعل.'**
  String assignPreview(Object assigned, Object moved, Object already);

  /// No description provided for @assignLoadAfter.
  ///
  /// In ar, this message translates to:
  /// **'عدد طلابه بعدها: {load} من {capacity}'**
  String assignLoadAfter(Object load, Object capacity);

  /// No description provided for @assignDone.
  ///
  /// In ar, this message translates to:
  /// **'اتعين {count} طالب للدكتور'**
  String assignDone(Object count);

  /// No description provided for @assignUnknownCodes.
  ///
  /// In ar, this message translates to:
  /// **'أكواد مش موجودة: {codes}'**
  String assignUnknownCodes(Object codes);

  /// No description provided for @assignNotStudents.
  ///
  /// In ar, this message translates to:
  /// **'أكواد مش لطلاب: {codes}'**
  String assignNotStudents(Object codes);

  /// No description provided for @assignAdvisorFull.
  ///
  /// In ar, this message translates to:
  /// **'عدد طلابه هيبقى {load} وحده {capacity}. زوّد الحد أو قلّل الطلاب.'**
  String assignAdvisorFull(Object load, Object capacity);

  /// No description provided for @assignNothingNew.
  ///
  /// In ar, this message translates to:
  /// **'كل الطلاب دول معاه بالفعل'**
  String get assignNothingNew;

  /// No description provided for @assignAction.
  ///
  /// In ar, this message translates to:
  /// **'تعيين'**
  String get assignAction;

  /// No description provided for @editCapacity.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الحد'**
  String get editCapacity;

  /// No description provided for @roleAssistant.
  ///
  /// In ar, this message translates to:
  /// **'المعيد'**
  String get roleAssistant;

  /// No description provided for @roleDescAssistant.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة طلبات التسجيل قبل المرشد: تبعتها له أو ترجّعها للطالب بملاحظاتك'**
  String get roleDescAssistant;

  /// No description provided for @waitingForTheAssistant.
  ///
  /// In ar, this message translates to:
  /// **'عند المعيد'**
  String get waitingForTheAssistant;

  /// No description provided for @yourRequestIsWithTheAssistant.
  ///
  /// In ar, this message translates to:
  /// **'طلبك عند المعيد بيراجعه، وبعدها هيروح للمرشد الأكاديمي.'**
  String get yourRequestIsWithTheAssistant;

  /// No description provided for @returnedByTheAssistant.
  ///
  /// In ar, this message translates to:
  /// **'المعيد رجّعلك الطلب. عدّل اللي قالك عليه وابعته تاني.'**
  String get returnedByTheAssistant;

  /// No description provided for @assistantsNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة المعيد'**
  String get assistantsNote;

  /// No description provided for @sentToTheAdvisorByYou.
  ///
  /// In ar, this message translates to:
  /// **'بعته للمرشد'**
  String get sentToTheAdvisorByYou;

  /// No description provided for @returnedToTheStudent.
  ///
  /// In ar, this message translates to:
  /// **'رجّعته للطالب'**
  String get returnedToTheStudent;

  /// No description provided for @assistantsDecision.
  ///
  /// In ar, this message translates to:
  /// **'قرار المعيد'**
  String get assistantsDecision;

  /// No description provided for @assistantNoteField.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get assistantNoteField;

  /// No description provided for @assistantNoteHelper.
  ///
  /// In ar, this message translates to:
  /// **'اختيارية لو بعته للمرشد (بتظهر له)، ومطلوبة لو رجّعته للطالب'**
  String get assistantNoteHelper;

  /// No description provided for @forwardToAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'ابعته للمرشد'**
  String get forwardToAdvisor;

  /// No description provided for @returnToStudent.
  ///
  /// In ar, this message translates to:
  /// **'رجّعه للطالب'**
  String get returnToStudent;

  /// No description provided for @forwardConfirm.
  ///
  /// In ar, this message translates to:
  /// **'طلب {name} هيروح للمرشد الأكاديمي بتاعه.'**
  String forwardConfirm(Object name);

  /// No description provided for @returnConfirm.
  ///
  /// In ar, this message translates to:
  /// **'{name} هيشوف ملاحظتك ويعدّل طلبه ويبعته تاني.'**
  String returnConfirm(Object name);

  /// No description provided for @forwardedToAdvisor.
  ///
  /// In ar, this message translates to:
  /// **'اتبعت الطلب للمرشد'**
  String get forwardedToAdvisor;

  /// No description provided for @returnedWithYourNote.
  ///
  /// In ar, this message translates to:
  /// **'اترجع الطلب للطالب بملاحظتك'**
  String get returnedWithYourNote;

  /// No description provided for @writeWhatToFix.
  ///
  /// In ar, this message translates to:
  /// **'اكتب للطالب يعدّل إيه'**
  String get writeWhatToFix;

  /// No description provided for @assistantToReview.
  ///
  /// In ar, this message translates to:
  /// **'المعيد اللي هيراجع طلبك'**
  String get assistantToReview;

  /// No description provided for @chooseAnAssistant.
  ///
  /// In ar, this message translates to:
  /// **'اختار معيد'**
  String get chooseAnAssistant;

  /// No description provided for @sendToTheAssistant.
  ///
  /// In ar, this message translates to:
  /// **'إرسال للمعيد'**
  String get sendToTheAssistant;

  /// No description provided for @requestNoteAssistant.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة المعيد ({name}): {text}'**
  String requestNoteAssistant(Object name, Object text);

  /// No description provided for @rejectAssistantRequired.
  ///
  /// In ar, this message translates to:
  /// **'لازم تختار معيد يراجع طلبك'**
  String get rejectAssistantRequired;

  /// No description provided for @rejectAssistantNotFound.
  ///
  /// In ar, this message translates to:
  /// **'المعيد ده مش متاح لبرنامجك'**
  String get rejectAssistantNotFound;

  /// No description provided for @rejectNoteRequired.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ملاحظة للطالب'**
  String get rejectNoteRequired;

  /// No description provided for @sectionsListView.
  ///
  /// In ar, this message translates to:
  /// **'قائمة'**
  String get sectionsListView;

  /// No description provided for @weeklyTimetable.
  ///
  /// In ar, this message translates to:
  /// **'الجدول الأسبوعي'**
  String get weeklyTimetable;

  /// No description provided for @chooseProgramForTimetable.
  ///
  /// In ar, this message translates to:
  /// **'اختار برنامج عشان تشوف جدول محاضراته وسكاشنه'**
  String get chooseProgramForTimetable;

  /// No description provided for @timetableEmpty.
  ///
  /// In ar, this message translates to:
  /// **'مفيش شعب لمواد البرنامج ده في الفصل ده'**
  String get timetableEmpty;

  /// No description provided for @allYears.
  ///
  /// In ar, this message translates to:
  /// **'كل السنين'**
  String get allYears;

  /// No description provided for @allTerms.
  ///
  /// In ar, this message translates to:
  /// **'الترمين'**
  String get allTerms;

  /// No description provided for @timetableConflicts.
  ///
  /// In ar, this message translates to:
  /// **'فيه {count} تعارض بين مواد نفس السنة والترم (متعلّم باللون الأحمر)'**
  String timetableConflicts(Object count);

  /// No description provided for @conflictWith.
  ///
  /// In ar, this message translates to:
  /// **'متعارضة مع {codes}'**
  String conflictWith(Object codes);

  /// No description provided for @timetableEditHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على أي ميعاد عشان تغيّر مادته أو يومه أو وقته أو قاعته'**
  String get timetableEditHint;

  /// No description provided for @sectionsWithoutMeetings.
  ///
  /// In ar, this message translates to:
  /// **'شعب من غير مواعيد: {codes}'**
  String sectionsWithoutMeetings(Object codes);

  /// No description provided for @noDay.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مواعيد اليوم ده'**
  String get noDay;

  /// No description provided for @deleteAccount.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'⚠️ حذف حساب {name}'**
  String deleteAccountTitle(Object name);

  /// No description provided for @deleteAccountWarning.
  ///
  /// In ar, this message translates to:
  /// **'الحذف نهائي ومفيش رجوع فيه. الحساب هيتقفل وبياناته دي هتتمسح:'**
  String get deleteAccountWarning;

  /// No description provided for @deleteImpactGrades.
  ///
  /// In ar, this message translates to:
  /// **'{count} درجة في الكشف'**
  String deleteImpactGrades(Object count);

  /// No description provided for @deleteImpactEnrollments.
  ///
  /// In ar, this message translates to:
  /// **'{count} مادة محجوزة في الترم الحالي (أماكنها هترجع للشعب)'**
  String deleteImpactEnrollments(Object count);

  /// No description provided for @deleteImpactRequests.
  ///
  /// In ar, this message translates to:
  /// **'{count} طلب تسجيل'**
  String deleteImpactRequests(Object count);

  /// No description provided for @deleteImpactWarnings.
  ///
  /// In ar, this message translates to:
  /// **'{count} إنذار أكاديمي'**
  String deleteImpactWarnings(Object count);

  /// No description provided for @deleteImpactAdvisees.
  ///
  /// In ar, this message translates to:
  /// **'{count} طالب في إشرافه هيبقوا من غير مرشد'**
  String deleteImpactAdvisees(Object count);

  /// No description provided for @deleteImpactSections.
  ///
  /// In ar, this message translates to:
  /// **'{count} شعبة بيدرّسها هتبقى من غير مدرس'**
  String deleteImpactSections(Object count);

  /// No description provided for @deleteImpactPendingReview.
  ///
  /// In ar, this message translates to:
  /// **'{count} طلب مستني مراجعته هيروح للمرشد على طول'**
  String deleteImpactPendingReview(Object count);

  /// No description provided for @deleteImpactReviewed.
  ///
  /// In ar, this message translates to:
  /// **'{count} طلب راجعه هيفضل من غير اسمه'**
  String deleteImpactReviewed(Object count);

  /// No description provided for @deleteImpactNothing.
  ///
  /// In ar, this message translates to:
  /// **'مفيش بيانات مرتبطة بالحساب غير بياناته الأساسية.'**
  String get deleteImpactNothing;

  /// No description provided for @typeCodeToConfirm.
  ///
  /// In ar, this message translates to:
  /// **'للتأكيد اكتب كود الحساب: {code}'**
  String typeCodeToConfirm(Object code);

  /// No description provided for @deleteForever.
  ///
  /// In ar, this message translates to:
  /// **'احذف نهائيًا'**
  String get deleteForever;

  /// No description provided for @accountDeleted.
  ///
  /// In ar, this message translates to:
  /// **'اتمسح حساب {name}'**
  String accountDeleted(Object name);

  /// No description provided for @showSavedPassword.
  ///
  /// In ar, this message translates to:
  /// **'عرض كلمة السر'**
  String get showSavedPassword;

  /// No description provided for @showSavedPasswordConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هتظهر كلمة سر {name} المحفوظة. العرض بيتسجل باسمك، فاعرضها بس لو صاحب الحساب نسيها وطلبها بنفسه.'**
  String showSavedPasswordConfirm(Object name);

  /// No description provided for @savedPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر المحفوظة'**
  String get savedPassword;

  /// No description provided for @savedPasswordNote.
  ///
  /// In ar, this message translates to:
  /// **'سلّمها لصاحب الحساب بس، واطلب منه يغيرها من زرار حسابه.'**
  String get savedPasswordNote;

  /// No description provided for @changePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة السر'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الحالية'**
  String get currentPassword;

  /// No description provided for @newPasswordField.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الجديدة'**
  String get newPasswordField;

  /// No description provided for @confirmNewPassword.
  ///
  /// In ar, this message translates to:
  /// **'أكّد كلمة السر الجديدة'**
  String get confirmNewPassword;

  /// No description provided for @passwordMinLength.
  ///
  /// In ar, this message translates to:
  /// **'6 حروف أو أرقام على الأقل'**
  String get passwordMinLength;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتين السر مش زي بعض'**
  String get passwordsDontMatch;

  /// No description provided for @passwordChanged.
  ///
  /// In ar, this message translates to:
  /// **'اتغيرت كلمة السر'**
  String get passwordChanged;

  /// No description provided for @changePasswordNote.
  ///
  /// In ar, this message translates to:
  /// **'لو نسيتها بعد كده، الـ IT يقدر يقولهالك.'**
  String get changePasswordNote;

  /// No description provided for @rejectCannotDeleteSelf.
  ///
  /// In ar, this message translates to:
  /// **'مينفعش تحذف حسابك انت'**
  String get rejectCannotDeleteSelf;

  /// No description provided for @rejectLastSystemManager.
  ///
  /// In ar, this message translates to:
  /// **'ده آخر حساب IT، ومينفعش يتحذف'**
  String get rejectLastSystemManager;

  /// No description provided for @rejectConfirmMismatch.
  ///
  /// In ar, this message translates to:
  /// **'الكود اللي اتكتب مش هو كود الحساب'**
  String get rejectConfirmMismatch;

  /// No description provided for @rejectWrongPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الحالية غلط'**
  String get rejectWrongPassword;

  /// No description provided for @rejectSamePassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة السر الجديدة هي نفس القديمة'**
  String get rejectSamePassword;

  /// No description provided for @rejectNoCopy.
  ///
  /// In ar, this message translates to:
  /// **'مفيش نسخة محفوظة لكلمة سر الحساب ده (اتعمل قبل التحديث ده). اعمل إعادة تعيين.'**
  String get rejectNoCopy;

  /// No description provided for @rejectAmbiguousCourse.
  ///
  /// In ar, this message translates to:
  /// **'الاسم ده بيطابق أكتر من مادة: اكتب كود المادة أو حدد البرنامج'**
  String get rejectAmbiguousCourse;

  /// No description provided for @rejectInvalidDay.
  ///
  /// In ar, this message translates to:
  /// **'اليوم مش مفهوم (اكتب Sunday أو الأحد مثلًا)'**
  String get rejectInvalidDay;

  /// No description provided for @rejectInvalidTime.
  ///
  /// In ar, this message translates to:
  /// **'الوقت مش صالح: اكتب البداية والنهاية زي 09:00 و 10:30، والنهاية بعد البداية'**
  String get rejectInvalidTime;

  /// No description provided for @rejectGroupMissing.
  ///
  /// In ar, this message translates to:
  /// **'اكتب المجموعة أو رقم الشعبة'**
  String get rejectGroupMissing;

  /// No description provided for @noteCourseGuessed.
  ///
  /// In ar, this message translates to:
  /// **'اسم المادة مش مطابق بالظبط، واتعرف بالأقرب: راجعه'**
  String get noteCourseGuessed;

  /// No description provided for @noteGroupConflict.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة دي عندها مادتين في نفس الوقت'**
  String get noteGroupConflict;

  /// No description provided for @noteSkippedUnknown.
  ///
  /// In ar, this message translates to:
  /// **'المادة مش موجودة في النظام، والصف اتخطى'**
  String get noteSkippedUnknown;

  /// No description provided for @importTimetableTitle.
  ///
  /// In ar, this message translates to:
  /// **'رفع جدول المحاضرات والسكاشن'**
  String get importTimetableTitle;

  /// No description provided for @importTimetableUnit.
  ///
  /// In ar, this message translates to:
  /// **'ميعاد'**
  String get importTimetableUnit;

  /// No description provided for @importTimetableHelp.
  ///
  /// In ar, this message translates to:
  /// **'صف لكل ميعاد: المجموعة، المادة (الكود أو الاسم)، النوع (محاضرة / سكشن / معمل)، اليوم، البداية، النهاية، القاعة، والمحاضر. كل مجموعة بتبقى شعبة للمادة في الفصل المختار، ومواعيد الشعبة بتتبدل باللي في الملف. المحاضرة المشتركة بين مجموعتين (نفس المادة والقاعة والوقت) مش تعارض.'**
  String get importTimetableHelp;

  /// No description provided for @importTimetableButton.
  ///
  /// In ar, this message translates to:
  /// **'رفع جدول (Excel)'**
  String get importTimetableButton;

  /// No description provided for @importTimetableSemester.
  ///
  /// In ar, this message translates to:
  /// **'هيتضاف على: {semester}'**
  String importTimetableSemester(Object semester);

  /// No description provided for @skipUnknownCourses.
  ///
  /// In ar, this message translates to:
  /// **'تخطي المواد اللي مش موجودة في النظام (لبرامج لسه خطتها مترفعتش)'**
  String get skipUnknownCourses;

  /// No description provided for @importNotesTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات (مش بتمنع الاستيراد):'**
  String get importNotesTitle;

  /// No description provided for @importNewSections.
  ///
  /// In ar, this message translates to:
  /// **'شعب جديدة'**
  String get importNewSections;

  /// No description provided for @importUpdatedSections.
  ///
  /// In ar, this message translates to:
  /// **'شعب اتحدثت'**
  String get importUpdatedSections;

  /// No description provided for @importMeetings.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد'**
  String get importMeetings;

  /// No description provided for @importSkippedRows.
  ///
  /// In ar, this message translates to:
  /// **'صفوف اتخطت'**
  String get importSkippedRows;

  /// No description provided for @conflictsWithCourses.
  ///
  /// In ar, this message translates to:
  /// **'بتتعارض مع مواعيد {codes} اللي في طلبك'**
  String conflictsWithCourses(Object codes);

  /// No description provided for @noConflictWithRequest.
  ///
  /// In ar, this message translates to:
  /// **'مفيش تعارض مع مواعيد طلبك'**
  String get noConflictWithRequest;

  /// No description provided for @sectionGroup.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة {group}'**
  String sectionGroup(Object group);

  /// No description provided for @importSkipRowsAndCheck.
  ///
  /// In ar, this message translates to:
  /// **'تخطي الـ {count} صف دول (مواد مش في النظام) وافحص تاني'**
  String importSkipRowsAndCheck(Object count);

  /// No description provided for @timetablePeriod.
  ///
  /// In ar, this message translates to:
  /// **'الفترة {n}'**
  String timetablePeriod(Object n);

  /// No description provided for @timetableByGroup.
  ///
  /// In ar, this message translates to:
  /// **'حسب المجموعة'**
  String get timetableByGroup;

  /// No description provided for @timetableByProgram.
  ///
  /// In ar, this message translates to:
  /// **'حسب البرنامج'**
  String get timetableByProgram;

  /// No description provided for @timetableGroupLabel.
  ///
  /// In ar, this message translates to:
  /// **'المجموعة'**
  String get timetableGroupLabel;

  /// No description provided for @timetableNoGroups.
  ///
  /// In ar, this message translates to:
  /// **'مفيش جداول مجموعات في الفصل ده لسه. ارفع جدول الكلية من زرار \"رفع جدول (Excel)\"'**
  String get timetableNoGroups;

  /// No description provided for @timetableGroupConflicts.
  ///
  /// In ar, this message translates to:
  /// **'فيه {count} ميعاد متداخل بين مواد المجموعة دي (متعلّم باللون الأحمر)'**
  String timetableGroupConflicts(Object count);

  /// No description provided for @editMeetingTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الميعاد'**
  String get editMeetingTitle;

  /// No description provided for @meetingCourseLabel.
  ///
  /// In ar, this message translates to:
  /// **'المادة'**
  String get meetingCourseLabel;

  /// No description provided for @meetingChangeCourseHint.
  ///
  /// In ar, this message translates to:
  /// **'لو غيّرت المادة، الميعاد بيتنقل لشعبتها في نفس المجموعة (ولو مفيش بتتعمل)'**
  String get meetingChangeCourseHint;

  /// No description provided for @meetingStaffLabel.
  ///
  /// In ar, this message translates to:
  /// **'المحاضر'**
  String get meetingStaffLabel;

  /// No description provided for @meetingWarningsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تحذيرات قبل الحفظ'**
  String get meetingWarningsTitle;

  /// No description provided for @saveAnyway.
  ///
  /// In ar, this message translates to:
  /// **'احفظ برضه'**
  String get saveAnyway;

  /// No description provided for @meetingHasWarnings.
  ///
  /// In ar, this message translates to:
  /// **'فيه تحذيرات فوق. راجعها واضغط \"احفظ برضه\" لو متأكد'**
  String get meetingHasWarnings;

  /// No description provided for @warnGroupConflict.
  ///
  /// In ar, this message translates to:
  /// **'متداخل مع {codes} في نفس المجموعة'**
  String warnGroupConflict(Object codes);

  /// No description provided for @warnStaffBusy.
  ///
  /// In ar, this message translates to:
  /// **'المحاضر عنده ميعاد تاني في نفس الوقت ({codes})'**
  String warnStaffBusy(Object codes);

  /// No description provided for @warnStudentsClash.
  ///
  /// In ar, this message translates to:
  /// **'{count} طالب مسجلين في الشعبة دي عندهم {codes} في الوقت الجديد'**
  String warnStudentsClash(Object count, Object codes);

  /// No description provided for @warnSourceHasStudents.
  ///
  /// In ar, this message translates to:
  /// **'فيه {count} طالب مسجلين في شعبة المادة القديمة، والميعاد ده هيتشال منها'**
  String warnSourceHasStudents(Object count);

  /// No description provided for @takenBy.
  ///
  /// In ar, this message translates to:
  /// **'واخدها: {codes}'**
  String takenBy(Object codes);

  /// No description provided for @rejectMeetingOverlap.
  ///
  /// In ar, this message translates to:
  /// **'الشعبة دي ليها ميعاد تاني في نفس الوقت'**
  String get rejectMeetingOverlap;

  /// No description provided for @editWholeSection.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الشعبة كلها'**
  String get editWholeSection;

  /// No description provided for @yourRequestHasntBeenSentToAssistant.
  ///
  /// In ar, this message translates to:
  /// **'طلبك لم يُرسل بعد. راجع المواد واختار المعيد وأرسله له؛ المعيد بيراجعه الأول وبعدين بيبعته لمرشدك.'**
  String get yourRequestHasntBeenSentToAssistant;

  /// No description provided for @courseEquivalentsButton.
  ///
  /// In ar, this message translates to:
  /// **'معادلة المواد'**
  String get courseEquivalentsButton;

  /// No description provided for @courseEquivalentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'معادلة المواد بين اللوائح'**
  String get courseEquivalentsTitle;

  /// No description provided for @courseEquivalentsHelp.
  ///
  /// In ar, this message translates to:
  /// **'المادة التابعة بتحضر مع شعب المادة الأصل في الجدول: نفس المجموعة والمواعيد والقاعات والدكاترة، وبتتحدث لوحدها مع أي تعديل أو رفع جدول. الطالب بيسجل في مادته هو ودرجته بتتحسب لها.'**
  String get courseEquivalentsHelp;

  /// No description provided for @linkedCoursesTitle.
  ///
  /// In ar, this message translates to:
  /// **'المواد المربوطة'**
  String get linkedCoursesTitle;

  /// No description provided for @noCourseEquivalents.
  ///
  /// In ar, this message translates to:
  /// **'مفيش مواد مربوطة لسه'**
  String get noCourseEquivalents;

  /// No description provided for @equivalenceSuggestionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'اقتراحات بالاسم (راجع كل اقتراح قبل الربط)'**
  String get equivalenceSuggestionsTitle;

  /// No description provided for @noEquivalenceSuggestions.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اقتراحات'**
  String get noEquivalenceSuggestions;

  /// No description provided for @taughtWithLabel.
  ///
  /// In ar, this message translates to:
  /// **'بتحضر مع'**
  String get taughtWithLabel;

  /// No description provided for @linkCoursesAction.
  ///
  /// In ar, this message translates to:
  /// **'ربط'**
  String get linkCoursesAction;

  /// No description provided for @unlinkCoursesAction.
  ///
  /// In ar, this message translates to:
  /// **'فك الربط'**
  String get unlinkCoursesAction;

  /// No description provided for @linkCoursesManually.
  ///
  /// In ar, this message translates to:
  /// **'ربط مادتين بإيدك'**
  String get linkCoursesManually;

  /// No description provided for @chooseLinkedCourse.
  ///
  /// In ar, this message translates to:
  /// **'اختار المادة اللي هتحضر (اللائحة القديمة)'**
  String get chooseLinkedCourse;

  /// No description provided for @chooseHostCourse.
  ///
  /// In ar, this message translates to:
  /// **'اختار المادة اللي ليها الشعب في الجدول'**
  String get chooseHostCourse;

  /// No description provided for @linkedSectionsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} شعبة مربوطة'**
  String linkedSectionsCount(Object count);

  /// No description provided for @matchScore.
  ///
  /// In ar, this message translates to:
  /// **'تشابه {score}%'**
  String matchScore(Object score);

  /// No description provided for @rejectChained.
  ///
  /// In ar, this message translates to:
  /// **'مينفعش: المادة الأصل تابعة لمادة تانية، أو المادة دي أصل لمواد تانية'**
  String get rejectChained;

  /// No description provided for @rejectLinkedSection.
  ///
  /// In ar, this message translates to:
  /// **'الشعبة دي مربوطة بشعبة مادة تانية (معادلة المواد) ومواعيدها بتمشي وراها. عدّل الشعبة الأصل.'**
  String get rejectLinkedSection;

  /// No description provided for @alsoTaughtTo.
  ///
  /// In ar, this message translates to:
  /// **'ومعاها: {codes}'**
  String alsoTaughtTo(Object codes);

  /// No description provided for @taughtWithCode.
  ///
  /// In ar, this message translates to:
  /// **'بتحضر مع {code}'**
  String taughtWithCode(Object code);

  /// No description provided for @accountActions.
  ///
  /// In ar, this message translates to:
  /// **'خيارات الحساب'**
  String get accountActions;

  /// No description provided for @department.
  ///
  /// In ar, this message translates to:
  /// **'القسم'**
  String get department;

  /// No description provided for @noDepartment.
  ///
  /// In ar, this message translates to:
  /// **'من غير قسم'**
  String get noDepartment;

  /// No description provided for @manageDepartments.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الأقسام'**
  String get manageDepartments;

  /// No description provided for @departmentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأقسام (التخصص الرئيسي)'**
  String get departmentsTitle;

  /// No description provided for @departmentsHelp.
  ///
  /// In ar, this message translates to:
  /// **'القسم بيضم البرامج (التخصصات الفرعية)، والشعب والجدول بيتعرضوا قسم ← برنامج. قسم البرنامج بيتحدد من فورم البرنامج.'**
  String get departmentsHelp;

  /// No description provided for @newDepartment.
  ///
  /// In ar, this message translates to:
  /// **'قسم جديد'**
  String get newDepartment;

  /// No description provided for @editDepartment.
  ///
  /// In ar, this message translates to:
  /// **'تعديل قسم'**
  String get editDepartment;

  /// No description provided for @departmentCode.
  ///
  /// In ar, this message translates to:
  /// **'كود القسم'**
  String get departmentCode;

  /// No description provided for @departmentCodeHelp.
  ///
  /// In ar, this message translates to:
  /// **'مثال: ELEC'**
  String get departmentCodeHelp;

  /// No description provided for @departmentNameAr.
  ///
  /// In ar, this message translates to:
  /// **'اسم القسم'**
  String get departmentNameAr;

  /// No description provided for @departmentNameEn.
  ///
  /// In ar, this message translates to:
  /// **'الاسم بالإنجليزي'**
  String get departmentNameEn;

  /// No description provided for @deleteDepartment.
  ///
  /// In ar, this message translates to:
  /// **'حذف القسم'**
  String get deleteDepartment;

  /// No description provided for @deleteDepartmentMessage.
  ///
  /// In ar, this message translates to:
  /// **'هيتمسح قسم {name}، وبرامجه هتفضل زي ما هي من غير قسم.'**
  String deleteDepartmentMessage(Object name);

  /// No description provided for @noDepartments.
  ///
  /// In ar, this message translates to:
  /// **'مفيش أقسام لسه'**
  String get noDepartments;

  /// No description provided for @departmentProgramsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} برنامج'**
  String departmentProgramsCount(Object count);

  /// No description provided for @rejectDepartmentNotFound.
  ///
  /// In ar, this message translates to:
  /// **'القسم مش موجود'**
  String get rejectDepartmentNotFound;

  /// No description provided for @allDepartments.
  ///
  /// In ar, this message translates to:
  /// **'كل الأقسام'**
  String get allDepartments;

  /// No description provided for @sectionsActions.
  ///
  /// In ar, this message translates to:
  /// **'إجراءات الشعب'**
  String get sectionsActions;

  /// No description provided for @sectionsScopeLabel.
  ///
  /// In ar, this message translates to:
  /// **'العرض'**
  String get sectionsScopeLabel;

  /// No description provided for @chooseSectionsScope.
  ///
  /// In ar, this message translates to:
  /// **'اختار القسم والبرنامج'**
  String get chooseSectionsScope;

  /// No description provided for @planYearTermHeading.
  ///
  /// In ar, this message translates to:
  /// **'{year} · {term}'**
  String planYearTermHeading(Object year, Object term);

  /// No description provided for @notPlacedInPlan.
  ///
  /// In ar, this message translates to:
  /// **'من غير سنة في الخطة'**
  String get notPlacedInPlan;

  /// No description provided for @noSectionsForProgram.
  ///
  /// In ar, this message translates to:
  /// **'مفيش شعب لمواد البرنامج ده في الاختيار ده'**
  String get noSectionsForProgram;

  /// No description provided for @sharedLectureGroups.
  ///
  /// In ar, this message translates to:
  /// **'محاضرة مشتركة، والتعديل هيتطبق على المجموعات كلها: {groups}'**
  String sharedLectureGroups(Object groups);

  /// No description provided for @exportApprovedRegistrations.
  ///
  /// In ar, this message translates to:
  /// **'تصدير التسجيل المعتمد'**
  String get exportApprovedRegistrations;

  /// No description provided for @exportApprovedRegistrationsHelp.
  ///
  /// In ar, this message translates to:
  /// **'التسجيل المعتمد نهائيًا في الفصل الحالي، صف لكل مادة، لسيرفر الجامعة'**
  String get exportApprovedRegistrationsHelp;

  /// No description provided for @exportAsExcel.
  ///
  /// In ar, this message translates to:
  /// **'ملف Excel (.xlsx)'**
  String get exportAsExcel;

  /// No description provided for @exportAsCsv.
  ///
  /// In ar, this message translates to:
  /// **'ملف CSV'**
  String get exportAsCsv;

  /// No description provided for @noApprovedRegistrationsToExport.
  ///
  /// In ar, this message translates to:
  /// **'مفيش تسجيل معتمد نهائيًا في الفصل الحالي لسه'**
  String get noApprovedRegistrationsToExport;

  /// No description provided for @registrationsExported.
  ///
  /// In ar, this message translates to:
  /// **'اتصدّر تسجيل {students} طالب ({courses} مادة)'**
  String registrationsExported(Object students, Object courses);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
