import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_logo.dart';
import '../../../core/widgets/parental_gate.dart';
import '../../../l10n/l10n.dart';
import '../../encyclopedia/domain/entities/article.dart';
import '../data/fact_sharer.dart';

/// A square, branded picture of one fact, for sharing. Fixed colours (not
/// the reading theme) so it looks the same wherever it's posted.
class FactCard extends StatelessWidget {
  const FactCard({super.key, required this.label, required this.value, required this.source});

  /// Logical size; captured at 3× (1080 px).
  static const side = 360.0;

  final String label;
  final String value;

  /// The article it comes from.
  final String source;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    const ink = Color(0xFF1F2A44);
    return SizedBox.square(
      dimension: side,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFB847), Color(0xFFEE6A1A)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const AppLogo(height: 28),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      l10n.appTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: ink, fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                l10n.shareDidYouKnow,
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Color(0xFF6B5B4B), fontSize: 14),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      value,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 26,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                l10n.shareFrom(source),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Swipe through an article's key facts as cards and share one. Sharing
/// leaves the app, so it's behind the parental gate.
Future<void> showFactShareSheet(BuildContext context, {required Article article, int initial = 0}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => FactShareSheet(article: article, initial: initial),
    );

class FactShareSheet extends ConsumerStatefulWidget {
  const FactShareSheet({super.key, required this.article, this.initial = 0});

  final Article article;
  final int initial;

  @override
  ConsumerState<FactShareSheet> createState() => _FactShareSheetState();
}

class _FactShareSheetState extends ConsumerState<FactShareSheet> {
  late final _pages = PageController(initialPage: widget.initial, viewportFraction: 0.86);
  late final _keys = [for (final _ in widget.article.keyFacts) GlobalKey()];
  late int _index = widget.initial;
  bool _busy = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _share() async {
    final l10n = context.l10n;
    final box = context.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    if (!await showParentalGate(context) || !mounted) return;
    setState(() => _busy = true);
    try {
      final boundary =
          _keys[_index].currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 3);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      final fact = widget.article.keyFacts[_index];
      await ref.read(factSharerProvider).sharePng(
            bytes!.buffer.asUint8List(),
            text: l10n.shareText(fact.label, fact.value, widget.article.title),
            fileName: 'pocket-fact-${widget.article.id}-${_index + 1}.png',
            origin: origin,
          );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.shareFailed)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final facts = widget.article.keyFacts;
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.shareTitle, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            SizedBox(
              height: 300,
              child: PageView.builder(
                controller: _pages,
                itemCount: facts.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: FittedBox(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: RepaintBoundary(
                        key: _keys[i],
                        child: FactCard(
                          label: facts[i].label,
                          value: facts[i].value,
                          source: widget.article.title,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (facts.length > 1) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < facts.length; i++)
                    Container(
                      width: 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == _index ? scheme.primary : scheme.outlineVariant,
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _busy ? null : _share,
              icon: _busy
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.ios_share),
              label: Text(l10n.shareButton),
            ),
          ],
        ),
      ),
    );
  }
}
