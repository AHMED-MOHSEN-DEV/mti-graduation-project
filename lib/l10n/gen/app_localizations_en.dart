// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get courseRegistration => 'Course Registration';

  @override
  String get supabaseSettingsAreMissingRun =>
      'Supabase settings are missing.\nRun the app with: flutter run --dart-define-from-file=dev.json';

  @override
  String get nameIsRequired => 'Name is required';

  @override
  String get more => 'More';

  @override
  String get available => 'Available';

  @override
  String get selected => 'Selected';

  @override
  String get approved => 'Approved';

  @override
  String get locked => 'Locked';

  @override
  String get rejected => 'Rejected';

  @override
  String get lecture => 'Lecture';

  @override
  String get tutorial => 'Tutorial';

  @override
  String get lab => 'Lab';

  @override
  String get noSpecificTerm => 'No specific term';

  @override
  String get couldntLoadTheData => 'Couldn\'t load the data';

  @override
  String get checkYourInternetConnectionAnd =>
      'Check your internet connection and try again';

  @override
  String get tryAgain => 'Try again';

  @override
  String get thisItemNoLongerExists =>
      'This item no longer exists, refresh the page';

  @override
  String get save => 'Save';

  @override
  String get confirmDeletion => 'Confirm deletion';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String get couldntReachTheServerPlease =>
      'Couldn\'t reach the server, please try again';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get required => 'Required';

  @override
  String get wholeNumbersOnly => 'Whole numbers only';

  @override
  String get pickFromTheCalendar => 'Pick from the calendar';

  @override
  String get dateFormat20261010 => 'Date format: 2026-10-10';

  @override
  String get current => ' (current)';

  @override
  String get noCourses => 'No courses';

  @override
  String get noCoursesHaveBeenAdded =>
      'No courses have been added to the system yet';

  @override
  String get coursePrerequisites => 'Course prerequisites';

  @override
  String get thisCourseDoesntExist => 'This course doesn\'t exist';

  @override
  String get searchByCourseCodeOr => 'Search by course code or name';

  @override
  String get newCourse => 'New course';

  @override
  String get noResults => 'No results';

  @override
  String get tryADifferentSearch => 'Try a different search';

  @override
  String get noPrerequisites => 'No prerequisites';

  @override
  String prerequisites(Object length) {
    return 'Prerequisites: $length';
  }

  @override
  String get selectACourseToManage =>
      'Select a course to manage its prerequisites';

  @override
  String get prerequisites2 => 'Prerequisites';

  @override
  String get prereqs => 'Prereqs';

  @override
  String get studentGrades => 'Student grades';

  @override
  String get grades => 'Grades';

  @override
  String get accounts => 'Accounts';

  @override
  String get regulationsAndPlans => 'Regulations and plans';

  @override
  String get regulations => 'Regulations';

  @override
  String get dataTransfer => 'Data transfer';

  @override
  String get data => 'Data';

  @override
  String get coursesAndPrerequisites => 'Courses and prerequisites';

  @override
  String get courses => 'Courses';

  @override
  String get overview => 'Overview';

  @override
  String get approvalRequests => 'Approval requests';

  @override
  String get approvals => 'Approvals';

  @override
  String get academicSemesters => 'Academic semesters';

  @override
  String get semesters => 'Semesters';

  @override
  String get sections => 'Sections';

  @override
  String get academicWarnings => 'Academic warnings';

  @override
  String get warnings => 'Warnings';

  @override
  String get signOut => 'Sign out';

  @override
  String get noStudents => 'No students';

  @override
  String get noStudentAccountsHaveBeen =>
      'No student accounts have been added to the system yet';

  @override
  String get searchByUniversityCodeOr => 'Search by university code or name';

  @override
  String ofCredits(Object earnedCredits, Object totalCredits) {
    return '$earnedCredits of $totalCredits credits';
  }

  @override
  String get gpa => 'GPA';

  @override
  String get semester => 'Semester';

  @override
  String get newSection => 'New section';

  @override
  String get newSemester => 'New semester';

  @override
  String get noSemesters => 'No semesters';

  @override
  String get addASemesterAndMark =>
      'Add a semester and mark it as current to start registration';

  @override
  String get current2 => 'Current';

  @override
  String registrationOpens(Object formatDate) {
    return 'Registration opens: $formatDate';
  }

  @override
  String classesStart(Object formatDate) {
    return 'Classes start: $formatDate';
  }

  @override
  String addDeadline(Object formatDate) {
    return 'Add deadline: $formatDate';
  }

  @override
  String dropDeadline(Object formatDate) {
    return 'Drop deadline: $formatDate';
  }

  @override
  String withdrawDeadline(Object formatDate) {
    return 'Withdraw deadline: $formatDate';
  }

  @override
  String semesterEnds(Object formatDate) {
    return 'Semester ends: $formatDate';
  }

  @override
  String get thisGradeNoLongerExists =>
      'This grade no longer exists, the table was refreshed';

  @override
  String get deleteGrade => 'Delete grade';

  @override
  String theGradeInWillBe(Object code, Object label) {
    return 'The $code grade in $label will be deleted, and the student\'s GPA and credits will be recalculated.';
  }

  @override
  String deletedTheGrade(Object code) {
    return 'Deleted the $code grade';
  }

  @override
  String recordedIn(Object grade, Object code) {
    return 'Recorded $grade in $code';
  }

  @override
  String get studentGrades2 => 'Student grades';

  @override
  String get thisStudentHasNoStudy => 'This student has no study plan';

  @override
  String addAPrerequisiteFor(Object code) {
    return 'Add a prerequisite for $code';
  }

  @override
  String get grade => 'Grade';

  @override
  String get theGradeIsTheMinimum =>
      'The grade is the minimum grade required in the prerequisite';

  @override
  String get alreadyAPrerequisite => 'Already a prerequisite';

  @override
  String get dependsOnThisCourseCircular => 'Depends on this course (circular)';

  @override
  String get thisPrerequisiteNoLongerExists =>
      'This prerequisite no longer exists, the list was refreshed';

  @override
  String wasAddedAsAPrerequisite(Object code, Object code2) {
    return '$code was added as a prerequisite of $code2';
  }

  @override
  String theRequiredGradeInIs(Object code, Object grade) {
    return 'The required grade in $code is now $grade';
  }

  @override
  String get deletePrerequisite => 'Delete prerequisite';

  @override
  String passingWillNoLongerBe(Object code, Object code2) {
    return 'Passing $code will no longer be required to register $code2.';
  }

  @override
  String wasRemovedFromThePrerequisites(Object code, Object code2) {
    return '$code was removed from the prerequisites of $code2';
  }

  @override
  String get editCourse => 'Edit course';

  @override
  String get elective => 'Elective';

  @override
  String get compulsory => 'Compulsory';

  @override
  String get addPrerequisite => 'Add prerequisite';

  @override
  String get noPrerequisites2 => 'No prerequisites';

  @override
  String get minimumRequiredGrade => 'Minimum required grade';

  @override
  String get deletePrerequisite2 => 'Delete prerequisite';

  @override
  String get coursesThatDependOnThis => 'Courses that depend on this course';

  @override
  String get noCoursesDependOnIt => 'No courses depend on it';

  @override
  String get recordedGrades => 'Recorded grades';

  @override
  String get noGradesHaveBeenRecorded =>
      'No grades have been recorded for this course';

  @override
  String get notRecorded => 'Not recorded';

  @override
  String get deleteGrade2 => 'Delete grade';

  @override
  String get recordAGrade => 'Record a grade';

  @override
  String get aSectionWithRegisteredStudents =>
      'A section with registered students or grades can\'t be deleted';

  @override
  String get editSection => 'Edit section';

  @override
  String get deleteSection => 'Delete section';

  @override
  String sectionOfWillBeDeleted(Object widget, Object widget2) {
    return 'Section $widget of $widget2 will be deleted along with its meetings and waitlist. A section with students or grades can\'t be deleted.';
  }

  @override
  String get course => 'Course';

  @override
  String get noCourseSelectedYet => 'No course selected yet';

  @override
  String get choose => 'Choose';

  @override
  String get change => 'Change';

  @override
  String get chooseACourse => 'Choose a course';

  @override
  String get sectionNumber => 'Section number';

  @override
  String get capacity => 'Capacity';

  @override
  String get instructor => 'Instructor';

  @override
  String get noInstructor => 'No instructor';

  @override
  String get meetings => 'Meetings';

  @override
  String get addAMeeting => 'Add a meeting';

  @override
  String get noMeetingsAddedASection =>
      'No meetings added. A section without meetings never conflicts with any course.';

  @override
  String get day => 'Day';

  @override
  String get type => 'Type';

  @override
  String get deleteMeeting => 'Delete meeting';

  @override
  String get from => 'From';

  @override
  String get to => 'To';

  @override
  String get room => 'Room';

  @override
  String get aSemesterWithSectionsRegistration =>
      'A semester with sections, registration requests or grades can\'t be deleted';

  @override
  String get editSemester => 'Edit semester';

  @override
  String get newSemester2 => 'New semester';

  @override
  String get deleteSemester => 'Delete semester';

  @override
  String semesterWillBeDeletedA(Object widget) {
    return 'Semester $widget will be deleted. A semester with sections, requests or grades can\'t be deleted.';
  }

  @override
  String get academicYear => 'Academic year';

  @override
  String get term => 'Term';

  @override
  String get classesStart2 => 'Classes start';

  @override
  String get fillInTheOtherDates =>
      'Fill in the other dates from the start date';

  @override
  String get theDatesCanBeEdited =>
      'The dates can be edited after filling. The database checks that they are in the right order.';

  @override
  String get registrationOpens2 => 'Registration opens';

  @override
  String get lateRegistrationEnds => 'Late registration ends';

  @override
  String get addDeadline2 => 'Add deadline';

  @override
  String get dropDeadline2 => 'Drop deadline';

  @override
  String get withdrawDeadline2 => 'Withdraw deadline';

  @override
  String get semesterEnds2 => 'Semester ends';

  @override
  String get currentSemester => 'Current semester';

  @override
  String get onlyOneSemesterIsCurrent =>
      'Only one semester is current, and registration runs on it';

  @override
  String get registrationRequests => 'Registration requests';

  @override
  String get myStudents => 'My students';

  @override
  String get requests => 'Requests';

  @override
  String get noRequests => 'No requests';

  @override
  String get noneOfYourStudentsHas =>
      'None of your students has submitted a registration request this semester yet';

  @override
  String get noRequestsAreWaitingFor =>
      'No requests are waiting for your review';

  @override
  String get youHaveReviewedAllThe =>
      'You have reviewed all the requests sent to you';

  @override
  String get tryADifferentSearchOr =>
      'Try a different search or change the filter';

  @override
  String ofCredits2(Object totalCredits, Object maxCredits) {
    return '$totalCredits of $maxCredits credits';
  }

  @override
  String get overTheLimit => 'Over the limit';

  @override
  String get selectARequestToReview => 'Select a request to review';

  @override
  String get reviewRequest => 'Review request';

  @override
  String get thisRequestDoesntExist => 'This request doesn\'t exist';

  @override
  String get noStudentsHaveBeenAssigned =>
      'No students have been assigned to you yet';

  @override
  String gpa2(Object student) {
    return 'GPA $student';
  }

  @override
  String ofCredits3(Object earnedCredits, Object programCredits) {
    return '$earnedCredits of $programCredits credits';
  }

  @override
  String academicWarning(Object warningsCount) {
    return 'Academic warning × $warningsCount';
  }

  @override
  String get notActive => 'Not active';

  @override
  String get studentPlan => 'Student plan';

  @override
  String get approveTheRequest => 'Approve the request';

  @override
  String sRequestCreditsWillBe(Object fullName, Object totalCredits) {
    return '$fullName\'s request ($totalCredits credits) will be sent to the registration office for final approval.';
  }

  @override
  String get approve => 'Approve';

  @override
  String get approvedAndSentToThe =>
      'Approved and sent to the registration office';

  @override
  String get writeTheReasonForRejection =>
      'Write the reason for rejection so it reaches the student';

  @override
  String get rejectTheRequest => 'Reject the request';

  @override
  String sRequestWillBeRejected(Object fullName) {
    return '$fullName\'s request will be rejected and the reserved seats released, and the reason will reach the student so they can edit their request.';
  }

  @override
  String get reject => 'Reject';

  @override
  String get theRequestWasRejectedAnd =>
      'The request was rejected and the seats released';

  @override
  String get extraCourseForGraduation => 'Extra course for graduation';

  @override
  String willBeAllowedOneExtra(Object fullName) {
    return '$fullName will be allowed one extra course above the credit limit if it leads to graduation. This permission can\'t be undone.';
  }

  @override
  String get allow => 'Allow';

  @override
  String get anExtraCourseForGraduation =>
      'An extra course for graduation was allowed';

  @override
  String get requestedCourses => 'Requested courses';

  @override
  String get thereAreNoCoursesIn => 'There are no courses in this request';

  @override
  String get viewTheStudentsStudyPlan => 'View the student\'s study plan';

  @override
  String get advisorsDecision => 'Advisor\'s decision';

  @override
  String get noteToTheStudent => 'Note to the student';

  @override
  String get optionalWhenApprovingRequiredWhen =>
      'Optional when approving, required when rejecting';

  @override
  String get iAllowedAnExtraCourse =>
      'I allowed an extra course for graduation for this student';

  @override
  String get allowAnExtraCourseFor => 'Allow an extra course for graduation';

  @override
  String get yourNote => 'Your note';

  @override
  String get coordinatorsNote => 'Registration office note';

  @override
  String get waitingForMyReview => 'Waiting for my review';

  @override
  String get reviewed => 'Reviewed';

  @override
  String get all => 'All';

  @override
  String get waitingForYourReview => 'Waiting for your review';

  @override
  String get approvedByAdvisorWithCoordinator =>
      'Approved by advisor — with the registration office';

  @override
  String get approved2 => 'Approved';

  @override
  String get draft => 'Draft';

  @override
  String get allProgramsAndRegulations => 'All programs and regulations';

  @override
  String get noPrograms => 'No programs';

  @override
  String get academicAdvisor => 'Academic advisor';

  @override
  String get theAccountIsNotActive =>
      'The account is not active, please contact the administration';

  @override
  String get couldntReachTheServerCheck =>
      'Couldn\'t reach the server, check your internet and try again';

  @override
  String get theUniversityCodeOrPassword =>
      'The university code or password is incorrect';

  @override
  String get couldntSignInPleaseTry => 'Couldn\'t sign in, please try again';

  @override
  String get courseRegistrationSystem => 'Course Registration System';

  @override
  String get facultyOfEngineeringModernUniversity =>
      'Faculty of Engineering — Modern University for Technology and Information';

  @override
  String get universityCode => 'University code';

  @override
  String get enterTheUniversityCode => 'Enter the university code';

  @override
  String get enterTheCodeOnlyWithout =>
      'Enter the code only, without @mti.edu.eg';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get enterThePassword => 'Enter the password';

  @override
  String get signIn => 'Sign in';

  @override
  String get couldntReachTheServer => 'Couldn\'t reach the server';

  @override
  String scope(Object summary) {
    return 'Scope: $summary';
  }

  @override
  String get yourProgramsRegulationHasntBeen =>
      'Your program\'s regulation hasn\'t been published yet, so your plan and available courses aren\'t shown and you can\'t register. Everything will appear as soon as IT publishes it.';

  @override
  String get noApprovalRequestHasReached =>
      'No approval request has reached you this semester yet';

  @override
  String get noRequestsAreWaitingFor2 =>
      'No requests are waiting for your approval';

  @override
  String get youHaveMadeADecision =>
      'You have made a decision on all the requests sent to you';

  @override
  String get students => 'Students';

  @override
  String get sectionsAndCapacity => 'Sections and capacity';

  @override
  String get waitingForApproval => 'Waiting for approval';

  @override
  String get withAdvisors => 'With advisors';

  @override
  String get rejected2 => 'Rejected';

  @override
  String get unsubmittedDrafts => 'Unsubmitted drafts';

  @override
  String get offeredSections => 'Offered sections';

  @override
  String get full => 'Full';

  @override
  String get nearlyFull => 'Nearly full';

  @override
  String get onWaitlists => 'On waitlists';

  @override
  String get totalStudents => 'Total students';

  @override
  String get active => 'Active';

  @override
  String get academicWarnings2 => 'Academic warnings';

  @override
  String get thereIsNoCurrentSemester =>
      'There is no current semester. Set one from the semesters page.';

  @override
  String theAddPeriodEndedOn(Object formatDate) {
    return 'The add period ended on $formatDate';
  }

  @override
  String get todayIsTheLastDay => 'Today is the last day to add courses';

  @override
  String leftUntilTheAddDeadline(Object daysLabel, Object formatDate) {
    return '$daysLabel left until the add deadline ($formatDate)';
  }

  @override
  String section(Object sectionNo, Object creditsLabel) {
    return 'Section $sectionNo · $creditsLabel';
  }

  @override
  String get notAssignedYet => 'Not assigned yet';

  @override
  String get reserved => 'Reserved';

  @override
  String approved3(Object enrolledCount, Object confirmedCount) {
    return '$enrolledCount ($confirmedCount approved)';
  }

  @override
  String get waitlist => 'Waitlist';

  @override
  String get close => 'Close';

  @override
  String get noStudentAccountsHaveBeen2 =>
      'No student accounts have been added yet';

  @override
  String recordWarningsFor(Object label) {
    return 'Record warnings for $label';
  }

  @override
  String get anAcademicWarningWillBe =>
      'An academic warning will be recorded for every student whose semester GPA is below 2.0 this semester. Run this after all grades are recorded. A warning that was already recorded isn\'t repeated.';

  @override
  String get record => 'Record';

  @override
  String get noNewWarnings => 'No new warnings';

  @override
  String newWarningsWereRecorded(Object count) {
    return '$count new warnings were recorded';
  }

  @override
  String get couldntRecordTheWarningsPlease =>
      'Couldn\'t record the warnings, please try again';

  @override
  String get recordWarningsForTheCurrent =>
      'Record warnings for the current semester';

  @override
  String get noAcademicWarnings => 'No academic warnings';

  @override
  String get noWarningHasBeenRecorded =>
      'No warning has been recorded for any student yet';

  @override
  String get semesterGpa => 'Semester GPA';

  @override
  String get approveRegistration => 'Approve registration';

  @override
  String sRegistrationCoursesCreditsWill(
    Object fullName,
    Object length,
    Object totalCredits,
  ) {
    return '$fullName\'s registration ($length courses, $totalCredits credits) will be finally approved and the courses added to their schedule.';
  }

  @override
  String get approve2 => 'Approve';

  @override
  String sRegistrationWasApproved(Object fullName) {
    return '$fullName\'s registration was approved';
  }

  @override
  String get approvalDecision => 'Approval decision';

  @override
  String get optionalWhenApprovingRequiredWhen2 =>
      'Optional when approving, required when rejecting';

  @override
  String get yourNote2 => 'Your note:';

  @override
  String academicAdvisor2(Object advisorName) {
    return 'Academic advisor: $advisorName';
  }

  @override
  String theirNote(Object advisorNote) {
    return 'Their note: $advisorNote';
  }

  @override
  String get searchByCourseCodeName =>
      'Search by course code, name or instructor';

  @override
  String get noSectionsOffered => 'No sections offered';

  @override
  String get noSectionsHaveBeenOffered =>
      'No sections have been offered this semester yet';

  @override
  String section2(Object sectionNo) {
    return 'Section $sectionNo';
  }

  @override
  String of2(Object enrolledCount, Object capacity) {
    return '$enrolledCount of $capacity';
  }

  @override
  String waitlist2(Object waitlistCount) {
    return 'Waitlist: $waitlistCount';
  }

  @override
  String approved4(Object confirmedCount) {
    return 'Approved: $confirmedCount';
  }

  @override
  String get waitingForMyApproval => 'Waiting for my approval';

  @override
  String get decided => 'Decided';

  @override
  String get withAWaitlist => 'With a waitlist';

  @override
  String get withTheAdvisor => 'With the advisor';

  @override
  String get waitingForYourApproval => 'Waiting for your approval';

  @override
  String get conflict => 'Conflict';

  @override
  String get noCoursesOffered => 'No courses offered';

  @override
  String get noCoursesFromYourStudy =>
      'No courses from your study plan have been offered this semester yet';

  @override
  String get clear => 'Clear';

  @override
  String get selectACourseToSee => 'Select a course to see its details';

  @override
  String get courseDetails => 'Course details';

  @override
  String get thisCourseIsntAvailable => 'This course isn\'t available';

  @override
  String get noStudyPlan => 'No study plan';

  @override
  String get yourProgramsCoursesHaventBeen =>
      'Your program\'s courses haven\'t been set yet';

  @override
  String get meetingsHaventBeenSetYet => 'Meetings haven\'t been set yet';

  @override
  String passed(Object course) {
    return 'Passed · $course';
  }

  @override
  String get registeredThisTerm => 'Registered this term';

  @override
  String failed(Object course) {
    return 'Failed · $course';
  }

  @override
  String get availableToRegister => 'Available to register';

  @override
  String get remaining => 'Remaining';

  @override
  String get creditsEarned => 'Credits earned';

  @override
  String of3(Object earnedCredits, Object total) {
    return '$earnedCredits of $total';
  }

  @override
  String get creditsRemaining => 'Credits remaining';

  @override
  String get cumulativeGpa => 'Cumulative GPA';

  @override
  String get coursesPassed => 'Courses passed';

  @override
  String get coursesRegisteredNow => 'Courses registered now';

  @override
  String get coursesFailed => 'Courses failed';

  @override
  String get passed2 => 'Passed';

  @override
  String get notPassed => 'Not passed';

  @override
  String orHigher(Object minGrade) {
    return '$minGrade or higher';
  }

  @override
  String get notOfferedThisTerm => 'Not offered this term';

  @override
  String get yourAttempts => 'Your attempts';

  @override
  String section3(Object sectionNo) {
    return 'Section $sectionNo';
  }

  @override
  String get noSeatsLeft => 'No seats left';

  @override
  String left(Object seatsLabel) {
    return '$seatsLabel left';
  }

  @override
  String get improvement => 'Improvement';

  @override
  String get onTheWaitlist => 'On the waitlist';

  @override
  String get editASubmittedRequest => 'Edit a submitted request';

  @override
  String get addingACourseWillReturn =>
      'Adding a course will return your request to draft, and you\'ll need to send it to your academic advisor again.';

  @override
  String get add => 'Add';

  @override
  String wasAddedToTheRegistration(Object code) {
    return '$code was added to the registration request';
  }

  @override
  String get youJoinedTheWaitlist => 'You joined the waitlist';

  @override
  String wasRemovedFromTheRequest(Object code) {
    return '$code was removed from the request';
  }

  @override
  String get youHaveAlreadyPassedThis =>
      'You have already passed this course, so registering it will be an improvement (the higher grade counts).';

  @override
  String get seats => 'Seats';

  @override
  String theSectionIsFullOf(Object enrolledCount, Object capacity) {
    return 'The section is full ($enrolledCount of $capacity)';
  }

  @override
  String leftOf(Object seatsLabel, Object enrolledCount, Object capacity) {
    return '$seatsLabel left ($enrolledCount of $capacity)';
  }

  @override
  String get removeFromTheRequest => 'Remove from the request';

  @override
  String get addToTheRequest => 'Add to the request';

  @override
  String get youAreOnTheWaitlist => 'You are on the waitlist';

  @override
  String get joinTheWaitlist => 'Join the waitlist';

  @override
  String get theCourseWillBeAdded =>
      'The course will be added to your request automatically when a seat opens';

  @override
  String get studentsAndStaff => 'Students and staff';

  @override
  String get programPlans => 'Program plans';

  @override
  String get code => 'Code';

  @override
  String get name => 'Name';

  @override
  String get program => 'Program';

  @override
  String get role => 'Role';

  @override
  String get password2 => 'Password';

  @override
  String get courseName => 'Course name';

  @override
  String get year => 'Year';

  @override
  String get phase => 'Phase';

  @override
  String get row => 'row';

  @override
  String get active2 => 'Active';

  @override
  String get postponed => 'Postponed';

  @override
  String get withdrawn => 'Withdrawn';

  @override
  String get dismissed => 'Dismissed';

  @override
  String get graduate => 'Graduate';

  @override
  String get addAnAccount => 'Add an account';

  @override
  String get importFromAFile => 'Import from a file';

  @override
  String get noAccounts => 'No accounts';

  @override
  String get addAnAccountOrImport => 'Add an account or import a file';

  @override
  String get accountCreated => 'Account created';

  @override
  String sDetailsWereSaved(Object fullName) {
    return '$fullName\'s details were saved';
  }

  @override
  String get allPrograms => 'All programs';

  @override
  String advisor(Object advisorName) {
    return 'Advisor: $advisorName';
  }

  @override
  String wasSaved(Object fileName) {
    return '$fileName was saved';
  }

  @override
  String get exportFailedPleaseTryAgain => 'Export failed, please try again';

  @override
  String get export => 'Export';

  @override
  String get theFullCopyContainsAll =>
      'The full copy contains all of the university\'s data: regulations, programs, courses, plans, prerequisites, semesters, accounts and grades. Use it to move to another copy of the system or as a backup. CSV files open in Excel.';

  @override
  String get fullCopyJson => 'Full copy (JSON)';

  @override
  String get import => 'Import';

  @override
  String get everyImportIsCheckedFirst =>
      'Every import is checked first without adding anything. If a row has a problem you\'ll see its number and the reason, and nothing is added. Imports use codes, so the same file can be imported more than once without duplicates.';

  @override
  String get importAFullCopy => 'Import a full copy';

  @override
  String get import2 => 'Import';

  @override
  String get fromAFile => ' from a file';

  @override
  String get goodToKnow => 'Good to know';

  @override
  String get passwordsAreNeverExportedThey =>
      'Passwords are never exported (they are stored encrypted and can\'t be recovered). New accounts created during an import get random passwords shown only once, so save their file and hand it out.';

  @override
  String get systemManagerAccountsAreNot =>
      'IT accounts are not exported; every copy of the system has its own IT accounts.';

  @override
  String get sectionsMeetingsAndCurrentRegistration =>
      'Sections, meetings and current registration requests are not transferred; move data between semesters or create the sections in the new copy.';

  @override
  String get importedGradesAutomaticallyDriveThe =>
      'Imported grades automatically drive the GPA, earned credits and the courses open to each student.';

  @override
  String get theRegulationWasCreatedAs =>
      'The regulation was created as a draft. Publish it so its students can see it.';

  @override
  String get newRegulationWithAPlan => 'New regulation with a plan';

  @override
  String get emptyRegulation => 'Empty regulation';

  @override
  String get noRegulations => 'No regulations';

  @override
  String get createARegulationThenAdd =>
      'Create a regulation, then add its programs';

  @override
  String get publishTheRegulation => 'Publish the regulation';

  @override
  String get hideTheRegulation => 'Hide the regulation';

  @override
  String studentsOfProgramsWillSee(Object nameAr) {
    return 'Students of $nameAr programs will see their plan and available courses and will be able to register.';
  }

  @override
  String studentsOfProgramsWontSee(Object nameAr) {
    return 'Students of $nameAr programs won\'t see their plan or any available courses and can\'t register until you publish it again. Their current registrations aren\'t affected.';
  }

  @override
  String get publish => 'Publish';

  @override
  String get hide => 'Hide';

  @override
  String get theRegulationWasPublishedTo =>
      'The regulation was published to students';

  @override
  String get theRegulationWasHiddenFrom =>
      'The regulation was hidden from students';

  @override
  String get editTheRegulation => 'Edit the regulation';

  @override
  String get hideFromStudents => 'Hide from students';

  @override
  String get publishToStudents => 'Publish to students';

  @override
  String get thereAreNoProgramsIn => 'There are no programs in this regulation';

  @override
  String get newProgram => 'New program';

  @override
  String get publishedToStudents => 'Published to students';

  @override
  String get draftHiddenFromStudents => 'Draft (hidden from students)';

  @override
  String get selectAProgramToEdit => 'Select a program to edit its plan';

  @override
  String get programPlan => 'Program plan';

  @override
  String get thisProgramDoesntExist => 'This program doesn\'t exist';

  @override
  String get editCourse2 => 'Edit course';

  @override
  String get deleteCourse => 'Delete course';

  @override
  String willBeRemovedFromEvery(Object widget) {
    return '$widget will be removed from every plan and prerequisite list. A course with sections or grades can\'t be deleted.';
  }

  @override
  String get courseCode => 'Course code';

  @override
  String get exampleMath101 => 'Example: MATH 101';

  @override
  String get creditHours => 'Credit hours';

  @override
  String get courseType => 'Course type';

  @override
  String get countsTowardTheGpa => 'Counts toward the GPA';

  @override
  String get chooseACourse2 => 'Choose a course';

  @override
  String get thePasswordIsShownOnly =>
      'Copy the password and give it to the account owner. The system keeps an encrypted copy IT can show if it is forgotten, and the owner can change it from their account button.';

  @override
  String get done => 'Done';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get electiveGroups => 'Elective groups';

  @override
  String get noGroups => 'No groups';

  @override
  String get electiveCoursesMustBePlaced =>
      'Elective courses must be placed in a group';

  @override
  String atLeast(Object code, Object phaseLabel, Object creditsLabel) {
    return '$code · $phaseLabel · at least $creditsLabel';
  }

  @override
  String get newGroup => 'New group';

  @override
  String get editGroup => 'Edit group';

  @override
  String get newElectiveGroup => 'New elective group';

  @override
  String get deleteGroup => 'Delete group';

  @override
  String theGroupWillBeDeleted(Object widget) {
    return 'The group $widget will be deleted. A group that contains courses can\'t be deleted.';
  }

  @override
  String get exampleBasicEl => 'Example: BASIC_EL';

  @override
  String get minimumCreditsRequiredFromThe =>
      'Minimum credits required from the group';

  @override
  String get aJsonFileExportedFrom =>
      'A JSON file exported from \"Full copy\". Everything is added or updated by code, so the same copy can be imported more than once without duplicates. Existing accounts are left as they are, and new accounts get random passwords shown only once. If any row has a problem, nothing is added.';

  @override
  String get theFileIsNotValid => 'The file is not valid JSON';

  @override
  String get thisIsNotAFull => 'This is not a full copy file from the system';

  @override
  String get theFileContainsNoData => 'The file contains no data';

  @override
  String get programs => 'Programs';

  @override
  String get planCourses => 'Plan courses';

  @override
  String get couldntOpenTheFile => 'Couldn\'t open the file';

  @override
  String get theTemplateWasSaved => 'The template was saved';

  @override
  String get couldntSaveTheFile => 'Couldn\'t save the file';

  @override
  String get theSignInDetailsWere => 'The sign-in details were saved';

  @override
  String get chooseAFile => 'Choose a file';

  @override
  String get changeTheFile => 'Change the file';

  @override
  String get downloadATemplate => 'Download a template';

  @override
  String get checkTheFile => 'Check the file';

  @override
  String import3(Object total, Object unit) {
    return 'Import $total $unit';
  }

  @override
  String get saveSignInDetails => 'Save sign-in details';

  @override
  String theFileIsValidReady(Object total, Object unit) {
    return 'The file is valid: $total $unit ready to import.';
  }

  @override
  String ofRowsHaveProblemsFix(Object failed, Object total) {
    return '$failed of $total rows have problems. Fix the file and choose it again; nothing was added.';
  }

  @override
  String imported(Object total, Object unit) {
    return 'Imported $total $unit.';
  }

  @override
  String get passwordsAreShownHereOnly =>
      'Passwords are shown here only once. Save the sign-in details file before closing.';

  @override
  String get chooseThePlanSheetFile => 'Choose the plan sheet file first';

  @override
  String get addARegulationItsProgram =>
      'Add a regulation, its program and all its courses and prerequisites at once from a file. The file is checked first and nothing is added if there is a mistake. The regulation is created as a draft and isn\'t shown to students until you publish it.';

  @override
  String get regulation => 'Regulation';

  @override
  String get regulationCode => 'Regulation code';

  @override
  String get exampleR2022 => 'Example: R2022';

  @override
  String get regulationName => 'Regulation name';

  @override
  String get englishNameOptional => 'English name (optional)';

  @override
  String get yearOfEffectOptional => 'Year of effect (optional)';

  @override
  String get creditLimitsPerTerm => 'Credit limits per term';

  @override
  String get normalMaximum => 'Normal maximum';

  @override
  String get maximumForHighGpaStudents => 'Maximum for high-GPA students';

  @override
  String get gpaRequiredForTheHigher => 'GPA required for the higher limit';

  @override
  String get maximumInTheSummerSemester => 'Maximum in the summer semester';

  @override
  String get maximumForLowGpaOptional => 'Maximum for low GPA (optional)';

  @override
  String get gpaBelowWhichCountsAs => 'GPA below which counts as low';

  @override
  String get summerMaximumForAGpa =>
      'Summer maximum for a GPA below the high one (optional)';

  @override
  String get programCode => 'Program code';

  @override
  String get exampleComm22 => 'Example: COMM22';

  @override
  String get programName => 'Program name';

  @override
  String get englishName => 'English name';

  @override
  String get totalGraduationCredits => 'Total graduation credits';

  @override
  String get mustEqualTheTotalCredits =>
      'Must equal the total credits of the plan';

  @override
  String get planSheet => 'Plan sheet';

  @override
  String get createTheRegulation => 'Create the regulation';

  @override
  String get check => 'Check';

  @override
  String get from0To4 => 'From 0 to 4';

  @override
  String get aNumberFrom0To => 'A number from 0 to 4';

  @override
  String thePlanIsValidTotal(
    Object total,
    Object unit,
    Object planCredits,
    Object programCredits,
  ) {
    return 'The plan is valid: $total $unit, total credits $planCredits of $programCredits. Ready to create.';
  }

  @override
  String problemsFixTheDataOr(Object failed) {
    return '$failed problems. Fix the data or the file and check again; nothing was added.';
  }

  @override
  String get addACourseToThe => 'Add a course to the plan';

  @override
  String get allMatchingCoursesAreAlready =>
      'All matching courses are already in the plan, or create a new course';

  @override
  String get coursePlacementInThePlan => 'Course placement in the plan';

  @override
  String add2(Object code) {
    return 'Add $code';
  }

  @override
  String get removeFromThePlan => 'Remove from the plan';

  @override
  String willBeRemovedFromThe(Object code) {
    return '$code will be removed from the program plan only; the course itself stays in the catalog.';
  }

  @override
  String get courseDetails2 => 'Course details';

  @override
  String get electiveGroup => 'Elective group';

  @override
  String get thereAreNoGroupsCreate =>
      'There are no groups; create one with the \"Elective groups\" button';

  @override
  String get chooseTheGroup => 'Choose the group';

  @override
  String get editProgram => 'Edit program';

  @override
  String get deleteProgram => 'Delete program';

  @override
  String theProgramAndItsStudy(Object widget) {
    return 'The program $widget and its study plan and elective groups will be deleted. A program with students can\'t be deleted.';
  }

  @override
  String get chooseTheRegulation => 'Choose the regulation';

  @override
  String get exampleComm => 'Example: COMM';

  @override
  String get maximumNumberOfMainSemesters => 'Maximum number of main semesters';

  @override
  String get minimumCreditsPerTermOptional =>
      'Minimum credits per term (optional)';

  @override
  String get leaveEmptyIfTheRegulation =>
      'Leave empty if the regulation doesn\'t set it';

  @override
  String copy2(Object code) {
    return 'Copy $code';
  }

  @override
  String get allPlanCoursesWithTheir =>
      'All plan courses with their placements and the elective groups are copied, then you can edit the copy freely without affecting the original.';

  @override
  String get theNewRegulation => 'The new regulation';

  @override
  String get newProgramCode => 'New program code';

  @override
  String graduation(Object creditsLabel) {
    return 'Graduation: $creditsLabel';
  }

  @override
  String compulsoryInThePlan(Object compulsory) {
    return 'Compulsory in the plan: $compulsory';
  }

  @override
  String electivesAvailable(Object elective) {
    return 'Electives available: $elective';
  }

  @override
  String courses2(Object length) {
    return '$length courses';
  }

  @override
  String get editProgram2 => 'Edit program';

  @override
  String get copyProgram => 'Copy program';

  @override
  String get editRegulation => 'Edit regulation';

  @override
  String get newRegulation => 'New regulation';

  @override
  String get deleteRegulation => 'Delete regulation';

  @override
  String theRegulationWillBeDeleted(Object widget) {
    return 'The regulation $widget will be deleted. A regulation with programs can\'t be deleted.';
  }

  @override
  String get exampleR2007 => 'Example: R2007';

  @override
  String get extraLimitsOptional => 'Extra limits (optional)';

  @override
  String get ifEmptyTheNormalLimits =>
      'If empty, the normal limits apply. Example for the 2022 regulation: 14 credits for a GPA below 2.0, and 8 credits in the summer for a GPA below 3.0.';

  @override
  String get maximumForLowGpa => 'Maximum for low GPA';

  @override
  String get summerMaximumForAGpa2 =>
      'Summer maximum for a GPA below the high one';

  @override
  String get resetPassword => 'Reset password';

  @override
  String aNewPasswordWillBe(Object fullName) {
    return 'A new password will be created for $fullName, and the old password will stop working.';
  }

  @override
  String get reset => 'Reset';

  @override
  String get newPassword => 'New password';

  @override
  String get editAccount => 'Edit account';

  @override
  String get itsTheSignInName =>
      'It\'s the sign-in name, English letters and digits';

  @override
  String get theCodeIsRequired => 'The code is required';

  @override
  String get studyProgram => 'Study program';

  @override
  String get cantBeChangedTheStudent =>
      'Can\'t be changed: the student has grades or registrations';

  @override
  String get chooseTheProgram => 'Choose the program';

  @override
  String get noAdvisor => 'No advisor';

  @override
  String get programsTheyCoordinate => 'Programs whose requests they review';

  @override
  String get ifNoneIsChosenThey => 'If none is chosen, they see all programs.';

  @override
  String get studyStatus => 'Study status';

  @override
  String get phoneNumberOptional => 'Phone number (optional)';

  @override
  String get passwordOptional => 'Password (optional)';

  @override
  String get ifLeftEmptyARandom =>
      'If left empty, a random password is generated';

  @override
  String get staff => 'Staff';

  @override
  String notificationsUnread(Object unread) {
    return 'Notifications ($unread unread)';
  }

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get advisorAndCoordinatorDecisionsAnd =>
      'Advisor and registration office decisions and new grades will appear here';

  @override
  String get notSentYet => 'Not sent yet';

  @override
  String get waitingForTheAcademicAdvisor => 'Waiting for the academic advisor';

  @override
  String get waitingForTheProgramCoordinator =>
      'Waiting for the registration office';

  @override
  String get deleteAnApprovedCourse => 'Delete an approved course';

  @override
  String isAnApprovedCourseIn(Object title) {
    return '$title is an approved course in your registration. Deleting it now will be recorded as a drop or a withdrawal depending on the academic dates, and can\'t be undone.';
  }

  @override
  String willBeDeletedAndYour(Object title) {
    return '$title will be deleted, and your request will return to draft and need to be sent to the advisor again.';
  }

  @override
  String willBeRemovedFromThe2(Object title) {
    return '$title will be removed from the request and its seat released for another student.';
  }

  @override
  String get sendTheRequestToThe => 'Send the request to the advisor';

  @override
  String coursesCreditsWillBeSent(Object length, Object totalCredits) {
    return '$length courses ($totalCredits credits) will be sent to the academic advisor for review.';
  }

  @override
  String get send => 'Send';

  @override
  String get theRequestWasSentTo =>
      'The request was sent to the academic advisor';

  @override
  String get youHaventChosenCoursesYet => 'You haven\'t chosen courses yet';

  @override
  String get addTheCoursesYouWant =>
      'Add the courses you want to register from the list of available courses';

  @override
  String get browseCourses => 'Browse courses';

  @override
  String get yourRequestHasntBeenSent =>
      'Your request hasn\'t been sent yet. Review the courses, then send it to your academic advisor.';

  @override
  String get yourRequestWasSentAnd =>
      'Your request was sent and is now with the academic advisor for review.';

  @override
  String get theAcademicAdvisorApprovedYour =>
      'The academic advisor approved your request, and it\'s waiting for the registration office\'s final approval.';

  @override
  String get yourRegistrationForThisSemester =>
      'Your registration for this semester was approved.';

  @override
  String get yourRequestWasRejectedYou =>
      'Your request was rejected. You can edit the courses and send a new request.';

  @override
  String get advisorsNote => 'Advisor\'s note';

  @override
  String get deleteTheCourse => 'Delete the course';

  @override
  String get totalCredits => 'Total credits';

  @override
  String of4(Object total, Object max) {
    return '$total of $max';
  }

  @override
  String numberOfCourses(Object length) {
    return 'Number of courses: $length';
  }

  @override
  String get youreAllowedOneExtraCourse =>
      'You\'re allowed one extra course for graduation with the advisor\'s approval';

  @override
  String get sendToTheAdvisor => 'Send to the advisor';

  @override
  String get yourRegistrationIsApproved => 'Your registration is approved';

  @override
  String get theRequestHasAlreadyBeen => 'The request has already been sent';

  @override
  String get welcome => 'Welcome';

  @override
  String welcome2(Object name) {
    return 'Welcome, $name';
  }

  @override
  String get noGpaYet => 'No GPA yet';

  @override
  String get outOf400 => 'out of 4.00';

  @override
  String of5(Object earnedCredits, Object programTotalCredits) {
    return '$earnedCredits of $programTotalCredits';
  }

  @override
  String get academicLevel => 'Academic level';

  @override
  String get thereIsNoOpenSemester => 'There is no open semester right now';

  @override
  String get registrationStatus => 'Registration status';

  @override
  String get youHaventStartedRegistering => 'You haven\'t started registering';

  @override
  String numberOfCoursesCredits(
    Object length,
    Object totalCredits,
    Object registration,
  ) {
    return 'Number of courses: $length · $totalCredits$registration credits';
  }

  @override
  String get registerYourCourses => 'Register your courses';

  @override
  String get viewTheRegistrationRequest => 'View the registration request';

  @override
  String registrationOpensIn(Object daysLabel, Object formatDate) {
    return 'Registration opens in $daysLabel ($formatDate)';
  }

  @override
  String get theRegistrationDeadlineHasntBeen =>
      'The registration deadline hasn\'t been set';

  @override
  String theRegistrationPeriodEndedOn(Object formatDate) {
    return 'The registration period ended on $formatDate';
  }

  @override
  String get todayIsTheLastDay2 =>
      'Today is the last day to register and add courses';

  @override
  String leftUntilTheRegistrationDeadline(Object daysLabel, Object formatDate) {
    return '$daysLabel left until the registration deadline ($formatDate)';
  }

  @override
  String get home => 'Home';

  @override
  String get availableCourses => 'Available courses';

  @override
  String get registrationRequest => 'Registration request';

  @override
  String get studyPlan => 'Study plan';

  @override
  String get myRequest => 'My request';

  @override
  String get myPlan => 'My plan';

  @override
  String of6(Object earnedCredits, Object programCredits) {
    return '$earnedCredits of $programCredits';
  }

  @override
  String get level => 'Level';

  @override
  String semester2(Object semesterLabel) {
    return '$semesterLabel semester';
  }

  @override
  String sentOn(Object formatDate) {
    return 'Sent on $formatDate';
  }

  @override
  String addDeadline3(Object formatDate) {
    return 'Add deadline $formatDate';
  }

  @override
  String courses3(Object length) {
    return '$length courses';
  }

  @override
  String get aboveTheMaximumAllowed => 'Above the maximum allowed';

  @override
  String get anExtraCourseForGraduation2 =>
      'An extra course for graduation is allowed';

  @override
  String get mySections => 'My sections';

  @override
  String get weeklySchedule => 'Weekly schedule';

  @override
  String get schedule => 'Schedule';

  @override
  String get noMeetings => 'No meetings';

  @override
  String get noMeetingsHaveBeenSet =>
      'No meetings have been set for your sections yet';

  @override
  String get noSections => 'No sections';

  @override
  String get youHaventBeenAssignedTo =>
      'You haven\'t been assigned to any sections this semester yet';

  @override
  String approvedStudents(Object confirmedCount) {
    return 'Approved students: $confirmedCount';
  }

  @override
  String capacity2(Object capacity) {
    return 'Capacity: $capacity';
  }

  @override
  String get selectASectionToRecord =>
      'Select a section to record its students\' grades';

  @override
  String get studentRoster => 'Student roster';

  @override
  String get thisSectionDoesntExist => 'This section doesn\'t exist';

  @override
  String get theStudentIsntRegisteredIn =>
      'The student isn\'t registered in this section';

  @override
  String get thisGradeCantBeRecorded => 'This grade can\'t be recorded';

  @override
  String theGradeOfWasCleared(Object universityCode) {
    return 'The grade of $universityCode was cleared';
  }

  @override
  String recordedFor(Object grade, Object universityCode) {
    return 'Recorded $grade for $universityCode';
  }

  @override
  String registeredStudents(Object length) {
    return 'Registered students ($length)';
  }

  @override
  String ofRecorded(Object graded, Object length) {
    return '$graded of $length recorded';
  }

  @override
  String get noRegisteredStudents => 'No registered students';

  @override
  String get studentsAppearHereAfterTheir =>
      'Students appear here after their registration in the section is approved';

  @override
  String get noGrade => 'No grade';

  @override
  String get unexpectedError => 'An unexpected error occurred';

  @override
  String get roleStudent => 'Student';

  @override
  String get roleAdvisor => 'Advisor';

  @override
  String get roleAdmin => 'Control';

  @override
  String get roleSystemManager => 'IT';

  @override
  String get statusUnavailable => 'Unavailable';

  @override
  String get statusUnderReview => 'Under review';

  @override
  String get daySunday => 'Sunday';

  @override
  String get dayMonday => 'Monday';

  @override
  String get dayTuesday => 'Tuesday';

  @override
  String get dayWednesday => 'Wednesday';

  @override
  String get dayThursday => 'Thursday';

  @override
  String get dayFriday => 'Friday';

  @override
  String get daySaturday => 'Saturday';

  @override
  String get phasePreparatory => 'Preparatory phase';

  @override
  String get phaseBasic => 'Basic phase';

  @override
  String get phaseSpecialized => 'Specialization phase';

  @override
  String get yearPreparatory => 'Preparatory';

  @override
  String get yearFirstSpec => 'First specialization year';

  @override
  String get yearSecondSpec => 'Second specialization year';

  @override
  String get yearThirdSpec => 'Third specialization year';

  @override
  String get yearFourthSpec => 'Fourth specialization year';

  @override
  String get yearOther => 'Other courses';

  @override
  String get termFirst => 'First term';

  @override
  String get termSecond => 'Second term';

  @override
  String get outsideStudyPlan => 'Outside the study plan';

  @override
  String get levelOne => 'Level 1';

  @override
  String get levelTwo => 'Level 2';

  @override
  String get levelThree => 'Level 3';

  @override
  String get levelFour => 'Level 4';

  @override
  String get levelFive => 'Level 5';

  @override
  String get semesterFall => 'Fall semester';

  @override
  String get semesterSpring => 'Spring semester';

  @override
  String get semesterSummer => 'Summer semester';

  @override
  String creditsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n credits',
      one: '1 credit',
    );
    return '$_temp0';
  }

  @override
  String daysCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String seatsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n seats',
      one: '1 seat',
    );
    return '$_temp0';
  }

  @override
  String get monthJanuary => 'January';

  @override
  String get monthFebruary => 'February';

  @override
  String get monthMarch => 'March';

  @override
  String get monthApril => 'April';

  @override
  String get monthMay => 'May';

  @override
  String get monthJune => 'June';

  @override
  String get monthJuly => 'July';

  @override
  String get monthAugust => 'August';

  @override
  String get monthSeptember => 'September';

  @override
  String get monthOctober => 'October';

  @override
  String get monthNovember => 'November';

  @override
  String get monthDecember => 'December';

  @override
  String get timeJustNow => 'Just now';

  @override
  String minutesAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String hoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String daysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String limitMax(Object count) {
    return 'Maximum $count credits';
  }

  @override
  String limitHigh(Object count, Object gpa) {
    return '$count for a GPA of $gpa or more';
  }

  @override
  String limitLow(Object count, Object gpa) {
    return '$count for a GPA below $gpa';
  }

  @override
  String limitSummer(Object count) {
    return '$count in summer';
  }

  @override
  String limitSummerLow(Object count, Object low, Object gpa) {
    return '$count in summer ($low for a GPA below $gpa)';
  }

  @override
  String get limitJoin => ', ';

  @override
  String get courseKindRegular => 'Regular';

  @override
  String get courseKindProject => 'Graduation project';

  @override
  String get courseKindTraining => 'Training';

  @override
  String get courseKindZeroCredit => 'Zero credits';

  @override
  String get csvEmpty => 'The file is empty';

  @override
  String csvMissingColumns(Object missing) {
    return 'The file is missing required columns: $missing';
  }

  @override
  String get csvNoRows => 'The file has no rows after the header';

  @override
  String get importUsersTitle => 'Import accounts from a file';

  @override
  String get importUsersUnit => 'account';

  @override
  String get importUsersHelp =>
      'The first row has the column names: code and name are required; program (program code), advisor (advisor code), phone, role and password are optional. A student must have a program. If you leave password empty, a random password is generated for each account.';

  @override
  String get importCoursesTitle => 'Import courses from a file';

  @override
  String get importCoursesUnit => 'course';

  @override
  String get importCoursesHelp =>
      'Required columns: code, title and credits. Optional: lecture, exercise and lab (lecture, tutorial and lab hours), kind (regular / project / training / zero_credit) and counts_in_gpa (true / false). An existing course with the same code has its details updated.';

  @override
  String get importPlanTitle => 'Import a program plan from a file';

  @override
  String get importPlanUnit => 'course';

  @override
  String get importPlanHelp =>
      'Required columns: program (program code) and course (course code, it must already exist). Optional: year (0 = preparatory, 1 to 4 = specialization years) and term (1 or 2), which must be set together; phase (preparatory / basic / specialized); requirement (compulsory / elective); and group (elective group code, it must already exist). If phase is empty it is derived from the year, and requirement is elective when a group is given.';

  @override
  String get importPrerequisitesTitle => 'Import prerequisites from a file';

  @override
  String get importPrerequisitesUnit => 'prerequisite';

  @override
  String get importPrerequisitesHelp =>
      'Required columns: course and prerequisite (the prerequisite of that course). Optional: min_grade (the lowest passing grade in the prerequisite, default D). The database rejects any circular prerequisite.';

  @override
  String get importGradesTitle => 'Import student grades from a file';

  @override
  String get importGradesUnit => 'grade';

  @override
  String get importGradesHelp =>
      'Required columns: student (university code), course (course code), year (academic year such as 2024/2025 or 2024-2025), term (fall / spring / summer, or 1 / 2 / 3) and grade (such as A, B+ or F). Optional: percent. The course must be in the student\'s program plan, and the semester is created if it doesn\'t exist. GPA and credits are calculated automatically from the grades.';

  @override
  String get importPlanSheetTitle => 'Regulation plan sheet';

  @override
  String get importPlanSheetUnit => 'row';

  @override
  String get importPlanSheetHelp =>
      'One row per course, and the column names in the first row. Required: code, title and credits. year (0 = preparatory, 1 to 4) and term (1 or 2) give the course\'s place in the plan. kind (regular / project / training / zero_credit). prerequisites lists the course\'s prerequisites separated by ; with an optional grade after : such as ELE 111;EMP 012:C. min_earned_credits is the minimum earned credits needed to register the course (such as the graduation project). An elective group is a row with type = group: code is its code, title is its name and credits is the minimum credits required from it, and a course belongs to a group through the group column.';

  @override
  String get rejectRegistrationClosed => 'Registration is currently closed';

  @override
  String get rejectStudentNotActive =>
      'Your academic status doesn\'t allow registration, please contact student affairs';

  @override
  String get rejectNotInStudyPlan =>
      'This course isn\'t part of your program\'s study plan';

  @override
  String get rejectAlreadyRegistered =>
      'You have already registered this course';

  @override
  String get rejectPrerequisitesNotMet =>
      'You must pass this course\'s prerequisite with at least a D';

  @override
  String get rejectProjectNotInSummer =>
      'The graduation project can\'t be registered in the summer semester';

  @override
  String get rejectCreditLimitExceeded =>
      'Adding this course exceeds your maximum allowed credits';

  @override
  String get rejectTimeConflict =>
      'This section\'s time conflicts with another course in your schedule';

  @override
  String get rejectSectionFull =>
      'This section is full, you can join the waitlist';

  @override
  String get rejectSectionNotFound => 'This section doesn\'t exist';

  @override
  String get rejectBelowMinCredits =>
      'Your credits can\'t fall below the semester minimum';

  @override
  String get rejectWithdrawDeadlinePassed =>
      'The final deadline to withdraw from the course has passed';

  @override
  String get rejectSectionNotFull =>
      'There are still seats available in this section, you can register directly';

  @override
  String get rejectNoDraftRequest =>
      'There is no open registration request to send';

  @override
  String get rejectEmptyRequest =>
      'You haven\'t chosen any courses yet, add courses first';

  @override
  String get rejectNotAllowed =>
      'You\'re not allowed to perform this operation';

  @override
  String get rejectWrongStatus =>
      'The request status changed, please refresh the page and try again';

  @override
  String get rejectNotFound => 'This course isn\'t in your registration';

  @override
  String get rejectNotActive => 'This course is no longer registered for you';

  @override
  String get rejectDropped => 'The course was dropped';

  @override
  String get rejectWithdrawn => 'You withdrew from the course';

  @override
  String get rejectSameCourse => 'A course can\'t be its own prerequisite';

  @override
  String get rejectAlreadyExists => 'This course is already a prerequisite';

  @override
  String get rejectInvalidGrade =>
      'The grade is not valid; it must come from the grade scale, and for prerequisites it must be a passing grade';

  @override
  String get rejectCycleDetected =>
      'Not allowed: this prerequisite would create a circular dependency between courses';

  @override
  String get rejectInvalidCode =>
      'The university code must be English letters and digits only (3 to 30 characters)';

  @override
  String get rejectInvalidName => 'The name is required';

  @override
  String get rejectInvalidRole => 'The role is unknown';

  @override
  String get rejectWeakPassword => 'The password must be at least 6 characters';

  @override
  String get rejectProgramRequired => 'Choose the student\'s study program';

  @override
  String get rejectProgramNotFound => 'This study program doesn\'t exist';

  @override
  String get rejectAdvisorNotFound => 'This academic advisor doesn\'t exist';

  @override
  String get rejectCodeExists => 'This code is already in use';

  @override
  String get rejectUserNotFound => 'This account doesn\'t exist';

  @override
  String get rejectInvalidStatus => 'The study status is not valid';

  @override
  String get rejectNotAStudent => 'This field is for students only';

  @override
  String get rejectHasRecords =>
      'A student who has grades or registrations can\'t change program';

  @override
  String get rejectEmpty => 'The file contains no rows';

  @override
  String get rejectTooMany =>
      'The file is too large, the maximum is 3000 rows at a time';

  @override
  String get rejectInvalidValue => 'One of the entered values is not valid';

  @override
  String get rejectInvalidKind => 'The course type is not valid';

  @override
  String get rejectInvalidPhase => 'The phase is not valid';

  @override
  String get rejectInvalidRequirement =>
      'The course requirement type (compulsory / elective) is not valid';

  @override
  String get rejectInvalidSlot =>
      'Year and term must both be set or both left empty';

  @override
  String get rejectGroupRequired =>
      'An elective course must belong to an elective group';

  @override
  String get rejectGroupNotFound =>
      'This elective group is not part of the program';

  @override
  String get rejectRegulationNotFound => 'This regulation doesn\'t exist';

  @override
  String get rejectHasPrograms =>
      'A regulation with programs can\'t be deleted; delete its programs or move them to another regulation';

  @override
  String get rejectHasStudents => 'A program with students can\'t be deleted';

  @override
  String get rejectHasCourses =>
      'A group with courses can\'t be deleted; move its courses first';

  @override
  String get rejectHasEnrollments =>
      'The course can\'t be removed: the program\'s students are registered in it this semester';

  @override
  String get rejectInUse =>
      'A course with sections or grades can\'t be deleted';

  @override
  String get rejectInvalidDates =>
      'The dates are in the wrong order: registration opens, classes start, add, drop, withdraw, then semester end';

  @override
  String get rejectSemesterExists =>
      'This semester already exists for the same year and term';

  @override
  String get rejectSectionExists =>
      'This section number already exists for the same course in this semester';

  @override
  String get rejectCapacityBelowEnrolled =>
      'The capacity is lower than the number currently registered in the section';

  @override
  String get rejectInstructorNotFound => 'This instructor doesn\'t exist';

  @override
  String get rejectInvalidMeeting =>
      'Invalid meeting: check the day and time (the end must be after the start) and that meetings don\'t overlap';

  @override
  String get rejectInstructorConflict =>
      'The section\'s meetings conflict with another section of the same instructor';

  @override
  String get rejectRoomConflict =>
      'The room is booked at the same time for another section';

  @override
  String get rejectCourseNotFound =>
      'This course doesn\'t exist in the catalog';

  @override
  String get rejectInvalidSemester =>
      'The academic year or term is not valid (example: 2024/2025 and fall)';

  @override
  String get rejectInvalidPackage =>
      'This file is not a valid full copy of the system';

  @override
  String get rejectError => 'An unexpected error occurred in this row';

  @override
  String get rejectRegulationNotPublished =>
      'Your program\'s regulation hasn\'t been published yet, please contact IT';

  @override
  String get rejectMinCreditsNotMet =>
      'You haven\'t completed the minimum credits required to register this course';

  @override
  String get rejectEmptyPlan =>
      'A regulation without a plan can\'t be published: add courses to at least one program';

  @override
  String get rejectCourseDiffers =>
      'This code belongs to an existing course with a different name or credits; use a new code or edit the existing course first';

  @override
  String get rejectCreditsMismatch =>
      'The plan\'s total credits (compulsory + minimum of the elective groups) don\'t equal the program\'s credits';

  @override
  String get rejectNotACoordinator =>
      'This account is not a teaching assistant';

  @override
  String get rejectStudentNotFound => 'This student doesn\'t exist';

  @override
  String get rejectSemesterNotFound => 'This semester doesn\'t exist';

  @override
  String get language => 'Language';

  @override
  String get csvListJoin => ' and ';

  @override
  String sectionProblemsSuffix(Object failed) {
    return ' ($failed with problems)';
  }

  @override
  String ofMaxSuffix(Object max) {
    return ' of $max';
  }

  @override
  String get transcriptTitle => 'Academic transcript';

  @override
  String get transcriptOpen => 'Transcript';

  @override
  String get transcriptPrint => 'Print';

  @override
  String get transcriptSavePdf => 'Save PDF';

  @override
  String get transcriptSaved => 'The transcript was saved';

  @override
  String get transcriptPrintFailed => 'Couldn\'t prepare the transcript file';

  @override
  String get transcriptUniversity =>
      'Modern University for Technology and Information — Faculty of Engineering';

  @override
  String transcriptIssued(Object date) {
    return 'Issued on $date';
  }

  @override
  String get transcriptDisclaimer =>
      'Issued by the course registration system; not a substitute for the officially stamped certificate from student affairs.';

  @override
  String transcriptPage(Object page, Object pages) {
    return 'Page $page of $pages';
  }

  @override
  String get transcriptName => 'Student name';

  @override
  String get transcriptCode => 'University code';

  @override
  String get transcriptProgram => 'Program';

  @override
  String get transcriptRegulation => 'Regulation';

  @override
  String get transcriptAdmission => 'Admitted';

  @override
  String get transcriptStatus => 'Study status';

  @override
  String get transcriptLevel => 'Level';

  @override
  String get transcriptGpa => 'Cumulative GPA';

  @override
  String get transcriptEarned => 'Credits earned';

  @override
  String transcriptEarnedOf(Object earned, Object total) {
    return '$earned of $total';
  }

  @override
  String get transcriptCourseCode => 'Code';

  @override
  String get transcriptCourseTitle => 'Course';

  @override
  String get transcriptCredits => 'Credits';

  @override
  String get transcriptGrade => 'Grade';

  @override
  String get transcriptPoints => 'Points';

  @override
  String transcriptSemesterGpa(Object gpa) {
    return 'Semester GPA: $gpa';
  }

  @override
  String transcriptCumulativeGpa(Object gpa) {
    return 'Cumulative GPA: $gpa';
  }

  @override
  String transcriptSemesterCredits(Object earned, Object attempted) {
    return 'Credits earned: $earned of $attempted';
  }

  @override
  String get transcriptInProgress => 'In progress';

  @override
  String get transcriptImprovement => 'Improvement';

  @override
  String get transcriptEmpty => 'No grades have been recorded yet';

  @override
  String get regAcademicRules => 'Academic rules';

  @override
  String get regWarningThreshold => 'Academic warning threshold';

  @override
  String get regWarningHelp =>
      'A semester GPA below it is recorded as a warning';

  @override
  String get regLevelThresholds => 'Earned-credit percentages for the levels';

  @override
  String regLevelUpTo(Object level) {
    return 'Level $level up to %';
  }

  @override
  String get regLevelsHelp => 'Level 5 is anything above level 4.';

  @override
  String get regLevelsInvalid =>
      'The percentages must increase, between 1 and 99';

  @override
  String regRulesLabel(Object gpa, Object levels) {
    return 'Warning below $gpa · levels $levels%';
  }

  @override
  String get importXlsOld =>
      'Old .xls files aren\'t supported. Open the file in Excel and save it as Excel Workbook (.xlsx) or CSV.';

  @override
  String get importXlsxInvalid =>
      'Couldn\'t read the Excel file. Make sure it isn\'t damaged and is saved as .xlsx, then try again.';

  @override
  String get importSheet => 'Sheet';

  @override
  String importSheetRows(String name, int count) {
    return '$name ($count rows)';
  }

  @override
  String get importMatchColumns => 'Match columns';

  @override
  String get importHideColumns => 'Hide column matching';

  @override
  String get importMatchHelp =>
      'Choose the column in your file for each field. Fields marked * are required; the rest are optional.';

  @override
  String get importColumnNone => '— not in the file —';

  @override
  String importColumnN(int n) {
    return 'Column $n';
  }

  @override
  String get importFormatsHint =>
      'Accepts an Excel (.xlsx) or CSV file whose first row has the column names. If the column names differ (such as a file exported from Oracle), pick them under \"Match columns\".';

  @override
  String get downloadExcelTemplate => 'Download Excel template';

  @override
  String get rejectImprovementLimitReached =>
      'You have used all the course improvements your regulation allows';

  @override
  String get rejectGradeNotInRegulation =>
      'This grade is not part of the student\'s regulation';

  @override
  String get rejectRetakeGradeCapped =>
      'The student failed this course before, and their regulation caps the grade of a retake';

  @override
  String get regGradingRules => 'Grading rules';

  @override
  String get regGradeLetters => 'Grades used by the regulation';

  @override
  String get regGradeLettersHelp =>
      'A grade that is not selected cannot be recorded for this regulation\'s students';

  @override
  String get regGradeLettersInvalid =>
      'Select F and at least one passing grade';

  @override
  String get regRetakeCap => 'Highest grade for a course retaken after failing';

  @override
  String get regNoCap => 'No cap';

  @override
  String get regMaxImprovements => 'Most course improvements during the study';

  @override
  String get regMaxImprovementsHelp => 'Empty = no limit';

  @override
  String regGradingLabel(Object cap, Object improvements) {
    return 'Retake after failing: $cap · improvements: $improvements';
  }

  @override
  String get regUnlimited => 'unlimited';

  @override
  String get courseMinEarnedCredits =>
      'Least earned credits to register it (optional)';

  @override
  String get courseMinEarnedCreditsHelp =>
      'Such as the graduation project. Empty = no condition';

  @override
  String courseSharedWarning(Object programs) {
    return 'This course is in the plan of: $programs. Any change to its details shows in all of them.';
  }

  @override
  String get semGradesButton => 'Record a full semester';

  @override
  String get semGradesTitle => 'Record a full semester\'s grades';

  @override
  String get semGradesHelp =>
      'Pick the semester, then set a grade next to each course the student took in it. Courses left empty are skipped.';

  @override
  String get semGradesOnlyRemaining => 'Only courses not passed yet';

  @override
  String get semGradesAllPlan => 'Whole plan';

  @override
  String get semGradesPlace => 'Place in the plan';

  @override
  String get semGradesSearch => 'Search by course code or name';

  @override
  String get semGradesNone => 'No courses match';

  @override
  String semGradesCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count courses will be recorded',
      one: '1 course will be recorded',
      zero: 'No grades chosen yet',
    );
    return '$_temp0';
  }

  @override
  String semGradesSaved(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count grades recorded',
      one: '1 grade recorded',
    );
    return '$_temp0';
  }

  @override
  String get semGradesFailed =>
      'No grade was recorded: fix the courses marked in red and try again';

  @override
  String semGradesExisting(Object grade) {
    return 'Recorded in this semester: $grade';
  }

  @override
  String get semGradesNoGrade => '—';

  @override
  String get roleDescStudent =>
      'Register courses and follow your request, plan and grades';

  @override
  String get roleDescAdvisor =>
      'Review your students\' requests, and your own sections and their grades';

  @override
  String get roleDescAdmin =>
      'Run the semester: final approval of requests, semesters, sections, grades and regulations';

  @override
  String get roleDescSystemManager =>
      'Accounts, regulations, plans and data transfer';

  @override
  String get youAreSignedInAs => 'Signed in as';

  @override
  String get treeNothingLinked => 'No linked courses in this plan';

  @override
  String get treeTapHint => 'Tap a course to see its chain';

  @override
  String treeUnlocksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Unlocks $count courses',
      one: 'Unlocks 1 course',
    );
    return '$_temp0';
  }

  @override
  String get treeSearchHint => 'Find a course by code or name';

  @override
  String get treeZoomOut => 'Zoom out';

  @override
  String get treeZoomIn => 'Zoom in';

  @override
  String get treeFit => 'Fit to screen';

  @override
  String get treeOnlyLinked => 'Linked courses only';

  @override
  String get treeLegendBefore => 'Required before';

  @override
  String get treeLegendAfter => 'Unlocks';

  @override
  String get treeRequires => 'Requires';

  @override
  String get treeUnlocks => 'Unlocks these courses';

  @override
  String get treeDetails => 'Details';

  @override
  String get treeManage => 'Manage prerequisites';

  @override
  String get viewTree => 'Course tree';

  @override
  String get viewGrid => 'Plan grid';

  @override
  String get viewList => 'List';

  @override
  String get legendPassed => 'Passed';

  @override
  String get legendFailed => 'Failed';

  @override
  String get wizStepReview => 'Review & create';

  @override
  String get wizRegulationHint =>
      'The regulation code and name, its study system and number of courses. It is created as a draft and stays hidden from students until you publish it.';

  @override
  String get wizLimitsHint =>
      'The most credits a student may take per term by GPA. Usual limits are filled in; empty optional fields mean the normal limit.';

  @override
  String get wizProgramHint =>
      'The regulation\'s first program and its graduation credits. You can add more programs later.';

  @override
  String get wizReviewHint =>
      'Review the details, then run the check. Checking adds nothing; creating is available once the check passes.';

  @override
  String wizStepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get wizBack => 'Back';

  @override
  String get wizNext => 'Next';

  @override
  String get wizNoFile => 'No plan file chosen yet';

  @override
  String get wizEdit => 'Edit';

  @override
  String get studySystem => 'Study system';

  @override
  String get studySystemCreditHours => 'Credit hours';

  @override
  String get studySystemSemesters => 'Semester-based (set courses per term)';

  @override
  String get studySystemAnnual => 'Annual';

  @override
  String get regulationCourseCount => 'Number of courses';

  @override
  String get regulationCourseCountHelp =>
      'Courses in the plan sheet (group rows not counted); the check makes sure they match';

  @override
  String regulationCoursesN(Object count) {
    return '$count courses';
  }

  @override
  String planCourseCountLine(Object count, Object expected) {
    return '$count of $expected courses in the sheet';
  }

  @override
  String get rejectCourseCountMismatch =>
      'The plan sheet has a different number of courses than the regulation';

  @override
  String get rejectInvalidSystem => 'Unknown study system';

  @override
  String get rejectInvalidCourseCount =>
      'The number of courses must be 1 to 500';

  @override
  String get backToList => 'Back to list';

  @override
  String get browseList => 'List';

  @override
  String get treeEditPlacement => 'Edit its place in the plan';

  @override
  String get planTreeCompulsory => 'Compulsory';

  @override
  String planTreeElectiveIn(Object group) {
    return 'Elective · $group';
  }

  @override
  String get planTreeNoPlace => 'No year in the plan';

  @override
  String get sheetReviewTitle => 'Sheet review';

  @override
  String get sheetReviewClean =>
      'The sheet looks clean: no errors or ambiguities';

  @override
  String sheetReviewErrors(Object count) {
    return '$count errors to fix in the file before you continue';
  }

  @override
  String sheetReviewWarnings(Object count) {
    return '$count notes to check (they don\'t block you)';
  }

  @override
  String sheetReviewSummary(Object courses, Object groups, Object credits) {
    return '$courses courses · $groups elective groups · $credits graduation credits';
  }

  @override
  String sheetReviewTrainings(Object count) {
    return '$count training/zero-credit courses (outside graduation credits)';
  }

  @override
  String sheetReviewRow(Object row) {
    return 'Row $row';
  }

  @override
  String get sheetIssueMissingCode => 'A row has no code';

  @override
  String sheetIssueMissingTitle(Object code) {
    return '$code: missing title';
  }

  @override
  String sheetIssueDuplicateCode(Object code, Object first) {
    return '$code is repeated (first in row $first)';
  }

  @override
  String sheetIssueDuplicateGroup(Object code) {
    return 'Group $code is repeated';
  }

  @override
  String sheetIssueBadCredits(Object code) {
    return '$code: credits are not a valid number';
  }

  @override
  String sheetIssueBadYear(Object code) {
    return '$code: year must be 0 (preparatory) to 4';
  }

  @override
  String sheetIssueBadTerm(Object code) {
    return '$code: term must be 1 or 2 (or 3 for summer)';
  }

  @override
  String sheetIssueBadPhase(Object code) {
    return '$code: phase must be preparatory, basic or specialized';
  }

  @override
  String sheetIssueUnknownGroup(Object code, Object group) {
    return '$code: group $group is not defined in the sheet';
  }

  @override
  String sheetIssueSelfPrerequisite(Object code) {
    return '$code is its own prerequisite';
  }

  @override
  String sheetIssueCycle(Object chain) {
    return 'Circular prerequisites: $chain';
  }

  @override
  String sheetIssuePrerequisiteOutside(Object code, Object prerequisite) {
    return '$code: prerequisite $prerequisite is not in the sheet (it must already exist in the system)';
  }

  @override
  String sheetIssuePrerequisiteNotEarlier(Object code, Object prerequisite) {
    return '$code: its prerequisite $prerequisite is in the same term or later in the plan';
  }

  @override
  String sheetIssueEmptyGroup(Object code) {
    return 'Group $code has no courses yet';
  }

  @override
  String sheetIssueGroupShort(Object code, Object available, Object required) {
    return 'Elective group $code: its courses in the sheet total only $available credits, but students must take $required from it. Add courses to the group, or fix the minimum in the group row (credits column).';
  }

  @override
  String sheetIssuePlaceholderCode(Object code) {
    return '$code: the code looks like a placeholder; check the real code';
  }

  @override
  String sheetIssueNoPlace(Object count, Object examples) {
    return '$count compulsory courses have no year in the plan (e.g. $examples)';
  }

  @override
  String get wizFilledFromSheet => 'Filled from the sheet; please check';

  @override
  String get wizSheetFirstHint =>
      'Start with the plan sheet (Excel or CSV). We review it right away and fill in the course count and graduation credits from it, then you complete the regulation details.';

  @override
  String get newProgramWithAPlan => 'New program with its plan';

  @override
  String wizUnderRegulation(Object regulation) {
    return 'Under the $regulation regulation';
  }

  @override
  String get wizProgramSheetHint =>
      'Upload this program\'s plan sheet (Excel or CSV). We review it right away and fill in the graduation credits from it, then you complete the program details. Courses that already exist with the same code (in another program or regulation) are reused.';

  @override
  String wizProgramUnderHint(Object regulation) {
    return 'The program is added to the $regulation regulation and follows its credit limits and rules. Each program has its own plan and graduation credits.';
  }

  @override
  String get createTheProgram => 'Create the program';

  @override
  String get theProgramWasCreatedWithPlan =>
      'The program was created with its plan';

  @override
  String get sheetIssueSampleTemplate =>
      'This file is the sample template (an example of the columns), not a program\'s plan sheet. Upload the program\'s own plan sheet, like the ready ones in docs/regulations.';

  @override
  String prerequisitesOfProgram(Object program) {
    return 'Prerequisites of this course in $program. The same course may have different ones in another program.';
  }

  @override
  String get studentsNoteOnRequest => 'Student\'s note';

  @override
  String get notesOnTheRequest => 'Notes on this request';

  @override
  String get noNotesOnTheRequest =>
      'No notes: the request follows the student\'s plan';

  @override
  String requestNoteOverLimit(Object credits, Object limit) {
    return 'Credits ($credits) exceed the allowed limit ($limit)';
  }

  @override
  String requestNoteBelowMin(Object credits, Object minimum) {
    return 'Credits ($credits) are below the minimum ($minimum)';
  }

  @override
  String requestNoteImprovement(Object codes) {
    return 'Improving passed courses: $codes';
  }

  @override
  String requestNoteRetake(Object codes) {
    return 'Retaking failed courses: $codes';
  }

  @override
  String requestNoteFailedNotRegistered(Object codes) {
    return 'Failed courses offered this term but not in the request: $codes';
  }

  @override
  String requestNoteSkippedCompulsory(Object codes) {
    return 'Compulsory courses from an earlier term, offered with prerequisites met, but not in the request: $codes';
  }

  @override
  String requestNoteLowGpa(Object gpa, Object threshold) {
    return 'GPA ($gpa) is below the warning threshold ($threshold)';
  }

  @override
  String requestNoteWarnings(Object count) {
    return 'Academic warnings on record: $count';
  }

  @override
  String requestNoteMayGraduate(Object credits, Object total) {
    return 'This request may complete graduation: $credits of $total credits';
  }

  @override
  String get noteToTheAdvisorOptional => 'Note to your advisor (optional)';

  @override
  String get noteToTheAdvisorHint => 'e.g. I need this course to graduate';

  @override
  String get rejectAdvisorFull =>
      'This advisor has reached their advisee limit';

  @override
  String get rejectCapacityBelowAssigned =>
      'The limit is below the number of students already assigned';

  @override
  String get rejectNotAnAdvisor => 'This account is not an academic advisor';

  @override
  String get advisingLoad => 'Advising load';

  @override
  String get advisingLoadHint =>
      'Set how many students each doctor advises. Auto-distribution assigns students without an advisor to doctors who have a limit and free places, preferring those who already advise the same program.';

  @override
  String advisorStudentsOfCapacity(Object students, Object capacity) {
    return '$students of $capacity';
  }

  @override
  String advisorStudentsNoCapacity(Object students) {
    return '$students students · no limit';
  }

  @override
  String get noAdvisors => 'No advisors yet';

  @override
  String get advisorCapacity => 'Maximum students';

  @override
  String get advisorCapacityHint =>
      'Empty = no limit (and no students from auto-distribution)';

  @override
  String setAdvisorCapacityTitle(Object name) {
    return 'Advisee limit for $name';
  }

  @override
  String get advisorCapacitySaved => 'Limit saved';

  @override
  String get distributeAdvisees => 'Distribute students without an advisor';

  @override
  String distributionPreview(Object assigned, Object remaining) {
    return '$assigned students will be assigned, $remaining will stay without an advisor';
  }

  @override
  String distributionDone(Object assigned) {
    return '$assigned students were assigned to advisors';
  }

  @override
  String get distributionNothing =>
      'No students without an advisor, or no advisor with free places';

  @override
  String studentToAdvisor(Object student, Object advisor) {
    return '$student → $advisor';
  }

  @override
  String get applyDistribution => 'Apply distribution';

  @override
  String adviseesOf(Object name) {
    return '$name\'s advisees';
  }

  @override
  String get noAdvisees => 'This doctor has no advisees yet';

  @override
  String get addStudents => 'Add students';

  @override
  String get removeFromAdvising => 'Remove from advising';

  @override
  String removeAdviseeTitle(Object name) {
    return 'Remove $name from advising?';
  }

  @override
  String get removeAdviseeMessage =>
      'The student will have no advisor until you assign another doctor, so their registration request cannot be reviewed.';

  @override
  String get remove => 'Remove';

  @override
  String adviseeRemoved(Object code) {
    return '$code now has no advisor';
  }

  @override
  String pickStudents(Object name) {
    return 'Choose students for $name';
  }

  @override
  String get onlyWithoutAdvisor => 'Without an advisor only';

  @override
  String get withoutAdvisor => 'No advisor';

  @override
  String get pasteCodes => 'Paste codes';

  @override
  String get pasteCodesHint =>
      'Paste the codes column from Excel: one per line, or separated by commas or spaces';

  @override
  String get selectPastedCodes => 'Select these codes';

  @override
  String pastedCodesSelected(Object count) {
    return '$count codes selected';
  }

  @override
  String addSelectedCount(Object count) {
    return 'Add ($count)';
  }

  @override
  String assignPreview(Object assigned, Object moved, Object already) {
    return '$assigned new students will be assigned ($moved of them move from another doctor), and $already are already with this doctor.';
  }

  @override
  String assignLoadAfter(Object load, Object capacity) {
    return 'Advisees afterwards: $load of $capacity';
  }

  @override
  String assignDone(Object count) {
    return '$count students assigned to the doctor';
  }

  @override
  String assignUnknownCodes(Object codes) {
    return 'Codes not found: $codes';
  }

  @override
  String assignNotStudents(Object codes) {
    return 'Codes that are not students: $codes';
  }

  @override
  String assignAdvisorFull(Object load, Object capacity) {
    return 'Their advisees would become $load, above the limit of $capacity. Raise the limit or choose fewer students.';
  }

  @override
  String get assignNothingNew =>
      'All these students are already with this doctor';

  @override
  String get assignAction => 'Assign';

  @override
  String get editCapacity => 'Edit limit';

  @override
  String get roleAssistant => 'Teaching assistant';

  @override
  String get roleDescAssistant =>
      'Review registration requests before the advisor: send them on, or return them to the student with your notes';

  @override
  String get waitingForTheAssistant => 'With the teaching assistant';

  @override
  String get yourRequestIsWithTheAssistant =>
      'A teaching assistant is reviewing your request; then it goes to your academic advisor.';

  @override
  String get returnedByTheAssistant =>
      'The teaching assistant returned your request. Fix what they pointed out and send it again.';

  @override
  String get assistantsNote => 'Teaching assistant\'s note';

  @override
  String get sentToTheAdvisorByYou => 'Sent to the advisor';

  @override
  String get returnedToTheStudent => 'Returned to the student';

  @override
  String get assistantsDecision => 'Your review';

  @override
  String get assistantNoteField => 'Note';

  @override
  String get assistantNoteHelper =>
      'Optional when sending to the advisor (they see it), required when returning to the student';

  @override
  String get forwardToAdvisor => 'Send to the advisor';

  @override
  String get returnToStudent => 'Return to the student';

  @override
  String forwardConfirm(Object name) {
    return '$name\'s request will go to their academic advisor.';
  }

  @override
  String returnConfirm(Object name) {
    return '$name will see your note, fix the request and send it again.';
  }

  @override
  String get forwardedToAdvisor => 'The request was sent to the advisor';

  @override
  String get returnedWithYourNote =>
      'The request was returned to the student with your note';

  @override
  String get writeWhatToFix => 'Tell the student what to fix';

  @override
  String get assistantToReview => 'Teaching assistant to review your request';

  @override
  String get chooseAnAssistant => 'Choose a teaching assistant';

  @override
  String get sendToTheAssistant => 'Send to the teaching assistant';

  @override
  String requestNoteAssistant(Object name, Object text) {
    return 'Teaching assistant\'s note ($name): $text';
  }

  @override
  String get rejectAssistantRequired =>
      'Choose a teaching assistant to review your request';

  @override
  String get rejectAssistantNotFound =>
      'This teaching assistant is not available for your program';

  @override
  String get rejectNoteRequired => 'Write a note for the student';

  @override
  String get sectionsListView => 'List';

  @override
  String get weeklyTimetable => 'Weekly timetable';

  @override
  String get chooseProgramForTimetable =>
      'Choose a program to see its lectures and sections timetable';

  @override
  String get timetableEmpty =>
      'No sections for this program\'s courses in this semester';

  @override
  String get allYears => 'All years';

  @override
  String get allTerms => 'Both terms';

  @override
  String timetableConflicts(Object count) {
    return '$count clashes between courses of the same year and term (marked in red)';
  }

  @override
  String conflictWith(Object codes) {
    return 'Clashes with $codes';
  }

  @override
  String get timetableEditHint =>
      'Tap a meeting to change its course, day, time or room';

  @override
  String sectionsWithoutMeetings(Object codes) {
    return 'Sections without meetings: $codes';
  }

  @override
  String get noDay => 'No meetings on this day';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String deleteAccountTitle(Object name) {
    return '⚠️ Delete $name\'s account';
  }

  @override
  String get deleteAccountWarning =>
      'Deleting is permanent and cannot be undone. The account will be closed and this data removed:';

  @override
  String deleteImpactGrades(Object count) {
    return '$count grades on the transcript';
  }

  @override
  String deleteImpactEnrollments(Object count) {
    return '$count booked courses this semester (their seats are released)';
  }

  @override
  String deleteImpactRequests(Object count) {
    return '$count registration requests';
  }

  @override
  String deleteImpactWarnings(Object count) {
    return '$count academic warnings';
  }

  @override
  String deleteImpactAdvisees(Object count) {
    return '$count advisees will be left without an advisor';
  }

  @override
  String deleteImpactSections(Object count) {
    return '$count sections they teach will have no instructor';
  }

  @override
  String deleteImpactPendingReview(Object count) {
    return '$count requests waiting for their review go straight to the advisor';
  }

  @override
  String deleteImpactReviewed(Object count) {
    return '$count requests they reviewed will no longer show their name';
  }

  @override
  String get deleteImpactNothing =>
      'Nothing is linked to this account besides its basic details.';

  @override
  String typeCodeToConfirm(Object code) {
    return 'To confirm, type the account code: $code';
  }

  @override
  String get deleteForever => 'Delete permanently';

  @override
  String accountDeleted(Object name) {
    return '$name\'s account was deleted';
  }

  @override
  String get showSavedPassword => 'Show password';

  @override
  String showSavedPasswordConfirm(Object name) {
    return '$name\'s saved password will be shown. Viewing is logged under your name, so only do this when the owner forgot it and asked in person.';
  }

  @override
  String get savedPassword => 'Saved password';

  @override
  String get savedPasswordNote =>
      'Give it to the account owner only, and ask them to change it from their account button.';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPasswordField => 'New password';

  @override
  String get confirmNewPassword => 'Confirm new password';

  @override
  String get passwordMinLength => 'At least 6 characters';

  @override
  String get passwordsDontMatch => 'The passwords don\'t match';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get changePasswordNote => 'If you forget it later, IT can tell you.';

  @override
  String get rejectCannotDeleteSelf => 'You can\'t delete your own account';

  @override
  String get rejectLastSystemManager =>
      'This is the last IT account and can\'t be deleted';

  @override
  String get rejectConfirmMismatch =>
      'The typed code doesn\'t match the account code';

  @override
  String get rejectWrongPassword => 'The current password is wrong';

  @override
  String get rejectSamePassword =>
      'The new password is the same as the old one';

  @override
  String get rejectNoCopy =>
      'No saved copy for this account (created before this update). Reset its password.';

  @override
  String get rejectAmbiguousCourse =>
      'This name matches more than one course: use the course code or set the program';

  @override
  String get rejectInvalidDay => 'Unknown day (write e.g. Sunday or Sun)';

  @override
  String get rejectInvalidTime =>
      'Invalid time: write the start and end like 09:00 and 10:30, with the end after the start';

  @override
  String get rejectGroupMissing => 'Fill in the group or the section number';

  @override
  String get noteCourseGuessed =>
      'The course name isn\'t an exact match and was matched to the closest one: check it';

  @override
  String get noteGroupConflict => 'This group has two courses at the same time';

  @override
  String get noteSkippedUnknown =>
      'The course isn\'t in the system, so the row was skipped';

  @override
  String get importTimetableTitle => 'Upload the lecture and section timetable';

  @override
  String get importTimetableUnit => 'meetings';

  @override
  String get importTimetableHelp =>
      'One row per meeting: group, course (code or name), kind (lecture / section / lab), day, start, end, room and staff. Each group becomes a section of the course in the chosen semester, and the section\'s meetings are replaced by the file. A lecture shared by two groups (same course, room and time) is not a conflict.';

  @override
  String get importTimetableButton => 'Upload timetable (Excel)';

  @override
  String importTimetableSemester(Object semester) {
    return 'Will be added to: $semester';
  }

  @override
  String get skipUnknownCourses =>
      'Skip courses that aren\'t in the system (for programs whose plan isn\'t uploaded yet)';

  @override
  String get importNotesTitle => 'Notes (they don\'t block the import):';

  @override
  String get importNewSections => 'New sections';

  @override
  String get importUpdatedSections => 'Updated sections';

  @override
  String get importMeetings => 'Meetings';

  @override
  String get importSkippedRows => 'Skipped rows';

  @override
  String conflictsWithCourses(Object codes) {
    return 'Clashes with $codes in your request';
  }

  @override
  String get noConflictWithRequest => 'No clash with the times in your request';

  @override
  String sectionGroup(Object group) {
    return 'Group $group';
  }

  @override
  String importSkipRowsAndCheck(Object count) {
    return 'Skip these $count rows (courses not in the system) and check again';
  }

  @override
  String timetablePeriod(Object n) {
    return 'Period $n';
  }

  @override
  String get timetableByGroup => 'By group';

  @override
  String get timetableByProgram => 'By program';

  @override
  String get timetableGroupLabel => 'Group';

  @override
  String get timetableNoGroups =>
      'No group timetables in this semester yet. Upload the faculty timetable with \"Upload timetable (Excel)\"';

  @override
  String timetableGroupConflicts(Object count) {
    return '$count overlapping meetings between this group\'s courses (marked in red)';
  }

  @override
  String get editMeetingTitle => 'Edit meeting';

  @override
  String get meetingCourseLabel => 'Course';

  @override
  String get meetingChangeCourseHint =>
      'Changing the course moves this meeting to that course\'s section in the same group (created if missing)';

  @override
  String get meetingStaffLabel => 'Lecturer';

  @override
  String get meetingWarningsTitle => 'Warnings before saving';

  @override
  String get saveAnyway => 'Save anyway';

  @override
  String get meetingHasWarnings =>
      'There are warnings above. Review them and press \"Save anyway\" if you are sure';

  @override
  String warnGroupConflict(Object codes) {
    return 'Overlaps $codes in the same group';
  }

  @override
  String warnStaffBusy(Object codes) {
    return 'The lecturer has another meeting at that time ($codes)';
  }

  @override
  String warnStudentsClash(Object count, Object codes) {
    return '$count students registered in this section have $codes at the new time';
  }

  @override
  String warnSourceHasStudents(Object count) {
    return '$count students are registered in the old course\'s section, and this meeting will leave it';
  }

  @override
  String takenBy(Object codes) {
    return 'Taken by: $codes';
  }

  @override
  String get rejectMeetingOverlap =>
      'This section already has another meeting at that time';

  @override
  String get editWholeSection => 'Edit the whole section';

  @override
  String get yourRequestHasntBeenSentToAssistant =>
      'Your request hasn\'t been sent yet. Review the courses, choose a teaching assistant and send it; the assistant reviews it first, then forwards it to your advisor.';

  @override
  String get courseEquivalentsButton => 'Course equivalents';

  @override
  String get courseEquivalentsTitle => 'Course equivalents across regulations';

  @override
  String get courseEquivalentsHelp =>
      'The linked course is taught with the original course\'s sections: same group, meetings, rooms and staff, kept in sync with every edit or timetable upload. Students register in their own course and get their grade in it.';

  @override
  String get linkedCoursesTitle => 'Linked courses';

  @override
  String get noCourseEquivalents => 'No linked courses yet';

  @override
  String get equivalenceSuggestionsTitle =>
      'Suggestions by name (check each one before linking)';

  @override
  String get noEquivalenceSuggestions => 'No suggestions';

  @override
  String get taughtWithLabel => 'taught with';

  @override
  String get linkCoursesAction => 'Link';

  @override
  String get unlinkCoursesAction => 'Unlink';

  @override
  String get linkCoursesManually => 'Link two courses manually';

  @override
  String get chooseLinkedCourse =>
      'Choose the course that will attend (older regulation)';

  @override
  String get chooseHostCourse =>
      'Choose the course that has the timetable sections';

  @override
  String linkedSectionsCount(Object count) {
    return '$count linked sections';
  }

  @override
  String matchScore(Object score) {
    return '$score% match';
  }

  @override
  String get rejectChained =>
      'Not allowed: the original course is itself linked to another course, or this course hosts other courses';

  @override
  String get rejectLinkedSection =>
      'This section is linked to another course\'s section (course equivalents) and follows its meetings. Edit the original section.';

  @override
  String alsoTaughtTo(Object codes) {
    return 'Also: $codes';
  }

  @override
  String taughtWithCode(Object code) {
    return 'Taught with $code';
  }

  @override
  String get accountActions => 'Account actions';

  @override
  String get department => 'Department';

  @override
  String get noDepartment => 'No department';

  @override
  String get manageDepartments => 'Manage departments';

  @override
  String get departmentsTitle => 'Departments (main specialization)';

  @override
  String get departmentsHelp =>
      'A department groups programs (sub-specializations); sections and timetables are shown by department, then program. A program\'s department is set in the program form.';

  @override
  String get newDepartment => 'New department';

  @override
  String get editDepartment => 'Edit department';

  @override
  String get departmentCode => 'Department code';

  @override
  String get departmentCodeHelp => 'Example: ELEC';

  @override
  String get departmentNameAr => 'Department name (Arabic)';

  @override
  String get departmentNameEn => 'Department name (English)';

  @override
  String get deleteDepartment => 'Delete department';

  @override
  String deleteDepartmentMessage(Object name) {
    return 'The $name department will be deleted; its programs stay, without a department.';
  }

  @override
  String get noDepartments => 'No departments yet';

  @override
  String departmentProgramsCount(Object count) {
    return '$count programs';
  }

  @override
  String get rejectDepartmentNotFound => 'The department was not found';

  @override
  String get allDepartments => 'All departments';

  @override
  String get sectionsActions => 'Section actions';

  @override
  String get sectionsScopeLabel => 'Showing';

  @override
  String get chooseSectionsScope => 'Choose department and program';

  @override
  String planYearTermHeading(Object year, Object term) {
    return '$year · $term';
  }

  @override
  String get notPlacedInPlan => 'Not placed in a plan year';

  @override
  String get noSectionsForProgram =>
      'No sections for this program\'s courses in this selection';

  @override
  String sharedLectureGroups(Object groups) {
    return 'Shared lecture; the change applies to all its groups: $groups';
  }

  @override
  String get exportApprovedRegistrations => 'Export approved registrations';

  @override
  String get exportApprovedRegistrationsHelp =>
      'Final approved registrations of the current semester, one row per course, for the university server';

  @override
  String get exportAsExcel => 'Excel file (.xlsx)';

  @override
  String get exportAsCsv => 'CSV file';

  @override
  String get noApprovedRegistrationsToExport =>
      'No registration has been finally approved in the current semester yet';

  @override
  String registrationsExported(Object students, Object courses) {
    return 'Exported the registrations of $students students ($courses courses)';
  }
}
