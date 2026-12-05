// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Wolof (`wo`).
class AppLocalizationsWo extends AppLocalizations {
  AppLocalizationsWo([String locale = 'wo']) : super(locale);

  @override
  String get appName => 'Coumbish';

  @override
  String get welcome => 'Dalal ak jamm !';

  @override
  String get searchTask => 'Seet liggéey...';

  @override
  String get profile => 'Profil';

  @override
  String get editProfile => 'Soppi profil';

  @override
  String get changePassword => 'Soppi baatu jàll';

  @override
  String get language => 'Làkk';

  @override
  String get theme => 'Mel';

  @override
  String get about => 'Ci mbirum Coumbish';

  @override
  String get logout => 'Génn';

  @override
  String get light => 'Leer';

  @override
  String get dark => 'Lëndëm';

  @override
  String get system => 'Sistèm';

  @override
  String get loginSubtitle => 'Dugg ci sa kont';

  @override
  String get email => 'Email';

  @override
  String get password => 'Baatu jàll';

  @override
  String get forgotPassword => 'Fàtte nga sa baatu jàll ?';

  @override
  String get login => 'Dugg';

  @override
  String get orContinueWith => 'walla kontine ak';

  @override
  String get noAccount => 'Amuloo kont ?';

  @override
  String get register => 'Bindu';

  @override
  String get fillAllFields => 'Dugalal lépp ci yeneen champ yi';

  @override
  String get loginSuccess => 'Dugg nañu ci kont bi !';

  @override
  String homeGreeting(Object username) {
    return 'Dalal, $username 👋';
  }

  @override
  String get homeUser => 'Jëfandikukat';

  @override
  String get homeSubtitle => 'Lii mooy say liggéey yu tey';

  @override
  String get all => 'Yépp';

  @override
  String get high => 'Kawe';

  @override
  String get medium => 'Digg';

  @override
  String get low => 'Suufe';

  @override
  String get home => 'Kër';

  @override
  String get calendar => 'Kalendar';

  @override
  String get notifications => 'Xibaar yi';

  @override
  String loadTasksError(Object error) {
    return 'Njuumte ci yebbi liggéey yi : $error';
  }

  @override
  String get calendarTasks => 'Liggéey yu';

  @override
  String get noTasksForDate => 'Amul liggéey ci bés bii';

  @override
  String get upcomingTask => 'Liggéey bu ñëw';

  @override
  String get upcomingTasks => 'Liggéey yu ñëw';

  @override
  String get noUpcomingTask => 'Amul liggéey bu ñëw.';

  @override
  String upcomingTasksCount(Object count) {
    return '$count liggéey bu ñëw.';
  }

  @override
  String get completedTask => 'Liggéey bu jeex';

  @override
  String get completedTasks => 'Liggéey yu jeex';

  @override
  String get noCompletedTask => 'Amul liggéey bu jeex.';

  @override
  String completedTasksCount(Object count) {
    return '$count liggéey yu jeex.';
  }

  @override
  String get reminder => 'Fattalikul';

  @override
  String get reminders => 'Fattalikul yi';

  @override
  String get noReminder => 'Amul fattalikul léegi.';

  @override
  String remindersCount(Object count) {
    return '$count fattalikul.';
  }

  @override
  String get viewTasks => 'Xool liggéey yi';

  @override
  String get upcomingTasksMessage => 'Lii mooy say liggéey yu des nga def.';

  @override
  String get completedTasksMessage => 'Lii mooy say liggéey yu nga jeexal.';

  @override
  String get remindersMessage => 'Lii mooy say liggéey yu jeexant ci jamono.';

  @override
  String totalTasks(Object count) {
    return '$count liggéey ci yépp';
  }

  @override
  String get notificationsLoadError => 'Mënunu yebbi xibaar yi.';

  @override
  String get retry => 'Jéemaat';

  @override
  String get noTasks => 'Amul liggéey';

  @override
  String get noNotificationsCategory => 'Amul xibaar ci wàll bii léegi.';

  @override
  String get dateNotDefined => 'Bés bi ñu tekkiwul';

  @override
  String get untitled => 'Tur wu ñu joxul';

  @override
  String get loading => 'Mi ngi yeb...';

  @override
  String get profilePhotoUpdated => 'Nataalu profil bi yeesal na';

  @override
  String get error => 'Njuumte';

  @override
  String get deleteAccount => 'Màbb sama kont';

  @override
  String get deleteAccountTitle => 'Màbb sama kont';

  @override
  String get deleteAccountMessage => 'Ndax wóor na la ne bëgg nga màbb sa kont? Jëf jii duñu ko man a delloo.';

  @override
  String get cancel => 'Neenal';

  @override
  String get accountDeleted => 'Sa kont màbb na.';

  @override
  String get deleteAccountError => 'Mënunu màbb kont bi';

  @override
  String get deletingAccount => 'Mi ngi màbb kont bi...';
}
