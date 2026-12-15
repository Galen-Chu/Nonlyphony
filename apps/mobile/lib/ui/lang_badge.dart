/// 語言代碼徽章（NFR-12：顏色不可單獨承載意義，須同時顯示代碼文字）。
library;

import 'package:material_ui/material_ui.dart';

import '../design/tokens.dart';

class LangBadge extends StatelessWidget {
  const LangBadge({super.key, required this.style});

  final LangStyle style;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? style.dark : style.light;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: accent),
        borderRadius: BorderRadius.circular(Radii.pill),
      ),
      child: Text(
        style.badge,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: accent),
      ),
    );
  }
}
