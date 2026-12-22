// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get login => 'Inloggen';

  @override
  String get logout => 'Uitloggen';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Wachtwoord';

  @override
  String welcomeBack(String name) {
    return 'Welkom terug, $name!';
  }

  @override
  String get incorrectCredentials =>
      'Onjuist e-mailadres of wachtwoord. Probeer het opnieuw.';

  @override
  String get cannotConnect =>
      'Kan geen verbinding maken met de server. Controleer je netwerk.';

  @override
  String loginFailed(String error) {
    return 'Inloggen mislukt: $error';
  }

  @override
  String get householdLogin => 'Huishouden Inloggen';

  @override
  String get householdChores => 'Huishoudelijke Taken';

  @override
  String get addNewChore => 'Nieuwe Taak Toevoegen';

  @override
  String get editChore => 'Taak Bewerken';

  @override
  String get saveChore => 'Taak Opslaan';

  @override
  String get updateChore => 'Taak Bijwerken';

  @override
  String get choreAdded => 'Taak toegevoegd!';

  @override
  String get choreUpdated => 'Taak bijgewerkt!';

  @override
  String failedToSave(String error) {
    return 'Opslaan mislukt: $error';
  }

  @override
  String get choreTitle => 'Taaknaam (bijv. Toilet schoonmaken)';

  @override
  String get titleRequired => 'Voer een naam in';

  @override
  String get description => 'Omschrijving (Optioneel)';

  @override
  String get defaultAssignee => 'Standaard Toegewezen Aan';

  @override
  String get unassignedAnyone => 'Niet toegewezen (Iedereen)';

  @override
  String get oneTimeOverride => 'Eenmalige Overschrijving (Alleen deze cyclus)';

  @override
  String get noneUseDefault => 'Geen (Gebruik standaard)';

  @override
  String get desiredInterval => 'Herhaal elke';

  @override
  String get unitLabel => 'Eenheid';

  @override
  String get maxDeadline => 'Deadline';

  @override
  String get season => 'Seizoen';

  @override
  String get seasonOverrides => 'Seizoensspecifieke Overschrijvingen';

  @override
  String get seasonOverridesSubtitle =>
      'Overschrijf interval per seizoen (0 = gebruik standaard)';

  @override
  String get spring => 'Lente';

  @override
  String get summer => 'Zomer';

  @override
  String get autumn => 'Herfst';

  @override
  String get winter => 'Winter';

  @override
  String get seasonFieldHint => '0 = gebruik standaard';

  @override
  String get intervalDays => 'Dagen';

  @override
  String get intervalWeeks => 'Weken';

  @override
  String get intervalMonths => 'Maanden';

  @override
  String get intervalQuarters => 'Kwartalen';

  @override
  String get intervalYears => 'Jaren';

  @override
  String completeChore(String title) {
    return 'Voltooien: $title';
  }

  @override
  String get markingTaskAsDone =>
      'Deze taak als voltooid markeren! Voeg gerust bewijs toe.';

  @override
  String get attachBeforePhoto => '\"Voor\"-foto Toevoegen';

  @override
  String get beforePhotoSelected => 'Voor-foto Geselecteerd!';

  @override
  String get attachAfterPhoto => '\"Na\"-foto Toevoegen';

  @override
  String get afterPhotoSelected => 'Na-foto Geselecteerd!';

  @override
  String get notes => 'Notities (Optioneel)';

  @override
  String get notesHint => 'bijv. Zeep was op!';

  @override
  String get submitCompletion => 'Voltooiing Indienen';

  @override
  String failedToSubmit(String error) {
    return 'Indienen mislukt: $error';
  }

  @override
  String get taskCompleted => 'Geweldig! Taak voltooid.';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get deleteChore => 'Taak Verwijderen';

  @override
  String deleteConfirm(String title) {
    return 'Verwijder \"$title\"? Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get cancel => 'Annuleren';

  @override
  String get delete => 'Verwijderen';

  @override
  String get choreDeleted => 'Taak verwijderd.';

  @override
  String failedToDelete(String error) {
    return 'Verwijderen mislukt: $error';
  }

  @override
  String history(String title) {
    return 'Geschiedenis: $title';
  }

  @override
  String get noHistoryYet => 'Nog geen voltooiingen geregistreerd.';

  @override
  String failedToLoadHistory(String error) {
    return 'Laden van geschiedenis mislukt: $error';
  }

  @override
  String get unknownUser => 'Onbekend';

  @override
  String covering(String name) {
    return '$name (Vervangt)';
  }

  @override
  String get neverCompleted => 'Nooit voltooid';

  @override
  String overdue(int days) {
    return '$days d te laat';
  }

  @override
  String get dueToday => 'Vandaag';

  @override
  String dueInDays(int days) {
    return 'Over $days d';
  }

  @override
  String get viewHistory => 'Geschiedenis bekijken';

  @override
  String get editChoreTooltip => 'Taak bewerken';

  @override
  String get deleteChoreTooltip => 'Taak verwijderen';

  @override
  String get selectLanguage => 'Taal Selecteren';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageDutch => 'Nederlands';

  @override
  String get languageSpanish => 'Español';

  @override
  String get houseConfiguration => 'Huis Configuratie';

  @override
  String get houseName => 'Huis Naam';

  @override
  String get serverUrl => 'Server URL';

  @override
  String get activeHouse => 'Actief Huis';

  @override
  String get houseAdded => 'Huis toegevoegd!';

  @override
  String get houseUpdated => 'Huis bijgewerkt!';

  @override
  String get houseDeleted => 'Huis verwijderd.';

  @override
  String get deleteHouse => 'Huis Verwijderen';

  @override
  String deleteHouseConfirm(Object name) {
    return 'Verwijder \"$name\"? Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String deleteHouseFailed(Object error) {
    return 'Verwijderen van huis mislukt: $error';
  }

  @override
  String saveFailed(Object error) {
    return 'Opslaan mislukt: $error';
  }

  @override
  String get edit => 'Bewerken';

  @override
  String get enterHouseNameHint => 'bijv. Thuis, Kantoor, Oma\'s';

  @override
  String get enterServerUrlHint => 'bijv. http://127.0.0.1:9010';

  @override
  String get invalidUrlError => 'Voer een geldige URL in';

  @override
  String get requiredField => 'Dit veld is verplicht';

  @override
  String pastDeadline(int days) {
    return '$days d na deadline';
  }

  @override
  String get appVersionLabel => 'App v';

  @override
  String get versionWarningTitle => 'Versiewaarschuwing';

  @override
  String get versionEndpointNotFound =>
      'Deze server rapporteert zijn versie niet. Mogelijk is hij verouderd. Toch doorgaan?';

  @override
  String get versionCheckFailed =>
      'Serverversie kon niet worden geverifieerd. Toch doorgaan?';

  @override
  String get continueAnyway => 'Toch doorgaan';

  @override
  String get appTooOld => 'App moet worden bijgewerkt';

  @override
  String appTooOldDetail(String appVersion, String serverVersion) {
    return 'Jouw app (v$appVersion) is te oud voor deze server (v$serverVersion). Werk de app bij.';
  }

  @override
  String get serverTooOld => 'Server moet worden bijgewerkt';

  @override
  String serverTooOldDetail(String serverVersion, String appVersion) {
    return 'Jouw server (v$serverVersion) is te oud voor deze app (v$appVersion). Werk de server bij.';
  }

  @override
  String get save => 'Opslaan';

  @override
  String get manageUsers => 'Gebruikers Beheren';

  @override
  String get addUser => 'Gebruiker Toevoegen';

  @override
  String get editUser => 'Gebruiker Bewerken';

  @override
  String get deleteUser => 'Gebruiker Verwijderen';

  @override
  String deleteUserConfirm(String name) {
    return 'Verwijder $name? Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get userDeleted => 'Gebruiker verwijderd.';

  @override
  String get userAdded => 'Gebruiker toegevoegd!';

  @override
  String get userUpdated => 'Gebruiker bijgewerkt!';

  @override
  String get adminBadge => 'Beheerder';

  @override
  String get adminBadgeSubtitle => 'Kan gebruikers en instellingen beheren';

  @override
  String get userName => 'Naam';

  @override
  String get newPassword => 'Nieuw Wachtwoord';

  @override
  String get passwordConfirm => 'Wachtwoord Bevestigen';

  @override
  String get changePassword => 'Wachtwoord wijzigen';

  @override
  String get passwordsDoNotMatch => 'Wachtwoorden komen niet overeen';

  @override
  String get passwordTooShort => 'Gebruik minstens 10 tekens';

  @override
  String get cannotDeleteSelf => 'Je kunt je eigen account niet verwijderen';

  @override
  String get noUsersFound => 'Geen gebruikers gevonden';

  @override
  String get youLabel => 'jij';

  @override
  String get dashboardOverview => 'Vandaag thuis';

  @override
  String dashboardSubtitle(String houseName, String userName) {
    return '$houseName is actief. Ingelogd als $userName.';
  }

  @override
  String dashboardSubtitleNoUser(String houseName) {
    return '$houseName is actief.';
  }

  @override
  String get assignedToMe => 'Aan mij toegewezen';

  @override
  String get needsAttention => 'Heeft aandacht nodig';

  @override
  String get critical => 'Kritiek';

  @override
  String get filterAll => 'Alles';

  @override
  String get filterMine => 'Van mij';

  @override
  String get filterNeedsAttention => 'Aandacht';

  @override
  String get filterCritical => 'Kritiek';

  @override
  String get gettingStartedTitle => 'Begin met je eerste routine';

  @override
  String get gettingStartedBody =>
      'Voeg een taak toe, kies hoe vaak die moet gebeuren en wijs hem aan iemand toe. Na voltooiing plant het dashboard automatisch de volgende datum.';

  @override
  String get addFirstChore => 'Eerste taak toevoegen';

  @override
  String get gettingStartedAddChoreTitle => 'Maak praktische taken';

  @override
  String get gettingStartedAddChoreBody =>
      'Gebruik duidelijke namen, normale intervallen, harde deadlines en optionele seizoensinstellingen voor klussen die per seizoen veranderen.';

  @override
  String get gettingStartedUsersTitle => 'Voeg huisgenoten toe';

  @override
  String get gettingStartedUsersBody =>
      'Beheerders kunnen gebruikers toevoegen, beheerders instellen en vaste eigenaars toewijzen zodat iedereen ziet wat van hen is.';

  @override
  String get gettingStartedCompleteTitle => 'Tik op een taak om af te ronden';

  @override
  String get gettingStartedCompleteBody =>
      'Je kunt een taak voltooien, notities of foto\'s toevoegen en hem indien nodig namens iemand anders afronden.';

  @override
  String get dashboardHelpTitle => 'Zo werkt dit dashboard';

  @override
  String get dashboardHelpFiltersTitle => 'Gebruik filters voor focus';

  @override
  String get dashboardHelpFiltersBody =>
      'Van mij toont jouw taken, Aandacht toont taken die nu moeten of te laat zijn, en Kritiek toont taken voorbij de harde deadline.';

  @override
  String get noFilteredChoresTitle => 'Niets in deze weergave';

  @override
  String get noFilteredChoresBody =>
      'Probeer een ander filter of seizoen, of geniet even van een lege lijst.';

  @override
  String get completedBy => 'Voltooid door';

  @override
  String get complete => 'Voltooien';

  @override
  String get undo => 'Ongedaan maken';

  @override
  String get completionUndone => 'Voltooiing ongedaan gemaakt.';

  @override
  String get unassigned => 'Niet toegewezen';

  @override
  String get noPermission => 'Je hebt hier geen rechten voor.';

  @override
  String get photoTooLarge => 'De foto is te groot voor de server.';

  @override
  String get sessionExpired => 'Je sessie is verlopen. Log opnieuw in.';

  @override
  String get connectionProblem =>
      'Vernieuwen mislukt. Dit is de laatst bekende lijst.';

  @override
  String get quickComplete => 'Snel voltooien';

  @override
  String get taskActions => 'Taakacties';

  @override
  String get cleaner => 'Schoonmaker';

  @override
  String get cleanerSubtitle =>
      'Ziet en voltooit alleen taken voor de schoonmaker';

  @override
  String get allSeasonsOption => 'Hele jaar';

  @override
  String outOfSeasonTitle(int count) {
    return 'Buiten het seizoen ($count)';
  }

  @override
  String get outOfSeasonBody =>
      'Deze taken komen terug zodra hun seizoen begint.';

  @override
  String get outOfSeasonHint =>
      'Deze taak is gepauzeerd tot het gekozen seizoen begint. Je vindt hem onderaan het dashboard.';

  @override
  String get appMenu => 'App-menu';

  @override
  String get appSettings => 'App-instellingen';

  @override
  String get dashboardPreferences => 'Dashboardvoorkeuren';

  @override
  String get taskHistory => 'Taakgeschiedenis';

  @override
  String get roomsTitle => 'Kamers en focuszones';

  @override
  String get installApp => 'App installeren of verbinden';

  @override
  String get allRooms => 'Alle kamers';

  @override
  String get noCleanerTasksTitle => 'Nog geen schoonmaaktaken';

  @override
  String get noCleanerTasksBody =>
      'Een huisgenoot kan taken aan deze lijst toevoegen via de schoonmakeroptie bij een taak.';

  @override
  String get celebration1 => 'Goed bezig. Weer een taak minder!';

  @override
  String get templateTitle => 'Begin met een sjabloon';

  @override
  String get templateLabel => 'Veelvoorkomende taken';

  @override
  String get showInCleanerList => 'Toon in schoonmakerslijst';

  @override
  String get showInCleanerListBody =>
      'Schoonmakers kunnen deze taak zien en voltooien.';

  @override
  String get noRoomsYet =>
      'Nog geen kamers. Voeg ze later toe via het app-menu.';

  @override
  String get assignToRooms => 'Aan kamers toewijzen';

  @override
  String get assignToRoomsEdit =>
      'Bij meerdere kamers wordt deze taak bijgewerkt en krijgt elke extra kamer een eigen kopie.';

  @override
  String get assignToRoomsNew =>
      'Bij meerdere kamers krijgt elke kamer een eigen taak.';

  @override
  String get noRoom => 'Geen kamer';

  @override
  String get invalidNumber => 'Vul 1 of meer in';

  @override
  String get deadlineBeforeInterval => 'Minstens gelijk aan interval';

  @override
  String get takePhoto => 'Foto maken';

  @override
  String get chooseFromGallery => 'Kies uit galerij';

  @override
  String get before => 'Voor';

  @override
  String get after => 'Na';

  @override
  String get noCompletedTasks => 'Nog geen voltooide taken.';

  @override
  String get deletedTask => 'Verwijderde taak';

  @override
  String completedByLine(String date, String name) {
    return '$date door $name';
  }

  @override
  String get hidePassword => 'Wachtwoord verbergen';

  @override
  String get showPassword => 'Wachtwoord tonen';

  @override
  String get connectTitle => 'Verbind met je huishoudserver';

  @override
  String get connectBody =>
      'Vul eenmalig het adres van je server in. Vraag het na bij wie de server heeft ingesteld.';

  @override
  String get connectButton => 'Serveradres instellen';

  @override
  String get switchHouse => 'Wissel van huis';

  @override
  String get addHouse => 'Huis toevoegen';

  @override
  String get editHouse => 'Huis bewerken';

  @override
  String get housesHint => 'Tik op een huis om het actief te maken.';

  @override
  String get saveAnyway => 'Toch opslaan';

  @override
  String get serverNotVerifiedTitle => 'Server niet gevonden';

  @override
  String get serverNotVerified =>
      'Op dit adres reageert geen Huishoudelijke Taken-server. Controleer adres en poort, en of dit apparaat op hetzelfde netwerk zit.';

  @override
  String get settingsSaved => 'Instellingen opgeslagen.';

  @override
  String get mobileReminders => 'Mobiele herinneringen';

  @override
  String get mobileRemindersBody =>
      'Herinneringen worden per telefoon gepland, tot 30 dagen vooruit. Door de app te openen blijven ze actueel.';

  @override
  String get enableMobileNotifications => 'Mobiele meldingen inschakelen';

  @override
  String get onlyNotifyAssigned => 'Alleen de toegewezen persoon melden';

  @override
  String get dailyReminderTime => 'Dagelijkse herinneringstijd';

  @override
  String get showCompleteAction => 'Toon knop Voltooien';

  @override
  String get showCompleteActionBody =>
      'Voltooi een taak direct vanuit de melding.';

  @override
  String get reminderTriggers => 'Waarvoor wil je herinneringen';

  @override
  String get triggerOverdue => 'Te laat of nooit voltooid';

  @override
  String get triggerCritical => 'Voorbij de harde deadline';

  @override
  String get escalationAndQuiet => 'Urgentie en stille uren';

  @override
  String get quietHours => 'Stille uren';

  @override
  String get quietFrom => 'Van';

  @override
  String get quietUntil => 'Tot';

  @override
  String get escalateAfter => 'Urgent na aantal dagen te laat';

  @override
  String get haDigestBody =>
      'Stuurt dagelijks een lijst met openstaande taken naar een Home Assistant-webhook.';

  @override
  String get enableHaDigest => 'Dagelijks overzicht inschakelen';

  @override
  String get haWebhookUrl => 'Home Assistant-webhook-URL';

  @override
  String get appearance => 'Weergave';

  @override
  String get themeSystem => 'Apparaat';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get fasterCheckins => 'Sneller afvinken';

  @override
  String get showQuickComplete => 'Toon snelle afvinkknoppen';

  @override
  String get showQuickCompleteBody =>
      'Voegt een vinkje toe aan elke taak om die met één tik als jezelf te voltooien.';

  @override
  String get microCelebrations => 'Mini-feestjes';

  @override
  String get microCelebrationsBody =>
      'Een vrolijker bericht en een korte trilling na het voltooien.';

  @override
  String get defaultFocus => 'Standaardfilter';

  @override
  String get defaultFocusBody => 'Kies het filter waarmee het dashboard opent.';

  @override
  String get addRoom => 'Kamer toevoegen';

  @override
  String get editRoom => 'Kamer bewerken';

  @override
  String get roomName => 'Naam van de kamer';

  @override
  String get roomNameHint => 'Keuken, Toilet, Slaapkamer...';

  @override
  String get roomPicture => 'Kamerpictogram';

  @override
  String get duplicateRoom => 'Kamer dupliceren';

  @override
  String get duplicateRoomTitle => 'Kamer en taken dupliceren';

  @override
  String get newRoomName => 'Naam van de nieuwe kamer';

  @override
  String roomCopyName(String name) {
    return '$name kopie';
  }

  @override
  String get duplicate => 'Dupliceren';

  @override
  String get deleteRoomTitle => 'Kamer verwijderen?';

  @override
  String deleteRoomBody(String name) {
    return '$name verwijderen? De taken blijven bestaan, maar horen niet meer bij een kamer.';
  }

  @override
  String get suggestedChores => 'Voorgestelde taken';

  @override
  String suggestedChoresFor(String name) {
    return 'Voorgestelde taken voor $name';
  }

  @override
  String get addSelected => 'Selectie toevoegen';

  @override
  String suggestionsAdded(int count) {
    return '$count taken toegevoegd.';
  }

  @override
  String get addChoreHere => 'Taak toevoegen';

  @override
  String roomChoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count taken',
      one: '1 taak',
      zero: 'Geen taken',
    );
    return '$_temp0';
  }

  @override
  String get createFirstRoom => 'Maak je eerste kamer';

  @override
  String get createFirstRoomBody =>
      'Met kamers richt je je op één zone tegelijk en krijg je passende taaksuggesties.';

  @override
  String get reminderChannelName => 'Openstaande taken';

  @override
  String get reminderChannelDescription =>
      'Herinneringen voor taken die aandacht nodig hebben.';

  @override
  String reminderDueToday(String title) {
    return 'Vandaag: $title';
  }

  @override
  String reminderOverdue(String title) {
    return 'Te laat: $title';
  }

  @override
  String reminderUrgent(String title) {
    return 'Dringend: $title';
  }

  @override
  String reminderCritical(String title) {
    return 'Voorbij de deadline: $title';
  }

  @override
  String reminderNeverCompleted(String title) {
    return 'Nog nooit gedaan: $title';
  }

  @override
  String reminderAssignee(String name) {
    return 'Toegewezen aan: $name';
  }

  @override
  String get installHeadline => 'Zet Huishoudelijke Taken op je startscherm';

  @override
  String get installIntro =>
      'Installeer de webapp via je browser, of download de Android-app van je eigen server.';

  @override
  String get installOpenPage => 'Installatiepagina openen';

  @override
  String get installDownloadApk => 'APK downloaden';

  @override
  String get installWebTitle => 'Webapp';

  @override
  String get installWebBody =>
      'Open deze pagina in je browser en tik op Installeren, of kies Toevoegen aan startscherm in het browsermenu.';

  @override
  String get installApkTitle => 'Android-app';

  @override
  String get installApkBody =>
      'Nodig voor herinneringen op Android. Je telefoon vraagt mogelijk om installaties via de browser toe te staan.';

  @override
  String get installIosTitle => 'iPhone en iPad';

  @override
  String get installIosBody =>
      'Open de installatiepagina in Safari, tik op Deel en dan op Zet op beginscherm.';

  @override
  String get installHttpsTitle => 'HTTPS aanbevolen';

  @override
  String get installHttpsBody =>
      'Browsers tonen alleen via HTTPS een echte installatieknop.';

  @override
  String get libraryFloor => 'Vloer schoonmaken';

  @override
  String get libraryFloorBody => 'Stofzuigen, vegen of dweilen.';

  @override
  String get libraryWindows => 'Ramen lappen';

  @override
  String get libraryWindowsBody => 'Glas, vensterbank en vingerafdrukken.';

  @override
  String get libraryDust => 'Stoffen';

  @override
  String get libraryDustBody =>
      'Planken, lampen, randen en andere oppervlakken.';

  @override
  String get libraryTrash => 'Prullenbak legen';

  @override
  String get libraryTrashBody => 'Leeg de prullenbak en vervang de zak.';

  @override
  String get libraryTidy => 'Opruimen';

  @override
  String get libraryTidyBody => 'Leg spullen terug op hun plek.';

  @override
  String get libraryToilet => 'Toilet schoonmaken';

  @override
  String get libraryToiletBody => 'Pot, bril, buitenkant en vloer eromheen.';

  @override
  String get librarySinkMirror => 'Wastafel en spiegel schoonmaken';

  @override
  String get librarySinkMirrorBody =>
      'Wastafel, kraan, spiegel en tandpastavlekken.';

  @override
  String get libraryCounters => 'Aanrecht en kookplaat afnemen';

  @override
  String get libraryCountersBody => 'Kruimels en vlekken verwijderen.';

  @override
  String get libraryFridge => 'Koelkast schoonmaken';

  @override
  String get libraryFridgeBody => 'Oud eten weggooien en vlekken afnemen.';

  @override
  String get libraryBedding => 'Bed verschonen';

  @override
  String get libraryBeddingBody => 'Lakens en kussenslopen.';

  @override
  String get libraryKitchenReset => 'Keuken opruimen';

  @override
  String get libraryKitchenResetBody =>
      'Aanrecht leeg, vaat inruimen, spoelbak en kookplaat afnemen.';

  @override
  String get libraryBathroom => 'Badkamer schoonmaken';

  @override
  String get libraryBathroomBody => 'Toilet, wastafel, spiegel en handgrepen.';

  @override
  String get libraryLaundry => 'De was doen';

  @override
  String get libraryLaundryBody => 'Wassen, drogen, vouwen en opruimen.';

  @override
  String get libraryBins => 'Afval en papier buiten zetten';

  @override
  String get libraryBinsBody =>
      'Bakken binnen legen en containers buiten zetten.';

  @override
  String get libraryGuests => 'Klaarmaken voor bezoek';

  @override
  String get libraryGuestsBody => 'Hal, badkamer, keuken en rommel opruimen.';

  @override
  String get roomKindRoom => 'Kamer';

  @override
  String get roomKindKitchen => 'Keuken';

  @override
  String get roomKindBathroom => 'Badkamer';

  @override
  String get roomKindToilet => 'Toilet';

  @override
  String get roomKindBedroom => 'Slaapkamer';

  @override
  String get roomKindDressing => 'Kleedkamer';

  @override
  String get roomKindLiving => 'Woonkamer';

  @override
  String get roomKindDining => 'Eetkamer';

  @override
  String get roomKindHallway => 'Hal';

  @override
  String get roomKindGarden => 'Tuin';

  @override
  String get roomKindLaundry => 'Wasruimte';

  @override
  String get roomKindUtility => 'Bijkeuken';

  @override
  String get roomKindPantry => 'Voorraadkast';

  @override
  String get roomKindGarage => 'Garage';

  @override
  String get roomKindOffice => 'Kantoor';

  @override
  String get roomKindAttic => 'Zolder';

  @override
  String get roomKindBasement => 'Kelder';

  @override
  String get roomKindStorage => 'Berging';

  @override
  String everyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elke $count dagen',
      one: 'Elke dag',
    );
    return '$_temp0';
  }

  @override
  String everyWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elke $count weken',
      one: 'Elke week',
    );
    return '$_temp0';
  }

  @override
  String everyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elke $count maanden',
      one: 'Elke maand',
    );
    return '$_temp0';
  }

  @override
  String everyQuarters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elke $count kwartalen',
      one: 'Elk kwartaal',
    );
    return '$_temp0';
  }

  @override
  String everyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elke $count jaar',
      one: 'Elk jaar',
    );
    return '$_temp0';
  }

  @override
  String get languageSystem => 'Taal van apparaat';

  @override
  String get notToday => 'Niet vandaag';

  @override
  String get snoozeTitle => 'Wanneer doe je het wel?';

  @override
  String get snoozeTomorrow => 'Morgen';

  @override
  String get snoozeWeekend => 'Zaterdag';

  @override
  String get snoozeNextWeek => 'Maandag';

  @override
  String get snoozePick => 'Kies een dag';

  @override
  String get snoozeEnd => 'Terug naar de gewone dag';

  @override
  String snoozedUntil(String day) {
    return 'Uitgesteld tot $day';
  }

  @override
  String snoozeSaved(String day) {
    return 'Verplaatst naar $day.';
  }

  @override
  String get groupToday => 'Vandaag';

  @override
  String get groupThisWeek => 'Deze week';

  @override
  String get groupLater => 'Later';

  @override
  String get groupAnytime => 'Wanneer het uitkomt';

  @override
  String get allDoneToday => 'Alles gedaan voor vandaag!';

  @override
  String get search => 'Zoeken';

  @override
  String get searchHint => 'Zoek taken, kamers of personen';

  @override
  String get oneOff => 'Eenmalige taak';

  @override
  String get oneOffBody => 'Verdwijnt van de lijst zodra hij klaar is.';

  @override
  String get oneOffShort => 'Eenmalig';

  @override
  String get oneOffDate => 'Doen op';

  @override
  String get noDate => 'Geen datum';

  @override
  String get clearDate => 'Datum verwijderen';

  @override
  String get takeTurns => 'Om de beurt';

  @override
  String get takeTurnsBody =>
      'Kies twee of meer personen in de volgorde van de beurten. Na elke voltooiing is de volgende aan de beurt.';

  @override
  String get whoseTurn => 'Wie is nu aan de beurt';

  @override
  String get savedOffline =>
      'Opgeslagen op dit apparaat. Wordt verstuurd zodra je weer online bent.';

  @override
  String pendingCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voltooiingen wachten op verzending.',
      one: '1 voltooiing wacht op verzending.',
    );
    return '$_temp0';
  }

  @override
  String completionsRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count offline voltooiingen konden niet worden opgeslagen, omdat de taken niet meer bestaan.',
      one:
          '1 offline voltooiing kon niet worden opgeslagen, omdat de taak niet meer bestaat.',
    );
    return '$_temp0';
  }

  @override
  String get photoNeedsConnection =>
      'Voor foto\'s is verbinding nodig. Probeer het later, of voltooi zonder foto\'s.';

  @override
  String get connectPhone => 'Telefoon verbinden';

  @override
  String get connectPhoneBody =>
      'Scan deze code met de camera van de andere telefoon. Er opent een pagina om de app te downloaden en met deze server te verbinden.';

  @override
  String get connectQuestion => 'Verbinden met deze server?';

  @override
  String connectQuestionBody(String url) {
    return '$url\n\nGa alleen door als je deze server kent. Je logt er in met je huishoudaccount.';
  }

  @override
  String get connect => 'Verbinden';

  @override
  String get tooManyAttempts =>
      'Te veel pogingen. Wacht een minuut en probeer het opnieuw.';

  @override
  String updateAvailable(String version) {
    return 'Versie $version is beschikbaar';
  }

  @override
  String get updateBody =>
      'Open de download als die klaar is en tik op Updaten. Je blijft ingelogd.';

  @override
  String get updateDownload => 'Downloaden';

  @override
  String get updateReload => 'Vernieuwen';

  @override
  String get updateLater => 'Later';

  @override
  String updateOpenFailed(String url) {
    return 'Kan de download niet openen. Ga in je browser naar $url.';
  }
}
