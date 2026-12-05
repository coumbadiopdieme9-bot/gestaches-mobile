// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Coumbish';

  @override
  String get welcome => 'Bienvenue !';

  @override
  String get searchTask => 'Rechercher une tâche...';

  @override
  String get profile => 'Profil';

  @override
  String get editProfile => 'Modifier le profil';

  @override
  String get changePassword => 'Changer le mot de passe';

  @override
  String get language => 'Langue';

  @override
  String get theme => 'Thème';

  @override
  String get about => 'À propos';

  @override
  String get logout => 'Déconnexion';

  @override
  String get light => 'Clair';

  @override
  String get dark => 'Sombre';

  @override
  String get system => 'Système';

  @override
  String get loginSubtitle => 'Connectez-vous à votre compte';

  @override
  String get email => 'Email';

  @override
  String get password => 'Mot de passe';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get login => 'Se connecter';

  @override
  String get orContinueWith => 'ou continuer avec';

  @override
  String get noAccount => 'Vous n\'avez pas de compte ?';

  @override
  String get register => 'S\'inscrire';

  @override
  String get fillAllFields => 'Veuillez remplir tous les champs';

  @override
  String get loginSuccess => 'Connexion réussie !';

  @override
  String homeGreeting(Object username) {
    return 'Bonjour, $username 👋';
  }

  @override
  String get homeUser => 'Utilisateur';

  @override
  String get homeSubtitle => 'Voici vos tâches d’aujourd’hui';

  @override
  String get all => 'Toutes';

  @override
  String get high => 'Haute';

  @override
  String get medium => 'Moyenne';

  @override
  String get low => 'Basse';

  @override
  String get home => 'Accueil';

  @override
  String get calendar => 'Calendrier';

  @override
  String get notifications => 'Notifications';

  @override
  String loadTasksError(Object error) {
    return 'Erreur lors du chargement des tâches : $error';
  }

  @override
  String get calendarTasks => 'Tâches du';

  @override
  String get noTasksForDate => 'Aucune tâche pour cette date';

  @override
  String get upcomingTask => 'Tâche à venir';

  @override
  String get upcomingTasks => 'Tâches à venir';

  @override
  String get noUpcomingTask => 'Aucune tâche à venir.';

  @override
  String upcomingTasksCount(Object count) {
    return '$count tâche(s) à venir.';
  }

  @override
  String get completedTask => 'Tâche complétée';

  @override
  String get completedTasks => 'Tâches complétées';

  @override
  String get noCompletedTask => 'Aucune tâche complétée.';

  @override
  String completedTasksCount(Object count) {
    return '$count tâche(s) terminée(s).';
  }

  @override
  String get reminder => 'Rappel';

  @override
  String get reminders => 'Rappels';

  @override
  String get noReminder => 'Aucun rappel pour le moment.';

  @override
  String remindersCount(Object count) {
    return '$count rappel(s).';
  }

  @override
  String get viewTasks => 'Voir les tâches';

  @override
  String get upcomingTasksMessage => 'Voici les tâches que vous devez encore effectuer.';

  @override
  String get completedTasksMessage => 'Voici les tâches que vous avez terminées.';

  @override
  String get remindersMessage => 'Voici les tâches dont l’échéance approche.';

  @override
  String totalTasks(Object count) {
    return '$count tâche(s) au total';
  }

  @override
  String get notificationsLoadError => 'Impossible de charger les notifications.';

  @override
  String get retry => 'Réessayer';

  @override
  String get noTasks => 'Aucune tâche';

  @override
  String get noNotificationsCategory => 'Il n’y a aucune notification dans cette catégorie pour le moment.';

  @override
  String get dateNotDefined => 'Date non définie';

  @override
  String get untitled => 'Sans titre';

  @override
  String get loading => 'Chargement...';

  @override
  String get profilePhotoUpdated => 'Photo de profil mise à jour';

  @override
  String get error => 'Erreur';

  @override
  String get deleteAccount => 'Supprimer mon compte';

  @override
  String get deleteAccountTitle => 'Supprimer mon compte';

  @override
  String get deleteAccountMessage => 'Êtes-vous sûr de vouloir supprimer votre compte ? Cette action est irréversible.';

  @override
  String get cancel => 'Annuler';

  @override
  String get accountDeleted => 'Votre compte a été supprimé.';

  @override
  String get deleteAccountError => 'Impossible de supprimer le compte';

  @override
  String get deletingAccount => 'Suppression du compte...';
}
