import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_colors.dart';
import '../../services/api_service.dart';
import '../../services/api_errors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool? _registrationEnabled;
  bool? _emailVerificationEnabled;
  bool _loading  = true;
  bool _saving   = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiService.instance.getSettings();
      if (mounted) {
        setState(() {
          _registrationEnabled       = data['registrationEnabled']      as bool? ?? false;
          _emailVerificationEnabled  = data['emailVerificationEnabled'] as bool? ?? false;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _error = friendlyError(e); _loading = false; });
    }
  }

  Future<void> _toggle({bool? registrationEnabled, bool? emailVerificationEnabled}) async {
    setState(() => _saving = true);
    try {
      final data = await ApiService.instance.updateSettings(
        registrationEnabled: registrationEnabled,
        emailVerificationEnabled: emailVerificationEnabled,
      );
      if (mounted) {
        setState(() {
          _registrationEnabled      = data['registrationEnabled']      as bool? ?? _registrationEnabled;
          _emailVerificationEnabled = data['emailVerificationEnabled'] as bool? ?? _emailVerificationEnabled;
          _saving = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(friendlyError(e))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = RoleColorsProvider.of(context);

    return Scaffold(
      backgroundColor: c.bg0,
      body: SafeArea(
        child: Column(children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.borderSubtle)),
            ),
            child: const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Podešavanja',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500, letterSpacing: -0.4),
              ),
            ),
          ),

          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            Expanded(
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(_error!, style: TextStyle(fontSize: 13, color: AppColors.danger)),
                  const SizedBox(height: 16),
                  OutlinedButton(onPressed: _load, child: const Text('Pokušaj ponovo')),
                ]),
              ),
            )
          else
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                children: [
                  _sectionLabel('REGISTRACIJA', c),
                  _settingRow(
                    title: 'Omogući registraciju',
                    desc: 'Korisnici mogu kreirati nalog putem /register ili mobilne aplikacije.',
                    value: _registrationEnabled ?? false,
                    enabled: !_saving,
                    onChanged: (v) => _toggle(registrationEnabled: v),
                    c: c,
                  ),
                  const SizedBox(height: 20),
                  _sectionLabel('EMAIL VERIFIKACIJA', c),
                  _settingRow(
                    title: 'Verifikacija email adrese',
                    desc: 'Novi korisnici moraju potvrditi email pre prijave.',
                    value: _emailVerificationEnabled ?? false,
                    enabled: !_saving,
                    onChanged: (v) => _toggle(emailVerificationEnabled: v),
                    c: c,
                  ),
                ],
              ),
            ),
        ]),
      ),
    );
  }

  Widget _sectionLabel(String label, RoleColors c) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        label,
        style: GoogleFonts.jetBrainsMono(fontSize: 10, color: c.textTertiary, letterSpacing: 1.4),
      ),
    );
  }

  Widget _settingRow({
    required String title,
    required String desc,
    required bool value,
    required bool enabled,
    required ValueChanged<bool> onChanged,
    required RoleColors c,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.bg1,
        border: Border.all(color: c.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: c.textPrimary)),
            const SizedBox(height: 4),
            Text(desc,
              style: TextStyle(fontSize: 11, color: c.textTertiary, height: 1.4)),
          ]),
        ),
        const SizedBox(width: 12),
        Switch(
          value: value,
          onChanged: enabled ? onChanged : null,
          activeThumbColor: AppColors.adminAccent,
          activeTrackColor: AppColors.adminAccent.withValues(alpha: 0.4),
        ),
      ]),
    );
  }
}
