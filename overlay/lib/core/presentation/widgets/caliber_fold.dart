import 'package:flutter/material.dart';

/// fix26.72: shared caliber fold (extracted from trends
/// fix26.71) — long explanation prose folds behind an info
/// icon, original text retained verbatim, default hidden.
/// Graphics/numbers first, explanation one tap away; same
/// rule on guardline/diary/trends/insights.
class CaliberFold extends StatefulWidget {
  final String semanticsId;
  final Widget child;
  const CaliberFold({super.key, required this.semanticsId, required this.child});
  @override
  State<CaliberFold> createState() => _CaliberFoldState();
}

class _CaliberFoldState extends State<CaliberFold> {
  bool _open = false;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          identifier: widget.semanticsId,
          child: InkWell(
            onTap: () => setState(() => _open = !_open),
            child: Icon(
              _open ? Icons.info : Icons.info_outline,
              size: 18,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        if (_open) widget.child,
      ],
    );
  }
}
