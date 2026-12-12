import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pocket_judge/constants.dart';
import 'package:pocket_judge/preferences_state.dart';
import 'package:provider/provider.dart';

const _exitDialogBackground = Color(0xff1b3143);
const _exitDialogTextStyle = TextStyle(
  color: accentOrange,
  fontFamily: spiegel,
  fontSize: 18,
  fontWeight: FontWeight.bold,
);
const _dontShowTextStyle = TextStyle(color: example, fontFamily: spiegel);

Future<void> requestAppExit(BuildContext context) async {
  final preferences = context.read<PreferencesState>();
  await preferences.initialized;
  if (!preferences.isExitConfirmationEnabled) {
    await SystemNavigator.pop();
    return;
  }
  if (!context.mounted) {
    return;
  }

  var dontShowAgain = false;
  final shouldExit = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        backgroundColor: _exitDialogBackground,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        titlePadding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
        contentPadding: const EdgeInsets.fromLTRB(8, 0, 20, 0),
        actionsPadding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
        buttonPadding: const EdgeInsets.symmetric(horizontal: 8),
        title: const Text(
          'Are you sure you want to exit Pocket Judge?',
          style: _exitDialogTextStyle,
        ),
        content: Align(
          alignment: Alignment.centerRight,
          heightFactor: 1,
          child: InkWell(
            onTap: () => setDialogState(() => dontShowAgain = !dontShowAgain),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Don't show this again", style: _dontShowTextStyle),
                const SizedBox(width: 2),
                Checkbox(
                  semanticLabel: "Don't show this again",
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  value: dontShowAgain,
                  activeColor: example,
                  checkColor: _exitDialogBackground,
                  side: const BorderSide(color: example),
                  onChanged: (value) {
                    setDialogState(() => dontShowAgain = value ?? false);
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            style: TextButton.styleFrom(
              foregroundColor: accentOrange,
              textStyle: const TextStyle(fontFamily: spiegel),
            ),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: accentOrange,
              textStyle: const TextStyle(fontFamily: spiegel),
            ),
            child: const Text('Exit'),
          ),
        ],
      ),
    ),
  );
  if (shouldExit != true) {
    return;
  }

  if (dontShowAgain) {
    await preferences.setExitConfirmationEnabled(false);
  }
  await SystemNavigator.pop();
}
