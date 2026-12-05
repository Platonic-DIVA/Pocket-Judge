import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../utils/sorting.dart';
import 'rule.dart';

class CoreRulesViewModel extends ChangeNotifier {
  late List<RuleModel> _rules = [];
  final Map<String, int> _reverseLookup = {};

  List<RuleModel> _filteredRules = [];

  List<RuleModel> get rules => _filteredRules;
  bool get isFiltered => _rules.length != _filteredRules.length;
  Map<String, int> get lookup => _reverseLookup;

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

    final rulesFile = await rootBundle.loadString('lib/assets/core_rules.json');
    _rules = await compute(_parseRules, rulesFile);
    for (var i = 0; i < _rules.length; i++) {
      _reverseLookup[_rules[i].number] = i;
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
