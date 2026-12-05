// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Coumbish';

  @override
  String get welcome => 'Welcome!';

  @override
  String get searchTask => 'Search for a task...';

  @override
  String get profile => 'Profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get changePassword => 'Change password';

  @override
  String get language => 'Language';

  @override
  String get theme => 'Theme';

  @override
  String get about => 'About';

  @override
  String get logout => 'Log out';

  @override
  String get light => 'Light';

  @override
  String get dark => 'Dark';

  @override
  String get system => 'System';

  @override
  String get loginSubtitle => 'Log in to your account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get login => 'Log in';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get register => 'Sign up';

  @override
  String get fillAllFields => 'Please fill in all fields';

  @override
  String get loginSuccess => 'Login successful!';

  @override
  String homeGreeting(Object username) {
    return 'Hello, $username 👋';
  }

  @override
  String get homeUser => 'User';

  @override
  String get homeSubtitle => 'Here are your tasks for today';

  @override
  String get all => 'All';

  @override
  String get high => 'High';

  @override
  String get medium => 'Medium';

  @override
  String get low => 'Low';

  @override
  String get home => 'Home';

  @override
  String get calendar => 'Calendar';

  @override
  String get notifications => 'Notifications';

  @override
  String loadTasksError(Object error) {
    return 'Error loading tasks: $error';
  }

  @override
  String get calendarTasks => 'Tasks for';

  @override
  String get noTasksForDate => 'No tasks for this date';

  @override
  String get upcomingTask => 'Upcoming task';

  @override
  String get upcomingTasks => 'Upcoming tasks';

  @override
  String get noUpcomingTask => 'No upcoming tasks.';

  @override
  String upcomingTasksCount(Object count) {
    return '$count upcoming task(s).';
  }

  @override
  String get completedTask => 'Completed task';

  @override
  String get completedTasks => 'Completed tasks';

  @override
  String get noCompletedTask => 'No completed tasks.';

  @override
  String completedTasksCount(Object count) {
    return '$count completed task(s).';
  }

  @override
  String get reminder => 'Reminder';

  @override
  String get reminders => 'Reminders';

  @override
  String get noReminder => 'No reminders at the moment.';

  @override
  String remindersCount(Object count) {
    return '$count reminder(s).';
  }

  @override
  String get viewTasks => 'View tasks';

  @override
  String get upcomingTasksMessage => 'Here are the tasks you still need to complete.';

  @override
  String get completedTasksMessage => 'Here are the tasks you have completed.';

  @override
  String get remindersMessage => 'Here are the tasks whose deadline is approaching.';

  @override
  String totalTasks(Object count) {
    return '$count task(s) in total';
  }

  @override
  String get notificationsLoadError => 'Unable to load notifications.';

  @override
  String get retry => 'Retry';

  @override
  String get noTasks => 'No tasks';

  @override
  String get noNotificationsCategory => 'There are no notifications in this category at the moment.';

  @override
  String get dateNotDefined => 'Date not defined';

  @override
  String get untitled => 'Untitled';

  @override
  String get loading => 'Loading...';

  @override
  String get profilePhotoUpdated => 'Profile photo updated';

  @override
  String get error => 'Error';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountTitle => 'Delete my account';

  @override
  String get deleteAccountMessage => 'Are you sure you want to delete your account? This action cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get accountDeleted => 'Your account has been deleted.';

  @override
  String get deleteAccountError => 'Unable to delete the account';

  @override
  String get deletingAccount => 'Deleting account...';
}
