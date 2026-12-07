import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/services.dart';
import '../../../core/engine/engine.dart';
import '../../../core/prefs/app_prefs.dart';
import '../../../design_system/design_system.dart';

/// Configuration : prénom facultatif, devise, thème, rappels opt-in. Aucun compte.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});
  @override
  ConsumerState<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends ConsumerState<SetupScreen> {
  final _name = TextEditingController();
  String _currency = 'XOF';
  ThemeMode _theme = ThemeMode.system;
  bool _reminders = false;
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);

  @override
  void initState() {
    super.initState();
    final p = ref.read(prefsProvider);
    _name.text = p.firstName ?? '';
    _currency = p.currency;
    _theme = p.themeMode;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _done() async {
    var reminders = _reminders;
    if (reminders) {
      reminders = await ref.read(reminderServiceProvider).requestPermission();
      if (!reminders && mounted) {
        showAppSnack(
          context,
          'Notifications refusées',
          detail: 'Votre calendrier reste disponible. Vous pourrez les activer dans les paramètres Android.',
        );
      }
    }
    final name = _name.text.trim();
    await ref
        .read(prefsProvider.notifier)
        .update(
          (p) => p.copyWith(
            setupDone: true,
            onboardingDone: true,
            firstName: name.isEmpty ? null : (name.length > 40 ? name.substring(0, 40) : name),
            clearFirstName: name.isEmpty,
            currency: _currency,
            themeMode: _theme,
            reminderHour: _time.hour,
            reminderMinute: _time.minute,
            remindersDefault: reminders,
          ),
        );
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screenH, Space.md, Space.screenH, Space.xl),
          children: [
            const Center(child: AppLogo(variant: LogoVariant.wordmark, height: 40)),
            const SizedBox(height: Space.lg),
            Semantics(header: true, child: Text('Configuration', style: context.text.displaySmall)),
            const SizedBox(height: Space.xxs),
            Text(
              'Tout est facultatif et reste sur votre téléphone. Aucun compte n’est nécessaire.',
              style: context.text.bodyMedium,
            ),
            const SizedBox(height: Space.lg),
            FieldRow(
              label: 'Prénom (facultatif)',
              icon: Icons.person_outline_rounded,
              child: TextField(
                controller: _name,
                maxLength: 40,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'Ex. Awa', counterText: ''),
              ),
            ),
            FieldRow(
              label: 'Devise par défaut',
              icon: Icons.payments_outlined,
              child: DropdownButtonFormField<String>(
                initialValue: _currency,
                isExpanded: true,
                items: [
                  for (final c in Currency.all)
                    DropdownMenuItem(value: c.code, child: Text('${c.label} (${c.symbol})')),
                ],
                onChanged: (v) => setState(() => _currency = v ?? 'XOF'),
              ),
            ),
            FieldRow(
              label: 'Thème',
              icon: Icons.contrast_rounded,
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('Système')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Clair')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Sombre')),
                ],
                selected: {_theme},
                onSelectionChanged: (s) {
                  setState(() => _theme = s.first);
                  ref.read(prefsProvider.notifier).update((p) => p.copyWith(themeMode: s.first));
                },
              ),
            ),
            SectionCard(
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _reminders,
                    onChanged: (v) => setState(() => _reminders = v),
                    title: const Text('Rappels d’épargne'),
                    subtitle: const Text(
                      'Notifications locales discrètes, sans montant par défaut. Désactivées tant que vous ne les activez pas.',
                    ),
                  ),
                  if (_reminders)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.schedule_rounded),
                      title: const Text('Heure des rappels'),
                      trailing: Text(_time.format(context), style: context.text.titleMedium),
                      onTap: () async {
                        final t = await showTimePicker(context: context, initialTime: _time);
                        if (t != null) setState(() => _time = t);
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: Space.xl),
            AppButton(label: 'Terminer', icon: Icons.check_rounded, onPressed: _done),
          ],
        ),
      ),
    );
  }
}
