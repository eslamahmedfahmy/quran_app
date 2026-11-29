import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/shared/network/remote/dio_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fake_adapter.dart';

const _url = 'https://api.quran.com/api/v4/chapters?language=en';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('a successful GET is returned and stored in the cache', () async {
    DioHelper.init(client: dioWith(FakeAdapter.json(fixture('chapters'))));
    final response = await DioHelper.getData(url: _url);
    expect(response.data['chapters'], hasLength(2));
    expect(DioHelper.lastResponseFromCache, isFalse);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('${DioHelper.cachePrefix}$_url'), isNotNull);
  });

  test('when offline the cached response for the same URL is used', () async {
    DioHelper.init(client: dioWith(FakeAdapter.json(fixture('chapters'))));
    await DioHelper.getData(url: _url);

    DioHelper.init(client: dioWith(FakeAdapter.offline()));
    final response = await DioHelper.getData(url: _url);
    expect(DioHelper.lastResponseFromCache, isTrue);
    expect(response.data['chapters'][0]['name_simple'], 'Al-Fatihah');
  });

  test('when offline with nothing cached the error is thrown', () async {
    DioHelper.init(client: dioWith(FakeAdapter.offline()));
    expect(DioHelper.getData(url: _url), throwsA(isA<DioException>()));
  });

  test('server errors are not hidden by the cache', () async {
    DioHelper.init(client: dioWith(FakeAdapter.json(fixture('chapters'))));
    await DioHelper.getData(url: _url);

    DioHelper.init(
      client: dioWith(
        FakeAdapter((_) async => FakeAdapter.jsonResponse({}, status: 500)),
      ),
    );
    expect(DioHelper.getData(url: _url), throwsA(isA<DioException>()));
  });
}
