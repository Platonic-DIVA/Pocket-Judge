import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_judge/tournament_rules/tournament_rules_viewmodel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('keeps rule references within the containing tournament rule', () async {
    final viewModel = TournamentRulesViewModel();

    await viewModel.load();

    final rule = viewModel.rules.singleWhere(
      (rule) => rule.number == '703.4.c.5.',
    );
    expect(
      rule.text,
      'At Professional OPL, extra cards in a player’s deck box as described '
      'in 703.4.a.5. upgrades this penalty to [Game Loss].',
    );

    viewModel.dispose();
  });
}
