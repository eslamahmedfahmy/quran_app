import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_app/model/juz_model.dart';
import 'package:quran_app/shared/network/remote/dio_helper.dart';

import 'juz_states.dart';

class JuzCubit extends Cubit<JuzStates> {
  JuzCubit() : super(InitialJuzState());

  static JuzCubit get(BuildContext context) => BlocProvider.of(context);

  late JuzModel juzModel;
  bool isJuzLoading = false;
  void getJuzData(int num) {
    emit(JuzLoadingState());
    DioHelper.getData(
          url: "https://api.alquran.cloud/v1/juz/$num/quran-uthmani",
        )
        .then((value) {
          juzModel = JuzModel.fromJson(value.data);
          isJuzLoading = true;
          debugPrint("juz= ${juzModel.data.ayahs[0].text}");
          emit(JuzSuccessState());
        })
        .catchError((e) {
          isJuzLoading = false;
          debugPrint("juz error = $e");
          emit(JuzErrorState(message: e.toString()));
        });
  }
}
