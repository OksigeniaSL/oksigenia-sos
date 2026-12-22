// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Oksigenia SOS';

  @override
  String get sosButton => 'SOS';

  @override
  String get statusReady => 'Protegido';

  @override
  String get statusConnecting => 'Conectando satélites...';

  @override
  String get statusLocationFixed => 'Localização fixada';

  @override
  String get statusSent => 'Alerta enviado com sucesso.';

  @override
  String get alarmSendingNow => 'Enviando alerta…';

  @override
  String get alarmSendFailed => 'SOS não enviado';

  @override
  String get btnRetry => 'Tentar novamente';

  @override
  String get statusSendFailed => '⚠️ SOS não enviado';

  @override
  String get statusSendFailedBody =>
      'Não foi possível enviar nenhum SMS. Verifique a cobertura e os contactos e tente novamente.';

  @override
  String get statusSendRetrying =>
      'Ainda não chegou a todos os contactos (sem rede?). A tentar novamente automaticamente.';

  @override
  String pauseNotifResumesIn(String time) {
    return 'Retoma em $time';
  }

  @override
  String get smsLiveTrackingHeader => '📍 RASTREAMENTO AO VIVO — Oksigenia SOS';

  @override
  String get smsLiveCheckinHeader => '✅ ESTOU BEM — Oksigenia SOS';

  @override
  String sentPartialTitle(String sent, String total) {
    return 'Alerta enviado a $sent de $total contactos';
  }

  @override
  String get sentBeaconInfo =>
      'Se te deslocares mais de 300 m, a tua nova localização é enviada aos teus contactos.';

  @override
  String get sentStopExplain =>
      'O botão abaixo para os envios de localização e as novas tentativas pendentes. Prime-o só quando estiveres em segurança.';

  @override
  String get btnSafeStop => 'Estou em segurança: avisar e parar';

  @override
  String statusError(Object error) {
    return 'Erro: $error';
  }

  @override
  String get menuWeb => 'Site Oficial';

  @override
  String get menuSupport => 'Suporte Técnico';

  @override
  String get menuLanguages => 'Idioma';

  @override
  String get menuSettings => 'Configurações';

  @override
  String get menuPrivacy => 'Privacidade e Legal';

  @override
  String get menuDonate => 'Doar';

  @override
  String get menuX => '𝕏 (Twitter)';

  @override
  String get menuInsta => 'Instagram';

  @override
  String get motto => 'Respira > Inspira > Crece;';

  @override
  String panicMessage(Object link) {
    return '🆘 *ALERTA OKSIGENIA* 🆘\n\nPreciso de ajuda urgente.\n📍 Localização: $link\n\nRespira > Inspira > Crece;';
  }

  @override
  String get settingsTitle => 'Configuração SOS';

  @override
  String get settingsLabel => 'Telefone de Emergência';

  @override
  String get settingsHint => 'Ex: +351 912 345 678';

  @override
  String get settingsSave => 'Guardar';

  @override
  String get settingsSavedMsg => 'Contacto guardado corretamente';

  @override
  String get errorNoContact => '⚠️ Configure um contacto primeiro!';

  @override
  String get autoModeLabel => 'Deteção de Quedas';

  @override
  String get autoModeDescription => 'Monitoriza impactos severos.';

  @override
  String get inactivityModeLabel => 'Monitor de Inatividade';

  @override
  String get inactivityModeDescription =>
      'Alerta si não for detectado movimento.';

  @override
  String get alertFallDetected => 'Impacto detetado!';

  @override
  String get alertFallBody => 'Queda severa detetada. Estás bem?';

  @override
  String get alertInactivityDetected => 'Inatividade detetada!';

  @override
  String get alertInactivityBody => 'Sem movimento detetado. Estás bem?';

  @override
  String get btnImOkay => 'Estou bem';

  @override
  String get disclaimerTitle => '⚠️ Aviso legal e privacidade';

  @override
  String get disclaimerText =>
      'Oksigenia SOS é uma ferramenta de apoio, não um substituto para serviços de emergência profissionais. O seu funcionamento depende de fatores externos: bateria, sinal GPS e cobertura móvel.\n\nAo activar esta aplicação, aceita que o software é fornecido \'tal como está\' e isenta os programadores de responsabilidade legal por falhas técnicas. Você é responsável pela sua própria segurança.\n\nCustos do serviço SMS: Todos os custos de mensagens são da responsabilidade del utilizador, de acordo com as tarifas do seu operador móvel. A Oksigenia não cobre nem cobra por estas mensagens.';

  @override
  String get btnAccept => 'Aceito o risco';

  @override
  String get btnDecline => 'Sair';

  @override
  String get privacyTitle => 'Termos e Privacidade';

  @override
  String get privacyPolicyContent =>
      'Política de privacidade e termos\n\n1. Sem coleta de dados\nOksigenia SOS funciona localmente. Não enviamos dados para a nuvem nem vendemos as suas informações.\n\n2. Permissões\n- Localização: Para coordenadas em caso de alerta.\n- SMS: Exclusivamente para enviar a mensagem de socorro.\n\n3. Limitação de responsabilidade\nA aplicação é entregue \'tal como está\'. Não nos responsabilizamos por falhas de cobertura ou hardware.';

  @override
  String get advSettingsTitle => 'Funções Avançadas';

  @override
  String get advSettingsSubtitle => 'Multi-contacto, Rastreio GPS...';

  @override
  String get dialogCommunityTitle => '💎 Comunidade Oksigenia';

  @override
  String get dialogCommunityBody => 'Versão Community (Grátis).';

  @override
  String get dialogStoreTitle => '🔒 Oksigenia Pro';

  @override
  String get dialogStoreBody => 'Subscreva o PRO.';

  @override
  String get btnDonate => 'Ofereça-me um café ☕';

  @override
  String get btnSubscribe => 'Subscrever';

  @override
  String get btnClose => 'Fechar';

  @override
  String get permSmsTitle => 'Perigo! Permissão SMS bloqueada';

  @override
  String get permSmsBody => 'A aplicação não pode enviar alertas.';

  @override
  String get permSmsButton => 'Ativar SMS';

  @override
  String get restrictedSettingsTitle => 'Definições Restritas';

  @override
  String get restrictedSettingsBody => 'O Android restringiu esta permissão.';

  @override
  String get contactsTitle => 'Contactos de Emergência';

  @override
  String get contactsSubtitle => 'O primeiro recebe o rastreio GPS.';

  @override
  String get contactsAddHint => 'Novo número';

  @override
  String get contactsEmpty => '⚠️ Sem contactos.';

  @override
  String get messageTitle => 'Mensagem Personalizada';

  @override
  String get messageSubtitle => 'Enviada antes das coordenadas.';

  @override
  String get messageHint => 'Ex : Diabético. Rota Norte...';

  @override
  String get trackingTitle => 'Rastreio GPS';

  @override
  String get trackingSubtitle => 'Envia posição a intervalos.';

  @override
  String get trackOff => '❌ Desactivado';

  @override
  String get track30 => '⏱️ A cada 30 min';

  @override
  String get track60 => '⏱️ A cada 1 hora';

  @override
  String get track120 => '⏱️ A cada 2 horas';

  @override
  String get inactivityTimeTitle => 'Tempo para Alerta';

  @override
  String get inactivityTimeSubtitle => 'Quanto tempo sem movimento?';

  @override
  String get ina30s => '🧪 30 seg';

  @override
  String get ina1h => '⏱️ 1 hora';

  @override
  String get ina2h => '⏱️ 2 horas';

  @override
  String get ina30m => '⏱️ 30 min';

  @override
  String get ina45m => '⏱️ 45 min';

  @override
  String get inactivityShortWarning =>
      'Com um tempo curto, o alarme pode disparar durante uma pausa ou com o telemóvel parado na mochila. Toca durante 30 s antes de avisar os seus contactos, e nesse tempo pode pará-lo.';

  @override
  String get testModeWarning => 'Modo de teste: o alarme dispara em 30 s.';

  @override
  String get toastHoldToSOS => 'Segure para SOS';

  @override
  String get donateDialogTitle => '💎 Apoie o Projeto';

  @override
  String get donateDialogBody => 'Pague-nos um café.';

  @override
  String get donateBtn => 'Doar via PayPal';

  @override
  String get donateClose => 'Fechar';

  @override
  String get alertSendingIn => 'Aviso seus contatos em';

  @override
  String get alertCancel => 'Cancelar';

  @override
  String get warningKeepAlive =>
      'Deixe a aplicação aberta em segundo plano. Se a fechar deslizando-a nas aplicações recentes, a proteção pode parar.';

  @override
  String get aboutTitle => 'Sobre';

  @override
  String get menuShareLog => 'Compartilhar registro';

  @override
  String get menuShareLogSubtitle =>
      'Para relatar um problema. Números ocultos e posições arredondadas para cerca de 100 m.';

  @override
  String get shareLogEmpty => 'Ainda não há registro.';

  @override
  String get shadowModeTitle => 'Modo de registro (beta)';

  @override
  String get shadowModeBody =>
      'Anota os impactos acima de 4 G e como terminam, com os dados do sensor, para ajustar a detecção de quedas, também na Equitação, que ainda não a tem. E a cada 2 s, se o telefone se mexe e a que velocidade você vai, para ajustar a inatividade. No Parapente, anota o voo: decolagem, pouso e se teria perguntado (ative o Monitor de Inatividade). Nunca toca e não muda o alarme. Usa o GPS, um pouco mais de bateria e até 25 MB. É enviado com “Compartilhar registro”.';

  @override
  String get homeAlertDndSilent =>
      '“Não perturbe” está silenciando tudo: o alarme não vai tocar. Toque para corrigir.';

  @override
  String get dndDialogTitle => 'O alarme não pode tocar';

  @override
  String get dndDialogBody =>
      '“Não perturbe” está em silêncio total (ou num modo que não deixa passar alarmes). Assim o Android silencia qualquer alarme, a vibração e a tela. O SMS de SOS sai mesmo assim ao fim da contagem, e a lanterna pisca durante o alarme. Deixe passar os alarmes nas configurações de “Não perturbe”.';

  @override
  String get dndOpenSettings => 'Configurações de “Não perturbe”';

  @override
  String get dndAllowAccess => 'Deixar o alarme passar';

  @override
  String get dndAccessExplain =>
      'Nesta versão do Android, o app pode passar por cima do “Não perturbe” enquanto o alarme toca, se você der a ele acesso ao “Não perturbe”.';

  @override
  String get backstopTitle => 'O Oksigenia SOS parou de vigiar';

  @override
  String get backstopBody =>
      'O Android fechou o app. Abra-o para voltar a ficar protegido.';

  @override
  String get keepAliveTitle => 'Impedir que o Android a feche';

  @override
  String get keepAliveIntro =>
      'Alguns celulares fecham apps em segundo plano mesmo com a bateria sem restrições, e a proteção para sem aviso.';

  @override
  String get keepAliveSamsung =>
      'Samsung: Configurações › Bateria › Limites de uso em segundo plano › “Apps que nunca entram em suspensão” e adicione o Oksigenia SOS. Na bateria do app, “Sem restrições”.';

  @override
  String get keepAliveXiaomi =>
      'Xiaomi, Redmi e POCO: ative o “Início automático”, ponha a economia de bateria do app em “Sem restrições” e trave-o com o cadeado nos Recentes.';

  @override
  String get keepAliveHuawei =>
      'Huawei e Honor: em “Inicialização de apps”, gerencie manualmente com os três interruptores ligados e trave-o com o cadeado nos Recentes.';

  @override
  String get keepAliveOppo =>
      'Oppo, Realme e OnePlus: permita o início automático e a atividade em segundo plano, e não otimize a bateria dele. Confira após cada atualização.';

  @override
  String get keepAliveOther =>
      'Na bateria do app, “Sem restrições”. Se usar a economia extrema, adicione-o aos apps essenciais.';

  @override
  String get keepAliveOpenSettings => 'Abrir as configurações';

  @override
  String get keepAliveUnusedOff =>
      'O Android pode pausá-lo e tirar suas permissões se você passar meses sem abri-lo.';

  @override
  String get keepAliveUnusedOk =>
      'O Android não vai pausá-lo mesmo que você não o abra.';

  @override
  String get keepAliveUnusedFix => 'Evitar';

  @override
  String get homeAlertUnusedPause =>
      'O Android pode pausar o Oksigenia se você passar meses sem abri-lo. Toque para evitar.';

  @override
  String get indicatorSensor => 'Sensor';

  @override
  String get indicatorNoSensor => 'Sem sensor';

  @override
  String get gpsSearching => 'Buscando…';

  @override
  String get gpsNoPermission => 'Sem permissão';

  @override
  String smsCauseFall(String time) {
    return 'Possível queda às $time, alarme não cancelado.';
  }

  @override
  String smsCauseInactivity(String time) {
    return 'Sem me mexer desde as $time, alarme não cancelado.';
  }

  @override
  String smsCauseManual(String time) {
    return 'Apertei SOS às $time.';
  }

  @override
  String smsOldFix(String time) {
    return 'Posição das $time, não atual:';
  }

  @override
  String get smsNoFix => 'Ainda sem posição GPS: chega assim que eu tiver.';

  @override
  String get smsWhatToDo =>
      'Me liga. Se eu não atender, liga para a emergência e passa estas coordenadas.';

  @override
  String get smsWhatToDoNoFix =>
      'Me liga. Se eu não atender, liga para a emergência.';

  @override
  String get smsTestHeader =>
      'TESTE do Oksigenia SOS, NÃO é uma emergência: não ligue para ninguém. Um alerta real fica assim:';

  @override
  String smsBatteryLow(String pct) {
    return 'OKSIGENIA: bateria em $pct%, meu celular vai desligar logo e parar de me vigiar. Não é um SOS.';
  }

  @override
  String smsLastPosition(String time) {
    return 'Última posição $time:';
  }

  @override
  String get smsNoPosition => 'Sem posição GPS.';

  @override
  String get sentYourPosition => 'Sua posição';

  @override
  String sentPositionFrom(String time) {
    return 'Sua posição às $time';
  }

  @override
  String get sentCoordinatesCopied => 'Coordenadas copiadas';

  @override
  String sentCallNumber(String number) {
    return 'Ligar para o $number';
  }

  @override
  String get welcomeDialogTitle => 'Avisar seu contato';

  @override
  String welcomeDialogBody(String number) {
    return 'Mandar para $number um SMS que explica o que vai receber se um alarme disparar e o que fazer?';
  }

  @override
  String get welcomeSend => 'Enviar';

  @override
  String get welcomeLater => 'Agora não';

  @override
  String get welcomeSent => 'Aviso enviado';

  @override
  String get welcomeFailed => 'Não foi possível enviar o aviso';

  @override
  String get smsWelcome =>
      'Oksigenia SOS: coloquei você como contato de emergência. Se eu cair e não me mexer, ou apertar SOS, você vai receber um SMS que começa com SOS OKSIGENIA com a minha posição. Então me liga; se eu não atender, liga para a emergência e passa as coordenadas. Não precisa responder.';

  @override
  String get bandProtected => 'Protegido';

  @override
  String get bandPaused => 'Em pausa';

  @override
  String get bandUnprotected => 'Sem proteção';

  @override
  String bandResumesAt(String time) {
    return 'Volta sozinha às $time';
  }

  @override
  String get bandTurnOn => 'Ative Quedas ou Inatividade';

  @override
  String get modeFalls => 'Quedas';

  @override
  String modeInactivity(String time) {
    return 'Inatividade de $time';
  }

  @override
  String modeFallsAndInactivity(String time) {
    return 'Quedas e inatividade de $time';
  }

  @override
  String toggleFallsSub(String profile, String g) {
    return '$profile, impacto de $g G';
  }

  @override
  String toggleInactivitySub(String time) {
    return 'Sem se mexer por $time';
  }

  @override
  String get warnNoContactTitle => 'Ninguém vai receber o SOS';

  @override
  String get warnNoContactWhy => 'Não há nenhum contato';

  @override
  String get warnDndTitle => 'O alarme não vai tocar';

  @override
  String get warnDndWhy => '«Não perturbe» silencia tudo';

  @override
  String warnBatteryTitle(String pct) {
    return 'Bateria em $pct%';
  }

  @override
  String get warnBatteryWhy => 'Seus contatos recebem um aviso aos 8%';

  @override
  String get verbAdd => 'Adicionar';

  @override
  String get verbFix => 'Corrigir';

  @override
  String get verbStop => 'Parar';

  @override
  String get sosHoldHint => 'Segure 3 s para pedir ajuda';

  @override
  String get holdHint => 'Mantenha pressionado';

  @override
  String get sentTitle => 'SOS enviado';

  @override
  String sentReachedOf(String sent, String total) {
    return 'Para $sent de $total contatos.';
  }

  @override
  String get sentRetryingRest => 'Continuo tentando os outros.';

  @override
  String get sentStatusSent => 'Enviado';

  @override
  String sentStatusRetrying(String time) {
    return 'Sem sinal, nova tentativa em $time';
  }

  @override
  String get sentStatusNotSent => 'Não enviado';

  @override
  String get sentCopy => 'Copiar';

  @override
  String get sentAltitude => 'altitude';

  @override
  String get sentAccuracy => 'precisão';

  @override
  String get tileBattery => 'Bateria';

  @override
  String get alarmQuestion => 'Você está bem?';

  @override
  String get alarmWhatFall => 'Um impacto forte e depois imóvel.';

  @override
  String alarmWhatInactivity(String time) {
    return 'Você não se mexe há $time.';
  }

  @override
  String get alarmWhatManual => 'Você pediu ajuda.';

  @override
  String get alarmIfNoAnswer => 'Se você não responder, aviso seus contatos em';

  @override
  String get alarmHelpNow => 'Pedir ajuda já';

  @override
  String get alarmImOk => 'Estou bem';

  @override
  String get alarmSoundsUntil => 'Toca e vibra até você responder';

  @override
  String get sentToYourContact => 'Para o seu contato.';

  @override
  String sentToAllContacts(String total) {
    return 'Para os seus $total contatos.';
  }

  @override
  String smsAllClear(String time) {
    return 'OKSIGENIA: estou bem. O SOS das $time terminou, não é preciso ajuda. Não chegarão mais avisos.';
  }

  @override
  String get verbImSafe => 'Em segurança';

  @override
  String get safeDialogTitle => 'Você está em segurança?';

  @override
  String get safeDialogBody =>
      'Aviso seus contatos de que você está bem e paro os avisos de posição.';

  @override
  String get safeDialogConfirm => 'Avisar e parar';

  @override
  String get landingQuestion => 'Você pousou bem?';

  @override
  String get landingWhat => 'Você pousou e não saiu andando.';

  @override
  String get landingWalkHint => 'Se sair andando, entendo que está tudo bem.';

  @override
  String get alertLandingBody => 'Sem resposta após o pouso.';

  @override
  String smsCauseLanding(String time) {
    return 'Sem resposta após o pouso às $time.';
  }

  @override
  String get settingsLandingTitle => 'Perguntar após o pouso (em teste)';

  @override
  String get settingsLandingBody =>
      'Após um voo, se você ficar parado ou não sair andando, pergunta se está bem. Sem resposta, avisa seus contatos. Precisa do monitor de inatividade ligado.';

  @override
  String get settingsLandingWindow => 'Tempo para responder';

  @override
  String notifAnswerWithin(String time) {
    return 'Responda em $time ou aviso seus contatos.';
  }

  @override
  String get aboutVersion => 'Versão';

  @override
  String get aboutDisclaimer => 'Aviso Legal';

  @override
  String get aboutPrivacy => 'Política de Privacidade';

  @override
  String get aboutSourceCode => 'Código-fonte (GitHub)';

  @override
  String get aboutLicenses => 'Licenças de Software';

  @override
  String get aboutDevelopedBy => 'Desenvolvido com ❤️ por Oksigenia';

  @override
  String get dialogClose => 'Fechar';

  @override
  String get permSmsText =>
      'Permissões SMS em falta. Não é possível enviar alertas.';

  @override
  String get phoneLabel => 'Telefone (ex: +351...)';

  @override
  String get btnAdd => 'Adicionar';

  @override
  String get noContacts => 'Nenhum contato configurado.';

  @override
  String get inactivityTitle => 'Tempo de Inatividade';

  @override
  String get invalidNumberWarning => 'Número inválido ou muito curto';

  @override
  String get contactMain =>
      'Contacto principal — também recebe o Rastreamento ao Vivo';

  @override
  String get inactivitySubtitle => 'Tempo sem movimento antes de pedir ajuda.';

  @override
  String get dialogPermissionTitle => 'Como ativar permissões';

  @override
  String get dialogPermissionStep1 =>
      '1. Toque em \'Ir para definições\' abaixo.';

  @override
  String get dialogPermissionStep2 =>
      '2. No novo ecrã, toque nos 3 pontos (⠇) no canto superior direito.';

  @override
  String get dialogPermissionStep3 =>
      '3. Selecione \'Permitir definições restritas\' (se visível).';

  @override
  String get dialogPermissionStep4 => '4. Volte a esta aplicação.';

  @override
  String get btnGoToSettings => 'Ir para definições';

  @override
  String get timerLabel => 'Temporizador';

  @override
  String get timerSeconds => 'seg';

  @override
  String get permSmsOk => 'Permissão SMS ativa';

  @override
  String get permSensorsOk => 'Sensores ativos';

  @override
  String get permNotifOk => 'Notificações ativas';

  @override
  String get permSmsMissing => 'Falta permissão SMS';

  @override
  String get permSensorsMissing => 'Faltam sensores';

  @override
  String get permNotifMissing => 'Faltam notificações';

  @override
  String get permOverlayMissing => 'Falta sobreposição';

  @override
  String get permDialogTitle => 'Permissão Necessária';

  @override
  String get permSmsHelpTitle => 'Ajuda SMS';

  @override
  String get permGoSettings => 'Ir para Configurações';

  @override
  String get gpsHelpTitle => 'Sobre o GPS';

  @override
  String get gpsHelpBody =>
      'A precisão depende do chip físico do seu telemóvel e da visão direta do céu.\n\nEm interiores, garagens ou túneis, o sinal de satélite é bloqueado e a localização pode ser aproximada ou nula.\n\nOksigenia tentará sempre triangular a melhor posição possível.';

  @override
  String get holdToCancel => 'Segure para cancelar';

  @override
  String get statusMonitorStopped => 'Monitor parado.';

  @override
  String get statusScreenSleep => 'Ecrã a desligar...';

  @override
  String get btnRestartSystem => 'Reiniciar sistema';

  @override
  String get smsDyingGasp => 'BATERIA <5%. A desligar sistema. Loc:';

  @override
  String get smsHelpMessage => 'AJUDA! Preciso de assistência urgente.';

  @override
  String get smsBeaconHeader =>
      'OKSIGENIA SOS - acompanhamento (NÃO é um novo alarme):';

  @override
  String get batteryDialogTitle => 'Restrição de Bateria';

  @override
  String get btnDisableBatterySaver => 'Desativar poupança';

  @override
  String get batteryDialogBody =>
      'O sistema restringe a bateria desta app. Para o SOS funcionar em segundo plano, selecione \'Sem restrições\' ou \'Não otimizar\'.';

  @override
  String get permBgLocationTitle => 'GPS em segundo plano';

  @override
  String get bgLocationDialogBody =>
      'Quando o alarme dispara, o telemóvel costuma estar no bolso com o ecrã apagado. Para que o SOS saia com a tua posição exata nesse momento, o Android exige a localização em modo «Permitir sempre».\n\nA tua localização nunca sai do telemóvel: nem internet, nem nuvem, nem rastreadores — viaja apenas dentro do SMS de SOS para os teus próprios contactos.\n\nNo ecrã seguinte, escolhe «Permitir sempre».';

  @override
  String get whyPermsBgLocation =>
      'Obtém a tua posição GPS com o ecrã apagado ou a app em segundo plano — exatamente quando um SOS dispara. A localização só é enviada dentro do SMS de SOS para os teus contactos; nunca sai do telemóvel de outra forma.';

  @override
  String get btnEnableBgLocation => 'Permitir sempre';

  @override
  String get permLocMissing => 'Falta Permissão Localização';

  @override
  String get slideStopSystem => 'Mantenha pressionado para parar tudo';

  @override
  String get onboardingTitle => 'Configurar o seu sistema de segurança';

  @override
  String get onboardingSubtitle =>
      'Estas permissões são essenciais para que o Oksigenia SOS o proteja no terreno.';

  @override
  String get onboardingGrant => 'Conceder';

  @override
  String get onboardingGranted => 'Concedido ✓';

  @override
  String get onboardingNext => 'Continuar';

  @override
  String get onboardingFinish => 'Pronto — abrir a aplicação';

  @override
  String get onboardingMandatory => 'Necessário para ativar a monitorização';

  @override
  String get onboardingSkip => 'Ignorar';

  @override
  String get fullScreenIntentTitle => 'Alarme no Ecrã Bloqueado';

  @override
  String get fullScreenIntentBody =>
      'Permite que o alarme apareça sobre o ecrã bloqueado. Sem isto, o alarme soa mas o ecrã não acende. No Android 14+: Definições → Apps → Oksigenia SOS → Notificações em ecrã completo.';

  @override
  String get btnEnableFullScreenIntent => 'Ativar';

  @override
  String get pauseMonitoringSheet =>
      'Pausar toda a monitorização durante… (retoma sozinha)';

  @override
  String get pauseTitle => 'Monitorização pausada';

  @override
  String get pauseResumeNow => 'Retomar agora';

  @override
  String get pauseResumedMsg => 'Monitorização retomada';

  @override
  String get pauseHoldHint => 'Segure para pausar';

  @override
  String get pauseSec5 => '5 segundos';

  @override
  String get liveTrackingTitle => 'Rastreamento ao Vivo';

  @override
  String get liveTrackingSubtitle =>
      'Envia a sua posição GPS por SMS em intervalos regulares.';

  @override
  String get liveTrackingInterval => 'Intervalo de envio';

  @override
  String get liveTrackingShutdownReminder => 'Lembrete de desligamento';

  @override
  String get liveTrackingNoReminder => '❌ Sem lembrete';

  @override
  String get liveTrackingReminder2h => '⏰ Após 2 horas';

  @override
  String get liveTrackingReminder3h => '⏰ Após 3 horas';

  @override
  String get liveTrackingReminder4h => '⏰ Após 4 horas';

  @override
  String get liveTrackingReminder5h => '⏰ Após 5 horas';

  @override
  String get liveTrackingLegalTitle => '⚠️ Custos de SMS';

  @override
  String get liveTrackingLegalBody =>
      'O Rastreamento ao Vivo envia um SMS por intervalo ao seu contacto principal. As tarifas do seu operador aplicam-se. É o único responsável por todos os custos de mensagens.';

  @override
  String get liveTrackingActivate => 'Ativar rastreamento';

  @override
  String get liveTrackingDeactivate => 'Desativar';

  @override
  String liveTrackingNextUpdate(Object time) {
    return 'Próxima atualização em $time';
  }

  @override
  String get liveTrackingCardTitle => 'Rastreamento ao Vivo Ativo';

  @override
  String get liveTrackingPausedSOS => 'Pausado — SOS ativo';

  @override
  String get liveTrackingTest1m => '🧪 1 min (teste)';

  @override
  String get liveTrackingTest2m => '🧪 2 min (teste)';

  @override
  String liveTrackingTestWarning(Object time) {
    return 'Modo teste: Rastreamento enviará a cada $time.';
  }

  @override
  String get selectLanguage => 'Selecionar idioma';

  @override
  String get whyPermsTitle => 'Por que essas permissões?';

  @override
  String get whyPermsSms =>
      'Envia alertas de emergência por SMS aos seus contatos. Funciona sem internet.';

  @override
  String get whyPermsLocation =>
      'Inclui coordenadas GPS no alerta para que os socorristas saibam exatamente onde você está.';

  @override
  String get whyPermsNotifications =>
      'Mostra o status de monitoramento e permite cancelar um alarme falso da tela de bloqueio.';

  @override
  String get whyPermsActivity =>
      'Detecta padrões de movimento para evitar falsos alarmes ao caminhar ou correr.';

  @override
  String get whyPermsSensors =>
      'Lê o acelerômetro para detectar a força G de uma queda.';

  @override
  String get whyPermsBattery =>
      'Impede que o Android encerre o app durante o monitoramento em segundo plano.';

  @override
  String get whyPermsFullScreen =>
      'Mostra o alarme sobre a tela de bloqueio para que você possa responder sem desbloquear.';

  @override
  String get sentinelGreen => 'Sistema ativo';

  @override
  String get sentinelYellow => 'Impacto detetado. A analisar…';

  @override
  String get sentinelOrange => 'Alerta iminente!';

  @override
  String get sentinelRed => 'Alarme ativo';

  @override
  String get activityProfileTitle => 'Perfil de atividade';

  @override
  String get activityProfileSubtitle =>
      'Escolha a atividade mais parecida com a sua: ela define qual impacto conta como queda e quanto se espera antes do alarme.';

  @override
  String get profileTrekking => 'Trekking / Caminhada';

  @override
  String get profileTrekkingDesc =>
      'Predefinição. Caminhar ao ar livre com o telemóvel no bolso ou mochila. Sensibilidade equilibrada.';

  @override
  String get profileRunning => 'Corrida (estrada)';

  @override
  String get profileRunningDesc =>
      'Corrida em asfalto ou pavimento duro. Limiar de impacto mais elevado (10G) e detetor de cadência adaptativo — gere o regime sustentado de força horizontal da corrida que quebra o detetor de cadência padrão.';

  @override
  String get profileTrailMtb => 'Trail / BTT';

  @override
  String get profileTrailMtbDesc =>
      'Limite de impacto mais alto e cadência mais permissiva — a vibração constante em terreno irregular provocaria falsos alarmes com a configuração padrão.';

  @override
  String get profileMountaineering => 'Alpinismo';

  @override
  String get profileMountaineeringDesc =>
      'Mesma base do trekking com janela de observação alargada a 90 segundos, para recuperações lentas em terreno técnico.';

  @override
  String get profileParagliding => 'Parapente';

  @override
  String get profileParaglidingDesc =>
      'A deteção automática de quedas está desativada — o acelerómetro não consegue distinguir manobras de voo de uma queda real. SOS manual e monitor de inatividade continuam ativos.';

  @override
  String get profileKayak => 'Caiaque / Desportos aquáticos';

  @override
  String get profileKayakDesc =>
      'A deteção automática de quedas está desativada — a água amortece os impactos e o movimento de flutuação não é informativo. Usa o monitor de inatividade e o SOS manual.';

  @override
  String get profileEquitation => 'Equitação';

  @override
  String get profileEquitationDesc =>
      'A deteção automática de quedas está desativada — a cadência do cavalo (trote, galope) interfere com o detetor de marcha humana. O monitor de inatividade e o SOS manual protegem-te durante a montaria.';

  @override
  String get profileProfessional => 'Profissional / Resgate';

  @override
  String get profileProfessionalDesc =>
      'Janela de observação alargada a 120 segundos para uso operacional avançado onde a recuperação após uma queda pode exceder os tempos padrão.';

  @override
  String get homeAlertSensorPermDenied => 'Permissão de sensores negada';

  @override
  String get homeConfirmTitleImpact => 'Deteção de impactos';

  @override
  String get homeConfirmTitleObservation => 'Observação';

  @override
  String get homeConfirmTitleGps => 'Intervalo GPS';

  @override
  String homeConfirmValueOn(int threshold) {
    return 'Ativado, $threshold G';
  }

  @override
  String get homeConfirmValueOff => 'Desativado';

  @override
  String get homeProfileNoFallWarning =>
      'Este perfil não deteta quedas. Ative o Monitor de Inatividade; o botão SOS funciona sempre.';

  @override
  String get homeActionApply => 'Aplicar';

  @override
  String get smsBeaconDistance => 'do ponto do SOS.';

  @override
  String get homeBeaconBanner =>
      'A enviar a tua localização ao contacto após o SOS — toca para parar';

  @override
  String get beaconStopped => 'Avisos de movimento parados';

  @override
  String get smsLimitBanner =>
      'Limite de SMS demasiado baixo: o seu SOS pode não sair';

  @override
  String get smsLimitTitle => 'O limite de SMS do Android é demasiado baixo';

  @override
  String smsLimitBody(int limit, int needed, int parts) {
    return 'Este telemóvel pede confirmação quando uma app envia mais de $limit SMS em pouco tempo. O seu SOS precisa de $needed ($parts por contacto): se ninguém confirmar, parte não será enviada.\n\nAumente o limite para pelo menos $needed (no LineageOS: Trust → Limite de mensagens SMS) e reinicie o telemóvel por precaução: em alguns telemóveis a alteração só se aplica depois de reiniciar. Ou use menos contactos ou uma mensagem personalizada mais curta.';
  }

  @override
  String smsLimitBodyAlways(int needed) {
    return 'Este telemóvel pede confirmação antes de qualquer app enviar um SMS («Confirmar sempre»): se ninguém confirmar, o seu SOS não será enviado.\n\nEscolha um limite de pelo menos $needed (no LineageOS: Trust → Limite de mensagens SMS) e reinicie o telemóvel por precaução: em alguns telemóveis a alteração só se aplica depois de reiniciar.';
  }

  @override
  String get homeAlertProfileNoImpact =>
      'Sem proteção — este perfil não deteta quedas. Ative o Monitor de Inatividade.';

  @override
  String get homeFallUnavailable => 'Indisponível neste perfil';

  @override
  String homeAlertPaused(String time) {
    return 'Em pausa até às $time';
  }

  @override
  String get a11ySosHint =>
      'Mantenha premido 3 segundos para alertar os seus contactos';

  @override
  String get a11ySosLongPress => 'enviar um SOS';

  @override
  String get a11ySosCountdown =>
      'SOS dentro de 3 segundos. Toque duas vezes para cancelar.';

  @override
  String get a11yStopLabel => 'Parar o Oksigenia SOS';

  @override
  String get a11yStopHint =>
      'Mantenha premido 2 segundos. Para toda a monitorização e fecha a app.';

  @override
  String get a11yStopLongPress => 'parar a monitorização e fechar a app';

  @override
  String get a11yStopCountdown =>
      'Para dentro de 2 segundos. Toque duas vezes para cancelar.';

  @override
  String get a11yAlarmCancelHint =>
      'Mantenha premido 2 segundos para cancelar o alerta';

  @override
  String get a11yAlarmCancelLongPress => 'cancelar o alerta';

  @override
  String get a11yAlarmCancelCountdown =>
      'O alerta é cancelado dentro de 2 segundos. Toque duas vezes para o manter.';

  @override
  String get a11yMotionOk => 'Sensor de movimento ativo';

  @override
  String get a11yMotionOff => 'Sensor de movimento sem permissão';

  @override
  String a11yBattery(int level) {
    return 'Bateria $level%';
  }

  @override
  String a11yBatteryRestricted(int level) {
    return 'Bateria $level%, restrita pelo Android';
  }

  @override
  String a11yGps(String meters) {
    return 'GPS com precisão de $meters m';
  }

  @override
  String get a11yGpsNone => 'GPS: ainda sem posição';

  @override
  String get a11yAddContact => 'Adicionar contacto';

  @override
  String a11yDeleteContact(String number) {
    return 'Apagar $number';
  }

  @override
  String get a11yStopTracking => 'Parar o rastreamento ao vivo';

  @override
  String get contactCheckTitle => 'O indicativo do país está correto?';

  @override
  String contactCheckBody(String number) {
    return 'O seu SOS será enviado para $number. Se o indicativo estiver errado, escreva o número com + e o indicativo.';
  }

  @override
  String get contactCheckSave => 'Sim, guardar';

  @override
  String get contactCheckEdit => 'Corrigir';

  @override
  String get onboardingPermLocation => 'GPS / Localização';

  @override
  String get onboardingPermNotifications => 'Notificações';

  @override
  String get onboardingPermActivity => 'Atividade física';

  @override
  String get onboardingPermSensors => 'Sensores de movimento';

  @override
  String get onboardingSettingsLocation => 'Localização';

  @override
  String get onboardingSettingsSensors => 'Sensores';

  @override
  String onboardingSettingsPath(String permission) {
    return 'Definições → Apps → Oksigenia SOS → Autorizações → $permission';
  }

  @override
  String get onboardingSmsStep1Done =>
      'Passo 1 concluído: o Android já mostrou o aviso de segurança.';

  @override
  String get onboardingSmsStep2 => '2. Abra as Definições (botão abaixo).';

  @override
  String get onboardingSmsStep3 =>
      '3. Toque em ⋮ (canto superior direito) → «Permitir definições restritas» → PIN.';

  @override
  String get onboardingSmsStep4 => '4. Autorizações → SMS → Permitir.';

  @override
  String smsPlanStart(
      String start, String back, String deadline, String number) {
    return 'OKSIGENIA: saio às $start e volto às $back. Se às $deadline você não tiver notícias minhas, ligue para o $number.';
  }

  @override
  String smsPlanRoute(String note) {
    return 'Rota: $note';
  }

  @override
  String get smsPlanStartPoint => 'Saio daqui:';

  @override
  String get smsPlanNoFix => 'Sem posição GPS na saída.';

  @override
  String get smsPlanBack => 'OKSIGENIA: voltei, estou bem.';

  @override
  String smsPlanLate(String back, String deadline, String number) {
    return 'OKSIGENIA: vou me atrasar, agora volto às $back. Se às $deadline você não tiver notícias minhas, ligue para o $number.';
  }

  @override
  String smsCauseOverdue(String time) {
    return 'Não voltei: eu devia voltar às $time.';
  }

  @override
  String get alertOverdueBody => 'Você não voltou do seu plano de saída.';

  @override
  String alarmWhatOverdue(String time) {
    return 'Não voltou: você voltaria às $time';
  }

  @override
  String get planReminderTitle => 'Você voltou?';

  @override
  String planReminderBody(String time) {
    return 'Responda antes das $time ou aviso seus contatos.';
  }

  @override
  String planCardBack(String time) {
    return 'Volto às $time';
  }

  @override
  String planCardIfNot(String time) {
    return 'Se não, aviso seus contatos às $time';
  }

  @override
  String get planBack => 'Voltei';

  @override
  String get planLate30 => '+30 min';

  @override
  String get planRowTitle => 'Plano de saída';

  @override
  String get planRowSub => 'Seus contatos saberão quando você volta';

  @override
  String get planRowAction => 'Preparar';

  @override
  String planOverdueTitle(String time) {
    return 'Você voltou? Voltaria às $time';
  }

  @override
  String planAlertAt(String time, String left) {
    return 'Aviso seus contatos às $time, daqui a $left';
  }

  @override
  String get planSnoozedTitle => 'Você está bem, mas ainda não voltou';

  @override
  String planSnoozedAsk(String time) {
    return 'Pergunto de novo às $time';
  }

  @override
  String get planSentOne => 'Enviado ao seu contato';

  @override
  String planSentAll(String count) {
    return 'Enviado aos seus $count contatos';
  }

  @override
  String planSentSome(String sent, String total) {
    return 'Enviado a $sent de $total. Continuo tentando com os outros';
  }

  @override
  String get planSentNone =>
      'Seus contatos ainda não receberam: continuo tentando';

  @override
  String get planLate => 'Vou me atrasar';

  @override
  String get planLateTitle => 'Quanto mais tarde?';

  @override
  String planLateOption(String add, String time) {
    return '+$add, volto às $time';
  }

  @override
  String get planDetailCalm =>
      'O plano já vale no seu celular: se você não voltar, o alarme dispara do mesmo jeito.';

  @override
  String get planEnded => 'Plano encerrado. Avisei que você está bem';

  @override
  String get planEndedNoSignal =>
      'Plano encerrado. Aviso assim que houver sinal';

  @override
  String get planEndedNotSent =>
      'Plano encerrado. Seus contatos não chegaram a recebê-lo.';

  @override
  String get planStopTitle => 'Você tem um plano de saída em andamento';

  @override
  String get planStopBody =>
      'Se parar agora, seus contatos não vão saber que você voltou.';

  @override
  String get planStopBack => 'Voltei: avisar e parar';

  @override
  String get planScreenTitle => 'Plano de saída';

  @override
  String get planBackAtLabel => 'Volto às';

  @override
  String planIn(String time) {
    return 'daqui a $time';
  }

  @override
  String get planDeadlineLabel => 'Se eu não voltar, aviso às';

  @override
  String get planRouteLabel => 'Rota (opcional)';

  @override
  String get planRouteHint => 'Pico da Bandeira pela Casa Queimada';

  @override
  String get planWhoLabel => 'Para quem';

  @override
  String get planNoContacts => 'Adicione primeiro um contato de emergência.';

  @override
  String get planNoneChosen => 'Escolha pelo menos um contato';

  @override
  String get planWhatTheyGet => 'O que eles recebem';

  @override
  String planSmsCount(int count) {
    return '$count SMS';
  }

  @override
  String get planSend => 'Enviar o plano';

  @override
  String get planSending => 'Enviando…';

  @override
  String get afterOkTitle => 'Certo, continuo vigiando';

  @override
  String get afterOkNobody => 'Seus contatos não receberam nada.';

  @override
  String get afterOkHeading => 'Para não tocar de novo nesta parada';

  @override
  String afterOkPause(String time) {
    return 'Pausar $time';
  }

  @override
  String afterOkPauseUntil(String time) {
    return 'Retoma sozinha às $time';
  }

  @override
  String afterOkLonger(String time) {
    return 'Passar para $time';
  }

  @override
  String get afterOkLongerDetail => 'A partir de agora, até você mudar';

  @override
  String get afterOkKeep => 'Deixar como está';

  @override
  String afterOkKeepDetail(String time) {
    return 'Continua em $time';
  }

  @override
  String get afterOkAutoClose => 'Se você não escolher nada, fica como está.';
}
