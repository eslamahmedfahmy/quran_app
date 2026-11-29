import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/screens/quran/surah/surah_cubit/surah_cubit.dart';
import 'package:quran_app/screens/quran/surah/surah_cubit/surah_states.dart';
import 'package:quran_app/shared/network/remote/dio_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_adapter.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('getSurah emits loading then success and fills the model', () async {
    DioHelper.init(client: dioWith(FakeAdapter.json(fixture('surah'))));
    final cubit = SurahCubit();
    final states = <SurahStates>[];
    final sub = cubit.stream.listen(states.add);

    cubit.getSurah(1);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(states.first, isA<SurahLoadingState>());
    expect(states.last, isA<SurahSuccessState>());
    expect(cubit.surahIsLoading, isTrue);
    expect(cubit.surahModel.verses, hasLength(7));
    await sub.cancel();
    await cubit.close();
  });

  test('getSurah emits an error state with a message when offline', () async {
    DioHelper.init(client: dioWith(FakeAdapter.offline()));
    final cubit = SurahCubit();
    final states = <SurahStates>[];
    final sub = cubit.stream.listen(states.add);

    cubit.getSurah(1);
    await Future<void>.delayed(const Duration(milliseconds: 100));

    expect(states.last, isA<SurahErrorState>());
    expect((states.last as SurahErrorState).message, 'No Internet Connection');
    expect(cubit.surahIsLoading, isFalse);
    expect(cubit.loadError, 'No Internet Connection');
    await sub.cancel();
    await cubit.close();
  });

  test('getSurah works from the cache after one online load', () async {
    DioHelper.init(client: dioWith(FakeAdapter.json(fixture('surah'))));
    final online = SurahCubit()..getSurah(1);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await online.close();

    DioHelper.init(client: dioWith(FakeAdapter.offline()));
    final offline = SurahCubit()..getSurah(1);
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(offline.surahIsLoading, isTrue);
    expect(offline.surahModel.verses.first.verseKey, '1:1');
    await offline.close();
  });
}
