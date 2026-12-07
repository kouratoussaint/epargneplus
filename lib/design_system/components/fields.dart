import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/engine/engine.dart';
import '../tokens.dart';
import '../theme.dart';

/// Ligne de formulaire : pictogramme dans une tuile, libellé au-dessus du champ.
class FieldRow extends StatelessWidget {
  const FieldRow({
    super.key,
    required this.label,
    required this.child,
    this.icon,
    this.iconTint,
    this.required = false,
    this.hint,
  });
  final String label;
  final Widget child;
  final IconData? icon;
  final Color? iconTint;
  final bool required;

  /// Explication courte affichée sous le champ (ex. sens d'une date).
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: c.surfaceTint, borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, color: iconTint ?? c.primary, size: 22),
              ),
            ),
            const SizedBox(width: Space.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: label),
                        if (required)
                          TextSpan(
                            text: ' *',
                            style: TextStyle(color: c.error),
                          ),
                      ],
                    ),
                    style: context.text.titleSmall,
                  ),
                ),
                child,
                if (hint != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, left: 4),
                    child: Text(hint!, style: context.text.bodySmall?.copyWith(color: c.textSecondary)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Groupage des milliers pendant la saisie (unités entières ou décimales selon la devise).
class GroupedAmountFormatter extends TextInputFormatter {
  GroupedAmountFormatter(this.currency);
  final Currency currency;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    var raw = newValue.text.replaceAll(RegExp(r'[\s  ]'), '');
    if (currency.decimals == 0) {
      raw = raw.replaceAll(RegExp(r'[^0-9]'), '');
    } else {
      raw = raw.replaceAll('.', ',').replaceAll(RegExp(r'[^0-9,]'), '');
      final i = raw.indexOf(',');
      if (i >= 0) {
        final frac = raw.substring(i + 1).replaceAll(',', '');
        raw = '${raw.substring(0, i)},${frac.length > currency.decimals ? frac.substring(0, currency.decimals) : frac}';
      }
    }
    raw = raw.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (raw.length > 16) return oldValue;
    final parts = raw.split(',');
    final intPart = parts[0];
    final b = StringBuffer();
    for (var k = 0; k < intPart.length; k++) {
      if (k > 0 && (intPart.length - k) % 3 == 0) b.write(' ');
      b.write(intPart[k]);
    }
    final text = parts.length > 1 ? '$b,${parts[1]}' : b.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Champ montant : clavier numérique, suffixe devise, format groupé, validation sous le champ.
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    required this.currency,
    this.errorText,
    this.hint,
    this.onChanged,
    this.focusNode,
    this.textInputAction = TextInputAction.next,
    this.semanticLabel,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final Currency currency;
  final String? errorText;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final FocusNode? focusNode;
  final TextInputAction textInputAction;
  final String? semanticLabel;
  final bool autofocus;

  static int? valueOf(TextEditingController c, Currency currency) => MoneyFormat.parse(c.text, currency);

  static String textFor(int? minor, Currency currency) {
    if (minor == null) return '';
    final s = MoneyFormat.format(minor, currency, withSymbol: false);
    return s.replaceAll(MoneyFormat.groupSep, ' ').replaceAll('−', '');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: semanticLabel,
      textField: true,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        autofocus: autofocus,
        keyboardType: TextInputType.numberWithOptions(decimal: currency.decimals > 0),
        textInputAction: textInputAction,
        inputFormatters: [GroupedAmountFormatter(currency)],
        style: amountStyle(context, size: 18, weight: FontWeight.w700),
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint ?? '0',
          errorText: errorText,
          suffixIcon: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: c.surfaceTint, borderRadius: BorderRadius.circular(9)),
            alignment: Alignment.center,
            width: 72,
            child: Text(currency.symbol, style: context.text.labelLarge?.copyWith(color: c.textPrimary)),
          ),
        ),
      ),
    );
  }
}

