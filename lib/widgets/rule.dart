import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pocket_judge/constants.dart';
import 'package:pocket_judge/core_rules/rule.dart';
import 'package:pocket_judge/utils/extensions/context_extensions.dart';

class RuleWidget extends StatelessWidget {
  const RuleWidget({
    super.key,
    required this.model,
    required this.callback,
    this.shouldIndent = true,
  });

  final RuleModel model;
  final Function callback;
  final bool shouldIndent;

  String _getParentRule() {
    final fragments = model.number.split('.');
    final parentRuleNumber = fragments
        .take(math.min(2, fragments.length))
        .join('.');

    return parentRuleNumber.endsWith('.')
        ? parentRuleNumber
        : '$parentRuleNumber.';
  }

  double countCharacters(String text, String charToCount) {
    double count = 0;
    for (final c in text.characters) {
      if (c == charToCount) {
        count++;
      }
    }
    return count;
  }

  String _addFormattingLineBreaks(String text) {
    final formattingPattern = RegExp(
      r'[ \t]*(?:Example:|See [Rr]ule \d+(?:\.?[\w\d]\.?)+)',
    );
    return text.replaceAllMapped(formattingPattern, (match) {
      final marker = match.group(0)!.trimLeft();
      if (match.start == 0 || text[match.start - 1] == '\n') {
        return marker;
      }
      return '\n$marker';
    });
  }

  List<TextRange> _getFormattedRanges(String text) {
    final matches = RegExp(
      r'Example:|See [Rr]ule \d+(?:\.?[\w\d]\.?)+',
    ).allMatches(text).toList();
    return [
      for (var i = 0; i < matches.length; i++)
        TextRange(
          start: matches[i].start,
          end: i + 1 < matches.length
              ? matches[i + 1].start -
                    (text[matches[i + 1].start - 1] == '\n' ? 1 : 0)
              : text.length,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final text = _addFormattingLineBreaks(model.text.trimRight());
    final formattedRanges = _getFormattedRanges(text);
    final bodyStyle = context.textTheme.bodyMedium!;
    final exampleStyle = bodyStyle.copyWith(
      color: example,
      fontSize: (bodyStyle.fontSize ?? 14) - 1,
    );

    TextRange? getExampleRange(int position) {
      for (final range in formattedRanges) {
        if (range.start <= position && position < range.end) {
          return range;
        }
      }
      return null;
    }

    void addTextFragments(List<TextSpan> fragments, int start, int end) {
      var position = start;
      while (position < end) {
        final range = getExampleRange(position);
        var fragmentEnd = end;
        if (range != null && range.end < fragmentEnd) {
          fragmentEnd = range.end;
        } else if (range == null) {
          for (final candidate in formattedRanges) {
            if (candidate.start > position && candidate.start < fragmentEnd) {
              fragmentEnd = candidate.start;
              break;
            }
          }
        }

        fragments.add(
          TextSpan(
            text: text.substring(position, fragmentEnd),
            style: range == null ? null : exampleStyle,
          ),
        );
        position = fragmentEnd;
      }
    }

    final String seeRulePattern =
        r'See (?:[Rr]ule )?(\d+(?:\.?[\w\d]\.?)+).+?(?= for )?|\[.+?\]';
    final RegExp seeRuleRegex = RegExp(
      seeRulePattern,
      multiLine: true,
      dotAll: true,
    );

    var matches = seeRuleRegex.allMatches(text);

    List<TextSpan> fragments = [];
    int currentPosition = 0;

    for (final match in matches) {
      if (match.start > 0) {
        addTextFragments(fragments, currentPosition, match.start);
      }

      final text = match.group(0)!;
      final baseStyle = getExampleRange(match.start) == null
          ? bodyStyle
          : exampleStyle;
      if (text.startsWith('[')) {
        final isPenalty = penalties.any((p) => text.contains(p));
        final penaltyStyle = baseStyle.copyWith(
          fontWeight: FontWeight.bold,
          color: yellowish,
        );
        fragments.add(
          TextSpan(text: text, style: isPenalty ? penaltyStyle : baseStyle),
        );
      } else {
        var seeRuleNumber = match.group(1)!.split(' ')[0];
        if (!seeRuleNumber.endsWith('.')) {
          seeRuleNumber += '.';
        }

        fragments.add(
          TextSpan(
            text: text,
            style: baseStyle.copyWith(color: context.colorScheme.secondary),
            recognizer: TapGestureRecognizer()
              ..onTap = () => callback(model.number, seeRuleNumber),
          ),
        );
      }

      currentPosition = match.end;
    }
    addTextFragments(fragments, currentPosition, text.length);

    final double leftPadding = shouldIndent
        ? math.max(20 * (countCharacters(model.number, '.') - 1), 0)
        : 0;
    final richText = RichText(
      text: TextSpan(
        style: bodyStyle,
        children: [
          TextSpan(
            text: '${model.number} ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          ...fragments,
        ],
      ),
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(leftPadding, 0, 0, 12),
      child: Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => callback(model.number, _getParentRule()),
            onLongPress: () {
              Clipboard.setData(
                ClipboardData(text: richText.text.toPlainText()),
              );
              HapticFeedback.vibrate();
            },
            child: Row(children: [Flexible(child: richText)]),
          ),
        ],
      ),
    );
  }
}
