import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/model/audio_model.dart';
import 'package:quran_app/model/chaper_model.dart';
import 'package:quran_app/model/prayer_times_model.dart';
import 'package:quran_app/model/surah_model.dart';
import 'package:quran_app/model/tran_surah_model.dart';

import 'support/fake_adapter.dart';

void main() {
  test('ChaptersModel parses the chapters list', () {
    final model = ChaptersModel.fromJson(fixture('chapters'));
    expect(model.chapters, hasLength(2));
    final first = model.chapters.first;
    expect(first.id, 1);
    expect(first.nameSimple, 'Al-Fatihah');
    expect(first.versesCount, 7);
    expect(first.translatedName.name, 'The Opener');
  });

  test('SurahModel parses verses', () {
    final model = SurahModel.fromJson(fixture('surah'));
    expect(model.verses, hasLength(7));
    expect(model.verses.first.verseKey, '1:1');
    expect(model.verses.first.textIndopak, isNotEmpty);
    expect(model.meta.filters.chapterNumber, '1');
  });

  test('TranSurahModel parses translations and strips footnote markup', () {
    final model = TranSurahModel.fromJson(fixture('translation'));
    expect(model.translations, hasLength(2));
    expect(model.translations.first.text, contains('<sup'));
    expect(model.translations.first.plainText, isNot(contains('<')));
    expect(model.translations.first.plainText, startsWith('In the name'));
    expect(model.translations.first.plainText, isNot(contains('Allāh,1')));
  });

  test('TranSurahModel accepts the empty answer with null meta names', () {
    final model = TranSurahModel.fromJson({
      'translations': [],
      'meta': {
        'translation_name': null,
        'author_name': null,
        'filters': {'chapter_number': '1'},
      },
    });
    expect(model.translations, isEmpty);
    expect(model.meta.translationName, isNull);
  });

  test('AudioModel parses the audio url', () {
    final model = AudioModel.fromJson(fixture('audio'));
    expect(model.audioFile.chapterId, 1);
    expect(model.audioFile.audioUrl, endsWith('.mp3'));
  });

  test('PrayerTimesModel parses timings per day', () {
    final model = PrayerTimesModel.fromJson(fixture('prayer_times'));
    expect(model.code, 200);
    expect(model.data, hasLength(2));
    final timings = model.data.first.timings;
    expect(timings.Fajr, contains(':'));
    expect(timings.Isha, contains(':'));
    expect(model.data.first.date.gregorian.day, '01');
  });
}
