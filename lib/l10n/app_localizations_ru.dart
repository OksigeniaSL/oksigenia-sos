// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Oksigenia SOS';

  @override
  String get sosButton => 'SOS';

  @override
  String get statusReady => 'Под защитой';

  @override
  String get statusConnecting => 'Подключение к спутникам...';

  @override
  String get statusLocationFixed => 'Позиция зафиксирована';

  @override
  String get statusSent => 'Тревога отправлена успешно.';

  @override
  String get alarmSendingNow => 'Отправка сигнала…';

  @override
  String get alarmSendFailed => 'SOS не отправлен';

  @override
  String get btnRetry => 'Повторить';

  @override
  String get statusSendFailed => '⚠️ SOS не отправлен';

  @override
  String get statusSendFailedBody =>
      'Не удалось отправить ни одного SMS. Проверьте сигнал сети и контакты, затем повторите.';

  @override
  String get statusSendRetrying =>
      'Ещё не все контакты получили его (нет сети?). Повторная отправка автоматически.';

  @override
  String pauseNotifResumesIn(String time) {
    return 'Возобновится через $time';
  }

  @override
  String get smsLiveTrackingHeader => '📍 LIVE TRACKING — Oksigenia SOS';

  @override
  String get smsLiveCheckinHeader => '✅ Я В ПОРЯДКЕ — Oksigenia SOS';

  @override
  String sentPartialTitle(String sent, String total) {
    return 'Тревога отправлена $sent из $total контактов';
  }

  @override
  String get sentBeaconInfo =>
      'Если вы переместитесь более чем на 300 м, новое местоположение будет отправлено вашим контактам.';

  @override
  String get sentStopExplain =>
      'Кнопка ниже останавливает отправку местоположения и ожидающие повторные попытки. Нажимайте её, только когда будете в безопасности.';

  @override
  String get btnSafeStop => 'Я в безопасности: сообщить и остановить';

  @override
  String statusError(Object error) {
    return 'Ошибка: $error';
  }

  @override
  String get menuWeb => 'Официальный сайт';

  @override
  String get menuSupport => 'Техподдержка';

  @override
  String get menuLanguages => 'Язык';

  @override
  String get menuSettings => 'Настройки';

  @override
  String get menuPrivacy => 'Конфиденциальность';

  @override
  String get menuDonate => 'Поддержать';

  @override
  String get menuX => '𝕏 (Twitter)';

  @override
  String get menuInsta => 'Instagram';

  @override
  String get motto => 'Respira > Inspira > Crece;';

  @override
  String panicMessage(Object link) {
    return '🆘 *ТРЕВОГА OKSIGENIA* 🆘\n\nМне нужна срочная помощь.\n📍 Местоположение: $link\n\nRespira > Inspira > Crece;';
  }

  @override
  String get settingsTitle => 'Настройки SOS';

  @override
  String get settingsLabel => 'Аварийный телефон';

  @override
  String get settingsHint => 'Напр.: +7 900 123 4567';

  @override
  String get settingsSave => 'Сохранить';

  @override
  String get settingsSavedMsg => 'Контакт сохранён';

  @override
  String get errorNoContact => '⚠️ Сначала добавьте контакт!';

  @override
  String get autoModeLabel => 'Детектор падений';

  @override
  String get autoModeDescription => 'Отслеживает сильные удары.';

  @override
  String get inactivityModeLabel => 'Монитор бездействия';

  @override
  String get inactivityModeDescription => 'Тревога при отсутствии движения.';

  @override
  String get alertFallDetected => 'Обнаружен удар!';

  @override
  String get alertFallBody => 'Обнаружено серьёзное падение. Всё в порядке?';

  @override
  String get alertInactivityDetected => 'Обнаружено бездействие!';

  @override
  String get alertInactivityBody => 'Движение не обнаружено. Всё в порядке?';

  @override
  String get btnImOkay => 'Я в порядке';

  @override
  String get disclaimerTitle => '⚠️ Юридическое уведомление';

  @override
  String get disclaimerText =>
      'Oksigenia SOS — это вспомогательный инструмент, а не замена профессиональным аварийным службам. Работа зависит от внешних факторов: батареи, GPS-сигнала и покрытия мобильной сети.\n\nАктивируя приложение, вы принимаете, что ПО предоставляется «как есть», и освобождаете разработчиков от юридической ответственности за технические сбои. Вы сами отвечаете за свою безопасность.\n\nСтоимость SMS: все расходы на сообщения несёт пользователь по тарифам своего оператора. Oksigenia не покрывает и не взимает плату за эти сообщения.';

  @override
  String get btnAccept => 'Принимаю риск';

  @override
  String get btnDecline => 'Выйти';

  @override
  String get privacyTitle => 'Условия и конфиденциальность';

  @override
  String get privacyPolicyContent =>
      'Политика конфиденциальности\n\n1. Без сбора данных\nOksigenia SOS работает локально. Мы не загружаем данные в облако и не продаём вашу информацию.\n\n2. Разрешения\n- Местоположение: для координат при тревоге.\n- SMS: исключительно для отправки сообщения о бедствии.\n\n3. Ограничение ответственности\nПриложение предоставляется «как есть». Не несём ответственности за сбои покрытия или оборудования.';

  @override
  String get advSettingsTitle => 'Расширенные функции';

  @override
  String get advSettingsSubtitle => 'Несколько контактов, GPS-трекинг...';

  @override
  String get dialogCommunityTitle => '💎 Сообщество Oksigenia';

  @override
  String get dialogCommunityBody => 'Это версия Community (бесплатная).';

  @override
  String get dialogStoreTitle => '🔒 Oksigenia Pro';

  @override
  String get dialogStoreBody =>
      'Подпишитесь на PRO, чтобы открыть несколько контактов и трекинг в реальном времени.';

  @override
  String get btnDonate => 'Купите мне кофе ☕';

  @override
  String get btnSubscribe => 'Подписаться';

  @override
  String get btnClose => 'Закрыть';

  @override
  String get permSmsTitle => 'Опасно! Разрешение на SMS заблокировано';

  @override
  String get permSmsBody =>
      'Приложение не сможет отправлять тревоги даже с сохранёнными контактами.';

  @override
  String get permSmsButton => 'Включить SMS в настройках';

  @override
  String get restrictedSettingsTitle => 'Ограниченные настройки';

  @override
  String get restrictedSettingsBody =>
      'Android ограничил это разрешение, потому что приложение установлено вручную (sideload).';

  @override
  String get contactsTitle => 'Аварийные контакты';

  @override
  String get contactsSubtitle => 'Первый (главный) получит GPS-трекинг.';

  @override
  String get contactsAddHint => 'Добавить номер';

  @override
  String get contactsEmpty => '⚠️ Нет контактов. Тревога не уйдёт.';

  @override
  String get messageTitle => 'Своё сообщение';

  @override
  String get messageSubtitle => 'Отправляется перед координатами.';

  @override
  String get messageHint => 'Напр.: Диабет. Северный маршрут...';

  @override
  String get trackingTitle => 'GPS-трекинг';

  @override
  String get trackingSubtitle =>
      'Отправляет позицию главному контакту каждые X.';

  @override
  String get trackOff => '❌ Выключено';

  @override
  String get track30 => '⏱️ Каждые 30 мин';

  @override
  String get track60 => '⏱️ Каждый час';

  @override
  String get track120 => '⏱️ Каждые 2 часа';

  @override
  String get inactivityTimeTitle => 'Время до тревоги';

  @override
  String get inactivityTimeSubtitle =>
      'Сколько времени без движения до тревоги?';

  @override
  String get ina30s => '🧪 30 с (Тестовый режим)';

  @override
  String get ina1h => '⏱️ 1 час (Рекомендуется)';

  @override
  String get ina2h => '⏱️ 2 часа (Долгий перерыв)';

  @override
  String get testModeWarning => 'Тестовый режим: тревога сработает через 30 с.';

  @override
  String get toastHoldToSOS => 'Удерживайте кнопку SOS';

  @override
  String get donateDialogTitle => '💎 Поддержите проект';

  @override
  String get donateDialogBody =>
      'Это бесплатное и open-source ПО. Если оно помогает вам оставаться в безопасности, угостите нас кофе.';

  @override
  String get donateBtn => 'Поддержать через PayPal';

  @override
  String get donateClose => 'Закрыть';

  @override
  String get alertSendingIn => 'Сообщу вашим контактам через';

  @override
  String get alertCancel => 'Отмена';

  @override
  String get warningKeepAlive =>
      'Оставьте приложение открытым в фоне. Если вы смахнёте его из недавних приложений, защита может прекратиться.';

  @override
  String get aboutTitle => 'О приложении';

  @override
  String get menuShareLog => 'Поделиться журналом';

  @override
  String get menuShareLogSubtitle =>
      'Чтобы сообщить об ошибке. Номера телефонов скрыты, координаты округлены примерно до 100 м.';

  @override
  String get shareLogEmpty => 'Журнала пока нет.';

  @override
  String get shadowModeTitle => 'Режим записи (бета)';

  @override
  String get shadowModeBody =>
      'Записывает толчки сильнее 4 G и то, чем они заканчиваются, вместе с данными датчика, чтобы настроить обнаружение падений. Никогда не звучит и не меняет тревогу. Расходует чуть больше заряда и до 25 МБ. Отправляется через «Поделиться журналом». В Парапланеризме записывает полёт: взлёт, посадку и то, задал бы он вопрос (включите Монитор бездействия).';

  @override
  String get homeAlertDndSilent =>
      '«Не беспокоить» глушит всё: тревога не зазвучит. Нажмите, чтобы исправить.';

  @override
  String get dndDialogTitle => 'Тревога не может зазвучать';

  @override
  String get dndDialogBody =>
      '«Не беспокоить» включён в режиме полной тишины (или в режиме, который не пропускает будильники). Тогда Android глушит любую тревогу, вибрацию и экран. SMS SOS всё равно уйдёт после обратного отсчёта, а фонарик мигает во время тревоги. Разрешите будильники в настройках «Не беспокоить».';

  @override
  String get dndOpenSettings => 'Настройки «Не беспокоить»';

  @override
  String get dndAllowAccess => 'Пропускать тревогу';

  @override
  String get dndAccessExplain =>
      'В этой версии Android приложение может обходить «Не беспокоить», пока звучит его тревога, если дать ему доступ к «Не беспокоить».';

  @override
  String get backstopTitle => 'Oksigenia SOS перестала следить';

  @override
  String get backstopBody =>
      'Android закрыл приложение. Откройте его, чтобы снова быть под защитой.';

  @override
  String get keepAliveTitle => 'Не дать Android её закрыть';

  @override
  String get keepAliveIntro =>
      'Некоторые телефоны закрывают приложения в фоне даже без ограничений батареи, и защита прекращается без предупреждения.';

  @override
  String get keepAliveSamsung =>
      'Samsung: Настройки › Батарея › Ограничения фонового использования › «Приложения, которые никогда не переходят в спящий режим», добавьте Oksigenia SOS. В батарее приложения — «Без ограничений».';

  @override
  String get keepAliveXiaomi =>
      'Xiaomi, Redmi и POCO: включите «Автозапуск», поставьте экономию батареи приложения на «Нет ограничений» и закрепите его замком в недавних приложениях.';

  @override
  String get keepAliveHuawei =>
      'Huawei и Honor: в «Запуске приложений» управляйте им вручную, включив три переключателя, и закрепите его замком в недавних приложениях.';

  @override
  String get keepAliveOppo =>
      'Oppo, Realme и OnePlus: разрешите автозапуск и работу в фоне и не оптимизируйте его батарею. Проверяйте после каждого обновления.';

  @override
  String get keepAliveOther =>
      'В батарее приложения — «Без ограничений». Если пользуетесь экстремальной экономией, добавьте его в основные приложения.';

  @override
  String get keepAliveOpenSettings => 'Открыть настройки';

  @override
  String get keepAliveUnusedOff =>
      'Android может приостановить его и отозвать разрешения, если вы не открываете его месяцами.';

  @override
  String get keepAliveUnusedOk =>
      'Android не приостановит его, даже если вы его не открываете.';

  @override
  String get keepAliveUnusedFix => 'Предотвратить';

  @override
  String get homeAlertUnusedPause =>
      'Android может приостановить Oksigenia, если вы не открываете её месяцами. Нажмите, чтобы предотвратить.';

  @override
  String homeStatusProtected(String modes) {
    return 'Под защитой · $modes';
  }

  @override
  String get indicatorSensor => 'Датчик';

  @override
  String get indicatorNoSensor => 'Нет датчика';

  @override
  String get gpsSearching => 'Поиск…';

  @override
  String get gpsNoPermission => 'Нет разрешения';

  @override
  String smsCauseFall(String time) {
    return 'Возможное падение в $time, тревога не отменена.';
  }

  @override
  String smsCauseInactivity(String time) {
    return 'Без движения с $time, тревога не отменена.';
  }

  @override
  String smsCauseManual(String time) {
    return 'SOS нажат в $time.';
  }

  @override
  String smsOldFix(String time) {
    return 'Позиция на $time, не текущая:';
  }

  @override
  String get smsNoFix => 'Пока нет GPS-позиции: придёт, как только появится.';

  @override
  String get smsWhatToDo =>
      'Позвони мне. Если не отвечу, звони в экстренные службы и назови эти координаты.';

  @override
  String get smsWhatToDoNoFix =>
      'Позвони мне. Если не отвечу, звони в экстренные службы.';

  @override
  String get smsTestHeader =>
      'ТЕСТ Oksigenia SOS, это НЕ тревога: никому не звони. Настоящая тревога выглядит так:';

  @override
  String smsBatteryLow(String pct) {
    return 'OKSIGENIA: заряд $pct%, мой телефон скоро выключится и перестанет следить за мной. Это не SOS.';
  }

  @override
  String smsLastPosition(String time) {
    return 'Последняя позиция $time:';
  }

  @override
  String get smsNoPosition => 'Нет GPS-позиции.';

  @override
  String get sentYourPosition => 'Ваша позиция';

  @override
  String sentPositionFrom(String time) {
    return 'Ваша позиция в $time';
  }

  @override
  String get sentCoordinatesCopied => 'Координаты скопированы';

  @override
  String sentCallNumber(String number) {
    return 'Позвонить $number';
  }

  @override
  String get welcomeDialogTitle => 'Предупредить контакт';

  @override
  String welcomeDialogBody(String number) {
    return 'Отправить на $number SMS с объяснением, что придёт при тревоге и что делать?';
  }

  @override
  String get welcomeSend => 'Отправить';

  @override
  String get welcomeLater => 'Не сейчас';

  @override
  String get welcomeSent => 'Сообщение отправлено';

  @override
  String get welcomeFailed => 'Не удалось отправить сообщение';

  @override
  String get smsWelcome =>
      'Oksigenia SOS: вы добавлены как экстренный контакт. Если я упаду и не буду двигаться или нажму SOS, придёт SMS, начинающееся с SOS OKSIGENIA, с моей позицией. Тогда позвоните мне; если не отвечу, звоните в экстренные службы и назовите координаты. Отвечать не нужно.';

  @override
  String get bandProtected => 'Под защитой';

  @override
  String get bandPaused => 'На паузе';

  @override
  String get bandUnprotected => 'Без защиты';

  @override
  String bandResumesAt(String time) {
    return 'Возобновится само в $time';
  }

  @override
  String get bandTurnOn => 'Включите «Падения» или «Неподвижность»';

  @override
  String get modeFalls => 'Падения';

  @override
  String modeInactivity(String time) {
    return 'Неподвижность $time';
  }

  @override
  String toggleFallsSub(String profile, String g) {
    return '$profile · удар $g G';
  }

  @override
  String toggleInactivitySub(String time) {
    return 'Без движения $time';
  }

  @override
  String get warnNoContactTitle => 'SOS никто не получит';

  @override
  String get warnNoContactWhy => 'Нет ни одного контакта';

  @override
  String get warnDndTitle => 'Тревога не прозвучит';

  @override
  String get warnDndWhy => '«Не беспокоить» глушит всё';

  @override
  String warnBatteryTitle(String pct) {
    return 'Батарея $pct%';
  }

  @override
  String get warnBatteryWhy => 'При 8% контакты получат сообщение';

  @override
  String get verbAdd => 'Добавить';

  @override
  String get verbFix => 'Исправить';

  @override
  String get verbStop => 'Остановить';

  @override
  String get sosHoldHint => 'Удерживайте 3 с, чтобы позвать на помощь';

  @override
  String get holdHint => 'Удерживайте';

  @override
  String get sentTitle => 'SOS отправлен';

  @override
  String sentReachedOf(String sent, String total) {
    return '$sent из $total контактов.';
  }

  @override
  String get sentRetryingRest => 'Остальным продолжаю отправлять.';

  @override
  String get sentStatusSent => 'Отправлено';

  @override
  String sentStatusRetrying(String time) {
    return 'Нет сети · $time';
  }

  @override
  String get sentStatusNotSent => 'Не отправлено';

  @override
  String get sentCopy => 'Копировать';

  @override
  String get sentAltitude => 'высота';

  @override
  String get tileBattery => 'Батарея';

  @override
  String get alarmQuestion => 'Вы в порядке?';

  @override
  String get alarmWhatFall => 'Сильный удар, затем неподвижность.';

  @override
  String alarmWhatInactivity(String time) {
    return 'Вы не двигались $time.';
  }

  @override
  String get alarmWhatManual => 'Вы попросили о помощи.';

  @override
  String get alarmIfNoAnswer =>
      'Если вы не ответите, я сообщу вашим контактам через';

  @override
  String get alarmHelpNow => 'Позвать на помощь';

  @override
  String get alarmImOk => 'Я в порядке';

  @override
  String get alarmSoundsUntil => 'Звонит и вибрирует, пока вы не ответите';

  @override
  String get sentToYourContact => 'Вашему контакту.';

  @override
  String sentToAllContacts(String total) {
    return 'Всем вашим контактам ($total).';
  }

  @override
  String smsAllClear(String time) {
    return 'OKSIGENIA: я в порядке. SOS в $time отменён, помощь не нужна. Больше сообщений не будет.';
  }

  @override
  String get verbImSafe => 'В безопасности';

  @override
  String get safeDialogTitle => 'Вы в безопасности?';

  @override
  String get safeDialogBody =>
      'Я сообщу вашим контактам, что вы в порядке, и остановлю отправку позиции.';

  @override
  String get safeDialogConfirm => 'Сообщить и остановить';

  @override
  String get landingQuestion => 'Вы благополучно приземлились?';

  @override
  String get landingWhat => 'Вы приземлились и не пошли дальше.';

  @override
  String get landingWalkHint =>
      'Если вы пойдёте дальше, я пойму, что всё в порядке.';

  @override
  String get alertLandingBody => 'Нет ответа после приземления.';

  @override
  String smsCauseLanding(String time) {
    return 'Нет ответа после приземления в $time.';
  }

  @override
  String get settingsLandingTitle => 'Спрашивать после приземления (тест)';

  @override
  String get settingsLandingBody =>
      'После полёта, если вы не двигаетесь или не идёте дальше, спрашивает, всё ли в порядке. Без ответа сообщает вашим контактам. Нужен включённый монитор неподвижности.';

  @override
  String get settingsLandingWindow => 'Время на ответ';

  @override
  String get notifTapToAnswer => 'Нажмите, чтобы ответить.';

  @override
  String get aboutVersion => 'Версия';

  @override
  String get aboutDisclaimer => 'Юридическое уведомление';

  @override
  String get aboutPrivacy => 'Политика конфиденциальности';

  @override
  String get aboutSourceCode => 'Исходный код (GitHub)';

  @override
  String get aboutLicenses => 'Лицензии ПО';

  @override
  String get aboutDevelopedBy => 'Сделано с ❤️ Oksigenia';

  @override
  String get dialogClose => 'Закрыть';

  @override
  String get permSmsText =>
      'Нет разрешений SMS. Приложение не может отправлять тревоги.';

  @override
  String get phoneLabel => 'Телефон (напр. +7...)';

  @override
  String get btnAdd => 'Добавить';

  @override
  String get noContacts => 'Контакты не настроены.';

  @override
  String get inactivityTitle => 'Время бездействия';

  @override
  String get invalidNumberWarning => 'Номер неверный или слишком короткий';

  @override
  String get contactMain => 'Главный контакт — также получает Live Tracking';

  @override
  String get inactivitySubtitle => 'Время без движения до вызова помощи.';

  @override
  String get dialogPermissionTitle => 'Как включить разрешения';

  @override
  String get dialogPermissionStep1 => '1. Нажмите «Перейти в настройки» ниже.';

  @override
  String get dialogPermissionStep2 =>
      '2. На новом экране нажмите 3 точки (⠇) сверху справа.';

  @override
  String get dialogPermissionStep3 =>
      '3. Выберите «Разрешить ограниченные настройки» (если видно).';

  @override
  String get dialogPermissionStep4 => '4. Вернитесь в это приложение.';

  @override
  String get btnGoToSettings => 'Перейти в настройки';

  @override
  String get timerLabel => 'Таймер';

  @override
  String get timerSeconds => 'с';

  @override
  String get permSmsOk => 'Разрешение SMS активно';

  @override
  String get permSensorsOk => 'Датчики активны';

  @override
  String get permNotifOk => 'Уведомления активны';

  @override
  String get permSmsMissing => 'Нет разрешения SMS';

  @override
  String get permSensorsMissing => 'Нет датчиков';

  @override
  String get permNotifMissing => 'Нет уведомлений';

  @override
  String get permOverlayMissing => 'Нет наложения';

  @override
  String get permDialogTitle => 'Требуется разрешение';

  @override
  String get permSmsHelpTitle => 'Помощь по SMS';

  @override
  String get permGoSettings => 'В настройки';

  @override
  String get gpsHelpTitle => 'О GPS';

  @override
  String get gpsHelpBody =>
      'Точность зависит от физического чипа телефона и прямой видимости неба.\n\nВнутри помещений, в гаражах или туннелях сигнал спутника блокируется, и местоположение может быть приблизительным или отсутствовать.\n\nOksigenia всегда попытается определить наилучшую возможную позицию.';

  @override
  String get holdToCancel => 'Удерживайте для отмены';

  @override
  String get statusMonitorStopped => 'Монитор остановлен.';

  @override
  String get statusScreenSleep => 'Экран скоро погаснет.';

  @override
  String get btnRestartSystem => 'Перезапустить';

  @override
  String get smsDyingGasp => 'БАТАРЕЯ <5%. Система выключается. Лок:';

  @override
  String get smsHelpMessage => 'ПОМОГИТЕ! Нужна помощь.';

  @override
  String get smsBeaconHeader =>
      'OKSIGENIA SOS - обновление (это НЕ новая тревога):';

  @override
  String get batteryDialogTitle => 'Ограничение батареи';

  @override
  String get btnDisableBatterySaver => 'Отключить экономию';

  @override
  String get batteryDialogBody =>
      'Система ограничивает батарею этого приложения. Чтобы SOS работал в фоне, выберите «Без ограничений» или «Не оптимизировать».';

  @override
  String get permBgLocationTitle => 'GPS в фоновом режиме';

  @override
  String get bgLocationDialogBody =>
      'Когда срабатывает тревога, телефон обычно лежит в кармане с выключенным экраном. Чтобы SOS ушёл с вашей точной позицией в этот момент, Android требует уровень геолокации «Разрешить всегда».\n\nВаша геопозиция никогда не покидает телефон: нет интернета, облака и трекеров — она передаётся только внутри SOS-SMS вашим собственным контактам.\n\nНа следующем экране выберите «Разрешить всегда».';

  @override
  String get whyPermsBgLocation =>
      'Получает вашу GPS-позицию при выключенном экране или приложении в фоне — именно тогда, когда срабатывает SOS. Геопозиция отправляется только в SOS-SMS вашим контактам; иначе она никогда не покидает телефон.';

  @override
  String get btnEnableBgLocation => 'Разрешить всегда';

  @override
  String get permLocMissing => 'Нет разрешения геолокации';

  @override
  String get slideStopSystem => 'Удерживайте, чтобы остановить всё';

  @override
  String get onboardingTitle => 'Настройте систему безопасности';

  @override
  String get onboardingSubtitle =>
      'Эти разрешения нужны, чтобы Oksigenia SOS защищала вас в поле.';

  @override
  String get onboardingGrant => 'Разрешить';

  @override
  String get onboardingGranted => 'Разрешено ✓';

  @override
  String get onboardingNext => 'Далее';

  @override
  String get onboardingFinish => 'Готово — открыть приложение';

  @override
  String get onboardingMandatory => 'Требуется для активации мониторинга';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get fullScreenIntentTitle => 'Тревога на экране блокировки';

  @override
  String get fullScreenIntentBody =>
      'Позволяет тревоге появляться поверх экрана блокировки. Без этого тревога звучит, но экран не загорается. На Android 14+: Настройки → Приложения → Oksigenia SOS → Полноэкранные уведомления.';

  @override
  String get btnEnableFullScreenIntent => 'Включить';

  @override
  String get pauseMonitoringSheet =>
      'Приостановить весь мониторинг на… (возобновится сам)';

  @override
  String get pauseTitle => 'Мониторинг приостановлен';

  @override
  String pauseResumesIn(Object time) {
    return 'Пауза · осталось $time';
  }

  @override
  String get pauseResumeNow => 'Возобновить';

  @override
  String get pauseResumedMsg => 'Мониторинг возобновлён';

  @override
  String get pauseHoldHint => 'Удерживайте для паузы';

  @override
  String get pauseSec5 => '5 секунд';

  @override
  String get liveTrackingTitle => 'Live Tracking';

  @override
  String get liveTrackingSubtitle =>
      'Отправляет GPS-позицию по SMS через регулярные интервалы.';

  @override
  String get liveTrackingInterval => 'Интервал отправки';

  @override
  String get liveTrackingShutdownReminder => 'Напоминание об отключении';

  @override
  String get liveTrackingNoReminder => '❌ Без напоминания';

  @override
  String get liveTrackingReminder2h => '⏰ Через 2 часа';

  @override
  String get liveTrackingReminder3h => '⏰ Через 3 часа';

  @override
  String get liveTrackingReminder4h => '⏰ Через 4 часа';

  @override
  String get liveTrackingReminder5h => '⏰ Через 5 часов';

  @override
  String get liveTrackingLegalTitle => '⚠️ Стоимость SMS';

  @override
  String get liveTrackingLegalBody =>
      'Live Tracking отправляет одну SMS за интервал главному контакту. Применяются тарифы оператора. Все расходы на SMS несёте вы.';

  @override
  String get liveTrackingActivate => 'Активировать трекинг';

  @override
  String get liveTrackingDeactivate => 'Выключить';

  @override
  String liveTrackingNextUpdate(Object time) {
    return 'Следующее обновление через $time';
  }

  @override
  String get liveTrackingCardTitle => 'Live Tracking активен';

  @override
  String get liveTrackingPausedSOS => 'Пауза — SOS активен';

  @override
  String get liveTrackingTest1m => '🧪 1 мин (тест)';

  @override
  String get liveTrackingTest2m => '🧪 2 мин (тест)';

  @override
  String liveTrackingTestWarning(Object time) {
    return 'Тестовый режим: Live Tracking будет отправлять каждые $time.';
  }

  @override
  String get selectLanguage => 'Выберите язык';

  @override
  String get whyPermsTitle => 'Зачем эти разрешения?';

  @override
  String get whyPermsSms =>
      'Отправляет аварийные тревоги по SMS контактам. Работает без интернета.';

  @override
  String get whyPermsLocation =>
      'Включает GPS-координаты в тревогу, чтобы спасатели знали, где вы.';

  @override
  String get whyPermsNotifications =>
      'Показывает статус мониторинга и позволяет отменить ложную тревогу с экрана блокировки.';

  @override
  String get whyPermsActivity =>
      'Распознаёт паттерны движения, чтобы избежать ложных тревог при ходьбе или беге.';

  @override
  String get whyPermsSensors =>
      'Считывает акселерометр для определения G-силы падения.';

  @override
  String get whyPermsBattery =>
      'Не даёт Android выключать приложение во время фонового мониторинга.';

  @override
  String get whyPermsFullScreen =>
      'Показывает тревогу поверх экрана блокировки, чтобы вы могли реагировать без разблокировки.';

  @override
  String get sentinelGreen => 'Система активна';

  @override
  String get sentinelYellow => 'Удар обнаружен · анализ...';

  @override
  String get sentinelOrange => 'Тревога скоро!';

  @override
  String get sentinelRed => 'Тревога активна';

  @override
  String get activityProfileTitle => 'Профиль активности';

  @override
  String get activityProfileSubtitle =>
      'Выберите занятие, ближе всего к вашему: от него зависит, какой удар считается падением и сколько ждать до тревоги.';

  @override
  String get profileTrekking => 'Треккинг / Походы';

  @override
  String get profileTrekkingDesc =>
      'По умолчанию. Ходьба на природе с телефоном в кармане или рюкзаке. Сбалансированная чувствительность.';

  @override
  String get profileRunning => 'Бег (асфальт)';

  @override
  String get profileRunningDesc =>
      'Бег по асфальту или твёрдому покрытию. Более высокий порог удара (10G) и адаптивный детектор каденции — справляется с устойчивым горизонтальным G-режимом бега, который ломает стандартный детектор каденции.';

  @override
  String get profileTrailMtb => 'Трейлраннинг / MTB';

  @override
  String get profileTrailMtbDesc =>
      'Более высокий порог удара и более терпимая каденция — постоянная вибрация на неровной поверхности иначе вызвала бы ложные тревоги.';

  @override
  String get profileMountaineering => 'Альпинизм';

  @override
  String get profileMountaineeringDesc =>
      'Та же база, что и треккинг, но с более длинным окном наблюдения 90 секунд после удара, для медленного восстановления на технической местности.';

  @override
  String get profileParagliding => 'Парапланеризм';

  @override
  String get profileParaglidingDesc =>
      'Автоматический детектор падений отключён — акселерометр не может надёжно отличить манёвры полёта от падения. Ручной SOS и монитор бездействия остаются активны.';

  @override
  String get profileKayak => 'Каяк / Водные виды';

  @override
  String get profileKayakDesc =>
      'Автоматический детектор падений отключён — вода поглощает удары, а движение на плаву неинформативно. Используйте монитор бездействия и ручной SOS.';

  @override
  String get profileEquitation => 'Конный спорт';

  @override
  String get profileEquitationDesc =>
      'Автоматический детектор падений отключён — каденция лошади (рысь, галоп) мешает детектору человеческой ходьбы. Монитор бездействия и ручной SOS защищают во время поездки.';

  @override
  String get profileProfessional => 'Профессиональный / Спасение';

  @override
  String get profileProfessionalDesc =>
      'Расширенное окно наблюдения 120 секунд для продвинутого оперативного использования, когда время восстановления после падения может превышать стандартные таймауты.';

  @override
  String homeSummaryWithImpact(int imp, int obs, String gps) {
    return 'Тревога, если вы неподвижны $obs с после удара $imp G · GPS каждые $gps';
  }

  @override
  String homeSummaryNoImpact(String gps) {
    return 'Без обнаружения падений · GPS каждые $gps';
  }

  @override
  String get homeAlertNotArmed => 'Без защиты · включите оповещение ниже';

  @override
  String get homeAlertSensorPermDenied => 'Разрешение на датчики отклонено';

  @override
  String get homeConfirmTitleImpact => 'Обнаружение ударов';

  @override
  String get homeConfirmTitleObservation => 'Наблюдение';

  @override
  String get homeConfirmTitleGps => 'Интервал GPS';

  @override
  String homeConfirmValueOn(int threshold) {
    return 'Вкл · ${threshold}G';
  }

  @override
  String get homeConfirmValueOff => 'Выкл';

  @override
  String get homeProfileNoFallWarning =>
      'Этот профиль не обнаруживает падения. Включите Монитор бездействия; кнопка SOS работает всегда.';

  @override
  String get homeActionApply => 'Применить';

  @override
  String get smsBeaconDistance => 'от точки SOS.';

  @override
  String get homeBeaconBanner =>
      'Отправка местоположения контакту после SOS — нажмите, чтобы остановить';

  @override
  String get beaconStopped => 'Оповещения о перемещении остановлены';

  @override
  String get smsLimitBanner =>
      'Слишком низкий лимит SMS: ваш SOS может не уйти';

  @override
  String get smsLimitTitle => 'Лимит SMS в Android слишком низкий';

  @override
  String smsLimitBody(int limit, int needed, int parts) {
    return 'Этот телефон просит подтверждение, когда приложение отправляет больше $limit SMS за короткое время. Вашему SOS нужно $needed ($parts на контакт): если никто не подтвердит, часть не будет отправлена.\n\nПоднимите лимит хотя бы до $needed (в LineageOS: Trust → Ограничение SMS-сообщений) и на всякий случай перезагрузите телефон: на некоторых телефонах изменение вступает в силу только после перезагрузки. Или используйте меньше контактов или более короткое своё сообщение.';
  }

  @override
  String smsLimitBodyAlways(int needed) {
    return 'Этот телефон просит подтверждение перед любой отправкой SMS приложением («Подтверждать всегда»): если никто не подтвердит, ваш SOS не будет отправлен.\n\nВыберите лимит не меньше $needed (в LineageOS: Trust → Ограничение SMS-сообщений) и на всякий случай перезагрузите телефон: на некоторых телефонах изменение вступает в силу только после перезагрузки.';
  }

  @override
  String get homeAlertProfileNoImpact =>
      'Нет защиты — этот профиль не определяет падения. Включите Монитор бездействия.';

  @override
  String get homeFallUnavailable => 'Недоступно в этом профиле';

  @override
  String homeAlertPaused(String time) {
    return 'Пауза до $time';
  }

  @override
  String get a11ySosHint =>
      'Удерживайте 3 секунды, чтобы оповестить ваши контакты';

  @override
  String get a11ySosLongPress => 'отправить SOS';

  @override
  String get a11ySosCountdown =>
      'SOS через 3 секунды. Дважды коснитесь для отмены.';

  @override
  String get a11yStopLabel => 'Остановить Oksigenia SOS';

  @override
  String get a11yStopHint =>
      'Удерживайте 2 секунды. Останавливает весь мониторинг и закрывает приложение.';

  @override
  String get a11yStopLongPress => 'остановить мониторинг и закрыть приложение';

  @override
  String get a11yStopCountdown =>
      'Остановка через 2 секунды. Дважды коснитесь для отмены.';

  @override
  String get a11yAlarmCancelHint =>
      'Удерживайте 2 секунды, чтобы отменить тревогу';

  @override
  String get a11yAlarmCancelLongPress => 'отменить тревогу';

  @override
  String get a11yAlarmCancelCountdown =>
      'Тревога отменится через 2 секунды. Дважды коснитесь, чтобы оставить её.';

  @override
  String get a11yMotionOk => 'Датчик движения работает';

  @override
  String get a11yMotionOff => 'Нет доступа к датчику движения';

  @override
  String a11yBattery(int level) {
    return 'Батарея $level%';
  }

  @override
  String a11yBatteryRestricted(int level) {
    return 'Батарея $level%, ограничена Android';
  }

  @override
  String a11yGps(String meters) {
    return 'Точность GPS $meters м';
  }

  @override
  String get a11yGpsNone => 'GPS: позиция ещё не определена';

  @override
  String get a11yAddContact => 'Добавить контакт';

  @override
  String a11yDeleteContact(String number) {
    return 'Удалить $number';
  }

  @override
  String get a11yStopTracking => 'Остановить Live Tracking';

  @override
  String get contactCheckTitle => 'Код страны указан верно?';

  @override
  String contactCheckBody(String number) {
    return 'Ваш SOS будет отправлен на $number. Если код страны неверный, введите номер с + и кодом страны.';
  }

  @override
  String get contactCheckSave => 'Да, сохранить';

  @override
  String get contactCheckEdit => 'Исправить';

  @override
  String get onboardingPermLocation => 'GPS / Местоположение';

  @override
  String get onboardingPermNotifications => 'Уведомления';

  @override
  String get onboardingPermActivity => 'Физическая активность';

  @override
  String get onboardingPermSensors => 'Датчики движения';

  @override
  String get onboardingSettingsLocation => 'Местоположение';

  @override
  String get onboardingSettingsSensors => 'Датчики';

  @override
  String onboardingSettingsPath(String permission) {
    return 'Настройки → Приложения → Oksigenia SOS → Разрешения → $permission';
  }

  @override
  String get onboardingSmsStep1Done =>
      'Шаг 1 выполнен: Android показал предупреждение безопасности.';

  @override
  String get onboardingSmsStep2 => '2. Откройте Настройки (кнопка ниже).';

  @override
  String get onboardingSmsStep3 =>
      '3. Нажмите ⋮ (вверху справа) → «Разрешить ограниченные настройки» → PIN-код.';

  @override
  String get onboardingSmsStep4 => '4. Разрешения → SMS → Разрешить.';
}
