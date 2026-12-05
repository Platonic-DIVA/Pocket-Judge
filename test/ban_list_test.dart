import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isar_community/isar.dart';
import 'package:pocket_judge/card_search/ban_list.dart';
import 'package:pocket_judge/card_search/card.dart';
import 'package:pocket_judge/utils/hashing.dart';

void main() {
  late Directory tempDir;
  late Isar isar;

  setUpAll(() async {
    await Isar.initializeIsarCore(download: true);
    tempDir = await Directory.systemTemp.createTemp();
    isar = await Isar.open(
      [CardModelSchema],
      directory: tempDir.path,
      name: 'ban-list-test',
    );
  });

  tearDownAll(() async {
    await isar.close(deleteFromDisk: true);
    await tempDir.delete(recursive: true);
  });

  test('applies current bans and resets removed bans', () async {
    CardModel card(String id, String name) {
      return CardModel.test()
        ..id = id
        ..isarId = fastHash(id)
        ..name = name
        ..hasErrata = false;
    }

    final riven = card('riven', 'Riven, Broken Blade');
    final zhonya = card('zhonya', 'Zhonya\u2019s Hourglass');
    final noLongerBanned = card('other', 'Another Card')
      ..legalities.constructed = 'banned';

    await isar.writeTxn(() async {
      await isar.cardModels.putAll([riven, zhonya, noLongerBanned]);
    });

    await updateBanList(isar);

    final updatedRiven = await isar.cardModels.get(riven.isarId);
    final updatedZhonya = await isar.cardModels.get(zhonya.isarId);
    final updatedOther = await isar.cardModels.get(noLongerBanned.isarId);

    expect(updatedRiven?.legalities.constructed, 'banned');
    expect(updatedRiven?.legalities.constructed_2v2, 'banned');
    expect(updatedZhonya?.legalities.constructed, 'banned');
    expect(updatedZhonya?.legalities.constructed_2v2, 'banned');
    expect(updatedOther?.legalities.constructed, 'legal');
    expect(updatedOther?.legalities.constructed_2v2, 'legal');
  });
}
