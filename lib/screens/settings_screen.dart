import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:oksigenia_sos/l10n/app_localizations.dart';
import '../services/preferences_service.dart';
import '../logic/sos_logic.dart';
import '../logic/activity_profile.dart';
import '../utils/phone_utils.dart';
import '../theme/sos_theme.dart';
import 'package:oksigenia_device/oksigenia_device.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  List<String> _contacts = [];
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  int _selectedInterval = 0;
  int _selectedInactivity = 3600;
  bool _isSmsPermissionGranted = true;
  bool _isLiveTrackingActive = false;
  int _liveTrackingInterval = 30;
  int _liveTrackingShutdown = 0;
  ActivityProfile _selectedProfile = ActivityProfile.trekking;
  bool _shadowMode = false;
  bool _landingCheck = false;
  int _landingWindowS = PreferencesService.defaultLandingWindowS;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
    _checkPermissions();
    
    // No country prefix is prefilled any more. It came from the phone's
    // language, not its SIM: a Spanish user with the phone in UK English got
    // «+44» and, typing a Spanish mobile after it, an SOS to a UK number that
    // does not exist. A number without its prefix is confirmed on saving.
  }

  // A number typed without + or 00 is normalised with a country guessed from
  // the phone's language. Show the result and let the user confirm it.
  Future<bool> _confirmDialledNumber(String phone, AppLocalizations l10n) async {
    if (phone.startsWith('+') || phone.startsWith('00')) return true;
    final String dialled = normalizePhoneE164(phone);
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.contactCheckTitle),
        content: Text(l10n.contactCheckBody(dialled)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.contactCheckEdit)),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.contactCheckSave)),
        ],
      ),
    );
    return ok ?? false;
  }

  // 🛡️ VALIDADOR DE NÚMEROS
  bool _isValidPhoneNumber(String input) {
    String cleanInput = input.trim();
    if (cleanInput.isEmpty) return false;

    // 1. Regex: números, +, espacios, guiones, paréntesis y puntos — los
    // formatos habituales al pegar desde la agenda, p.ej. (555) 123-4567.
    final RegExp validCharacters = RegExp(r'^[+0-9\-\s().]+$');
    if (!validCharacters.hasMatch(cleanInput)) return false;

    // 2. Conteo de dígitos reales:
    String justDigits = cleanInput.replaceAll(RegExp(r'[^0-9]'), '');
    return justDigits.length >= 6;
  }

  // Duplicados por número real, no por string: '+34600111222' y
  // '+34 600 111 222' son el mismo contacto (y el mismo SOS duplicado).
  bool _isDuplicateContact(String phone) {
    final normalized = normalizePhoneE164(phone);
    return _contacts.any((c) => normalizePhoneE164(c) == normalized);
  }

  // 💡 NUEVO: Diálogo de ayuda para permisos restringidos (Android 13+)
  void _showPermissionGuide(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.dialogPermissionTitle), // "Cómo activar..."
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.dialogPermissionStep1),
            const SizedBox(height: 8),
            Text(l10n.dialogPermissionStep2, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(l10n.dialogPermissionStep3),
            const SizedBox(height: 8),
            Text(l10n.dialogPermissionStep4),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.dialogClose ?? "Cerrar"), // Usamos dialogClose genérico si existe, o hardcode fallback
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              openAppSettings(); // Ahora sí vamos a ajustes
            },
            child: Text(l10n.btnGoToSettings),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    
    // Auto-save on dispose only for an unambiguous number (with + or 00); the
    // normal way out (back) already asked about the others.
    String pendingPhone = _phoneController.text.trim();
    if ((pendingPhone.startsWith('+') || pendingPhone.startsWith('00')) &&
        _isValidPhoneNumber(pendingPhone) && !_isDuplicateContact(pendingPhone)) {
       PreferencesService().addContact(pendingPhone);
    }

    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    final status = await Permission.sms.status;
    setState(() {
      _isSmsPermissionGranted = status.isGranted;
    });
  }

  Future<void> _loadData() async {
    final prefs = PreferencesService();
    setState(() {
      _contacts = prefs.getContacts();
      _selectedInterval = prefs.getUpdateInterval();
      _selectedInactivity = prefs.getInactivityTime();
      _messageController.text = prefs.getSosMessage();
      _isLiveTrackingActive = prefs.getLiveTrackingEnabled();
      _liveTrackingInterval = prefs.getLiveTrackingIntervalMinutes();
      _liveTrackingShutdown = prefs.getLiveTrackingShutdownMinutes();
      _selectedProfile = prefs.getActivityProfile();
      _shadowMode = prefs.getShadowMode();
      _landingCheck = prefs.getLandingCheck();
      _landingWindowS = prefs.getLandingWindowS();
    });
  }

  Future<void> _updateActivityProfile(ActivityProfile? profile) async {
    if (profile == null) return;
    setState(() => _selectedProfile = profile);
    await PreferencesService().saveActivityProfile(profile);
    // Re-arm Sylvia with the new profile if monitoring is active.
    if (mounted) {
      final logic = Provider.of<SOSLogic>(context, listen: false);
      if (logic.isFallDetectionActive || logic.isInactivityMonitorActive) {
        logic.reapplyMonitoringConfig();
      }
    }
  }

  String _profileLabel(AppLocalizations l10n, ActivityProfile p) {
    switch (p) {
      case ActivityProfile.trekking: return l10n.profileTrekking;
      case ActivityProfile.running: return l10n.profileRunning;
      case ActivityProfile.trailMtb: return l10n.profileTrailMtb;
      case ActivityProfile.mountaineering: return l10n.profileMountaineering;
      case ActivityProfile.paragliding: return l10n.profileParagliding;
      case ActivityProfile.kayak: return l10n.profileKayak;
      case ActivityProfile.equitation: return l10n.profileEquitation;
      case ActivityProfile.professional: return l10n.profileProfessional;
    }
  }

  String _profileDescription(AppLocalizations l10n, ActivityProfile p) {
    switch (p) {
      case ActivityProfile.trekking: return l10n.profileTrekkingDesc;
      case ActivityProfile.running: return l10n.profileRunningDesc;
      case ActivityProfile.trailMtb: return l10n.profileTrailMtbDesc;
      case ActivityProfile.mountaineering: return l10n.profileMountaineeringDesc;
      case ActivityProfile.paragliding: return l10n.profileParaglidingDesc;
      case ActivityProfile.kayak: return l10n.profileKayakDesc;
      case ActivityProfile.equitation: return l10n.profileEquitationDesc;
      case ActivityProfile.professional: return l10n.profileProfessionalDesc;
    }
  }

  Future<void> _addContact() async {
    final l10n = AppLocalizations.of(context)!;

    // 1. Chequeo de Permisos
    if (!_isSmsPermissionGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ ${l10n.permSmsText}"), backgroundColor: Colors.red)
      );
      return;
    }

    String phone = _phoneController.text.trim();

    // 2. Chequeo de Validación (Usando la traducción nueva)
    if (!_isValidPhoneNumber(phone)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("⚠️ ${l10n.invalidNumberWarning}"), 
          backgroundColor: Colors.orange,
          duration: const Duration(seconds: 2),
        )
      );
      return;
    }

    // 3. Confirm the country when the number came without its prefix.
    if (!await _confirmDialledNumber(phone, l10n)) return;
    if (!mounted) return;

    // 4. Añadir si no está repetido
    if (!_isDuplicateContact(phone)) {
      setState(() {
        _contacts.add(phone);
        _phoneController.clear();
      });
      await PreferencesService().addContact(phone);
      if (mounted) await _offerWelcomeSms(phone, l10n);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Contacto duplicado / Duplicate"))
      );
    }
  }

  // Step 4: a new contact can be told what they will get if an alarm goes off
  // and what to do. An SMS, so only if the person says yes.
  Future<void> _offerWelcomeSms(String phone, AppLocalizations l10n) async {
    final bool? send = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.welcomeDialogTitle),
        content: Text(l10n.welcomeDialogBody(phone)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.welcomeLater)),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.welcomeSend)),
        ],
      ),
    );
    if (send != true || !mounted) return;
    final bool ok = await Provider.of<SOSLogic>(context, listen: false).sendWelcomeSms(phone);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(ok ? l10n.welcomeSent : l10n.welcomeFailed)));
  }

  void _removeContact(String phone) {
    setState(() {
      _contacts.remove(phone);
    });
    PreferencesService().removeContact(phone);
  }

  void _updateInterval(int? value) {
    if (value != null) {
      setState(() => _selectedInterval = value);
      PreferencesService().setUpdateInterval(value);
    }
  }

  void _updateInactivity(int? value) {
    if (value != null) {
      setState(() => _selectedInactivity = value);
      PreferencesService().setInactivityTime(value);
    }
  }

  void _saveMessage(String value) {
    PreferencesService().setSosMessage(value);
  }

  void _toggleLiveTracking(BuildContext context, AppLocalizations l10n) {
    final sosLogic = context.read<SOSLogic>();
    if (_isLiveTrackingActive) {
      sosLogic.disableLiveTracking();
      setState(() => _isLiveTrackingActive = false);
    } else {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.liveTrackingLegalTitle),
          content: Text(l10n.liveTrackingLegalBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.btnDecline),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                sosLogic.enableLiveTracking(_liveTrackingInterval, _liveTrackingShutdown);
                setState(() => _isLiveTrackingActive = true);
              },
              child: Text(l10n.liveTrackingActivate),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Leaving with a number typed but not added goes through the same check
    // as the + button (country confirmation), instead of a silent auto-save.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final pending = _phoneController.text.trim();
        if (pending.isNotEmpty &&
            _isValidPhoneNumber(pending) &&
            !_isDuplicateContact(pending)) {
          await _addContact();
          if (!mounted || _phoneController.text.trim().isNotEmpty) return;
        }
        if (mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
      appBar: AppBar(title: Text(l10n.menuSettings)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SECCION DE PERMISOS
            if (!_isSmsPermissionGranted)
              Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(8)
                ),
                child: Column(
                  children: [
                    Row(children: [
                      const Icon(Icons.error, color: Colors.red),
                      const SizedBox(width: 10),
                      Expanded(child: Text(l10n.permSmsText, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
                    ]),
                    const SizedBox(height: 10),
                    ElevatedButton.icon(
                      // 👇 AQUÍ SE ACTIVA EL TUTORIAL
                      onPressed: () => _showPermissionGuide(context),
                      icon: const Icon(Icons.settings_applications),
                      label: Text(l10n.permSmsButton),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                    )
                  ],
                ),
              ),

            Text(l10n.contactsTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: l10n.phoneLabel,
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.phone),
                    ),
                    keyboardType: TextInputType.phone,
                    onSubmitted: (_) => _addContact(),
                  ),
                ),
                const SizedBox(width: 10),
                // The icon's semantic label names the button for screen
                // readers (it had none); the tooltip shows it on a long press.
                Tooltip(
                  message: l10n.a11yAddContact,
                  excludeFromSemantics: true,
                  child: ElevatedButton(
                    onPressed: _addContact,
                    child: Icon(Icons.add, semanticLabel: l10n.a11yAddContact),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            
            // LISTA DE CONTACTOS CON JERARQUÍA VISUAL
            if (_contacts.isEmpty)
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(l10n.noContacts, style: const TextStyle(color: Colors.red)),
              )
            else
              ..._contacts.asMap().entries.map((entry) {
                int index = entry.key;
                String phone = entry.value;
                bool isPrimary = (index == 0);
                // The number the SOS will really dial: contacts are kept as
                // typed and normalised at send time, so a wrong guess (country
                // taken from the phone's language) must be visible here.
                final String dialled = normalizePhoneE164(phone);
                final bool showDialled =
                    dialled != phone.replaceAll(RegExp(r'[\s\-().]'), '');

                return Card(
                  elevation: isPrimary ? 2 : 0,
                  color: isPrimary ? Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3) : null,
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: isPrimary 
                      ? const Icon(Icons.star, color: Colors.amber, size: 28) 
                      : const Icon(Icons.person),
                    title: Text(
                      phone,
                      style: TextStyle(
                        fontWeight: isPrimary ? FontWeight.bold : FontWeight.normal,
                        fontSize: isPrimary ? 18 : 16,
                      ),
                    ),
                    subtitle: (isPrimary || showDialled)
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (isPrimary)
                              Text(l10n.contactMain, style: TextStyle(color: Colors.amber[800], fontSize: 12)),
                            if (showDialled)
                              Text('→ $dialled', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                          ],
                        )
                      : null,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: l10n.a11yDeleteContact(phone),
                      onPressed: () => _removeContact(phone),
                    ),
                  ),
                );
              }),

            const Divider(height: 40),

            Text(l10n.messageTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(l10n.messageSubtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)), 
            const SizedBox(height: 10),
            TextField(
              controller: _messageController,
              decoration: InputDecoration(
                // labelText names the field for screen readers once it holds a
                // message (the hint is only read while it is empty).
                labelText: l10n.messageTitle,
                // Keep the example visible while the field is empty.
                floatingLabelBehavior: FloatingLabelBehavior.always,
                hintText: l10n.messageHint,
                border: const OutlineInputBorder(),
              ),
              onChanged: _saveMessage,
              maxLines: 3,
            ),

            const Divider(height: 40),

            Text(l10n.activityProfileTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(l10n.activityProfileSubtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<ActivityProfile>(
                  value: _selectedProfile,
                  isExpanded: true,
                  items: ActivityProfile.values.map((p) => DropdownMenuItem(
                    value: p,
                    child: Text(_profileLabel(l10n, p)),
                  )).toList(),
                  onChanged: _updateActivityProfile,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _profileDescription(l10n, _selectedProfile),
              style: const TextStyle(fontSize: 12, color: Colors.white70, fontStyle: FontStyle.italic),
            ),

            // The landing check (issue #14, step 6): only in Paragliding, off
            // until the pilot's flights tune it, and hidden until then.
            if (PreferencesService.landingCheckReleased &&
                _selectedProfile == ActivityProfile.paragliding) ...[
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsLandingTitle, style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(l10n.settingsLandingBody, style: const TextStyle(fontSize: 13)),
                value: _landingCheck,
                onChanged: (v) async {
                  setState(() => _landingCheck = v);
                  await PreferencesService().saveLandingCheck(v);
                  try { FlutterBackgroundService().invoke('landingConfig'); } catch (_) {}
                },
              ),
              if (_landingCheck) ...[
                const SizedBox(height: 4),
                Text(l10n.settingsLandingWindow, style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 6),
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 120, label: Text('2 min')),
                    ButtonSegment(value: 300, label: Text('5 min')),
                  ],
                  selected: {_landingWindowS},
                  onSelectionChanged: (sel) async {
                    final int v = sel.first;
                    setState(() => _landingWindowS = v);
                    await PreferencesService().saveLandingWindowS(v);
                    try { FlutterBackgroundService().invoke('landingConfig'); } catch (_) {}
                  },
                ),
              ],
            ],

            const Divider(height: 40),

            Text(l10n.inactivityTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(l10n.inactivitySubtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _selectedInactivity,
                  isExpanded: true,
                  items: [
                    const DropdownMenuItem(value: 30, child: Text("TEST (30s)", style: TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold))),
                    DropdownMenuItem(value: 1800, child: Text(l10n.ina30m)),
                    DropdownMenuItem(value: 2700, child: Text(l10n.ina45m)),
                    DropdownMenuItem(value: 3600, child: Text(l10n.ina1h)),
                    DropdownMenuItem(value: 7200, child: Text(l10n.ina2h)),
                  ],
                  onChanged: _updateInactivity,
                ),
              ),
            ),
            // Under 1 h, a break or the phone left in the bag is enough to set
            // it off (the pilot asked for shorter times, 12-12): say so here, so
            // it does not come as a surprise.
            if (_selectedInactivity >= 60 && _selectedInactivity < 3600) ...[
              const SizedBox(height: 10),
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.warning_amber_rounded, color: SosColors.of(context).unprotected, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(l10n.inactivityShortWarning, style: const TextStyle(fontSize: 13)),
                ),
              ]),
            ],
            
            const Divider(height: 40),

            Text(l10n.liveTrackingTitle, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            Text(l10n.liveTrackingSubtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
            const SizedBox(height: 14),

            // Interval selector
            Text(l10n.liveTrackingInterval, style: const TextStyle(fontSize: 14, color: Colors.white70)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _liveTrackingInterval,
                  isExpanded: true,
                  items: [
                    DropdownMenuItem(value: 1, child: Text(l10n.liveTrackingTest1m, style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold))),
                    DropdownMenuItem(value: 2, child: Text(l10n.liveTrackingTest2m, style: const TextStyle(color: Colors.deepOrange, fontWeight: FontWeight.bold))),
                    DropdownMenuItem(value: 30, child: Text(l10n.track30)),
                    DropdownMenuItem(value: 60, child: Text(l10n.track60)),
                    DropdownMenuItem(value: 120, child: Text(l10n.track120)),
                  ],
                  onChanged: _isLiveTrackingActive ? null : (v) {
                    if (v != null) setState(() => _liveTrackingInterval = v);
                  },
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Shutdown reminder selector
            Text(l10n.liveTrackingShutdownReminder, style: const TextStyle(fontSize: 14, color: Colors.white70)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _liveTrackingShutdown,
                  isExpanded: true,
                  items: [
                    DropdownMenuItem(value: 0, child: Text(l10n.liveTrackingNoReminder)),
                    DropdownMenuItem(value: 120, child: Text(l10n.liveTrackingReminder2h)),
                    DropdownMenuItem(value: 180, child: Text(l10n.liveTrackingReminder3h)),
                    DropdownMenuItem(value: 240, child: Text(l10n.liveTrackingReminder4h)),
                    DropdownMenuItem(value: 300, child: Text(l10n.liveTrackingReminder5h)),
                  ],
                  onChanged: _isLiveTrackingActive ? null : (v) {
                    if (v != null) setState(() => _liveTrackingShutdown = v);
                  },
                ),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(_isLiveTrackingActive ? Icons.stop_circle : Icons.play_circle_filled),
                label: Text(_isLiveTrackingActive ? l10n.liveTrackingDeactivate : l10n.liveTrackingActivate),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isLiveTrackingActive ? Colors.red[700] : Colors.blueAccent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: _contacts.isEmpty
                    ? null
                    : () => _toggleLiveTracking(context, l10n),
              ),
            ),

            const Divider(height: 40),

            // Keep the app alive on this brand (26-11 study, B4-6): its own
            // advice and screen, and the hibernation switch. Rebuilt with the
            // logic, which the health check refreshes when the person comes
            // back from the system settings.
            Consumer<SOSLogic>(builder: (context, logic, _) {
              final String advice = switch (logic.brand) {
                KeepAliveBrand.samsung => l10n.keepAliveSamsung,
                KeepAliveBrand.xiaomi => l10n.keepAliveXiaomi,
                KeepAliveBrand.huawei => l10n.keepAliveHuawei,
                KeepAliveBrand.oppo => l10n.keepAliveOppo,
                KeepAliveBrand.other => l10n.keepAliveOther,
              };
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.keepAliveTitle,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text(l10n.keepAliveIntro,
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 10),
                  Text(advice, style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.battery_saver_outlined),
                    label: Text(l10n.keepAliveOpenSettings),
                    onPressed: () => logic.openBrandBatterySettings(),
                  ),
                  const SizedBox(height: 8),
                  Row(children: [
                    Icon(logic.unusedExempt ? Icons.check_circle_outline : Icons.warning_amber_rounded,
                        color: logic.unusedExempt ? Colors.green : Colors.orangeAccent, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                          logic.unusedExempt ? l10n.keepAliveUnusedOk : l10n.keepAliveUnusedOff,
                          style: const TextStyle(fontSize: 13)),
                    ),
                    if (!logic.unusedExempt)
                      TextButton(
                          onPressed: () => logic.openUnusedAppSettings(),
                          child: Text(l10n.keepAliveUnusedFix)),
                  ]),
                ],
              );
            }),

            const Divider(height: 40),

            // Record mode: a 4 G detector that never sounds, for the detector
            // study (lib/detector/shadow_recorder.dart). Sylvia picks the change
            // up on the next setMonitoring.
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.shadowModeTitle,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(l10n.shadowModeBody,
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ),
              value: _shadowMode,
              onChanged: (v) async {
                setState(() => _shadowMode = v);
                await PreferencesService().saveShadowMode(v);
                if (!mounted) return;
                final logic = Provider.of<SOSLogic>(context, listen: false);
                if (logic.isFallDetectionActive || logic.isInactivityMonitorActive) {
                  logic.reapplyMonitoringConfig();
                }
              },
            ),

            const SizedBox(height: 50),
          ],
        ),
      ),
    ));
  }
}
