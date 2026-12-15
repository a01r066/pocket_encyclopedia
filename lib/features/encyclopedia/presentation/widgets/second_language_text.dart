import 'package:material_ui/material_ui.dart';

/// The same paragraph in the second language, quieter and marked with its
/// language, under the first (side-by-side reading).
class SecondLanguageText extends StatelessWidget {
  const SecondLanguageText({super.key, required this.text, required this.tag, this.heading = false});

  final String text;

  /// "EN" or "VI".
  final String tag;
  final bool heading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: scheme.tertiary.withValues(alpha: 0.6), width: 3)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$tag  ',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.tertiary,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                TextSpan(text: text),
              ],
            ),
            style: (heading ? theme.textTheme.titleSmall : theme.textTheme.bodyMedium)?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.45,
            ),
          ),
        ),
      ),
    );
  }
}
