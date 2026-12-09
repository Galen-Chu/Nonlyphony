/// S07 句卡庫（FR-17 收藏於階段 1 T1.13 實作；drift 本機資料庫已就緒）。
library;

import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabCards)),
      body: Center(child: Text(l10n.cardsEmpty)),
    );
  }
}
