// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Oksigenia SOS';

  @override
  String get sosButton => 'SOS';

  @override
  String get statusReady => 'Protegido';

  @override
  String get statusConnecting => 'Conectando satélites...';

  @override
  String get statusLocationFixed => 'Ubicación fijada';

  @override
  String get statusSent => 'Alerta enviada con éxito.';

  @override
  String get alarmSendingNow => 'Enviando alerta…';

  @override
  String get alarmSendFailed => 'SOS no enviado';

  @override
  String get btnRetry => 'Reintentar';

  @override
  String get statusSendFailed => '⚠️ SOS no enviado';

  @override
  String get statusSendFailedBody =>
      'No se pudo enviar ningún SMS. Comprueba cobertura y contactos, y reintenta.';

  @override
  String get statusSendRetrying =>
      'Aún no les ha llegado a todos los contactos (¿sin cobertura?). Se reintenta solo.';

  @override
  String pauseNotifResumesIn(String time) {
    return 'Se reanuda en $time';
  }

  @override
  String get smsLiveTrackingHeader => '📍 SEGUIMIENTO EN VIVO — Oksigenia SOS';

  @override
  String get smsLiveCheckinHeader => '✅ ESTOY BIEN — Oksigenia SOS';

  @override
  String sentPartialTitle(String sent, String total) {
    return 'Alerta enviada a $sent de $total contactos';
  }

  @override
  String get sentBeaconInfo =>
      'Si te mueves más de 300 m, se envía tu nueva ubicación a tus contactos.';

  @override
  String get sentStopExplain =>
      'El botón de abajo detiene los avisos de ubicación y los reintentos pendientes. Púlsalo solo cuando estés a salvo.';

  @override
  String get btnSafeStop => 'Estoy a salvo: avisar y parar';

  @override
  String statusError(Object error) {
    return 'Error: $error';
  }

  @override
  String get menuWeb => 'Sitio Web';

  @override
  String get menuSupport => 'Soporte Técnico';

  @override
  String get menuLanguages => 'Idioma';

  @override
  String get menuSettings => 'Ajustes';

  @override
  String get menuPrivacy => 'Privacidad y Legal';

  @override
  String get menuDonate => 'Donar';

  @override
  String get menuX => '𝕏 (Twitter)';

  @override
  String get menuInsta => 'Instagram';

  @override
  String get motto => 'Respira > Inspira > Crece;';

  @override
  String panicMessage(Object link) {
    return '🆘 *ALERTA OKSIGENIA* 🆘\n\nNecesito ayuda urgente.\n📍 Ubicación: $link';
  }

  @override
  String get settingsTitle => 'Configuración SOS';

  @override
  String get settingsLabel => 'Contacto Emergencia';

  @override
  String get settingsHint => 'Ej: +34 600 123 456';

  @override
  String get settingsSave => 'Guardar';

  @override
  String get settingsSavedMsg => 'Contacto guardado correctamente';

  @override
  String get errorNoContact => '⚠️ ¡Configura un contacto primero!';

  @override
  String get autoModeLabel => 'Detectar Caídas';

  @override
  String get autoModeDescription => 'Monitoriza impactos severos.';

  @override
  String get inactivityModeLabel => 'Monitor de Inactividad';

  @override
  String get inactivityModeDescription => 'Alerta si no se detecta movimiento.';

  @override
  String get alertFallDetected => '¡Impacto detectado!';

  @override
  String get alertFallBody => 'Caída severa detectada. ¿Estás bien?';

  @override
  String get alertInactivityDetected => '¡Inactividad detectada!';

  @override
  String get alertInactivityBody => 'Sin movimiento detectado. ¿Estás bien?';

  @override
  String get btnImOkay => 'Estoy bien';

  @override
  String get disclaimerTitle => '⚠️ Aviso legal y privacidad';

  @override
  String get disclaimerText =>
      'Oksigenia SOS es una herramienta de apoyo, no un sustituto de los servicios de emergencia profesionales. Su funcionamiento depende de factores externos: batería, señal GPS y cobertura móvil.\n\nAl activar esta aplicación, usted acepta que el software se proporciona \'tal cual\' y libera a los desarrolladores de responsabilidad legal por fallos técnicos. Usted es responsable de su propia seguridad.\n\nCostes de SMS: Todos los costes de mensajería son responsabilidad del usuario según las tarifas de su operador móvil. Oksigenia no cubre ni cobra por estos mensajes.';

  @override
  String get btnAccept => 'Acepto el riesgo';

  @override
  String get btnDecline => 'Salir';

  @override
  String get privacyTitle => 'Términos y Privacidad';

  @override
  String get privacyPolicyContent =>
      'Política de privacidad y términos\n\n1. Sin recolección de datos\nOksigenia SOS funciona localmente. No subimos datos a la nube ni vendemos tu información.\n\n2. Permisos\n- Ubicación: Para coordenadas en caso de alerta.\n- SMS: Exclusivamente para enviar el mensaje de socorro.\n\n3. Limitación de responsabilidad\nApp entregada \'tal cual\'. No nos hacemos responsables por fallos de cobertura o hardware.';

  @override
  String get advSettingsTitle => 'Funciones Avanzadas';

  @override
  String get advSettingsSubtitle => 'Multi-contacto, Rastreo GPS...';

  @override
  String get dialogCommunityTitle => '💎 Comunidad Oksigenia';

  @override
  String get dialogCommunityBody =>
      'Esta es la versión Community (Gratis).\n\nTodas las funciones están desbloqueadas gracias al código abierto.';

  @override
  String get dialogStoreTitle => '🔒 Oksigenia Pro';

  @override
  String get dialogStoreBody =>
      'Suscríbete a PRO para desbloquear múltiples contactos y rastreo en tiempo real.';

  @override
  String get btnDonate => 'Invítame a un café ☕';

  @override
  String get btnSubscribe => 'Suscribirse';

  @override
  String get btnClose => 'Cerrar';

  @override
  String get permSmsTitle => '¡Peligro! Permiso SMS bloqueado';

  @override
  String get permSmsBody =>
      'La app no podrá enviar alertas aunque tengas contactos.';

  @override
  String get permSmsButton => 'Activar SMS en Ajustes';

  @override
  String get restrictedSettingsTitle => 'Ajustes Restringidos';

  @override
  String get restrictedSettingsBody =>
      'Android ha restringido este permiso porque la aplicación se instaló manualmente (side-loaded).';

  @override
  String get contactsTitle => 'Contactos de Emergencia';

  @override
  String get contactsSubtitle => 'El primero recibirá el seguimiento GPS.';

  @override
  String get contactsAddHint => 'Nuevo número';

  @override
  String get contactsEmpty => '⚠️ Sin contactos. La alerta no saldrá.';

  @override
  String get messageTitle => 'Mensaje Personalizado';

  @override
  String get messageSubtitle => 'Se enviará antes de las coordenadas.';

  @override
  String get messageHint => 'Ej: Soy diabético. Ruta Norte...';

  @override
  String get trackingTitle => 'Seguimiento GPS';

  @override
  String get trackingSubtitle => 'Envía posición al Principal cada X tiempo.';

  @override
  String get trackOff => '❌ Desactivado';

  @override
  String get track30 => '⏱️ Cada 30 min';

  @override
  String get track60 => '⏱️ Cada 1 hora';

  @override
  String get track120 => '⏱️ Cada 2 horas';

  @override
  String get inactivityTimeTitle => 'Tiempo para Alerta';

  @override
  String get inactivityTimeSubtitle =>
      '¿Cuánto tiempo sin moverte antes de avisar?';

  @override
  String get ina30s => '🧪 30 seg (modo test)';

  @override
  String get ina1h => '⏱️ 1 hora (Recomendado)';

  @override
  String get ina2h => '⏱️ 2 horas (Pausa larga)';

  @override
  String get ina30m => '⏱️ 30 min';

  @override
  String get ina45m => '⏱️ 45 min';

  @override
  String get inactivityShortWarning =>
      'Con un tiempo corto, la alarma puede saltar en un descanso o con el móvil quieto en la mochila. Suena 30 s antes de avisar a tus contactos, y en ese rato puedes pararla.';

  @override
  String get testModeWarning => 'Modo prueba: la alarma salta en 30 s.';

  @override
  String get toastHoldToSOS => 'Mantén pulsado para SOS';

  @override
  String get donateDialogTitle => '💎 Apoya el Proyecto';

  @override
  String get donateDialogBody =>
      'Esta app es software libre y gratuito. Si te da seguridad, invítanos a un café.';

  @override
  String get donateBtn => 'Donar con PayPal';

  @override
  String get donateClose => 'Cerrar';

  @override
  String get alertSendingIn => 'Aviso a tus contactos en';

  @override
  String get alertCancel => 'Cancelar';

  @override
  String get warningKeepAlive =>
      'Deja la app abierta en segundo plano. Si la quitas de las apps recientes deslizándola, la protección puede detenerse.';

  @override
  String get aboutTitle => 'Acerca de';

  @override
  String get menuShareLog => 'Compartir registro';

  @override
  String get menuShareLogSubtitle =>
      'Para avisar de un fallo. Sin números de teléfono y con la posición redondeada a unos 100 m.';

  @override
  String get shareLogEmpty => 'Todavía no hay registro.';

  @override
  String get shadowModeTitle => 'Modo registro (beta)';

  @override
  String get shadowModeBody =>
      'Anota los golpes de más de 4 G y cómo terminan, con los datos del sensor, para ajustar la detección de caídas, también en Equitación, que aún no la tiene. Y cada 2 s, si el móvil se mueve y a qué velocidad vas, para ajustar la inactividad. En Parapente anota el vuelo: despegue, aterrizaje y si habría preguntado (activa el Monitor de Inactividad). No suena nunca ni cambia la alarma. Usa el GPS, gasta algo más de batería y hasta 25 MB. Se envía con «Compartir registro».';

  @override
  String get homeAlertDndSilent =>
      '«No molestar» lo silencia todo: la alarma no sonará. Toca para cambiarlo.';

  @override
  String get dndDialogTitle => 'La alarma no puede sonar';

  @override
  String get dndDialogBody =>
      '«No molestar» está en silencio total (o en un modo que no deja pasar las alarmas). Así Android calla cualquier alarma, la vibración y la pantalla. El SMS de SOS sale igual al acabar la cuenta atrás, y la linterna parpadea durante la alarma. Deja pasar las alarmas en los ajustes de «No molestar».';

  @override
  String get dndOpenSettings => 'Ajustes de «No molestar»';

  @override
  String get dndAllowAccess => 'Dejar que la alarma lo salte';

  @override
  String get dndAccessExplain =>
      'En esta versión de Android la app puede saltarse «No molestar» mientras suena su alarma, si le das acceso a «No molestar».';

  @override
  String get backstopTitle => 'Oksigenia SOS dejó de vigilar';

  @override
  String get backstopBody =>
      'Android cerró la app. Ábrela para volver a estar protegido.';

  @override
  String get keepAliveTitle => 'Que Android no la cierre';

  @override
  String get keepAliveIntro =>
      'Algunos móviles cierran las apps en segundo plano aunque tengan la batería sin restricciones, y la vigilancia se para sin avisar.';

  @override
  String get keepAliveSamsung =>
      'Samsung: Ajustes › Batería › Límites de uso en segundo plano › «Apps que nunca se suspenden», y añade Oksigenia SOS. En la batería de la app, «Sin restricciones».';

  @override
  String get keepAliveXiaomi =>
      'Xiaomi, Redmi y POCO: activa su «Inicio automático», pon su ahorro de batería en «Sin restricciones» y fíjala con el candado en Recientes.';

  @override
  String get keepAliveHuawei =>
      'Huawei y Honor: en «Inicio de apps», gestiónala a mano con los tres interruptores encendidos, y fíjala con el candado en Recientes.';

  @override
  String get keepAliveOppo =>
      'Oppo, Realme y OnePlus: permite el inicio automático y la actividad en segundo plano, y no optimices su batería. Compruébalo tras cada actualización.';

  @override
  String get keepAliveOther =>
      'En la batería de la app, «Sin restricciones». Si usas el ahorro extremo, añádela a las apps esenciales.';

  @override
  String get keepAliveOpenSettings => 'Abrir los ajustes';

  @override
  String get keepAliveUnusedOff =>
      'Android puede pausarla y quitarle los permisos si pasas meses sin abrirla.';

  @override
  String get keepAliveUnusedOk => 'Android no la pausará aunque no la abras.';

  @override
  String get keepAliveUnusedFix => 'Evitarlo';

  @override
  String get homeAlertUnusedPause =>
      'Android puede pausar Oksigenia si pasas meses sin abrirla. Toca para evitarlo.';

  @override
  String get indicatorSensor => 'Sensor';

  @override
  String get indicatorNoSensor => 'Sin sensor';

  @override
  String get gpsSearching => 'Buscando…';

  @override
  String get gpsNoPermission => 'Sin permiso';

  @override
  String smsCauseFall(String time) {
    return 'Posible caída a las $time, alarma no cancelada.';
  }

  @override
  String smsCauseInactivity(String time) {
    return 'Sin moverme desde las $time, alarma no cancelada.';
  }

  @override
  String smsCauseManual(String time) {
    return 'He pulsado SOS a las $time.';
  }

  @override
  String smsOldFix(String time) {
    return 'Posición de las $time, no actual:';
  }

  @override
  String get smsNoFix =>
      'Sin posición GPS todavía: llegará en cuanto la tenga.';

  @override
  String get smsWhatToDo =>
      'Llámame. Si no contesto, llama a emergencias y da estas coordenadas.';

  @override
  String get smsWhatToDoNoFix =>
      'Llámame. Si no contesto, llama a emergencias.';

  @override
  String get smsTestHeader =>
      'PRUEBA de Oksigenia SOS, NO es una emergencia: no llames a nadie. Una alerta real se ve así:';

  @override
  String smsBatteryLow(String pct) {
    return 'OKSIGENIA: batería al $pct%, mi móvil se apagará pronto y dejará de vigilarme. No es un SOS.';
  }

  @override
  String smsLastPosition(String time) {
    return 'Última posición $time:';
  }

  @override
  String get smsNoPosition => 'Sin posición GPS.';

  @override
  String get sentYourPosition => 'Tu posición';

  @override
  String sentPositionFrom(String time) {
    return 'Tu posición a las $time';
  }

  @override
  String get sentCoordinatesCopied => 'Coordenadas copiadas';

  @override
  String sentCallNumber(String number) {
    return 'Llamar al $number';
  }

  @override
  String get welcomeDialogTitle => 'Avisar a tu contacto';

  @override
  String welcomeDialogBody(String number) {
    return '¿Le envío a $number un SMS que le explica qué le llegará si salta una alarma y qué hacer?';
  }

  @override
  String get welcomeSend => 'Enviar';

  @override
  String get welcomeLater => 'Ahora no';

  @override
  String get welcomeSent => 'Aviso enviado';

  @override
  String get welcomeFailed => 'No se pudo enviar el aviso';

  @override
  String get smsWelcome =>
      'Oksigenia SOS: te he puesto como contacto de emergencia. Si me caigo y no me muevo, o pulso SOS, te llegará un SMS que empieza por SOS OKSIGENIA con mi posición. Entonces llámame; si no contesto, llama a emergencias y da las coordenadas. No hace falta que contestes.';

  @override
  String get bandProtected => 'Protegido';

  @override
  String get bandPaused => 'En pausa';

  @override
  String get bandUnprotected => 'Sin protección';

  @override
  String bandResumesAt(String time) {
    return 'Vuelve sola a las $time';
  }

  @override
  String get bandTurnOn => 'Enciende Caídas o Inactividad';

  @override
  String get modeFalls => 'Caídas';

  @override
  String modeInactivity(String time) {
    return 'Inactividad de $time';
  }

  @override
  String modeFallsAndInactivity(String time) {
    return 'Caídas e inactividad de $time';
  }

  @override
  String toggleFallsSub(String profile, String g) {
    return '$profile, golpe de $g G';
  }

  @override
  String toggleInactivitySub(String time) {
    return 'Sin moverte $time';
  }

  @override
  String get warnNoContactTitle => 'Nadie recibirá el SOS';

  @override
  String get warnNoContactWhy => 'No hay ningún contacto';

  @override
  String get warnDndTitle => 'La alarma no sonará';

  @override
  String get warnDndWhy => '«No molestar» lo silencia todo';

  @override
  String warnBatteryTitle(String pct) {
    return 'Batería al $pct %';
  }

  @override
  String get warnBatteryWhy => 'A tus contactos les llega un aviso al 8 %';

  @override
  String get verbAdd => 'Añadir';

  @override
  String get verbFix => 'Arreglar';

  @override
  String get verbStop => 'Parar';

  @override
  String get sosHoldHint => 'Mantén pulsado 3 s para pedir ayuda';

  @override
  String get holdHint => 'Mantén pulsado';

  @override
  String get sentTitle => 'SOS enviado';

  @override
  String sentReachedOf(String sent, String total) {
    return 'A $sent de $total contactos.';
  }

  @override
  String get sentRetryingRest => 'Al resto lo sigo intentando.';

  @override
  String get sentStatusSent => 'Enviado';

  @override
  String sentStatusRetrying(String time) {
    return 'Sin cobertura, reintento en $time';
  }

  @override
  String get sentStatusNotSent => 'Sin enviar';

  @override
  String get sentCopy => 'Copiar';

  @override
  String get sentAltitude => 'altitud';

  @override
  String get sentAccuracy => 'precisión';

  @override
  String get tileBattery => 'Batería';

  @override
  String get alarmQuestion => '¿Estás bien?';

  @override
  String get alarmWhatFall => 'Un golpe fuerte y luego quieto.';

  @override
  String alarmWhatInactivity(String time) {
    return 'No te has movido en $time.';
  }

  @override
  String get alarmWhatManual => 'Has pedido ayuda.';

  @override
  String get alarmIfNoAnswer => 'Si no respondes, aviso a tus contactos en';

  @override
  String get alarmHelpNow => 'Pedir ayuda ya';

  @override
  String get alarmImOk => 'Estoy bien';

  @override
  String get alarmSoundsUntil => 'Suena y vibra hasta que respondas';

  @override
  String get sentToYourContact => 'A tu contacto.';

  @override
  String sentToAllContacts(String total) {
    return 'A tus $total contactos.';
  }

  @override
  String smsAllClear(String time) {
    return 'OKSIGENIA: estoy bien. El SOS de las $time ha terminado, no hace falta ayuda. No llegarán más avisos.';
  }

  @override
  String get verbImSafe => 'Estoy a salvo';

  @override
  String get safeDialogTitle => '¿Estás a salvo?';

  @override
  String get safeDialogBody =>
      'Aviso a tus contactos de que estás bien y paro los avisos de posición.';

  @override
  String get safeDialogConfirm => 'Avisar y parar';

  @override
  String get landingQuestion => '¿Has aterrizado bien?';

  @override
  String get landingWhat => 'Has aterrizado y no te has puesto a andar.';

  @override
  String get landingWalkHint => 'Si echas a andar, entiendo que estás bien.';

  @override
  String get alertLandingBody => 'Sin respuesta tras aterrizar.';

  @override
  String smsCauseLanding(String time) {
    return 'Sin respuesta tras aterrizar a las $time.';
  }

  @override
  String get settingsLandingTitle => 'Preguntar al aterrizar (en pruebas)';

  @override
  String get settingsLandingBody =>
      'Tras un vuelo, si te quedas quieto o no echas a andar, pregunta si estás bien. Si no respondes, avisa a tus contactos. Necesita el monitor de inactividad encendido.';

  @override
  String get settingsLandingWindow => 'Tiempo para responder';

  @override
  String notifAnswerWithin(String time) {
    return 'Responde en $time o aviso a tus contactos.';
  }

  @override
  String get aboutVersion => 'Versión';

  @override
  String get aboutDisclaimer => 'Aviso Legal';

  @override
  String get aboutPrivacy => 'Política de Privacidad';

  @override
  String get aboutSourceCode => 'Código Fuente (GitHub)';

  @override
  String get aboutLicenses => 'Licencias de Software';

  @override
  String get aboutDevelopedBy => 'Desarrollado con ❤️ por Oksigenia';

  @override
  String get dialogClose => 'Cerrar';

  @override
  String get permSmsText =>
      'Faltan permisos de SMS. La app no podrá enviar alertas.';

  @override
  String get phoneLabel => 'Teléfono (ej: +34...)';

  @override
  String get btnAdd => 'Añadir';

  @override
  String get noContacts => 'No hay contactos configurados.';

  @override
  String get inactivityTitle => 'Tiempo de Inactividad';

  @override
  String get invalidNumberWarning => 'Número inválido o muy corto';

  @override
  String get contactMain =>
      'Contacto principal — también recibe el Seguimiento en Vivo';

  @override
  String get inactivitySubtitle =>
      'Tiempo sin movimiento antes de pedir ayuda.';

  @override
  String get dialogPermissionTitle => 'Cómo activar el permiso';

  @override
  String get dialogPermissionStep1 => '1. Toca \'Ir a ajustes\' abajo.';

  @override
  String get dialogPermissionStep2 =>
      '2. En la nueva pantalla, toca los 3 puntos (⠇) arriba a la derecha.';

  @override
  String get dialogPermissionStep3 =>
      '3. Selecciona \'Permitir ajustes restringidos\' (si aparece).';

  @override
  String get dialogPermissionStep4 => '4. Vuelve a esta app.';

  @override
  String get btnGoToSettings => 'Ir a ajustes';

  @override
  String get timerLabel => 'Temporizador';

  @override
  String get timerSeconds => 'seg';

  @override
  String get permSmsOk => 'Permiso SMS activo';

  @override
  String get permSensorsOk => 'Sensores activos';

  @override
  String get permNotifOk => 'Notificaciones activas';

  @override
  String get permSmsMissing => 'Falta permiso SMS';

  @override
  String get permSensorsMissing => 'Faltan sensores';

  @override
  String get permNotifMissing => 'Faltan notificaciones';

  @override
  String get permOverlayMissing => 'Falta permiso superposición';

  @override
  String get permDialogTitle => 'Permiso Requerido';

  @override
  String get permSmsHelpTitle => 'Ayuda SMS';

  @override
  String get permGoSettings => 'Ir a Ajustes';

  @override
  String get gpsHelpTitle => 'Sobre el GPS';

  @override
  String get gpsHelpBody =>
      'La precisión depende del chip físico de tu móvil y de tener visión directa del cielo.\n\nEn interiores, garajes o túneles, la señal de los satélites no entra y la ubicación puede ser aproximada o nula.\n\nOksigenia siempre intentará triangular la mejor posición posible.';

  @override
  String get holdToCancel => 'Mantén pulsado para cancelar';

  @override
  String get statusMonitorStopped => 'Monitor detenido.';

  @override
  String get statusScreenSleep => 'Apagando pantalla...';

  @override
  String get btnRestartSystem => 'Reiniciar sistema';

  @override
  String get smsDyingGasp => 'BATERIA <5%. Me apago. Loc:';

  @override
  String get smsHelpMessage => '¡AYUDA! Necesito asistencia.';

  @override
  String get smsBeaconHeader =>
      'OKSIGENIA SOS - seguimiento (NO es alarma nueva):';

  @override
  String get batteryDialogTitle => 'Restricción de Batería';

  @override
  String get btnDisableBatterySaver => 'Desactivar ahorro';

  @override
  String get batteryDialogBody =>
      'El sistema está restringiendo la batería de esta app. Para que SOS funcione en segundo plano, debes seleccionar \'Sin Restricciones\' o \'No Optimizar\'.';

  @override
  String get permBgLocationTitle => 'GPS en segundo plano';

  @override
  String get bgLocationDialogBody =>
      'Cuando la alarma salta, el móvil suele estar en el bolsillo con la pantalla apagada. Para que el SOS salga con tu posición exacta en ese momento, Android necesita la ubicación en modo «Permitir siempre».\n\nTu ubicación nunca sale del teléfono: ni internet, ni nube, ni rastreadores — sólo viaja dentro del SMS de SOS a tus propios contactos.\n\nEn la siguiente pantalla, elige «Permitir siempre».';

  @override
  String get whyPermsBgLocation =>
      'Obtiene tu posición GPS con la pantalla apagada o la app en segundo plano — justo cuando salta un SOS. La ubicación sólo se envía dentro del SMS de SOS a tus contactos; nunca sale del teléfono por otra vía.';

  @override
  String get btnEnableBgLocation => 'Permitir siempre';

  @override
  String get permLocMissing => 'Falta Permiso de Ubicación';

  @override
  String get slideStopSystem => 'Mantén pulsado para parar todo';

  @override
  String get onboardingTitle => 'Configura tu sistema de seguridad';

  @override
  String get onboardingSubtitle =>
      'Estos permisos son esenciales para que Oksigenia SOS pueda protegerte en el campo.';

  @override
  String get onboardingGrant => 'Conceder';

  @override
  String get onboardingGranted => 'Concedido ✓';

  @override
  String get onboardingNext => 'Continuar';

  @override
  String get onboardingFinish => 'Listo — abrir la app';

  @override
  String get onboardingMandatory => 'Necesario para activar la monitorización';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get fullScreenIntentTitle => 'Alarma en Pantalla Bloqueada';

  @override
  String get fullScreenIntentBody =>
      'Permite que la alarma aparezca sobre la pantalla bloqueada. Sin esto, la alarma suena pero la pantalla no se enciende. En Android 14+: Ajustes → Apps → Oksigenia SOS → Notificaciones en pantalla completa.';

  @override
  String get btnEnableFullScreenIntent => 'Activar';

  @override
  String get pauseMonitoringSheet =>
      'Pausar toda la monitorización durante… (se reanuda sola)';

  @override
  String get pauseTitle => 'Monitorización pausada';

  @override
  String get pauseResumeNow => 'Reanudar ahora';

  @override
  String get pauseResumedMsg => 'Monitorización reanudada';

  @override
  String get pauseHoldHint => 'Mantén para pausar';

  @override
  String get pauseSec5 => '5 segundos';

  @override
  String get liveTrackingTitle => 'Seguimiento en Vivo';

  @override
  String get liveTrackingSubtitle =>
      'Envía tu posición GPS por SMS a intervalos regulares.';

  @override
  String get liveTrackingInterval => 'Intervalo de envío';

  @override
  String get liveTrackingShutdownReminder => 'Recordatorio de apagado';

  @override
  String get liveTrackingNoReminder => '❌ Sin recordatorio';

  @override
  String get liveTrackingReminder2h => '⏰ A las 2 horas';

  @override
  String get liveTrackingReminder3h => '⏰ A las 3 horas';

  @override
  String get liveTrackingReminder4h => '⏰ A las 4 horas';

  @override
  String get liveTrackingReminder5h => '⏰ A las 5 horas';

  @override
  String get liveTrackingLegalTitle => '⚠️ Costes de SMS';

  @override
  String get liveTrackingLegalBody =>
      'El Seguimiento Vivo envía un SMS por intervalo a tu contacto principal. Se aplican las tarifas de tu operador. Eres el único responsable de los costes de mensajería.';

  @override
  String get liveTrackingActivate => 'Activar seguimiento';

  @override
  String get liveTrackingDeactivate => 'Desactivar';

  @override
  String liveTrackingNextUpdate(Object time) {
    return 'Próximo envío en $time';
  }

  @override
  String get liveTrackingCardTitle => 'Seguimiento en Vivo Activo';

  @override
  String get liveTrackingPausedSOS => 'Pausado — SOS activo';

  @override
  String get liveTrackingTest1m => '🧪 1 min (test)';

  @override
  String get liveTrackingTest2m => '🧪 2 min (test)';

  @override
  String liveTrackingTestWarning(Object time) {
    return 'Modo test: Live Tracking enviará cada $time.';
  }

  @override
  String get selectLanguage => 'Seleccionar idioma';

  @override
  String get whyPermsTitle => '¿Por qué estos permisos?';

  @override
  String get whyPermsSms =>
      'Envía alertas de emergencia por SMS a tus contactos. Funciona sin internet.';

  @override
  String get whyPermsLocation =>
      'Incluye coordenadas GPS en la alerta para que los rescatistas sepan exactamente dónde estás.';

  @override
  String get whyPermsNotifications =>
      'Muestra el estado de monitorización y permite cancelar una falsa alarma desde la pantalla de bloqueo.';

  @override
  String get whyPermsActivity =>
      'Detecta patrones de movimiento para evitar falsas alarmas al caminar o correr.';

  @override
  String get whyPermsSensors =>
      'Lee el acelerómetro para detectar la fuerza G de una caída.';

  @override
  String get whyPermsBattery =>
      'Evita que Android cierre la app mientras monitoriza en segundo plano.';

  @override
  String get whyPermsFullScreen =>
      'Muestra la alarma sobre la pantalla de bloqueo para que puedas responder sin desbloquear.';

  @override
  String get sentinelGreen => 'Sistema activo';

  @override
  String get sentinelYellow => 'Impacto detectado. Analizando…';

  @override
  String get sentinelOrange => '¡Alerta inminente!';

  @override
  String get sentinelRed => 'Alarma activa';

  @override
  String get activityProfileTitle => 'Perfil de actividad';

  @override
  String get activityProfileSubtitle =>
      'Elige la actividad más parecida a la tuya: decide qué golpe cuenta como caída y cuánto se espera antes de la alarma.';

  @override
  String get profileTrekking => 'Trekking / Senderismo';

  @override
  String get profileTrekkingDesc =>
      'Por defecto. Caminar al aire libre con el móvil en bolsillo o mochila. Sensibilidad equilibrada.';

  @override
  String get profileRunning => 'Running (asfalto)';

  @override
  String get profileRunningDesc =>
      'Correr en asfalto o pavimento duro. Umbral de impacto más alto (10G) y detector de cadencia adaptativo — gestiona el régimen sostenido de fuerza horizontal del running que rompe el detector de cadencia estándar.';

  @override
  String get profileTrailMtb => 'Trail / MTB';

  @override
  String get profileTrailMtbDesc =>
      'Umbral de impacto más alto y cadencia más permisiva — la vibración constante en terreno irregular generaría falsas alarmas con la configuración estándar.';

  @override
  String get profileMountaineering => 'Alpinismo';

  @override
  String get profileMountaineeringDesc =>
      'Misma base que trekking con ventana de observación ampliada a 90 segundos, para recuperaciones lentas en terreno técnico.';

  @override
  String get profileParagliding => 'Parapente';

  @override
  String get profileParaglidingDesc =>
      'La detección automática de caídas está desactivada — el acelerómetro no puede distinguir maniobras de vuelo de una caída real. SOS manual y monitor de inactividad siguen activos.';

  @override
  String get profileKayak => 'Kayak / Deportes acuáticos';

  @override
  String get profileKayakDesc =>
      'La detección automática de caídas está desactivada — el agua amortigua los impactos y el movimiento de flotación no es informativo. Usa el monitor de inactividad y el SOS manual.';

  @override
  String get profileEquitation => 'Equitación';

  @override
  String get profileEquitationDesc =>
      'La detección automática de caídas está desactivada — el ritmo del caballo (trote, galope) interfiere con el detector de marcha humana. El monitor de inactividad y el SOS manual te protegen durante la ruta.';

  @override
  String get profileProfessional => 'Profesional / Rescate';

  @override
  String get profileProfessionalDesc =>
      'Ventana de observación ampliada a 120 segundos para uso operativo avanzado donde la recuperación tras una caída puede superar los tiempos estándar.';

  @override
  String get homeAlertSensorPermDenied => 'Permiso de sensores denegado';

  @override
  String get homeConfirmTitleImpact => 'Detección de impactos';

  @override
  String get homeConfirmTitleObservation => 'Observación';

  @override
  String get homeConfirmTitleGps => 'Intervalo GPS';

  @override
  String homeConfirmValueOn(int threshold) {
    return 'Activado, $threshold G';
  }

  @override
  String get homeConfirmValueOff => 'Desactivado';

  @override
  String get homeProfileNoFallWarning =>
      'Este perfil no detecta caídas. Activa el Monitor de Inactividad; el botón SOS funciona siempre.';

  @override
  String get homeActionApply => 'Aplicar';

  @override
  String get smsBeaconDistance => 'desde el punto del SOS.';

  @override
  String get homeBeaconBanner =>
      'Enviando tu ubicación al contacto tras el SOS — toca para detener';

  @override
  String get beaconStopped => 'Avisos de movimiento detenidos';

  @override
  String get smsLimitBanner =>
      'Límite de SMS demasiado bajo: tu SOS podría no salir';

  @override
  String get smsLimitTitle => 'El límite de SMS de Android es demasiado bajo';

  @override
  String smsLimitBody(int limit, int needed, int parts) {
    return 'Este móvil pide confirmación cuando una app envía más de $limit SMS en poco tiempo. Tu SOS necesita $needed ($parts por contacto): si nadie lo confirma, parte no se enviará.\n\nSube el límite al menos a $needed (en LineageOS: Trust → Límite de mensajes SMS) y reinicia el móvil para asegurarte: en algunos móviles el cambio solo se aplica tras reiniciar. O usa menos contactos o un mensaje personalizado más corto.';
  }

  @override
  String smsLimitBodyAlways(int needed) {
    return 'Este móvil pide confirmación antes de que cualquier app envíe un SMS («Confirmar siempre»): si nadie lo confirma, tu SOS no se enviará.\n\nElige un límite de al menos $needed (en LineageOS: Trust → Límite de mensajes SMS) y reinicia el móvil para asegurarte: en algunos móviles el cambio solo se aplica tras reiniciar.';
  }

  @override
  String get homeAlertProfileNoImpact =>
      'Sin protección — este perfil no detecta caídas. Activa el Monitor de Inactividad.';

  @override
  String get homeFallUnavailable => 'No disponible con este perfil';

  @override
  String homeAlertPaused(String time) {
    return 'En pausa hasta las $time';
  }

  @override
  String get a11ySosHint =>
      'Mantén pulsado 3 segundos para avisar a tus contactos';

  @override
  String get a11ySosLongPress => 'enviar un SOS';

  @override
  String get a11ySosCountdown =>
      'SOS en 3 segundos. Toca dos veces para cancelar.';

  @override
  String get a11yStopLabel => 'Apagar Oksigenia SOS';

  @override
  String get a11yStopHint =>
      'Mantén pulsado 2 segundos. Detiene toda la vigilancia y cierra la app.';

  @override
  String get a11yStopLongPress => 'detener la vigilancia y cerrar la app';

  @override
  String get a11yStopCountdown =>
      'Se apaga en 2 segundos. Toca dos veces para cancelar.';

  @override
  String get a11yAlarmCancelHint =>
      'Mantén pulsado 2 segundos para cancelar la alerta';

  @override
  String get a11yAlarmCancelLongPress => 'cancelar la alerta';

  @override
  String get a11yAlarmCancelCountdown =>
      'La alerta se cancela en 2 segundos. Toca dos veces para mantenerla.';

  @override
  String get a11yMotionOk => 'Sensor de movimiento activo';

  @override
  String get a11yMotionOff => 'Sensor de movimiento sin permiso';

  @override
  String a11yBattery(int level) {
    return 'Batería $level %';
  }

  @override
  String a11yBatteryRestricted(int level) {
    return 'Batería $level %, restringida por Android';
  }

  @override
  String a11yGps(String meters) {
    return 'GPS con precisión de $meters m';
  }

  @override
  String get a11yGpsNone => 'GPS: aún sin posición';

  @override
  String get a11yAddContact => 'Añadir contacto';

  @override
  String a11yDeleteContact(String number) {
    return 'Borrar $number';
  }

  @override
  String get a11yStopTracking => 'Detener el seguimiento en vivo';

  @override
  String get contactCheckTitle => '¿Es correcto el prefijo del país?';

  @override
  String contactCheckBody(String number) {
    return 'Tu SOS se enviará al $number. Si el prefijo del país no es ese, escribe el número con + y su prefijo.';
  }

  @override
  String get contactCheckSave => 'Sí, guardar';

  @override
  String get contactCheckEdit => 'Corregir';

  @override
  String get onboardingPermLocation => 'GPS / Ubicación';

  @override
  String get onboardingPermNotifications => 'Notificaciones';

  @override
  String get onboardingPermActivity => 'Actividad física';

  @override
  String get onboardingPermSensors => 'Sensores de movimiento';

  @override
  String get onboardingSettingsLocation => 'Ubicación';

  @override
  String get onboardingSettingsSensors => 'Sensores';

  @override
  String onboardingSettingsPath(String permission) {
    return 'Ajustes → Apps → Oksigenia SOS → Permisos → $permission';
  }

  @override
  String get onboardingSmsStep1Done =>
      'Paso 1 hecho: Android ya ha mostrado su aviso de seguridad.';

  @override
  String get onboardingSmsStep2 => '2. Abre Ajustes (botón de abajo).';

  @override
  String get onboardingSmsStep3 =>
      '3. Toca ⋮ (arriba a la derecha) → «Permitir ajustes restringidos» → PIN.';

  @override
  String get onboardingSmsStep4 => '4. Permisos → SMS → Permitir.';

  @override
  String smsPlanStart(
      String start, String back, String deadline, String number) {
    return 'OKSIGENIA: salgo a las $start y vuelvo a las $back. Si a las $deadline no sabes de mí, llama al $number.';
  }

  @override
  String smsPlanRoute(String note) {
    return 'Ruta: $note';
  }

  @override
  String get smsPlanStartPoint => 'Salgo de aquí:';

  @override
  String get smsPlanNoFix => 'Sin posición GPS al salir.';

  @override
  String get smsPlanBack => 'OKSIGENIA: he vuelto, estoy bien.';

  @override
  String smsPlanLate(String back, String deadline, String number) {
    return 'OKSIGENIA: voy tarde, ahora vuelvo a las $back. Si a las $deadline no sabes de mí, llama al $number.';
  }

  @override
  String smsCauseOverdue(String time) {
    return 'No he vuelto: tenía que volver a las $time.';
  }

  @override
  String get alertOverdueBody => 'No has vuelto de tu plan de salida.';

  @override
  String alarmWhatOverdue(String time) {
    return 'No has vuelto: volvías a las $time';
  }

  @override
  String get planReminderTitle => '¿Has vuelto?';

  @override
  String planReminderBody(String time) {
    return 'Responde antes de las $time o aviso a tus contactos.';
  }

  @override
  String planCardBack(String time) {
    return 'Vuelvo a las $time';
  }

  @override
  String planCardIfNot(String time) {
    return 'Si no, aviso a tus contactos a las $time';
  }

  @override
  String get planBack => 'He vuelto';

  @override
  String get planLate30 => '+30 min';

  @override
  String get planRowTitle => 'Plan de salida';

  @override
  String get planRowSub => 'Tus contactos sabrán cuándo vuelves';

  @override
  String get planRowAction => 'Preparar';

  @override
  String planOverdueTitle(String time) {
    return '¿Has vuelto? Volvías a las $time';
  }

  @override
  String planAlertAt(String time, String left) {
    return 'Aviso a tus contactos a las $time, dentro de $left';
  }

  @override
  String get planSnoozedTitle => 'Estás bien, pero aún no has vuelto';

  @override
  String planSnoozedAsk(String time) {
    return 'Te vuelvo a preguntar a las $time';
  }

  @override
  String get planSentOne => 'Enviado a tu contacto';

  @override
  String planSentAll(String count) {
    return 'Enviado a tus $count contactos';
  }

  @override
  String planSentSome(String sent, String total) {
    return 'Enviado a $sent de $total. A los demás lo sigo intentando';
  }

  @override
  String get planSentNone =>
      'Tus contactos aún no lo tienen: lo sigo intentando';

  @override
  String get planLate => 'Voy tarde';

  @override
  String get planLateTitle => '¿Cuánto más tarde?';

  @override
  String planLateOption(String add, String time) {
    return '+$add, vuelvo a las $time';
  }

  @override
  String get planDetailCalm =>
      'El plan ya cuenta en tu móvil: si no vuelves, la alarma salta igual.';

  @override
  String get planEnded => 'Plan terminado. Les he dicho que estás bien';

  @override
  String get planEndedNoSignal =>
      'Plan terminado. Se lo digo en cuanto haya cobertura';

  @override
  String get planEndedNotSent =>
      'Plan terminado. Tus contactos no llegaron a recibirlo.';

  @override
  String get planStopTitle => 'Tienes un plan de salida en marcha';

  @override
  String get planStopBody =>
      'Si paras ahora, tus contactos no sabrán que has vuelto.';

  @override
  String get planStopBack => 'He vuelto: avisar y parar';

  @override
  String get planScreenTitle => 'Plan de salida';

  @override
  String get planBackAtLabel => 'Vuelvo a las';

  @override
  String planIn(String time) {
    return 'dentro de $time';
  }

  @override
  String get planDeadlineLabel => 'Si no he vuelto, aviso a las';

  @override
  String get planRouteLabel => 'Ruta (opcional)';

  @override
  String get planRouteHint => 'Teide por Montaña Blanca';

  @override
  String get planWhoLabel => 'A quién';

  @override
  String get planNoContacts => 'Primero añade un contacto de emergencia.';

  @override
  String get planNoneChosen => 'Elige al menos un contacto';

  @override
  String get planWhatTheyGet => 'Lo que reciben';

  @override
  String planSmsCount(int count) {
    return '$count SMS';
  }

  @override
  String get planSend => 'Enviar el plan';

  @override
  String get planSending => 'Enviando…';

  @override
  String get afterOkTitle => 'Vale, sigo vigilando';

  @override
  String get afterOkNobody => 'Tus contactos no han recibido nada.';

  @override
  String get afterOkHeading => 'Para que no vuelva a sonar en esta parada';

  @override
  String afterOkPause(String time) {
    return 'Pausar $time';
  }

  @override
  String afterOkPauseUntil(String time) {
    return 'Vuelve sola a las $time';
  }

  @override
  String afterOkLonger(String time) {
    return 'Pasar a $time';
  }

  @override
  String get afterOkLongerDetail => 'Desde ahora, hasta que lo cambies';

  @override
  String get afterOkKeep => 'Dejarlo como está';

  @override
  String afterOkKeepDetail(String time) {
    return 'Sigue en $time';
  }

  @override
  String get afterOkAutoClose => 'Si no eliges nada, se queda como está.';
}
