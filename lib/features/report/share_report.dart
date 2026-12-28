import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../common/busy.dart';
import '../common/deliver_file.dart';
import 'report_pdf.dart';

Future<void> shareReport(BuildContext context, ReportData data) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final now = DateTime.now();
  try {
    final bytes = await runBusy(
        context,
        () async => buildReport(
              data,
              l10n: l10n,
              regularFont:
                  await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
              boldFont: await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
              now: now,
            ));
    // No name in it: file names show up in more places than their contents.
    final stamp = DateFormat('yyyy-MM-dd-HHmm', 'en').format(now);
    if (!context.mounted) return;
    await deliverFile(
        context, 'feverlog-report-$stamp.pdf', 'application/pdf', bytes);
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l10n.reportFailed)));
  }
}
