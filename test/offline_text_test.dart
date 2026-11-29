import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/shared/component/constains.dart';

void main() {
  test('bundled offline Quran text matches the verse counts per surah', () {
    final data = jsonDecode(
      File('assets/hafs_smart_v8.json').readAsStringSync(),
    );
    final verses = data['quran'] as List;
    expect(verses, hasLength(6236));
    var index = 0;
    for (var s = 0; s < noOfVerses.length; s++) {
      for (var a = 0; a < noOfVerses[s]; a++) {
        expect(verses[index]['sura_no'], s + 1);
        expect(verses[index]['aya_no'], a + 1);
        expect(verses[index]['aya_text'], isNotEmpty);
        index++;
      }
    }
    expect(index, 6236);
  });
}
