/// 伺服器網址輸入與驗證（FR-26）：首次設定、設定頁與未設定提示共用。
library;

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/nonlyphony_api.dart';
import '../design/tokens.dart';
import '../l10n/generated/app_localizations.dart';
import '../state/session.dart';

const _probeTimeout = Duration(seconds: 10);

/// 網址欄位＋驗證按鈕；驗證成功才寫入設定並呼叫 [onConnected]。
class ServerUrlForm extends ConsumerStatefulWidget {
  const ServerUrlForm({
    super.key,
    required this.submitLabel,
    required this.failedMessage,
    required this.dismissLabel,
    required this.onDismiss,
    required this.onConnected,
    this.initialUrl = '',
  });

  final String submitLabel;
  final String failedMessage;
  final String dismissLabel;
  final VoidCallback onDismiss;
  final void Function(String url, ServerInfo info) onConnected;
  final String initialUrl;

  @override
  ConsumerState<ServerUrlForm> createState() => _ServerUrlFormState();
}

class _ServerUrlFormState extends ConsumerState<ServerUrlForm> {
  late final _controller = TextEditingController(text: widget.initialUrl);
  bool _failed = false;
  bool _checking = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _validate() async {
    final url = normalizeServerUrl(_controller.text);
    if (url == null) {
      setState(() => _failed = true);
      return;
    }
    setState(() {
      _checking = true;
      _failed = false;
    });
    try {
      final info = await ref.read(serverProbeProvider)(url).timeout(_probeTimeout);
      if (!mounted) return; // 驗證期間已離開：不套用
      await ref.read(serverSwitchProvider).apply(url, info);
      if (!mounted) return;
      setState(() => _checking = false);
      widget.onConnected(url, info);
    } catch (_) {
      // 含 TypeError：網址可連但不是 Nonlyphony 伺服器時，回應格式不符
      if (!mounted) return;
      setState(() {
        _checking = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          keyboardType: TextInputType.url,
          autocorrect: false,
          enableSuggestions: false,
          decoration: InputDecoration(
            hintText: l10n.serverUrlHint,
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (_) => _checking ? null : _validate(),
        ),
        if (_failed)
          Padding(
            padding: const EdgeInsets.only(top: Spacing.sm),
            child: Text(
              widget.failedMessage,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          ),
        const SizedBox(height: Spacing.md),
        Align(
          alignment: Alignment.centerRight,
          child: Wrap(
            spacing: Spacing.sm,
            children: [
              TextButton(onPressed: widget.onDismiss, child: Text(widget.dismissLabel)),
              FilledButton(
                onPressed: _checking ? null : _validate,
                child: Text(_checking ? l10n.phrasebookLoading : widget.submitLabel),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// FR-26.AC-1：切換伺服器對話框；成功後以 SnackBar 告知。
Future<void> showServerDialog(BuildContext context) => showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext);
        return AlertDialog(
          title: Text(l10n.serverSwitch),
          scrollable: true,
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Consumer(
                builder: (_, ref, _) => Text(currentServerLabel(l10n, ref)),
              ),
              const SizedBox(height: Spacing.md),
              ServerUrlForm(
                submitLabel: l10n.serverValidate,
                failedMessage: l10n.serverValidateFailed,
                dismissLabel: l10n.cancel,
                onDismiss: () => Navigator.of(dialogContext).pop(),
                onConnected: (url, info) {
                  Navigator.of(dialogContext).pop();
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.serverSwitched(info.name ?? url))),
                  );
                },
              ),
            ],
          ),
        );
      },
    );

/// 「目前: 網址」；未設定時顯示「尚未設定」。
String currentServerLabel(AppLocalizations l10n, WidgetRef ref) {
  final current =
      ref.watch(serverConfiguredProvider) ? ref.watch(apiBaseUrlProvider) : l10n.serverNotSet;
  return '${l10n.serverCurrent}: $current';
}

/// 未設定伺服器時的提示；已設定則不佔空間。
class ServerMissingBanner extends ConsumerWidget {
  const ServerMissingBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(serverConfiguredProvider)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: Spacing.lg),
      child: ListTile(
        leading: const Icon(Icons.dns_outlined),
        title: Text(l10n.serverMissing),
        trailing: TextButton(
          onPressed: () => showServerDialog(context),
          child: Text(l10n.serverSetUp),
        ),
      ),
    );
  }
}
