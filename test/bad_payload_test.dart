import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/screens/home_layout/home_cubit/home_cubit.dart';
import 'package:quran_app/screens/home_layout/home_cubit/home_states.dart';
import 'package:quran_app/screens/quran/juz/juz_cubit/juz_cubit.dart';
import 'package:quran_app/screens/quran/juz/juz_cubit/juz_states.dart';
import 'package:quran_app/screens/quran/surah/surah_cubit/surah_cubit.dart';
import 'package:quran_app/screens/quran/surah/surah_cubit/surah_states.dart';
import 'package:quran_app/shared/network/remote/dio_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_adapter.dart';

/// A response the app cannot read must fail loudly and never claim success:
/// the success state is what makes the screen touch the model.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a surah payload without verses is an error, not a success', () async {
    DioHelper.init(
      client: dioWith(FakeAdapter.json({'verses': 5, 'meta': {}})),
    );
    final cubit = SurahCubit();
    final states = <SurahStates>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.getSurah(1);
    await Future<void>.delayed(Duration.zero);

    expect(states.whereType<SurahSuccessState>(), isEmpty);
    expect(states.last, isA<SurahErrorState>());
    expect(cubit.surahIsLoading, isFalse);
    expect(
      cubit.loadError,
      'The server sent an unexpected response. Try again.',
    );
    await sub.cancel();
    await cubit.close();
  });

  test('a translation payload without translations is an error', () async {
    DioHelper.init(client: dioWith(FakeAdapter.json({'translations': 'nope'})));
    final cubit = SurahCubit();
    final states = <SurahStates>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.getTranSurah(1);
    await Future<void>.delayed(Duration.zero);

    expect(states.whereType<TranSurahSuccessState>(), isEmpty);
    expect(states.last, isA<TranSurahErrorState>());
    expect(cubit.tranIsLoading, isFalse);
    await sub.cancel();
    await cubit.close();
  });

  test('an audio payload without an audio file is an error', () async {
    DioHelper.init(client: dioWith(FakeAdapter.json({})));
    final cubit = SurahCubit();
    final states = <SurahStates>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.getAudio(1);
    await Future<void>.delayed(Duration.zero);

    expect(states.whereType<AudioSuccessState>(), isEmpty);
    expect(states.last, isA<AudioErrorState>());
    expect(cubit.isAudioLoading, isFalse);
    await sub.cancel();
    await cubit.close();
  });

  test('a juz payload without ayahs is an error', () async {
    DioHelper.init(
      client: dioWith(
        FakeAdapter.json({
          'data': {'number': 1, 'ayahs': 'nope'},
        }),
      ),
    );
    final cubit = JuzCubit();
    final states = <JuzStates>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.getJuzData(1);
    await Future<void>.delayed(Duration.zero);

    expect(states.whereType<JuzSuccessState>(), isEmpty);
    expect(states.last, isA<JuzErrorState>());
    expect(cubit.juzIsLoaded, isFalse);
    await sub.cancel();
    await cubit.close();
  });

  test('a chapter payload without chapters is an error', () async {
    DioHelper.init(client: dioWith(FakeAdapter.json({'chapters': 'nope'})));
    final cubit = HomeCubit();
    final states = <HomeStates>[];
    final sub = cubit.stream.listen(states.add);

    await cubit.getChapters();
    await Future<void>.delayed(Duration.zero);

    expect(states.whereType<ChapterSuccessState>(), isEmpty);
    expect(states.last, isA<ChapterErrorState>());
    expect(cubit.isChapter, isFalse);
    await sub.cancel();
    await cubit.close();
  });

  test('closing while a surah loads does not throw', () async {
    final release = Completer<void>();
    DioHelper.init(
      client: dioWith(
        FakeAdapter((options) async {
          await release.future;
          return FakeAdapter.jsonResponse(fixture('surah'));
        }),
      ),
    );
    final cubit = SurahCubit();

    final pending = cubit.getSurah(1);
    await cubit.close();
    release.complete();

    await pending;
    expect(cubit.isClosed, isTrue);
  });
}
