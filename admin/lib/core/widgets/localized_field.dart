import 'package:material_ui/material_ui.dart';

import '../model/localized_text.dart';

/// English and Vietnamese inputs for one piece of text, side by side on wide
/// screens. Vietnamese is optional; the app falls back to English.
class LocalizedField extends StatefulWidget {
  const LocalizedField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.maxLines = 1,
    this.requiredEn = false,
    this.helper,
    this.enabled = true,
  });

  final String label;
  final LocalizedText value;
  final ValueChanged<LocalizedText> onChanged;
  final int maxLines;
  final bool requiredEn;
  final String? helper;
  final bool enabled;

  @override
  State<LocalizedField> createState() => _LocalizedFieldState();
}

class _LocalizedFieldState extends State<LocalizedField> {
  late final _en = TextEditingController(text: widget.value.en);
  late final _vi = TextEditingController(text: widget.value.vi);

  @override
  void didUpdateWidget(LocalizedField old) {
    super.didUpdateWidget(old);
    // Values changed from outside (reordering, reverting): show them.
    if (widget.value.en != _en.text) _en.text = widget.value.en;
    if (widget.value.vi != _vi.text) _vi.text = widget.value.vi;
  }

  @override
  void dispose() {
    _en.dispose();
    _vi.dispose();
    super.dispose();
  }

  void _emit() => widget.onChanged(LocalizedText(en: _en.text, vi: _vi.text));

  @override
  Widget build(BuildContext context) {
    final multi = widget.maxLines > 1;
    final missingVi = widget.value.missingVi;
    final en = TextField(
      controller: _en,
      enabled: widget.enabled,
      minLines: multi ? 2 : 1,
      maxLines: widget.maxLines,
      onChanged: (_) => _emit(),
      decoration: InputDecoration(
        labelText: '${widget.label} · English${widget.requiredEn ? ' *' : ''}',
        helperText: widget.helper,
        errorText: widget.requiredEn && widget.value.enValue.isEmpty ? 'Required' : null,
      ),
    );
    final vi = TextField(
      controller: _vi,
      enabled: widget.enabled,
      minLines: multi ? 2 : 1,
      maxLines: widget.maxLines,
      onChanged: (_) => _emit(),
      decoration: InputDecoration(
        labelText: '${widget.label} · Tiếng Việt',
        helperText: missingVi ? 'Not translated: readers see the English' : null,
        helperStyle: missingVi ? TextStyle(color: Theme.of(context).colorScheme.tertiary) : null,
      ),
    );
    return LayoutBuilder(
      builder: (context, c) => c.maxWidth >= 640
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Expanded(child: en), const SizedBox(width: 12), Expanded(child: vi)],
            )
          : Column(children: [en, const SizedBox(height: 8), vi]),
    );
  }
}

/// A plain single-language text field that keeps in sync like [LocalizedField].
class SyncedTextField extends StatefulWidget {
  const SyncedTextField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.helper,
    this.error,
    this.enabled = true,
    this.maxLines = 1,
    this.keyboardType,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String? helper;
  final String? error;
  final bool enabled;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  State<SyncedTextField> createState() => _SyncedTextFieldState();
}

class _SyncedTextFieldState extends State<SyncedTextField> {
  late final _c = TextEditingController(text: widget.value);

  @override
  void didUpdateWidget(SyncedTextField old) {
    super.didUpdateWidget(old);
    if (widget.value != _c.text) _c.text = widget.value;
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
        controller: _c,
        enabled: widget.enabled,
        maxLines: widget.maxLines,
        keyboardType: widget.keyboardType,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          labelText: widget.label,
          helperText: widget.helper,
          errorText: widget.error,
        ),
      );
}
