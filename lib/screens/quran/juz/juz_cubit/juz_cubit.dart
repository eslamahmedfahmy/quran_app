import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/model/juz_model.dart';
import 'package:quran_app/shared/network/remote/dio_helper.dart';
import 'package:quran_app/utills/errors/failure.dart';

import 'juz_states.dart';

class JuzCubit extends Cubit<JuzStates> {
  JuzCubit() : super(InitialJuzState());

  static JuzCubit get(BuildContext context) => BlocProvider.of(context);

  late JuzModel juzModel;

  /// True once a juz has been parsed and stored.
  bool juzIsLoaded = false;

  int _request = 0;

  Future<void> getJuzData(int num) async {
    final request = ++_request;
    juzIsLoaded = false;
    emit(JuzLoadingState());
    try {
      final value = await DioHelper.getData(
        url: "https://api.alquran.cloud/v1/juz/$num/quran-uthmani",
      );
      final model = JuzModel.fromJson(value.data);
      if (isClosed || request != _request) return;
      juzModel = model;
      juzIsLoaded = true;
      emit(JuzSuccessState());
    } catch (error) {
      if (isClosed || request != _request) return;
      juzIsLoaded = false;
      debugPrint("juz error = $error");
      emit(
        JuzErrorState(
          message: error is DioException
              ? ServiceFailure.fromDioError(error).errorMessage
              : 'The server sent an unexpected response. Try again.',
        ),
      );
    }
  }
}
