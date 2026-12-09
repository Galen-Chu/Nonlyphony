/// S02 翻譯首頁（FR-04 輸入；翻譯呼叫於階段 1 T1.06 接上）。
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/settings.dart';
import 'results_screen.dart';
import 'lang_badge.dart';

class TranslateScreen extends ConsumerStatefulWidget {
  const TranslateScreen({super.key});

  @override
  ConsumerState<TranslateScreen> createState() => _TranslateScreenState();
}

class _TranslateScreenState extends ConsumerState<TranslateScreen> {
  static const maxLength = 200; // FR-04.AC-2
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsProvider);
    final length = _controller.value.text.characters.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.tabTranslate),
        actions: [
          // 右上：目前目標語言縮圖（點擊進設定）
          IconButton(
            tooltip: l10n.settingsTargets,
            onPressed: () => Navigator.of(context).pushNamed('/settings'),
            icon: Row(children: [for (final code in settings.targets.take(3)) LangBadge(style: langStyleOf(code))]),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _controller,
              maxLength: maxLength,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: l10n.inputHint,
                border: const OutlineInputBorder(),
                counterText: l10n.charCount(length),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: Spacing.md),
            FilledButton(
              // T1.06：送出 → S03 多語結果（SSE 串流）
              onPressed: length >= 1
                  ? () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ResultsScreen(text: _controller.text),
                        ),
                      )
                  : null,
              child: Text(l10n.translateButton),
            ),
            const SizedBox(height: Spacing.xl),
            Text(l10n.machineGeneratedNotice,
                style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