/// Champ date : date locale lisible et sélecteur.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.value,
    required this.onChanged,
    required this.first,
    required this.last,
    this.errorText,
    this.helpText,
    this.semanticLabel,
  });

  final CivilDate? value;
  final ValueChanged<CivilDate> onChanged;
  final CivilDate first;
  final CivilDate last;
  final String? errorText;
  final String? helpText;
  final String? semanticLabel;

  Future<void> _pick(BuildContext context) async {
    final init = value == null
        ? first.toDateTimeLocal()
        : CivilDate.max(first, CivilDate.min(last, value!)).toDateTimeLocal();
    final picked = await showDatePicker(
      context: context,
      initialDate: init,
      firstDate: first.toDateTimeLocal(),
      lastDate: last.toDateTimeLocal(),
      helpText: helpText,
      cancelText: 'Annuler',
      confirmText: 'Valider',
      locale: const Locale('fr'),
    );
    if (picked != null) onChanged(CivilDate.fromDateTime(picked));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = value == null ? 'Choisir une date' : DateFormatFr.dmy(value!);
    return Semantics(
      button: true,
      label: '${semanticLabel ?? 'Date'} : $text',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.field),
        onTap: () => _pick(context),
        child: InputDecorator(
          decoration: InputDecoration(
            errorText: errorText,
            suffixIcon: Icon(Icons.calendar_month_outlined, color: c.primary),
          ),
          child: Text(text, style: context.text.titleMedium),
        ),
      ),
    );
  }
}

/// Sélecteur de fréquence (liste déroulante, adaptée aux petits écrans).
class FrequencySelector extends StatelessWidget {
  const FrequencySelector({super.key, required this.value, required this.onChanged, this.allowCustom = false});
  final Frequency value;
  final ValueChanged<Frequency> onChanged;
  final bool allowCustom;

  @override
  Widget build(BuildContext context) {
    final items = Frequency.values.where((f) => allowCustom || f != Frequency.custom);
    return DropdownButtonFormField<Frequency>(
      initialValue: value,
      isExpanded: true,
      decoration: const InputDecoration(),
      style: context.text.titleMedium,
      borderRadius: BorderRadius.circular(Radii.field),
      items: [for (final f in items) DropdownMenuItem(value: f, child: Text(f.label))],
      onChanged: (f) {
        if (f != null) onChanged(f);
      },
    );
  }
}

/// Choix exclusif sous forme de puces (catégories, priorités, modes).
class ChoiceChips<T> extends StatelessWidget {
  const ChoiceChips({
    super.key,
    required this.values,
    required this.selected,
    required this.label,
    required this.onSelected,
    this.icon,
  });
  final List<T> values;
  final T selected;
  final String Function(T) label;
  final Widget Function(T)? icon;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        for (final v in values)
          ChoiceChip(
            avatar: icon?.call(v),
            label: Text(label(v)),
            selected: v == selected,
            onSelected: (_) => onSelected(v),
            materialTapTargetSize: MaterialTapTargetSize.padded,
          ),
      ],
    );
  }
}

/// Champ heure (24 h) : affichage HH:MM et sélecteur système.
class TimeField extends StatelessWidget {
  const TimeField({super.key, required this.minuteOfDay, required this.onChanged, this.errorText, this.semanticLabel});
  final int minuteOfDay;
  final ValueChanged<int> onChanged;
  final String? errorText;
  final String? semanticLabel;

  Future<void> _pick(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minuteOfDay ~/ 60, minute: minuteOfDay % 60),
      cancelText: 'Annuler',
      confirmText: 'Valider',
      helpText: 'Heure de l’opération',
      builder: (ctx, child) =>
          MediaQuery(data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (picked != null) onChanged(picked.hour * 60 + picked.minute);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = DateFormatFr.time(minuteOfDay);
    return Semantics(
      button: true,
      label: '${semanticLabel ?? 'Heure'} : $text',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(Radii.field),
        onTap: () => _pick(context),
        child: InputDecorator(
          decoration: InputDecoration(
            errorText: errorText,
            suffixIcon: Icon(Icons.schedule_rounded, color: c.primary),
          ),
          child: Text(text, style: context.text.titleMedium),
        ),
      ),
    );
  }
}
