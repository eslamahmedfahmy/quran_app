import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_app/model/chaper_model.dart';
import 'package:quran_app/screens/askar/askar_screen.dart';
import 'package:quran_app/screens/home_layout/home_cubit/home_screen.dart';
import 'package:quran_app/screens/prayer/prayer_cubit/prayer_screen.dart';
import 'package:quran_app/shared/network/remote/dio_helper.dart';
import 'package:quran_app/utills/errors/failure.dart';

import 'home_states.dart';

class HomeCubit extends Cubit<HomeStates> {
  HomeCubit() : super(InitailHomeState());

  static HomeCubit get(BuildContext context) => BlocProvider.of(context);

  int currentIndex = 0;

  List<Widget> bottomScreen = [
    const HomeScreen(),
    PrayerScreen(),
    const AskarScreen(ispressArrowBack: false),
  ];
  void changeBottom(int index) {
    currentIndex = index;
    emit(HomeChangeBottomNav());
  }

  late ChaptersModel chaptersModel;
  bool isChapter = false;

  int _chaptersRequest = 0;

  Future<void> getChapters() async {
    final request = ++_chaptersRequest;
    isChapter = false;
    emit(ChapterLoadingState());
    try {
      final value = await DioHelper.getData(
        url: "https://api.quran.com/api/v4/chapters?language=en",
      );
      final model = ChaptersModel.fromJson(value.data);
      if (isClosed || request != _chaptersRequest) return;
      chaptersModel = model;
      isChapter = true;
      emit(ChapterSuccessState());
    } catch (error) {
      if (isClosed || request != _chaptersRequest) return;
      isChapter = false;
      debugPrint("chapters error= $error");
      emit(
        ChapterErrorState(
          message: error is DioException
              ? ServiceFailure.fromDioError(error).errorMessage
              : 'The server sent an unexpected response. Try again.',
        ),
      );
    }
  }
}
