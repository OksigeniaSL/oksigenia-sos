// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appTitle => 'Oksigenia SOS';

  @override
  String get sosButton => 'SOS';

  @override
  String get statusReady => 'Chroniony';

  @override
  String get statusConnecting => 'Łączenie z satelitami...';

  @override
  String get statusLocationFixed => 'Pozycja ustalona';

  @override
  String get statusSent => 'Alarm wysłany pomyślnie.';

  @override
  String get alarmSendingNow => 'Wysyłanie alarmu…';

  @override
  String get alarmSendFailed => 'SOS nie wysłane';

  @override
  String get btnRetry => 'Spróbuj ponownie';

  @override
  String get statusSendFailed => '⚠️ SOS nie wysłane';

  @override
  String get statusSendFailedBody =>
      'Nie udało się wysłać żadnego SMS-a. Sprawdź zasięg i kontakty, a następnie spróbuj ponownie.';

  @override
  String get statusSendRetrying =>
      'Nie wszystkie kontakty go otrzymały (brak zasięgu?). Ponawiam automatycznie.';

  @override
  String pauseNotifResumesIn(String time) {
    return 'Wznowienie za $time';
  }

  @override
  String get smsLiveTrackingHeader => '📍 LIVE TRACKING — Oksigenia SOS';

  @override
  String get smsLiveCheckinHeader => '✅ WSZYSTKO OK — Oksigenia SOS';

  @override
  String sentPartialTitle(String sent, String total) {
    return 'Alert wysłany do $sent z $total kontaktów';
  }

  @override
  String get sentBeaconInfo =>
      'Jeśli przemieścisz się o ponad 300 m, Twoja nowa lokalizacja zostanie wysłana do kontaktów.';

  @override
  String get sentStopExplain =>
      'Przycisk poniżej zatrzymuje wysyłanie lokalizacji i oczekujące ponowne próby. Naciśnij go dopiero, gdy nic Ci już nie grozi.';

  @override
  String get btnSafeStop => 'Jestem bezpieczny: powiadom i zatrzymaj';

  @override
  String statusError(Object error) {
    return 'Błąd: $error';
  }

  @override
  String get menuWeb => 'Oficjalna strona';

  @override
  String get menuSupport => 'Wsparcie techniczne';

  @override
  String get menuLanguages => 'Język';

  @override
  String get menuSettings => 'Ustawienia';

  @override
  String get menuPrivacy => 'Prywatność i prawo';

  @override
  String get menuDonate => 'Wesprzyj';

  @override
  String get menuX => '𝕏 (Twitter)';

  @override
  String get menuInsta => 'Instagram';

  @override
  String get motto => 'Respira > Inspira > Crece;';

  @override
  String panicMessage(Object link) {
    return '🆘 *ALERT OKSIGENIA* 🆘\n\nPotrzebuję pilnej pomocy.\n📍 Lokalizacja: $link\n\nRespira > Inspira > Crece;';
  }

  @override
  String get settingsTitle => 'Ustawienia SOS';

  @override
  String get settingsLabel => 'Telefon alarmowy';

  @override
  String get settingsHint => 'Np: +48 600 123 456';

  @override
  String get settingsSave => 'Zapisz';

  @override
  String get settingsSavedMsg => 'Kontakt zapisany pomyślnie';

  @override
  String get errorNoContact => '⚠️ Najpierw skonfiguruj kontakt!';

  @override
  String get autoModeLabel => 'Wykrywanie upadku';

  @override
  String get autoModeDescription => 'Monitoruje silne uderzenia.';

  @override
  String get inactivityModeLabel => 'Monitor bezruchu';

  @override
  String get inactivityModeDescription => 'Alarm, gdy nie wykryto ruchu.';

  @override
  String get alertFallDetected => 'Wykryto uderzenie!';

  @override
  String get alertFallBody => 'Wykryto poważny upadek. Wszystko w porządku?';

  @override
  String get alertInactivityDetected => 'Wykryto bezruch!';

  @override
  String get alertInactivityBody => 'Brak ruchu. Wszystko w porządku?';

  @override
  String get btnImOkay => 'Wszystko OK';

  @override
  String get disclaimerTitle => '⚠️ Informacja prawna i prywatność';

  @override
  String get disclaimerText =>
      'Oksigenia SOS to narzędzie wsparcia, nie zastępuje profesjonalnych służb ratunkowych. Działanie zależy od czynników zewnętrznych: baterii, sygnału GPS i zasięgu sieci komórkowej.\n\nAktywując tę aplikację akceptujesz, że oprogramowanie jest dostarczane „w obecnej formie” i zwalniasz programistów z odpowiedzialności prawnej za awarie techniczne. Sam odpowiadasz za swoje bezpieczeństwo.\n\nKoszty SMS: wszystkie koszty wiadomości ponosi użytkownik zgodnie z taryfą operatora. Oksigenia nie pokrywa ani nie pobiera opłat za te wiadomości.';

  @override
  String get btnAccept => 'Akceptuję ryzyko';

  @override
  String get btnDecline => 'Wyjdź';

  @override
  String get privacyTitle => 'Warunki i prywatność';

  @override
  String get privacyPolicyContent =>
      'Polityka prywatności i warunki\n\n1. Brak zbierania danych\nOksigenia SOS działa lokalnie. Nie wysyłamy danych do chmury ani nie sprzedajemy twoich informacji.\n\n2. Uprawnienia\n- Lokalizacja: do współrzędnych w przypadku alarmu.\n- SMS: wyłącznie do wysłania wiadomości alarmowej.\n\n3. Ograniczenie odpowiedzialności\nAplikacja dostarczana „w obecnej formie”. Nie odpowiadamy za awarie zasięgu lub sprzętu.';

  @override
  String get advSettingsTitle => 'Funkcje zaawansowane';

  @override
  String get advSettingsSubtitle => 'Wiele kontaktów, śledzenie GPS...';

  @override
  String get dialogCommunityTitle => '💎 Społeczność Oksigenia';

  @override
  String get dialogCommunityBody => 'To wersja Community (darmowa).';

  @override
  String get dialogStoreTitle => '🔒 Oksigenia Pro';

  @override
  String get dialogStoreBody =>
      'Subskrybuj PRO, aby odblokować wiele kontaktów i śledzenie w czasie rzeczywistym.';

  @override
  String get btnDonate => 'Postaw mi kawę ☕';

  @override
  String get btnSubscribe => 'Subskrybuj';

  @override
  String get btnClose => 'Zamknij';

  @override
  String get permSmsTitle => 'Uwaga! Uprawnienie SMS zablokowane';

  @override
  String get permSmsBody =>
      'Aplikacja nie może wysyłać alertów nawet z zapisanymi kontaktami.';

  @override
  String get permSmsButton => 'Włącz SMS w ustawieniach';

  @override
  String get restrictedSettingsTitle => 'Ograniczone ustawienia';

  @override
  String get restrictedSettingsBody =>
      'Android ograniczył to uprawnienie, ponieważ aplikacja została zainstalowana ręcznie (sideload).';

  @override
  String get contactsTitle => 'Kontakty alarmowe';

  @override
  String get contactsSubtitle => 'Pierwszy (główny) otrzyma śledzenie GPS.';

  @override
  String get contactsAddHint => 'Dodaj numer';

  @override
  String get contactsEmpty => '⚠️ Brak kontaktów. Alarm nie zostanie wysłany.';

  @override
  String get messageTitle => 'Wiadomość niestandardowa';

  @override
  String get messageSubtitle => 'Wysyłana przed współrzędnymi.';

  @override
  String get messageHint => 'Np: Cukrzyk. Trasa północna...';

  @override
  String get trackingTitle => 'Śledzenie GPS';

  @override
  String get trackingSubtitle => 'Wysyła pozycję do głównego kontaktu co X.';

  @override
  String get trackOff => '❌ Wyłączone';

  @override
  String get track30 => '⏱️ Co 30 min';

  @override
  String get track60 => '⏱️ Co 1 godzinę';

  @override
  String get track120 => '⏱️ Co 2 godziny';

  @override
  String get inactivityTimeTitle => 'Czas przed alertem';

  @override
  String get inactivityTimeSubtitle => 'Jak długo bez ruchu przed alarmem?';

  @override
  String get ina30s => '🧪 30 s (tryb testowy)';

  @override
  String get ina1h => '⏱️ 1 godzina (Zalecane)';

  @override
  String get ina2h => '⏱️ 2 godziny (Długa przerwa)';

  @override
  String get ina30m => '⏱️ 30 min';

  @override
  String get ina45m => '⏱️ 45 min';

  @override
  String get inactivityShortWarning =>
      'Przy krótkim czasie alarm może się włączyć podczas przerwy albo gdy telefon leży nieruchomo w plecaku. Dzwoni przez 30 s, zanim powiadomi twoje kontakty, więc możesz go zatrzymać.';

  @override
  String get testModeWarning => 'Tryb testowy: alarm włączy się za 30 s.';

  @override
  String get toastHoldToSOS => 'Przytrzymaj przycisk SOS';

  @override
  String get donateDialogTitle => '💎 Wesprzyj projekt';

  @override
  String get donateDialogBody =>
      'Aplikacja jest darmowa i open source. Jeśli chroni cię w terenie, postaw nam kawę.';

  @override
  String get donateBtn => 'Wpłać przez PayPal';

  @override
  String get donateClose => 'Zamknij';

  @override
  String get alertSendingIn => 'Powiadomię Twoje kontakty za';

  @override
  String get alertCancel => 'Anuluj';

  @override
  String get warningKeepAlive =>
      'Zostaw aplikację otwartą w tle. Jeśli usuniesz ją z ostatnich aplikacji przesunięciem, ochrona może przestać działać.';

  @override
  String get aboutTitle => 'O aplikacji';

  @override
  String get menuShareLog => 'Udostępnij dziennik';

  @override
  String get menuShareLogSubtitle =>
      'Aby zgłosić błąd. Numery telefonów ukryte, pozycje zaokrąglone do około 100 m.';

  @override
  String get shareLogEmpty => 'Nie ma jeszcze dziennika.';

  @override
  String get shadowModeTitle => 'Tryb zapisu (beta)';

  @override
  String get shadowModeBody =>
      'Zapisuje wstrząsy powyżej 4 G i to, jak się kończą, wraz z danymi z czujnika, aby dostroić wykrywanie upadków, także w Jeździectwie, które jeszcze go nie ma. A co 2 s zapisuje, czy telefon się porusza i jak szybko się przemieszczasz, aby dostroić wykrywanie bezruchu. W Paralotniarstwie zapisuje lot: start, lądowanie i to, czy zadałby pytanie (włącz Monitor bezruchu). Nigdy nie dzwoni i nie zmienia alarmu. Korzysta z GPS, zużywa nieco więcej baterii i do 25 MB. Wysyłany przez „Udostępnij dziennik”.';

  @override
  String get homeAlertDndSilent =>
      '„Nie przeszkadzać” wycisza wszystko: alarm nie zadzwoni. Dotknij, aby to zmienić.';

  @override
  String get dndDialogTitle => 'Alarm nie może zadzwonić';

  @override
  String get dndDialogBody =>
      '„Nie przeszkadzać” jest w trybie całkowitej ciszy (albo w trybie, który nie przepuszcza alarmów). Android wycisza wtedy każdy alarm, wibracje i ekran. SMS SOS i tak zostanie wysłany po odliczaniu, a latarka miga podczas alarmu. Przepuść alarmy w ustawieniach „Nie przeszkadzać”.';

  @override
  String get dndOpenSettings => 'Ustawienia „Nie przeszkadzać”';

  @override
  String get dndAllowAccess => 'Przepuść alarm';

  @override
  String get dndAccessExplain =>
      'W tej wersji Androida aplikacja może pominąć „Nie przeszkadzać”, gdy dzwoni jej alarm, jeśli dasz jej dostęp do „Nie przeszkadzać”.';

  @override
  String get backstopTitle => 'Oksigenia SOS przestała czuwać';

  @override
  String get backstopBody =>
      'Android zamknął aplikację. Otwórz ją, aby znów być chronionym.';

  @override
  String get keepAliveTitle => 'Nie pozwól Androidowi jej zamykać';

  @override
  String get keepAliveIntro =>
      'Niektóre telefony zamykają aplikacje w tle nawet przy baterii bez ograniczeń, a ochrona przestaje działać bez ostrzeżenia.';

  @override
  String get keepAliveSamsung =>
      'Samsung: Ustawienia › Bateria › Limity użycia w tle › „Aplikacje nigdy nieusypiane” i dodaj Oksigenia SOS. W baterii aplikacji: „Bez ograniczeń”.';

  @override
  String get keepAliveXiaomi =>
      'Xiaomi, Redmi i POCO: włącz „Autostart”, ustaw oszczędzanie baterii aplikacji na „Bez ograniczeń” i zablokuj ją kłódką w ostatnich aplikacjach.';

  @override
  String get keepAliveHuawei =>
      'Huawei i Honor: w „Uruchamianiu aplikacji” zarządzaj nią ręcznie z trzema włączonymi przełącznikami i zablokuj ją kłódką w ostatnich aplikacjach.';

  @override
  String get keepAliveOppo =>
      'Oppo, Realme i OnePlus: zezwól na autostart i aktywność w tle i nie optymalizuj jej baterii. Sprawdzaj to po każdej aktualizacji.';

  @override
  String get keepAliveOther =>
      'W baterii aplikacji: „Bez ograniczeń”. Jeśli używasz ekstremalnego oszczędzania, dodaj ją do niezbędnych aplikacji.';

  @override
  String get keepAliveOpenSettings => 'Otwórz ustawienia';

  @override
  String get keepAliveUnusedOff =>
      'Android może ją wstrzymać i odebrać jej uprawnienia, jeśli nie otworzysz jej przez kilka miesięcy.';

  @override
  String get keepAliveUnusedOk =>
      'Android jej nie wstrzyma, nawet jeśli jej nie otwierasz.';

  @override
  String get keepAliveUnusedFix => 'Zapobiegnij temu';

  @override
  String get homeAlertUnusedPause =>
      'Android może wstrzymać Oksigenia, jeśli nie otworzysz jej przez kilka miesięcy. Dotknij, aby temu zapobiec.';

  @override
  String get indicatorSensor => 'Czujnik';

  @override
  String get indicatorNoSensor => 'Brak czujnika';

  @override
  String get gpsSearching => 'Szukam…';

  @override
  String get gpsNoPermission => 'Brak zgody';

  @override
  String smsCauseFall(String time) {
    return 'Możliwy upadek o $time, alarm nie został anulowany.';
  }

  @override
  String smsCauseInactivity(String time) {
    return 'Bez ruchu od $time, alarm nie został anulowany.';
  }

  @override
  String smsCauseManual(String time) {
    return 'Wciśnięto SOS o $time.';
  }

  @override
  String smsOldFix(String time) {
    return 'Pozycja z $time, nieaktualna:';
  }

  @override
  String get smsNoFix =>
      'Brak jeszcze pozycji GPS: przyjdzie, gdy tylko się pojawi.';

  @override
  String get smsWhatToDo =>
      'Zadzwoń. Jeśli nie odbiorę, dzwoń na numer alarmowy i podaj te współrzędne.';

  @override
  String get smsWhatToDoNoFix =>
      'Zadzwoń. Jeśli nie odbiorę, dzwoń na numer alarmowy.';

  @override
  String get smsTestHeader =>
      'TEST Oksigenia SOS, TO NIE alarm: nie dzwoń do nikogo. Prawdziwy alarm wygląda tak:';

  @override
  String smsBatteryLow(String pct) {
    return 'OKSIGENIA: bateria $pct%, mój telefon zaraz się wyłączy i przestanie mnie pilnować. To nie SOS.';
  }

  @override
  String smsLastPosition(String time) {
    return 'Ostatnia pozycja $time:';
  }

  @override
  String get smsNoPosition => 'Brak pozycji GPS.';

  @override
  String get sentYourPosition => 'Twoja pozycja';

  @override
  String sentPositionFrom(String time) {
    return 'Twoja pozycja o $time';
  }

  @override
  String get sentCoordinatesCopied => 'Skopiowano współrzędne';

  @override
  String sentCallNumber(String number) {
    return 'Zadzwoń pod $number';
  }

  @override
  String get welcomeDialogTitle => 'Powiadom swój kontakt';

  @override
  String welcomeDialogBody(String number) {
    return 'Wysłać do $number SMS z wyjaśnieniem, co dostanie, gdy włączy się alarm, i co robić?';
  }

  @override
  String get welcomeSend => 'Wyślij';

  @override
  String get welcomeLater => 'Nie teraz';

  @override
  String get welcomeSent => 'Wysłano wiadomość';

  @override
  String get welcomeFailed => 'Nie udało się wysłać wiadomości';

  @override
  String get smsWelcome =>
      'Oksigenia SOS: dodano Cię jako kontakt alarmowy. Jeśli upadnę i się nie ruszam albo nacisnę SOS, dostaniesz SMS zaczynający się od SOS OKSIGENIA z moją pozycją. Wtedy zadzwoń; jeśli nie odbiorę, dzwoń na numer alarmowy i podaj współrzędne. Nie musisz odpowiadać.';

  @override
  String get bandProtected => 'Chroniony';

  @override
  String get bandPaused => 'Wstrzymane';

  @override
  String get bandUnprotected => 'Bez ochrony';

  @override
  String bandResumesAt(String time) {
    return 'Wznowi się sama o $time';
  }

  @override
  String get bandTurnOn => 'Włącz Upadki lub Bezruch';

  @override
  String get modeFalls => 'Upadki';

  @override
  String modeInactivity(String time) {
    return 'Bezruch przez $time';
  }

  @override
  String modeFallsAndInactivity(String time) {
    return 'Upadki i bezruch przez $time';
  }

  @override
  String toggleFallsSub(String profile, String g) {
    return '$profile, uderzenie $g G';
  }

  @override
  String toggleInactivitySub(String time) {
    return 'Bez ruchu $time';
  }

  @override
  String get warnNoContactTitle => 'Nikt nie dostanie SOS';

  @override
  String get warnNoContactWhy => 'Brak kontaktów';

  @override
  String get warnDndTitle => 'Alarm nie zadzwoni';

  @override
  String get warnDndWhy => '„Nie przeszkadzać” wycisza wszystko';

  @override
  String warnBatteryTitle(String pct) {
    return 'Bateria $pct%';
  }

  @override
  String get warnBatteryWhy => 'Przy 8% kontakty dostaną wiadomość';

  @override
  String get verbAdd => 'Dodaj';

  @override
  String get verbFix => 'Napraw';

  @override
  String get verbStop => 'Zatrzymaj';

  @override
  String get sosHoldHint => 'Przytrzymaj 3 s, aby wezwać pomoc';

  @override
  String get holdHint => 'Przytrzymaj';

  @override
  String get sentTitle => 'SOS wysłany';

  @override
  String sentReachedOf(String sent, String total) {
    return 'Do $sent z $total kontaktów.';
  }

  @override
  String get sentRetryingRest => 'Do pozostałych wciąż próbuję.';

  @override
  String get sentStatusSent => 'Wysłano';

  @override
  String sentStatusRetrying(String time) {
    return 'Brak zasięgu, ponowna próba za $time';
  }

  @override
  String get sentStatusNotSent => 'Nie wysłano';

  @override
  String get sentCopy => 'Kopiuj';

  @override
  String get sentAltitude => 'wysokość';

  @override
  String get sentAccuracy => 'dokładność';

  @override
  String get tileBattery => 'Bateria';

  @override
  String get alarmQuestion => 'Wszystko w porządku?';

  @override
  String get alarmWhatFall => 'Mocne uderzenie, potem bez ruchu.';

  @override
  String alarmWhatInactivity(String time) {
    return 'Nie ruszasz się od $time.';
  }

  @override
  String get alarmWhatManual => 'Poprosiłeś o pomoc.';

  @override
  String get alarmIfNoAnswer =>
      'Jeśli nie odpowiesz, powiadomię Twoje kontakty za';

  @override
  String get alarmHelpNow => 'Wezwij pomoc teraz';

  @override
  String get alarmImOk => 'Nic mi nie jest';

  @override
  String get alarmSoundsUntil => 'Dzwoni i wibruje, dopóki nie odpowiesz';

  @override
  String get sentToYourContact => 'Do Twojego kontaktu.';

  @override
  String sentToAllContacts(String total) {
    return 'Do wszystkich kontaktów ($total).';
  }

  @override
  String smsAllClear(String time) {
    return 'OKSIGENIA: nic mi nie jest. SOS z $time jest zakończony, pomoc nie jest potrzebna. Nie będzie więcej wiadomości.';
  }

  @override
  String get verbImSafe => 'Bezpieczny';

  @override
  String get safeDialogTitle => 'Jesteś bezpieczny?';

  @override
  String get safeDialogBody =>
      'Powiadomię Twoje kontakty, że nic Ci nie jest, i zatrzymam wysyłanie pozycji.';

  @override
  String get safeDialogConfirm => 'Powiadom i zatrzymaj';

  @override
  String get landingQuestion => 'Wylądowałeś bezpiecznie?';

  @override
  String get landingWhat => 'Wylądowałeś i nie ruszyłeś w drogę.';

  @override
  String get landingWalkHint =>
      'Jeśli ruszysz w drogę, uznam, że wszystko w porządku.';

  @override
  String get alertLandingBody => 'Brak odpowiedzi po lądowaniu.';

  @override
  String smsCauseLanding(String time) {
    return 'Brak odpowiedzi po lądowaniu o $time.';
  }

  @override
  String get settingsLandingTitle => 'Pytaj po lądowaniu (testy)';

  @override
  String get settingsLandingBody =>
      'Po locie, jeśli się nie ruszasz albo nie ruszysz w drogę, zapyta, czy wszystko w porządku. Bez odpowiedzi powiadomi Twoje kontakty. Wymaga włączonego monitora bezruchu.';

  @override
  String get settingsLandingWindow => 'Czas na odpowiedź';

  @override
  String notifAnswerWithin(String time) {
    return 'Odpowiedz w ciągu $time, inaczej powiadomię Twoje kontakty.';
  }

  @override
  String get aboutVersion => 'Wersja';

  @override
  String get aboutDisclaimer => 'Informacja prawna';

  @override
  String get aboutPrivacy => 'Polityka prywatności';

  @override
  String get aboutSourceCode => 'Kod źródłowy (GitHub)';

  @override
  String get aboutLicenses => 'Licencje oprogramowania';

  @override
  String get aboutDevelopedBy => 'Stworzono z ❤️ przez Oksigenia';

  @override
  String get dialogClose => 'Zamknij';

  @override
  String get permSmsText =>
      'Brak uprawnień SMS. Aplikacja nie może wysyłać alertów.';

  @override
  String get phoneLabel => 'Telefon (np. +48...)';

  @override
  String get btnAdd => 'Dodaj';

  @override
  String get noContacts => 'Brak skonfigurowanych kontaktów.';

  @override
  String get inactivityTitle => 'Czas bezruchu';

  @override
  String get invalidNumberWarning => 'Numer nieprawidłowy lub za krótki';

  @override
  String get contactMain => 'Główny kontakt — otrzymuje też Live Tracking';

  @override
  String get inactivitySubtitle => 'Czas bez ruchu przed wezwaniem pomocy.';

  @override
  String get dialogPermissionTitle => 'Jak włączyć uprawnienia';

  @override
  String get dialogPermissionStep1 =>
      '1. Naciśnij „Przejdź do ustawień” poniżej.';

  @override
  String get dialogPermissionStep2 =>
      '2. Na nowym ekranie naciśnij 3 kropki (⠇) w prawym górnym rogu.';

  @override
  String get dialogPermissionStep3 =>
      '3. Wybierz „Zezwól na ograniczone ustawienia” (jeśli widoczne).';

  @override
  String get dialogPermissionStep4 => '4. Wróć do tej aplikacji.';

  @override
  String get btnGoToSettings => 'Przejdź do ustawień';

  @override
  String get timerLabel => 'Timer';

  @override
  String get timerSeconds => 's';

  @override
  String get permSmsOk => 'Uprawnienie SMS aktywne';

  @override
  String get permSensorsOk => 'Czujniki aktywne';

  @override
  String get permNotifOk => 'Powiadomienia aktywne';

  @override
  String get permSmsMissing => 'Brak uprawnienia SMS';

  @override
  String get permSensorsMissing => 'Brak czujników';

  @override
  String get permNotifMissing => 'Brak powiadomień';

  @override
  String get permOverlayMissing => 'Brak nakładki';

  @override
  String get permDialogTitle => 'Wymagane uprawnienie';

  @override
  String get permSmsHelpTitle => 'Pomoc SMS';

  @override
  String get permGoSettings => 'Przejdź do ustawień';

  @override
  String get gpsHelpTitle => 'O GPS';

  @override
  String get gpsHelpBody =>
      'Dokładność zależy od fizycznego chipu telefonu i bezpośredniej widoczności nieba.\n\nW pomieszczeniach, garażach lub tunelach sygnał satelity jest blokowany, a lokalizacja może być przybliżona lub niedostępna.\n\nOksigenia zawsze postara się triangulować najlepszą możliwą pozycję.';

  @override
  String get holdToCancel => 'Przytrzymaj, aby anulować';

  @override
  String get statusMonitorStopped => 'Monitor zatrzymany.';

  @override
  String get statusScreenSleep => 'Ekran wkrótce zgaśnie.';

  @override
  String get btnRestartSystem => 'Zrestartuj system';

  @override
  String get smsDyingGasp => 'BATERIA <5%. System się wyłącza. Lok:';

  @override
  String get smsHelpMessage => 'POMOCY! Potrzebuję wsparcia.';

  @override
  String get smsBeaconHeader =>
      'OKSIGENIA SOS - aktualizacja (to NIE nowy alarm):';

  @override
  String get batteryDialogTitle => 'Ograniczenie baterii';

  @override
  String get btnDisableBatterySaver => 'Wyłącz oszczędzanie';

  @override
  String get batteryDialogBody =>
      'System ogranicza baterię tej aplikacji. Aby SOS działało w tle, wybierz „Bez ograniczeń” lub „Nie optymalizuj”.';

  @override
  String get permBgLocationTitle => 'GPS w tle';

  @override
  String get bgLocationDialogBody =>
      'Gdy alarm się uruchamia, telefon zwykle leży w kieszeni z wygaszonym ekranem. Aby SOS wyszedł z Twoją dokładną pozycją w tym momencie, Android wymaga poziomu lokalizacji „Zawsze zezwalaj”.\n\nTwoja lokalizacja nigdy nie opuszcza telefonu: bez internetu, bez chmury, bez trackerów — podróżuje wyłącznie w SMS-ie SOS do Twoich własnych kontaktów.\n\nNa następnym ekranie wybierz „Zawsze zezwalaj”.';

  @override
  String get whyPermsBgLocation =>
      'Pobiera Twoją pozycję GPS przy wygaszonym ekranie lub aplikacji w tle — dokładnie wtedy, gdy uruchamia się SOS. Lokalizacja jest wysyłana wyłącznie w SMS-ie SOS do Twoich kontaktów; w żaden inny sposób nie opuszcza telefonu.';

  @override
  String get btnEnableBgLocation => 'Zawsze zezwalaj';

  @override
  String get permLocMissing => 'Brak uprawnienia lokalizacji';

  @override
  String get slideStopSystem => 'Przytrzymaj, aby zatrzymać wszystko';

  @override
  String get onboardingTitle => 'Skonfiguruj system bezpieczeństwa';

  @override
  String get onboardingSubtitle =>
      'Te uprawnienia są niezbędne, aby Oksigenia SOS chroniła cię w terenie.';

  @override
  String get onboardingGrant => 'Zezwól';

  @override
  String get onboardingGranted => 'Zezwolone ✓';

  @override
  String get onboardingNext => 'Dalej';

  @override
  String get onboardingFinish => 'Gotowe — otwórz aplikację';

  @override
  String get onboardingMandatory => 'Wymagane do aktywacji monitoringu';

  @override
  String get onboardingSkip => 'Pomiń';

  @override
  String get fullScreenIntentTitle => 'Alarm na ekranie blokady';

  @override
  String get fullScreenIntentBody =>
      'Pozwala alarmowi pojawić się na ekranie blokady. Bez tego alarm dźwięczy, ale ekran się nie budzi. Na Android 14+: Ustawienia → Aplikacje → Oksigenia SOS → Powiadomienia pełnoekranowe.';

  @override
  String get btnEnableFullScreenIntent => 'Włącz';

  @override
  String get pauseMonitoringSheet =>
      'Wstrzymaj cały monitoring na… (wznowi się sam)';

  @override
  String get pauseTitle => 'Monitoring wstrzymany';

  @override
  String get pauseResumeNow => 'Wznów teraz';

  @override
  String get pauseResumedMsg => 'Monitoring wznowiony';

  @override
  String get pauseHoldHint => 'Przytrzymaj, aby wstrzymać';

  @override
  String get pauseSec5 => '5 sekund';

  @override
  String get liveTrackingTitle => 'Live Tracking';

  @override
  String get liveTrackingSubtitle =>
      'Wysyła pozycję GPS przez SMS w regularnych odstępach.';

  @override
  String get liveTrackingInterval => 'Interwał wysyłki';

  @override
  String get liveTrackingShutdownReminder => 'Przypomnienie o wyłączeniu';

  @override
  String get liveTrackingNoReminder => '❌ Bez przypomnienia';

  @override
  String get liveTrackingReminder2h => '⏰ Po 2 godzinach';

  @override
  String get liveTrackingReminder3h => '⏰ Po 3 godzinach';

  @override
  String get liveTrackingReminder4h => '⏰ Po 4 godzinach';

  @override
  String get liveTrackingReminder5h => '⏰ Po 5 godzinach';

  @override
  String get liveTrackingLegalTitle => '⚠️ Koszty SMS';

  @override
  String get liveTrackingLegalBody =>
      'Live Tracking wysyła jeden SMS na interwał do głównego kontaktu. Obowiązują taryfy operatora. Wszystkie koszty SMS ponosisz wyłącznie ty.';

  @override
  String get liveTrackingActivate => 'Aktywuj tracking';

  @override
  String get liveTrackingDeactivate => 'Deaktywuj';

  @override
  String liveTrackingNextUpdate(Object time) {
    return 'Następna aktualizacja za $time';
  }

  @override
  String get liveTrackingCardTitle => 'Live Tracking aktywny';

  @override
  String get liveTrackingPausedSOS => 'Wstrzymano — SOS aktywne';

  @override
  String get liveTrackingTest1m => '🧪 1 min (test)';

  @override
  String get liveTrackingTest2m => '🧪 2 min (test)';

  @override
  String liveTrackingTestWarning(Object time) {
    return 'Tryb testowy: Live Tracking wyśle co $time.';
  }

  @override
  String get selectLanguage => 'Wybierz język';

  @override
  String get whyPermsTitle => 'Po co te uprawnienia?';

  @override
  String get whyPermsSms =>
      'Wysyła alerty awaryjne SMS-em do twoich kontaktów. Działa bez internetu.';

  @override
  String get whyPermsLocation =>
      'Dołącza współrzędne GPS do alertu, aby ratownicy wiedzieli, gdzie jesteś.';

  @override
  String get whyPermsNotifications =>
      'Pokazuje status monitoringu i pozwala anulować fałszywy alarm z ekranu blokady.';

  @override
  String get whyPermsActivity =>
      'Wykrywa wzorce ruchu, aby uniknąć fałszywych alarmów podczas chodzenia lub biegu.';

  @override
  String get whyPermsSensors =>
      'Odczytuje akcelerometr, aby wykryć siłę G upadku.';

  @override
  String get whyPermsBattery =>
      'Zapobiega wyłączaniu aplikacji przez Androida podczas monitorowania w tle.';

  @override
  String get whyPermsFullScreen =>
      'Pokazuje alarm na ekranie blokady, abyś mógł zareagować bez odblokowywania.';

  @override
  String get sentinelGreen => 'System aktywny';

  @override
  String get sentinelYellow => 'Wykryto uderzenie. Analiza…';

  @override
  String get sentinelOrange => 'Alarm nadchodzi!';

  @override
  String get sentinelRed => 'Alarm aktywny';

  @override
  String get activityProfileTitle => 'Profil aktywności';

  @override
  String get activityProfileSubtitle =>
      'Wybierz aktywność najbardziej podobną do twojej: decyduje, jakie uderzenie liczy się jako upadek i ile czasu mija do alarmu.';

  @override
  String get profileTrekking => 'Trekking / Wędrówki';

  @override
  String get profileTrekkingDesc =>
      'Domyślny. Chodzenie na zewnątrz z telefonem w kieszeni lub plecaku. Zrównoważona czułość.';

  @override
  String get profileRunning => 'Bieganie (asfalt)';

  @override
  String get profileRunningDesc =>
      'Bieganie po asfalcie lub twardej nawierzchni. Wyższy próg uderzenia (10G) i adaptacyjny detektor kadencji — radzi sobie z utrzymującym się poziomym reżimem G biegu, który łamie standardowy detektor kadencji.';

  @override
  String get profileTrailMtb => 'Trail running / MTB';

  @override
  String get profileTrailMtbDesc =>
      'Wyższy próg uderzenia i bardziej tolerancyjna kadencja — stałe wibracje na nierównym terenie powodowałyby fałszywe alarmy.';

  @override
  String get profileMountaineering => 'Alpinizm';

  @override
  String get profileMountaineeringDesc =>
      'Tak samo jak trekking, ale z dłuższym 90-sekundowym oknem obserwacji po uderzeniu, dla powolnego dochodzenia do siebie w trudnym terenie.';

  @override
  String get profileParagliding => 'Paralotniarstwo';

  @override
  String get profileParaglidingDesc =>
      'Automatyczne wykrywanie upadku jest wyłączone — akcelerometr nie potrafi niezawodnie odróżnić manewrów lotu od upadku. Ręczne SOS i monitor bezruchu pozostają aktywne.';

  @override
  String get profileKayak => 'Kajak / Sporty wodne';

  @override
  String get profileKayakDesc =>
      'Automatyczne wykrywanie upadku jest wyłączone — woda pochłania uderzenia, a ruch unoszenia się nie jest informatywny. Korzystaj z monitora bezruchu i ręcznego SOS.';

  @override
  String get profileEquitation => 'Jeździectwo';

  @override
  String get profileEquitationDesc =>
      'Automatyczne wykrywanie upadku jest wyłączone — kadencja konia (kłus, galop) zakłóca detektor ludzkiego chodu. Monitor bezruchu i ręczne SOS chronią podczas jazdy.';

  @override
  String get profileProfessional => 'Profesjonalny / Ratownictwo';

  @override
  String get profileProfessionalDesc =>
      'Wydłużone 120-sekundowe okno obserwacji do zaawansowanego użytku operacyjnego, gdy czas dochodzenia do siebie po upadku może przekraczać standardowe limity.';

  @override
  String get homeAlertSensorPermDenied => 'Brak uprawnień do czujników';

  @override
  String get homeConfirmTitleImpact => 'Wykrywanie uderzeń';

  @override
  String get homeConfirmTitleObservation => 'Obserwacja';

  @override
  String get homeConfirmTitleGps => 'Interwał GPS';

  @override
  String homeConfirmValueOn(int threshold) {
    return 'Włączone, $threshold G';
  }

  @override
  String get homeConfirmValueOff => 'Wyłączone';

  @override
  String get homeProfileNoFallWarning =>
      'Ten profil nie wykrywa upadków. Włącz Monitor bezruchu; przycisk SOS działa zawsze.';

  @override
  String get homeActionApply => 'Zastosuj';

  @override
  String get smsBeaconDistance => 'od punktu SOS.';

  @override
  String get homeBeaconBanner =>
      'Wysyłanie lokalizacji do kontaktu po SOS — dotknij, aby zatrzymać';

  @override
  String get beaconStopped => 'Powiadomienia o ruchu zatrzymane';

  @override
  String get smsLimitBanner =>
      'Za niski limit SMS: Twój SOS może nie zostać wysłany';

  @override
  String get smsLimitTitle => 'Limit SMS w Androidzie jest za niski';

  @override
  String smsLimitBody(int limit, int needed, int parts) {
    return 'Ten telefon prosi o potwierdzenie, gdy aplikacja wysyła więcej niż $limit SMS w krótkim czasie. Twój SOS wymaga $needed ($parts na kontakt): jeśli nikt nie potwierdzi, część nie zostanie wysłana.\n\nPodnieś limit do co najmniej $needed (w LineageOS: Trust → Limit wiadomości SMS) i na wszelki wypadek uruchom telefon ponownie: na niektórych telefonach zmiana działa dopiero po ponownym uruchomieniu. Albo użyj mniej kontaktów lub krótszej wiadomości niestandardowej.';
  }

  @override
  String smsLimitBodyAlways(int needed) {
    return 'Ten telefon prosi o potwierdzenie przed wysłaniem każdego SMS przez aplikację („Zawsze potwierdzaj”): jeśli nikt nie potwierdzi, Twój SOS nie zostanie wysłany.\n\nWybierz limit co najmniej $needed (w LineageOS: Trust → Limit wiadomości SMS) i na wszelki wypadek uruchom telefon ponownie: na niektórych telefonach zmiana działa dopiero po ponownym uruchomieniu.';
  }

  @override
  String get homeAlertProfileNoImpact =>
      'Brak ochrony — ten profil nie wykrywa upadków. Włącz Monitor bezruchu.';

  @override
  String get homeFallUnavailable => 'Niedostępne w tym profilu';

  @override
  String homeAlertPaused(String time) {
    return 'Wstrzymane do $time';
  }

  @override
  String get a11ySosHint =>
      'Przytrzymaj 3 sekundy, aby powiadomić swoje kontakty';

  @override
  String get a11ySosLongPress => 'wysłać SOS';

  @override
  String get a11ySosCountdown =>
      'SOS za 3 sekundy. Stuknij dwukrotnie, aby anulować.';

  @override
  String get a11yStopLabel => 'Wyłącz Oksigenia SOS';

  @override
  String get a11yStopHint =>
      'Przytrzymaj 2 sekundy. Wyłącza całe monitorowanie i zamyka aplikację.';

  @override
  String get a11yStopLongPress => 'wyłączyć monitorowanie i zamknąć aplikację';

  @override
  String get a11yStopCountdown =>
      'Wyłączenie za 2 sekundy. Stuknij dwukrotnie, aby anulować.';

  @override
  String get a11yAlarmCancelHint => 'Przytrzymaj 2 sekundy, aby anulować alarm';

  @override
  String get a11yAlarmCancelLongPress => 'anulować alarm';

  @override
  String get a11yAlarmCancelCountdown =>
      'Alarm zostanie anulowany za 2 sekundy. Stuknij dwukrotnie, aby go zachować.';

  @override
  String get a11yMotionOk => 'Czujnik ruchu działa';

  @override
  String get a11yMotionOff => 'Brak zgody na czujnik ruchu';

  @override
  String a11yBattery(int level) {
    return 'Bateria $level%';
  }

  @override
  String a11yBatteryRestricted(int level) {
    return 'Bateria $level%, ograniczona przez Androida';
  }

  @override
  String a11yGps(String meters) {
    return 'Dokładność GPS $meters m';
  }

  @override
  String get a11yGpsNone => 'GPS: brak pozycji';

  @override
  String get a11yAddContact => 'Dodaj kontakt';

  @override
  String a11yDeleteContact(String number) {
    return 'Usuń $number';
  }

  @override
  String get a11yStopTracking => 'Zatrzymaj Live Tracking';

  @override
  String get contactCheckTitle => 'Czy numer kierunkowy kraju jest poprawny?';

  @override
  String contactCheckBody(String number) {
    return 'Twój SOS zostanie wysłany na $number. Jeśli numer kierunkowy jest błędny, wpisz numer z + i kodem kraju.';
  }

  @override
  String get contactCheckSave => 'Tak, zapisz';

  @override
  String get contactCheckEdit => 'Popraw';

  @override
  String get onboardingPermLocation => 'GPS / Lokalizacja';

  @override
  String get onboardingPermNotifications => 'Powiadomienia';

  @override
  String get onboardingPermActivity => 'Aktywność fizyczna';

  @override
  String get onboardingPermSensors => 'Czujniki ruchu';

  @override
  String get onboardingSettingsLocation => 'Lokalizacja';

  @override
  String get onboardingSettingsSensors => 'Czujniki';

  @override
  String onboardingSettingsPath(String permission) {
    return 'Ustawienia → Aplikacje → Oksigenia SOS → Uprawnienia → $permission';
  }

  @override
  String get onboardingSmsStep1Done =>
      'Krok 1 gotowy: Android wyświetlił ostrzeżenie bezpieczeństwa.';

  @override
  String get onboardingSmsStep2 => '2. Otwórz Ustawienia (przycisk poniżej).';

  @override
  String get onboardingSmsStep3 =>
      '3. Dotknij ⋮ (w prawym górnym rogu) → „Zezwól na ograniczone ustawienia” → PIN.';

  @override
  String get onboardingSmsStep4 => '4. Uprawnienia → SMS → Zezwalaj.';

  @override
  String smsPlanStart(
      String start, String back, String deadline, String number) {
    return 'OKSIGENIA: wychodzę o $start i wracam o $back. Jeśli do $deadline nie dam znaku życia, zadzwoń pod $number.';
  }

  @override
  String smsPlanRoute(String note) {
    return 'Trasa: $note';
  }

  @override
  String get smsPlanStartPoint => 'Wychodzę stąd:';

  @override
  String get smsPlanNoFix => 'Brak pozycji GPS przy wyjściu.';

  @override
  String get smsPlanBack =>
      'OKSIGENIA: jestem z powrotem, wszystko w porządku.';

  @override
  String smsPlanLate(String back, String deadline, String number) {
    return 'OKSIGENIA: spóźnię się, wracam teraz o $back. Jeśli do $deadline nie dam znaku życia, zadzwoń pod $number.';
  }

  @override
  String smsCauseOverdue(String time) {
    return 'Brak powrotu: planowany powrót o $time.';
  }

  @override
  String get alertOverdueBody => 'Brak powrotu z planu wyjścia.';

  @override
  String alarmWhatOverdue(String time) {
    return 'Planowany powrót o $time';
  }

  @override
  String get planReminderTitle => 'Jesteś z powrotem?';

  @override
  String planReminderBody(String time) {
    return 'Odpowiedz przed $time, inaczej powiadomię Twoje kontakty.';
  }

  @override
  String planCardBack(String time) {
    return 'Powrót o $time';
  }

  @override
  String planCardIfNot(String time) {
    return 'Inaczej powiadomię Twoje kontakty o $time';
  }

  @override
  String get planBack => 'Jestem z powrotem';

  @override
  String get planLate30 => '+30 min';

  @override
  String get planRowTitle => 'Plan wyjścia';

  @override
  String get planRowSub => 'Twoje kontakty będą wiedzieć, kiedy wracasz';

  @override
  String get planRowAction => 'Przygotuj';

  @override
  String planOverdueTitle(String time) {
    return 'Jesteś z powrotem? Powrót był o $time';
  }

  @override
  String planAlertAt(String time, String left) {
    return 'Powiadomię Twoje kontakty o $time, za $left';
  }

  @override
  String get planSnoozedTitle =>
      'Wszystko w porządku, ale nie jesteś jeszcze z powrotem';

  @override
  String planSnoozedAsk(String time) {
    return 'Zapytam ponownie o $time';
  }

  @override
  String get planSentOne => 'Wysłano do Twojego kontaktu';

  @override
  String planSentAll(String count) {
    return 'Wysłano do Twoich kontaktów: $count';
  }

  @override
  String planSentSome(String sent, String total) {
    return 'Wysłano do $sent z $total. Do pozostałych wciąż próbuję';
  }

  @override
  String get planSentNone =>
      'Twoje kontakty jeszcze tego nie mają: wciąż próbuję';

  @override
  String get planLate => 'Spóźnię się';

  @override
  String get planLateTitle => 'O ile później?';

  @override
  String planLateOption(String add, String time) {
    return '+$add, powrót o $time';
  }

  @override
  String get planDetailCalm =>
      'Plan już działa w Twoim telefonie: jeśli nie wrócisz, alarm i tak się włączy.';

  @override
  String get planEnded => 'Plan zakończony. Wiedzą już, że wszystko w porządku';

  @override
  String get planEndedNoSignal =>
      'Plan zakończony. Dam im znać, gdy będzie zasięg';

  @override
  String get planEndedNotSent =>
      'Plan zakończony. Twoje kontakty go nie dostały.';

  @override
  String get planStopTitle => 'Masz włączony plan wyjścia';

  @override
  String get planStopBody =>
      'Jeśli zatrzymasz teraz, Twoje kontakty nie będą wiedzieć, że jesteś z powrotem.';

  @override
  String get planStopBack => 'Jestem z powrotem: powiadom i zatrzymaj';

  @override
  String get planScreenTitle => 'Plan wyjścia';

  @override
  String get planBackAtLabel => 'Powrót o';

  @override
  String planIn(String time) {
    return 'za $time';
  }

  @override
  String get planDeadlineLabel => 'Jeśli nie wrócę, alarm o';

  @override
  String get planRouteLabel => 'Trasa (opcjonalnie)';

  @override
  String get planRouteHint => 'Rysy od Morskiego Oka';

  @override
  String get planWhoLabel => 'Do kogo';

  @override
  String get planNoContacts => 'Najpierw dodaj kontakt alarmowy.';

  @override
  String get planNoneChosen => 'Wybierz co najmniej jeden kontakt';

  @override
  String get planWhatTheyGet => 'Co dostaną';

  @override
  String planSmsCount(int count) {
    return 'SMS: $count';
  }

  @override
  String get planSend => 'Wyślij plan';

  @override
  String get planSending => 'Wysyłanie…';

  @override
  String get afterOkTitle => 'Dobrze, czuwam dalej';

  @override
  String get afterOkNobody => 'Twoje kontakty nic nie dostały.';

  @override
  String get afterOkHeading =>
      'Żeby alarm nie włączył się znowu na tym postoju';

  @override
  String afterOkPause(String time) {
    return 'Wstrzymaj na $time';
  }

  @override
  String afterOkPauseUntil(String time) {
    return 'Wznowi się sam o $time';
  }

  @override
  String afterOkLonger(String time) {
    return 'Zmień na $time';
  }

  @override
  String get afterOkLongerDetail => 'Od teraz, dopóki tego nie zmienisz';

  @override
  String get afterOkKeep => 'Zostaw tak';

  @override
  String afterOkKeepDetail(String time) {
    return 'Zostaje $time';
  }

  @override
  String get afterOkAutoClose =>
      'Jeśli nic nie wybierzesz, zostanie tak, jak jest.';
}
