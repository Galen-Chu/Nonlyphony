/// S06 複習（FR-18/19：FSRS 排程與三種題型於階段 1 T1.14/T1.15 實作）。
library;

import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';

class ReviewScreen extends StatelessWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tabReview)),
      body: Center(child: Text(l10n.reviewEmpty)),
    );
  }
}
