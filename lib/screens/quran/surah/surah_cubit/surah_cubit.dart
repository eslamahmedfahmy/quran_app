import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/model/audio_model.dart';
import 'package:quran_app/model/surah_model.dart';
import 'package:quran_app/model/tran_surah_model.dart';
import 'package:quran_app/screens/quran/surah/surah_cubit/surah_states.dart';
import 'package:quran_app/shared/network/remote/dio_helper.dart';
import 'package:quran_app/utills/errors/failure.dart';

class SurahCubit extends Cubit<SurahStates> {
  SurahCubit() : super(InitialSurahState());

  static SurahCubit get(BuildContext context) => BlocProvider.of(context);

  /// Message of the last failed request, null while loading or after success.
  String? loadError;

  /// Reloads everything the surah screen needs.
  void retryAll(int index) {
    getSurah(index);
    getTranSurah(index);
    getAudio(index);
  }

  // One counter per request: a slow older answer must not overwrite a newer one.
  int _surahRequest = 0;
  int _tranRequest = 0;
  int _audioRequest = 0;

  late SurahModel surahModel;
  bool surahIsLoading = false;

  Future<void> getSurah(int index) async {
    final request = ++_surahRequest;
    loadError = null;
    surahIsLoading = false;
    emit(SurahLoadingState());
    try {
      final value = await DioHelper.getData(
        url:
            "https://api.quran.com/api/v4/quran/verses/indopak?chapter_number=$index",
      );
      // Parse first: the success state promises the screen a usable model.
      final model = SurahModel.fromJson(value.data);
      if (isClosed || request != _surahRequest) return;
      surahModel = model;
      surahIsLoading = true;
      emit(SurahSuccessState());
    } catch (error) {
      _fail(request, _surahRequest, (message) {
        surahIsLoading = false;
        loadError = message;
        emit(SurahErrorState(message: message));
      }, error);
    }
  }

  late TranSurahModel tranSurahModel;
  bool tranIsLoading = false;

  Future<void> getTranSurah(int index) async {
    final request = ++_tranRequest;
    tranIsLoading = false;
    emit(TranSurahLoadingState());
    try {
      final value = await DioHelper.getData(
        url:
            "https://api.quran.com/api/v4/quran/translations/20?chapter_number=$index",
      );
      final model = TranSurahModel.fromJson(value.data);
      if (isClosed || request != _tranRequest) return;
      tranSurahModel = model;
      tranIsLoading = true;
      emit(TranSurahSuccessState());
    } catch (error) {
      _fail(request, _tranRequest, (message) {
        tranIsLoading = false;
        loadError = message;
        emit(TranSurahErrorState(message: message));
      }, error);
    }
  }

  late AudioModel audioModel;
  bool isAudioLoading = false;

  Future<void> getAudio(int index) async {
    final request = ++_audioRequest;
    isAudioLoading = false;
    emit(AudioLoadingState());
    try {
      final value = await DioHelper.getData(
        url: "https://api.quran.com/api/v4/chapter_recitations/3/$index",
      );
      final model = AudioModel.fromJson(value.data);
      if (isClosed || request != _audioRequest) return;
      audioModel = model;
      isAudioLoading = true;
      emit(AudioSuccessState());
    } catch (error) {
      _fail(request, _audioRequest, (message) {
        isAudioLoading = false;
        loadError = message;
        emit(AudioErrorState(message: message));
      }, error);
    }
  }

  /// Runs [onFailure] only while this request is still the newest one and the
  /// cubit is open; a late failure of a replaced request is dropped.
  void _fail(
    int request,
    int newestRequest,
    void Function(String message) onFailure,
    Object error,
  ) {
    if (isClosed || request != newestRequest) return;
    debugPrint("quran request failed: $error");
    onFailure(_messageFor(error));
  }

  /// Dio's own `toString` is never shown, and a parse error is not a Dio error:
  /// passing one to [ServiceFailure.fromDioError] would throw again.
  static String _messageFor(Object error) {
    if (error is DioException) {
      return ServiceFailure.fromDioError(error).errorMessage;
    }
    return 'The server sent an unexpected response. Try again.';
  }
}
