import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:matumizi/src/theme/theme_x.dart';

/// A word or phrase of a [LinkedText] that opens something when tapped.
class TextLink {
  const TextLink(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;
}

/// A translated sentence with some words as links, e.g. "By continuing, you
/// accept the terms of use and the privacy policy."
///
/// [sentence] receives one marker per link and returns the sentence with
/// the markers where the links go: `(m) => l10n.legalNotice(m[0], m[1])`.
/// The translation decides the word order, the links keep their place.
class LinkedText extends StatefulWidget {
  const LinkedText({
    super.key,
    required this.sentence,
    required this.links,
    this.style,
    this.textAlign = TextAlign.start,
  });

  final String Function(List<String> markers) sentence;
  final List<TextLink> links;
  final TextStyle? style;
  final TextAlign textAlign;

  @override
  State<LinkedText> createState() => _LinkedTextState();
}

class _LinkedTextState extends State<LinkedText> {
  // Characters from Unicode's private use area: never in a translation.
  static String _marker(int i) => '\u{E000}$i\u{E001}';
  static final _markers = RegExp('\u{E000}(\\d+)\u{E001}');

  final _recognizers = <TapGestureRecognizer>[];

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  TapGestureRecognizer _recognizer(int i) {
    while (_recognizers.length <= i) {
      _recognizers.add(TapGestureRecognizer());
    }
    return _recognizers[i]..onTap = widget.links[i].onTap;
  }

  @override
  Widget build(BuildContext context) {
    final linkStyle = TextStyle(
      color: context.palette.brand,
      fontWeight: FontWeight.w600,
      decoration: TextDecoration.underline,
      decorationColor: context.palette.brand,
    );
    final text = widget.sentence([
      for (var i = 0; i < widget.links.length; i++) _marker(i),
    ]);

    final spans = <InlineSpan>[];
    var start = 0;
    for (final match in _markers.allMatches(text)) {
      if (match.start > start) {
        spans.add(TextSpan(text: text.substring(start, match.start)));
      }
      final i = int.parse(match.group(1)!);
      spans.add(
        TextSpan(
          text: widget.links[i].label,
          style: linkStyle,
          recognizer: _recognizer(i),
        ),
      );
      start = match.end;
    }
    if (start < text.length) spans.add(TextSpan(text: text.substring(start)));

    return Text.rich(
      TextSpan(children: spans),
      style: widget.style,
      textAlign: widget.textAlign,
    );
  }
}
