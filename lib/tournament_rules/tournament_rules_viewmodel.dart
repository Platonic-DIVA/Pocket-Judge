import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../core_rules/rule.dart';
import '../utils/sorting.dart';

class TrIndex {
  final String number;
  final String text;
  final int lookup;
  final bool isSubrule;

  TrIndex(this.number, this.text, this.lookup, this.isSubrule);
}

class TournamentRulesViewModel extends ChangeNotifier {
  late List<RuleModel> _rules = [];
  final Map<String, int> _reverseLookup = {};

  List<RuleModel> _filteredRules = [];
  final List<TrIndex> _indexMap = [];

  List<RuleModel> get rules => _filteredRules;
  bool get isFiltered => _rules.length != _filteredRules.length;
  Map<String, int> get lookup => _reverseLookup;
  List<TrIndex> get indexMap => _indexMap;

  void reset() {
    _filteredRules = _rules;
  }

  void search(String? search) {
    if (search == null || search.isEmpty) {
      _filteredRules = _rules;
      notifyListeners();
      return;
    }

    search = search.toLowerCase();
    _filteredRules = _rules
        .where(
          (r) =>
              r.text.toLowerCase().contains(search!) ||
              r.number.toLowerCase().contains(search),
        )
        .toList();
    notifyListeners();
  }

  Future load() async {
    if (_rules.isNotEmpty) {
      return;
    }

    final rulesFile = await rootBundle.loadString(
      'lib/assets/tournament_rules.json',
    );
    _rules = await compute(_parseRules, rulesFile);

    for (var i = 0; i < _rules.length; i++) {
      _reverseLookup[_rules[i].number] = i;
      var ruleFragments = _rules[i].number.split('.');
      ruleFragments.removeWhere((item) => item.isEmpty);
      if (ruleFragments.length <= 2) {
        final num = int.parse(_rules[i].number.split('.').first);
        // Trimming this to only errors for now.
        if (num < 702) {
          continue;
        }
        _indexMap.add(
          TrIndex(
            ruleFragments.join('.'),
            _rules[i].text.split(RegExp(r'[:\[]')).first,
            _reverseLookup[_rules[i].number]!,
            ruleFragments.length == 2,
          ),
        );
      }
    }

    _filteredRules = _rules;
    notifyListeners();
  }
}

List<RuleModel> _parseRules(String rulesFile) {
  final data = jsonDecode(rulesFile) as List<dynamic>;
  final rules = data
      .map((item) => RuleModel.fromJson(item as Map<String, dynamic>))
      .toList();
  rules.sort((a, b) => sortRules(a.number, b.number));
  return rules;
}
