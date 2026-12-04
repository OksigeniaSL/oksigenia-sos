import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oksigenia_sos/l10n/app_localizations.dart';
import 'package:oksigenia_sos/logic/sos_logic.dart';
import 'package:oksigenia_sos/main.dart'; 
import 'package:oksigenia_sos/screens/about_screen.dart';
import 'package:oksigenia_sos/utils/sentinel_log.dart';

class MainDrawer extends StatelessWidget {
  final SOSLogic sosLogic;

  const MainDrawer({super.key, required this.sosLogic});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Drawer(
      child: ListView(
        // padding: EdgeInsets.zero es CRÍTICO para que el color rojo suba hasta el borde superior de la pantalla
        padding: EdgeInsets.zero,
        children: [
          // 🛠️ FIX: Usamos Container en lugar de DrawerHeader para evitar el "Overflow"
          Container(
            width: double.infinity,
            color: const Color(0xFFB71C1C),
            padding: const EdgeInsets.only(
              top: 60, // Espacio seguro para la barra de estado (status bar)
              bottom: 20,
              left: 20,
              right: 20
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tu logo blanco grande (sin que corte la pantalla)
                Image.asset(
                  'assets/images/logo_white.png',
                  height: 80, 
                  width: 80,
                ),
                const SizedBox(height: 15),
                const Text(
                  "Oksigenia SOS", 
                  style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)
                ),
                const SizedBox(height: 5),
                // Screen readers said "Respira greater than Inspira…": read
                // the words, not the code-like symbols.
                Semantics(
                  label: l10n.motto
                      .replaceAll(RegExp(r'\s*>\s*'), ', ')
                      .replaceAll(';', ''),
                  excludeSemantics: true,
                  child: Text(
                    l10n.motto,
                    style: const TextStyle(color: Colors.white70, fontSize: 13)
                  ),
                ),
              ],
            ),
          ),
          
          // El resto del menú sigue igual
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.menuLanguages),
            onTap: () {
              Navigator.pop(context);
              _showLanguageDialog(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings),
            title: Text(l10n.menuSettings),
            onTap: () {
              Navigator.pop(context);
              sosLogic.openSettings(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.aboutTitle),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
          ),
          // The detector's log, for a bug report or a field test (the
          // paragliding pilot, the fall study). Android picks the app.
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.menuShareLog),
            subtitle: Text(l10n.menuShareLogSubtitle),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              Navigator.pop(context);
              bool shared = false;
              try {
                // Android sends only these scrubbed copies (cache/share), never
                // the log itself: see writeScrubbedLogCopies.
                final Directory logDir =
                    await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
                await writeScrubbedLogCopies(
                    logDir, Directory('${(await getTemporaryDirectory()).path}/share'));
                shared = await SOSLogic.platform
                        .invokeMethod<bool>('shareLog', {'title': l10n.menuShareLog}) ??
                    false;
              } catch (_) {}
              if (!shared) {
                messenger.showSnackBar(SnackBar(content: Text(l10n.shareLogEmpty)));
              }
            },
          ),

          const Divider(),
          
          ListTile(
            leading: const Icon(Icons.favorite, color: Colors.pinkAccent),
            title: Text(l10n.menuDonate),
            onTap: () {
              Navigator.pop(context);
              sosLogic.openDonation(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.alternate_email),
            title: Text(l10n.menuX),
            onTap: () => sosLogic.launchURL("https://x.com/oksigeniaX"), 
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: Text(l10n.menuInsta),
            onTap: () => sosLogic.launchURL("https://instagram.com/oksigenia"),
          ),
          ListTile(
            leading: const Icon(Icons.web),
            title: Text(l10n.menuWeb),
            onTap: () => sosLogic.launchURL("https://oksigenia.com"),
          ),
        ],
      ),
    );
  }

  void _showLanguageDialog(BuildContext context) {
    showDialog(context: context, builder: (context) => SimpleDialog(
      title: const Text('Idioma / Language'), 
      children: [
        _langOption(context, 'Deutsch', const Locale('de')),
        _langOption(context, 'English', const Locale('en')),
        _langOption(context, 'Español', const Locale('es')),
        _langOption(context, 'Français', const Locale('fr')),
        _langOption(context, 'Italiano', const Locale('it')),
        _langOption(context, 'Nederlands', const Locale('nl')),
        _langOption(context, 'Norsk bokmål', const Locale('nb')),
        _langOption(context, 'Polski', const Locale('pl')),
        _langOption(context, 'Português', const Locale('pt')),
        _langOption(context, 'Русский', const Locale('ru')),
        _langOption(context, 'Svenska', const Locale('sv')),
      ]
    ));
  }

  Widget _langOption(BuildContext context, String text, Locale locale) {
    return SimpleDialogOption(
      onPressed: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('language_code', locale.languageCode);

        if (context.mounted) {
          OksigeniaApp.setLocale(context, locale);
          Navigator.pop(context);
        }

        // El antiguo invoke('updateLanguage') no tenía handler en Sylvia: si
        // la alarma saltaba desde background antes de un resume, el SOS salía
        // en el idioma anterior. refreshConfig reenvía setConfig con los
        // textos ya en el idioma nuevo (espera 200ms al rebuild del locale).
        sosLogic.refreshConfig();
      },
      child: Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(text, style: const TextStyle(fontSize: 18))),
    );
  }
}