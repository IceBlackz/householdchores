// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get login => 'Iniciar Sesión';

  @override
  String get logout => 'Cerrar Sesión';

  @override
  String get email => 'Correo Electrónico';

  @override
  String get password => 'Contraseña';

  @override
  String welcomeBack(String name) {
    return '¡Bienvenido de vuelta, $name!';
  }

  @override
  String get incorrectCredentials =>
      'Correo o contraseña incorrectos. Inténtalo de nuevo.';

  @override
  String get cannotConnect =>
      'No se puede conectar al servidor. Comprueba tu red.';

  @override
  String loginFailed(String error) {
    return 'Error al iniciar sesión: $error';
  }

  @override
  String get householdLogin => 'Inicio de Sesión del Hogar';

  @override
  String get householdChores => 'Tareas del Hogar';

  @override
  String get addNewChore => 'Añadir Nueva Tarea';

  @override
  String get editChore => 'Editar Tarea';

  @override
  String get saveChore => 'Guardar Tarea';

  @override
  String get updateChore => 'Actualizar Tarea';

  @override
  String get choreAdded => '¡Tarea añadida!';

  @override
  String get choreUpdated => '¡Tarea actualizada!';

  @override
  String failedToSave(String error) {
    return 'Error al guardar: $error';
  }

  @override
  String get choreTitle => 'Nombre de la Tarea (ej. Limpiar el baño)';

  @override
  String get titleRequired => 'Por favor introduce un nombre';

  @override
  String get description => 'Descripción (Opcional)';

  @override
  String get defaultAssignee => 'Asignado Por Defecto';

  @override
  String get unassignedAnyone => 'Sin asignar (Cualquiera)';

  @override
  String get oneTimeOverride => 'Sustitución Puntual (Solo este ciclo)';

  @override
  String get noneUseDefault => 'Ninguno (Usar defecto)';

  @override
  String get desiredInterval => 'Repetir cada';

  @override
  String get unitLabel => 'Unidad';

  @override
  String get maxDeadline => 'Límite';

  @override
  String get season => 'Temporada';

  @override
  String get seasonOverrides => 'Intervalos por Temporada';

  @override
  String get seasonOverridesSubtitle =>
      'Anular intervalo por temporada (0 = usar defecto)';

  @override
  String get spring => 'Primavera';

  @override
  String get summer => 'Verano';

  @override
  String get autumn => 'Otoño';

  @override
  String get winter => 'Invierno';

  @override
  String get seasonFieldHint => '0 = usar defecto';

  @override
  String get intervalDays => 'Días';

  @override
  String get intervalWeeks => 'Semanas';

  @override
  String get intervalMonths => 'Meses';

  @override
  String get intervalQuarters => 'Trimestres';

  @override
  String get intervalYears => 'Años';

  @override
  String completeChore(String title) {
    return 'Completar: $title';
  }

  @override
  String get markingTaskAsDone =>
      '¡Marcando esta tarea como completada! Añade pruebas si quieres.';

  @override
  String get attachBeforePhoto => 'Adjuntar Foto \"Antes\"';

  @override
  String get beforePhotoSelected => '¡Foto Antes Seleccionada!';

  @override
  String get attachAfterPhoto => 'Adjuntar Foto \"Después\"';

  @override
  String get afterPhotoSelected => '¡Foto Después Seleccionada!';

  @override
  String get notes => 'Notas (Opcional)';

  @override
  String get notesHint => 'ej. ¡Se acabó el jabón!';

  @override
  String get submitCompletion => 'Enviar Tarea Completada';

  @override
  String failedToSubmit(String error) {
    return 'Error al enviar: $error';
  }

  @override
  String get taskCompleted => '¡Genial! Tarea completada.';

  @override
  String get retry => 'Reintentar';

  @override
  String get deleteChore => 'Eliminar Tarea';

  @override
  String deleteConfirm(String title) {
    return '¿Eliminar \"$title\"? No se puede deshacer.';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String get delete => 'Eliminar';

  @override
  String get choreDeleted => 'Tarea eliminada.';

  @override
  String failedToDelete(String error) {
    return 'Error al eliminar: $error';
  }

  @override
  String history(String title) {
    return 'Historial: $title';
  }

  @override
  String get noHistoryYet => 'Aún no hay completaciones registradas.';

  @override
  String failedToLoadHistory(String error) {
    return 'Error al cargar historial: $error';
  }

  @override
  String get unknownUser => 'Desconocido';

  @override
  String covering(String name) {
    return '$name (Sustituyendo)';
  }

  @override
  String get neverCompleted => 'Nunca completada';

  @override
  String overdue(int days) {
    return '$days d de retraso';
  }

  @override
  String get dueToday => 'Hoy';

  @override
  String dueInDays(int days) {
    return 'En $days d';
  }

  @override
  String get viewHistory => 'Ver historial';

  @override
  String get editChoreTooltip => 'Editar tarea';

  @override
  String get deleteChoreTooltip => 'Eliminar tarea';

  @override
  String get selectLanguage => 'Seleccionar Idioma';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageDutch => 'Nederlands';

  @override
  String get languageSpanish => 'Español';

  @override
  String get houseConfiguration => 'Configuración del Hogar';

  @override
  String get houseName => 'Nombre del Hogar';

  @override
  String get serverUrl => 'URL del Servidor';

  @override
  String get activeHouse => 'Hogar Activo';

  @override
  String get houseAdded => '¡Hogar añadido!';

  @override
  String get houseUpdated => '¡Hogar actualizado!';

  @override
  String get houseDeleted => 'Hogar eliminado.';

  @override
  String get deleteHouse => 'Eliminar Hogar';

  @override
  String deleteHouseConfirm(Object name) {
    return '¿Eliminar \"$name\"? No se puede deshacer.';
  }

  @override
  String deleteHouseFailed(Object error) {
    return 'Error al eliminar hogar: $error';
  }

  @override
  String saveFailed(Object error) {
    return 'Error al guardar: $error';
  }

  @override
  String get edit => 'Editar';

  @override
  String get enterHouseNameHint => 'ej. Casa, Oficina, Abuela';

  @override
  String get enterServerUrlHint => 'ej. http://127.0.0.1:9010';

  @override
  String get invalidUrlError => 'Por favor introduce una URL válida';

  @override
  String get requiredField => 'Este campo es obligatorio';

  @override
  String pastDeadline(int days) {
    return '$days d fuera de plazo';
  }

  @override
  String get appVersionLabel => 'App v';

  @override
  String get versionWarningTitle => 'Advertencia de version';

  @override
  String get versionEndpointNotFound =>
      'Este servidor no informa su version. Puede estar desactualizado. Continuar de todas formas?';

  @override
  String get versionCheckFailed =>
      'No se pudo verificar la version del servidor. Continuar de todas formas?';

  @override
  String get continueAnyway => 'Continuar de todas formas';

  @override
  String get appTooOld => 'La app necesita actualizarse';

  @override
  String appTooOldDetail(String appVersion, String serverVersion) {
    return 'Tu app (v$appVersion) es demasiado antigua para este servidor (v$serverVersion). Por favor actualiza la app.';
  }

  @override
  String get serverTooOld => 'El servidor necesita actualizarse';

  @override
  String serverTooOldDetail(String serverVersion, String appVersion) {
    return 'Tu servidor (v$serverVersion) es demasiado antiguo para esta app (v$appVersion). Por favor actualiza el servidor.';
  }

  @override
  String get save => 'Guardar';

  @override
  String get manageUsers => 'Gestionar Usuarios';

  @override
  String get addUser => 'Anadir Usuario';

  @override
  String get editUser => 'Editar Usuario';

  @override
  String get deleteUser => 'Eliminar Usuario';

  @override
  String deleteUserConfirm(String name) {
    return 'Eliminar a $name? No se puede deshacer.';
  }

  @override
  String get userDeleted => 'Usuario eliminado.';

  @override
  String get userAdded => 'Usuario anadido!';

  @override
  String get userUpdated => 'Usuario actualizado!';

  @override
  String get adminBadge => 'Admin';

  @override
  String get adminBadgeSubtitle => 'Puede gestionar usuarios y configuracion';

  @override
  String get userName => 'Nombre';

  @override
  String get newPassword => 'Nueva Contrasena';

  @override
  String get passwordConfirm => 'Confirmar Contrasena';

  @override
  String get changePassword => 'Cambiar contrasena';

  @override
  String get passwordsDoNotMatch => 'Las contrasenas no coinciden';

  @override
  String get passwordTooShort => 'Usa al menos 10 caracteres';

  @override
  String get cannotDeleteSelf => 'No puedes eliminar tu propia cuenta';

  @override
  String get noUsersFound => 'No se encontraron usuarios';

  @override
  String get youLabel => 'tu';

  @override
  String get dashboardOverview => 'Hoy en casa';

  @override
  String dashboardSubtitle(String houseName, String userName) {
    return '$houseName esta activo. Sesion iniciada como $userName.';
  }

  @override
  String dashboardSubtitleNoUser(String houseName) {
    return '$houseName esta activo.';
  }

  @override
  String get assignedToMe => 'Asignadas a mi';

  @override
  String get needsAttention => 'Necesitan atencion';

  @override
  String get critical => 'Criticas';

  @override
  String get filterAll => 'Todas';

  @override
  String get filterMine => 'Mias';

  @override
  String get filterNeedsAttention => 'Atencion';

  @override
  String get filterCritical => 'Criticas';

  @override
  String get gettingStartedTitle => 'Empieza con tu primera rutina';

  @override
  String get gettingStartedBody =>
      'Anade una tarea, elige cada cuanto debe hacerse y asignala a alguien. Cuando se completa, el panel calcula automaticamente la siguiente fecha.';

  @override
  String get addFirstChore => 'Anadir primera tarea';

  @override
  String get gettingStartedAddChoreTitle => 'Crea tareas practicas';

  @override
  String get gettingStartedAddChoreBody =>
      'Usa nombres claros, intervalos normales, fechas limite y ajustes por temporada para trabajos que cambian durante el ano.';

  @override
  String get gettingStartedUsersTitle => 'Anade miembros del hogar';

  @override
  String get gettingStartedUsersBody =>
      'Los admins pueden anadir usuarios, asignar admins y definir responsables recurrentes para que cada persona vea lo suyo.';

  @override
  String get gettingStartedCompleteTitle => 'Toca una tarea para completarla';

  @override
  String get gettingStartedCompleteBody =>
      'Puedes marcar una tarea como hecha, anadir notas o fotos y completarla en nombre de otra persona si hace falta.';

  @override
  String get dashboardHelpTitle => 'Como funciona este panel';

  @override
  String get dashboardHelpFiltersTitle => 'Usa filtros para enfocarte';

  @override
  String get dashboardHelpFiltersBody =>
      'Mias muestra tus tareas, Atencion muestra tareas vencidas o para hoy, y Criticas muestra tareas que pasaron el plazo maximo.';

  @override
  String get noFilteredChoresTitle => 'Nada en esta vista';

  @override
  String get noFilteredChoresBody =>
      'Prueba otro filtro o temporada, o disfruta por un momento de una lista vacia.';

  @override
  String get completedBy => 'Completado por';

  @override
  String get complete => 'Completar';

  @override
  String get undo => 'Deshacer';

  @override
  String get completionUndone => 'Finalización deshecha.';

  @override
  String get unassigned => 'Sin asignar';

  @override
  String get noPermission => 'No tienes permiso para hacer esto.';

  @override
  String get photoTooLarge => 'La foto es demasiado grande para el servidor.';

  @override
  String get sessionExpired => 'Tu sesión ha caducado. Inicia sesión de nuevo.';

  @override
  String get connectionProblem =>
      'No se pudo actualizar. Se muestra la última lista conocida.';

  @override
  String get quickComplete => 'Completar rápido';

  @override
  String get taskActions => 'Acciones de la tarea';

  @override
  String get cleaner => 'Limpiador';

  @override
  String get cleanerSubtitle =>
      'Solo puede ver y completar tareas marcadas para limpieza';

  @override
  String get allSeasonsOption => 'Todo el año';

  @override
  String outOfSeasonTitle(int count) {
    return 'Fuera de temporada ($count)';
  }

  @override
  String get outOfSeasonBody =>
      'Estas tareas vuelven cuando empieza su temporada.';

  @override
  String get outOfSeasonHint =>
      'Esta tarea queda en pausa hasta que empiece la temporada elegida. La encontrarás al final del panel.';

  @override
  String get appMenu => 'Menú';

  @override
  String get appSettings => 'Ajustes de la app';

  @override
  String get dashboardPreferences => 'Preferencias del panel';

  @override
  String get taskHistory => 'Historial de tareas';

  @override
  String get roomsTitle => 'Habitaciones y zonas';

  @override
  String get installApp => 'Instalar o conectar un teléfono';

  @override
  String get allRooms => 'Todas';

  @override
  String get noCleanerTasksTitle => 'Aún no hay tareas de limpieza';

  @override
  String get noCleanerTasksBody =>
      'Un miembro del hogar puede añadir tareas a esta lista activando la opción de limpieza.';

  @override
  String get celebration1 => '¡Buen trabajo! Una tarea menos.';

  @override
  String get templateTitle => 'Empezar con una plantilla';

  @override
  String get templateLabel => 'Tareas habituales';

  @override
  String get showInCleanerList => 'Mostrar en la lista de limpieza';

  @override
  String get showInCleanerListBody =>
      'El personal de limpieza puede ver y completar esta tarea.';

  @override
  String get noRoomsYet =>
      'Aún no hay habitaciones. Puedes añadirlas desde el menú.';

  @override
  String get assignToRooms => 'Asignar a habitaciones';

  @override
  String get assignToRoomsEdit =>
      'Si eliges varias habitaciones, se actualiza esta tarea y se crean copias independientes para las demás.';

  @override
  String get assignToRoomsNew =>
      'Si eliges varias habitaciones, se crea una tarea independiente para cada una.';

  @override
  String get noRoom => 'Sin habitación';

  @override
  String get invalidNumber => 'Introduce 1 o más';

  @override
  String get deadlineBeforeInterval => 'Debe ser al menos el intervalo';

  @override
  String get takePhoto => 'Hacer foto';

  @override
  String get chooseFromGallery => 'Elegir de la galería';

  @override
  String get before => 'Antes';

  @override
  String get after => 'Después';

  @override
  String get noCompletedTasks => 'Aún no hay tareas completadas.';

  @override
  String get deletedTask => 'Tarea eliminada';

  @override
  String completedByLine(String date, String name) {
    return '$date por $name';
  }

  @override
  String get hidePassword => 'Ocultar contraseña';

  @override
  String get showPassword => 'Mostrar contraseña';

  @override
  String get connectTitle => 'Conéctate al servidor de tu hogar';

  @override
  String get connectBody =>
      'Introduce la dirección de tu servidor una sola vez. Si no la sabes, pregunta a quien lo instaló.';

  @override
  String get connectButton => 'Configurar servidor';

  @override
  String get switchHouse => 'Cambiar de casa';

  @override
  String get addHouse => 'Añadir casa';

  @override
  String get editHouse => 'Editar casa';

  @override
  String get housesHint => 'Toca una casa para activarla.';

  @override
  String get saveAnyway => 'Guardar igualmente';

  @override
  String get serverNotVerifiedTitle => 'Servidor no encontrado';

  @override
  String get serverNotVerified =>
      'Ningún servidor de Household Chores responde en esta dirección. Comprueba la dirección, el puerto y que este dispositivo esté en la misma red.';

  @override
  String get settingsSaved => 'Ajustes guardados.';

  @override
  String get mobileReminders => 'Recordatorios móviles';

  @override
  String get mobileRemindersBody =>
      'Los recordatorios se programan en cada teléfono, hasta 30 días antes. Abre la app para mantenerlos al día.';

  @override
  String get enableMobileNotifications => 'Activar notificaciones móviles';

  @override
  String get onlyNotifyAssigned => 'Avisar solo a la persona asignada';

  @override
  String get dailyReminderTime => 'Hora del recordatorio diario';

  @override
  String get showCompleteAction => 'Mostrar botón Completar';

  @override
  String get showCompleteActionBody =>
      'Completa una tarea desde la notificación.';

  @override
  String get reminderTriggers => 'Cuándo recordar';

  @override
  String get triggerOverdue => 'Atrasada o nunca completada';

  @override
  String get triggerCritical => 'Pasada la fecha límite';

  @override
  String get escalationAndQuiet => 'Urgencia y horas de silencio';

  @override
  String get quietHours => 'Horas de silencio';

  @override
  String get quietFrom => 'Desde';

  @override
  String get quietUntil => 'Hasta';

  @override
  String get escalateAfter => 'Urgente tras días de retraso';

  @override
  String get haDigestBody =>
      'Envía cada día la lista de tareas pendientes a un webhook de Home Assistant.';

  @override
  String get enableHaDigest => 'Activar resumen diario';

  @override
  String get haWebhookUrl => 'URL del webhook de Home Assistant';

  @override
  String get appearance => 'Apariencia';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get fasterCheckins => 'Registro rápido';

  @override
  String get showQuickComplete => 'Mostrar botones de completar rápido';

  @override
  String get showQuickCompleteBody =>
      'Añade un botón a cada tarea para completarla con un toque.';

  @override
  String get microCelebrations => 'Mini celebraciones';

  @override
  String get microCelebrationsBody =>
      'Un mensaje más alegre y una vibración corta al completar.';

  @override
  String get defaultFocus => 'Filtro predeterminado';

  @override
  String get defaultFocusBody => 'Elige el filtro con el que se abre el panel.';

  @override
  String get addRoom => 'Añadir habitación';

  @override
  String get editRoom => 'Editar habitación';

  @override
  String get roomName => 'Nombre de la habitación';

  @override
  String get roomNameHint => 'Cocina, Baño, Dormitorio...';

  @override
  String get roomPicture => 'Icono de la habitación';

  @override
  String get duplicateRoom => 'Duplicar habitación';

  @override
  String get duplicateRoomTitle => 'Duplicar habitación y tareas';

  @override
  String get newRoomName => 'Nombre de la nueva habitación';

  @override
  String roomCopyName(String name) {
    return '$name copia';
  }

  @override
  String get duplicate => 'Duplicar';

  @override
  String get deleteRoomTitle => '¿Eliminar habitación?';

  @override
  String deleteRoomBody(String name) {
    return '¿Eliminar $name? Sus tareas se conservan, pero sin habitación.';
  }

  @override
  String get suggestedChores => 'Tareas sugeridas';

  @override
  String suggestedChoresFor(String name) {
    return 'Tareas sugeridas para $name';
  }

  @override
  String get addSelected => 'Añadir selección';

  @override
  String suggestionsAdded(int count) {
    return '$count tareas añadidas.';
  }

  @override
  String get addChoreHere => 'Añadir tarea aquí';

  @override
  String roomChoreCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tareas',
      one: '1 tarea',
      zero: 'Sin tareas',
    );
    return '$_temp0';
  }

  @override
  String get createFirstRoom => 'Crea tu primera habitación';

  @override
  String get createFirstRoomBody =>
      'Las habitaciones te permiten centrarte en una zona y recibir sugerencias.';

  @override
  String get reminderChannelName => 'Tareas pendientes';

  @override
  String get reminderChannelDescription =>
      'Recordatorios de tareas que necesitan atención.';

  @override
  String reminderDueToday(String title) {
    return 'Para hoy: $title';
  }

  @override
  String reminderOverdue(String title) {
    return 'Atrasada: $title';
  }

  @override
  String reminderUrgent(String title) {
    return 'Urgente: $title';
  }

  @override
  String reminderCritical(String title) {
    return 'Fuera de plazo: $title';
  }

  @override
  String reminderNeverCompleted(String title) {
    return 'Aún sin hacer: $title';
  }

  @override
  String reminderAssignee(String name) {
    return 'Asignada a: $name';
  }

  @override
  String get installHeadline => 'Pon Household Chores en tu pantalla de inicio';

  @override
  String get installIntro =>
      'Instala la app web desde el navegador o descarga la app de Android desde tu servidor.';

  @override
  String get installOpenPage => 'Abrir página de instalación';

  @override
  String get installDownloadApk => 'Descargar APK';

  @override
  String get installWebTitle => 'App web';

  @override
  String get installWebBody =>
      'Abre esta página en el navegador y pulsa Instalar, o elige Añadir a pantalla de inicio en el menú.';

  @override
  String get installApkTitle => 'App de Android';

  @override
  String get installApkBody =>
      'Necesaria para los recordatorios en Android. El teléfono puede pedirte permiso para instalar desde el navegador.';

  @override
  String get installIosTitle => 'iPhone y iPad';

  @override
  String get installIosBody =>
      'Abre la página en Safari, pulsa Compartir y luego Añadir a pantalla de inicio.';

  @override
  String get installHttpsTitle => 'HTTPS recomendado';

  @override
  String get installHttpsBody =>
      'Los navegadores solo ofrecen el botón de instalar con HTTPS.';

  @override
  String get libraryFloor => 'Limpiar el suelo';

  @override
  String get libraryFloorBody => 'Aspirar, barrer o fregar.';

  @override
  String get libraryWindows => 'Limpiar ventanas';

  @override
  String get libraryWindowsBody => 'Cristales, alféizar y huellas.';

  @override
  String get libraryDust => 'Quitar el polvo';

  @override
  String get libraryDustBody => 'Estantes, lámparas y otras superficies.';

  @override
  String get libraryTrash => 'Vaciar la papelera';

  @override
  String get libraryTrashBody => 'Vaciar y cambiar la bolsa.';

  @override
  String get libraryTidy => 'Ordenar';

  @override
  String get libraryTidyBody => 'Devolver las cosas a su sitio.';

  @override
  String get libraryToilet => 'Limpiar el inodoro';

  @override
  String get libraryToiletBody => 'Taza, asiento, exterior y suelo.';

  @override
  String get librarySinkMirror => 'Limpiar lavabo y espejo';

  @override
  String get librarySinkMirrorBody => 'Lavabo, grifo, espejo y manchas.';

  @override
  String get libraryCounters => 'Limpiar encimera y placa';

  @override
  String get libraryCountersBody => 'Quitar migas y manchas.';

  @override
  String get libraryFridge => 'Limpiar la nevera';

  @override
  String get libraryFridgeBody => 'Tirar comida vieja y limpiar manchas.';

  @override
  String get libraryBedding => 'Cambiar la ropa de cama';

  @override
  String get libraryBeddingBody => 'Sábanas y fundas de almohada.';

  @override
  String get libraryKitchenReset => 'Recoger la cocina';

  @override
  String get libraryKitchenResetBody =>
      'Despejar la encimera, cargar platos y limpiar.';

  @override
  String get libraryBathroom => 'Limpiar el baño';

  @override
  String get libraryBathroomBody => 'Inodoro, lavabo, espejo y superficies.';

  @override
  String get libraryLaundry => 'Hacer la colada';

  @override
  String get libraryLaundryBody => 'Lavar, secar, doblar y guardar.';

  @override
  String get libraryBins => 'Sacar la basura y el reciclaje';

  @override
  String get libraryBinsBody => 'Vaciar papeleras y sacar los contenedores.';

  @override
  String get libraryGuests => 'Preparar la casa para visitas';

  @override
  String get libraryGuestsBody => 'Ordenar entrada, baño, cocina y desorden.';

  @override
  String get roomKindRoom => 'Habitación';

  @override
  String get roomKindKitchen => 'Cocina';

  @override
  String get roomKindBathroom => 'Baño';

  @override
  String get roomKindToilet => 'Aseo';

  @override
  String get roomKindBedroom => 'Dormitorio';

  @override
  String get roomKindDressing => 'Vestidor';

  @override
  String get roomKindLiving => 'Salón';

  @override
  String get roomKindDining => 'Comedor';

  @override
  String get roomKindHallway => 'Pasillo';

  @override
  String get roomKindGarden => 'Jardín';

  @override
  String get roomKindLaundry => 'Lavadero';

  @override
  String get roomKindUtility => 'Cuarto de servicio';

  @override
  String get roomKindPantry => 'Despensa';

  @override
  String get roomKindGarage => 'Garaje';

  @override
  String get roomKindOffice => 'Oficina';

  @override
  String get roomKindAttic => 'Desván';

  @override
  String get roomKindBasement => 'Sótano';

  @override
  String get roomKindStorage => 'Trastero';

  @override
  String everyDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count días',
      one: 'Cada día',
    );
    return '$_temp0';
  }

  @override
  String everyWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count semanas',
      one: 'Cada semana',
    );
    return '$_temp0';
  }

  @override
  String everyMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count meses',
      one: 'Cada mes',
    );
    return '$_temp0';
  }

  @override
  String everyQuarters(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count trimestres',
      one: 'Cada trimestre',
    );
    return '$_temp0';
  }

  @override
  String everyYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cada $count años',
      one: 'Cada año',
    );
    return '$_temp0';
  }

  @override
  String get languageSystem => 'Idioma del dispositivo';

  @override
  String get notToday => 'Hoy no';

  @override
  String get snoozeTitle => '¿Cuándo lo harás?';

  @override
  String get snoozeTomorrow => 'Mañana';

  @override
  String get snoozeWeekend => 'El sábado';

  @override
  String get snoozeNextWeek => 'El lunes';

  @override
  String get snoozePick => 'Elegir un día';

  @override
  String get snoozeEnd => 'Volver a su día normal';

  @override
  String snoozedUntil(String day) {
    return 'Aplazada al $day';
  }

  @override
  String snoozeSaved(String day) {
    return 'Movida al $day.';
  }

  @override
  String get groupToday => 'Hoy';

  @override
  String get groupThisWeek => 'Esta semana';

  @override
  String get groupLater => 'Más adelante';

  @override
  String get groupAnytime => 'Cuando se pueda';

  @override
  String get allDoneToday => '¡Todo hecho por hoy!';

  @override
  String get search => 'Buscar';

  @override
  String get searchHint => 'Busca tareas, habitaciones o personas';

  @override
  String get oneOff => 'Tarea única';

  @override
  String get oneOffBody => 'Desaparece de la lista cuando está hecha.';

  @override
  String get oneOffShort => 'Única';

  @override
  String get oneOffDate => 'Hacer el';

  @override
  String get noDate => 'Sin fecha';

  @override
  String get clearDate => 'Quitar fecha';

  @override
  String get takeTurns => 'Por turnos';

  @override
  String get takeTurnsBody =>
      'Elige dos o más personas en el orden de los turnos. Tras cada finalización le toca a la siguiente.';

  @override
  String get whoseTurn => 'A quién le toca ahora';

  @override
  String get savedOffline =>
      'Guardado en este dispositivo. Se enviará cuando vuelvas a tener conexión.';

  @override
  String pendingCompletions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count finalizaciones por enviar.',
      one: '1 finalización por enviar.',
    );
    return '$_temp0';
  }

  @override
  String completionsRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'No se pudieron guardar $count finalizaciones porque las tareas ya no existen.',
      one: 'No se pudo guardar 1 finalización porque la tarea ya no existe.',
    );
    return '$_temp0';
  }

  @override
  String get photoNeedsConnection =>
      'Las fotos necesitan conexión. Inténtalo más tarde o completa sin fotos.';

  @override
  String get connectPhone => 'Conectar un teléfono';

  @override
  String get connectPhoneBody =>
      'Escanea este código con la cámara del otro teléfono. Se abre una página para descargar la app y conectarla a este servidor.';

  @override
  String get connectQuestion => '¿Conectar con este servidor?';

  @override
  String connectQuestionBody(String url) {
    return '$url\n\nContinúa solo si conoces este servidor. Iniciarás sesión con tu cuenta del hogar.';
  }

  @override
  String get connect => 'Conectar';

  @override
  String get tooManyAttempts =>
      'Demasiados intentos. Espera un minuto e inténtalo de nuevo.';

  @override
  String updateAvailable(String version) {
    return 'La versión $version está disponible';
  }

  @override
  String get updateBody =>
      'Abre la descarga cuando termine y pulsa Actualizar. Tu sesión se mantiene.';

  @override
  String get updateDownload => 'Descargar';

  @override
  String get updateReload => 'Recargar';

  @override
  String get updateLater => 'Más tarde';

  @override
  String updateOpenFailed(String url) {
    return 'No se pudo abrir la descarga. Ve a $url en tu navegador.';
  }
}
