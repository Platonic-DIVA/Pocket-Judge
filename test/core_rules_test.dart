import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_judge/constants.dart';
import 'package:pocket_judge/core_rules/core_rules_viewmodel.dart';
import 'package:pocket_judge/core_rules/rule.dart';
import 'package:pocket_judge/widgets/rule.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('does not add a trailing blank line to rules', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RuleWidget(
            model: const RuleModel(number: '123.', text: 'Rule text\n'),
            callback: (_, _) {},
          ),
        ),
      ),
    );

    final richText = tester.widget<RichText>(find.byType(RichText));
    expect(richText.text.toPlainText(), '123. Rule text');
  });

  test('loads Core Rules from the bundled local asset', () async {
    final viewModel = CoreRulesViewModel();

    await viewModel.load();

    expect(viewModel.rules, isNotEmpty);
    expect(viewModel.rules.first.number, '000.');
    expect(viewModel.lookup['000.'], 0);

    viewModel.dispose();
  });

  testWidgets('styles Example sentences in Core Rules', (
    WidgetTester tester,
  ) async {
    const ruleText =
        'Core rule. Example: This is an example. '
        'Following sentence. Example: Another example. Final sentence.';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RuleWidget(
            model: const RuleModel(number: '123.', text: ruleText),
            callback: (_, _) {},
          ),
        ),
      ),
    );

    final richText = tester.widget<RichText>(find.byType(RichText));
    final spans = (richText.text as TextSpan).children!;
    final exampleSpans = spans
        .whereType<TextSpan>()
        .where((span) => span.text?.startsWith('Example:') ?? false)
        .toList();
    final bodyFontSize = Theme.of(
      tester.element(find.byType(RichText)),
    ).textTheme.bodyMedium!.fontSize!;

    expect(
      richText.text.toPlainText(),
      contains('Core rule.\nExample: This is an example. Following sentence.'),
    );
    expect(exampleSpans, hasLength(2));
    expect(
      exampleSpans[0].text,
      'Example: This is an example. Following sentence.',
    );
    expect(exampleSpans[1].text, 'Example: Another example. Final sentence.');
    for (final span in exampleSpans) {
      expect(span.style?.color, example);
      expect(span.style?.fontSize, lessThan(bodyFontSize));
    }
  });

  testWidgets('formats See rule references like Examples', (
    WidgetTester tester,
  ) async {
    const ruleText =
        'Core rule. See rule 456. Read more. Another sentence. '
        'See Rule 789. Final details.';
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RuleWidget(
            model: const RuleModel(number: '123.', text: ruleText),
            callback: (_, _) {},
          ),
        ),
      ),
    );

    final richText = tester.widget<RichText>(find.byType(RichText));
    final spans = (richText.text as TextSpan).children!.whereType<TextSpan>();
    final seeRuleSpans = spans
        .where(
          (span) =>
              span.text?.startsWith('See rule') == true ||
              span.text?.startsWith('See Rule') == true,
        )
        .toList();
    final followingSentenceSpans = spans
        .where(
          (span) =>
              span.text?.contains('Read more.') == true &&
              span.text?.contains('Another sentence.') == true,
        )
        .toList();
    final finalSentenceSpans = spans
        .where((span) => span.text?.contains('Final details.') ?? false)
        .toList();
    final bodyFontSize = Theme.of(
      tester.element(find.byType(RichText)),
    ).textTheme.bodyMedium!.fontSize!;
    final linkColor = Theme.of(
      tester.element(find.byType(RichText)),
    ).colorScheme.secondary;

    expect(richText.text.toPlainText(), contains('Core rule.\nSee rule 456.'));
    expect(
      richText.text.toPlainText(),
      contains('Another sentence.\nSee Rule 789.'),
    );
    expect(seeRuleSpans, hasLength(2));
    expect(followingSentenceSpans, hasLength(1));
    expect(finalSentenceSpans, hasLength(1));
    for (final span in [...followingSentenceSpans, ...finalSentenceSpans]) {
      expect(span.style?.color, example);
      expect(span.style?.fontSize, lessThan(bodyFontSize));
    }
    for (final span in seeRuleSpans) {
      expect(span.style?.color, linkColor);
      expect(span.style?.fontSize, lessThan(bodyFontSize));
    }
    expect(seeRuleSpans.every((span) => span.recognizer != null), isTrue);
  });
}
