import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

  late SurahModel surahModel;
  bool surahIsLoading = false;
  void getSurah(int index) {
    loadError = null;
    emit(SurahLoadingState());
    DioHelper.getData(
          url:
              "https://api.quran.com/api/v4/quran/verses/indopak?chapter_number=$index",
        )
        .then((value) {
          emit(SurahSuccessState());
          surahModel = SurahModel.fromJson(value.data);
          surahIsLoading = true;
        })
        .catchError((e) {
          debugPrint("error =$e");
          surahIsLoading = false;
          loadError = ServiceFailure.fromDioError(e).errorMessage;
          emit(SurahErrorState(message: loadError!));
        });
  }

  late TranSurahModel tranSurahModel;
  bool tranIsLoading = false;
  void getTranSurah(int index) {
    emit(TranSurahLoadingState());
    DioHelper.getData(
          url:
              "https://api.quran.com/api/v4/quran/translations/20?chapter_number=$index",
        )
        .then((value) {
          emit(TranSurahSuccessState());

          tranSurahModel = TranSurahModel.fromJson(value.data);
          tranIsLoading = true;
        })
        .catchError((e) {
          debugPrint("error =$e");
          tranIsLoading = false;
          loadError = ServiceFailure.fromDioError(e).errorMessage;
          emit(TranSurahErrorState(message: loadError!));
        });
  }

  late AudioModel audioModel;
  bool isAudioLoading = false;
  void getAudio(int index) {
    emit(AudioLoadingState());
    DioHelper.getData(
          url: "https://api.quran.com/api/v4/chapter_recitations/3/$index",
        )
        .then((value) {
          emit(AudioSuccessState());

          audioModel = AudioModel.fromJson(value.data);
          isAudioLoading = true;
        })
        .catchError((e) {
          debugPrint("error =$e");
          isAudioLoading = false;
          loadError = ServiceFailure.fromDioError(e).errorMessage;
          emit(AudioErrorState(message: loadError!));
        });
  }
}
