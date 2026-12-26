import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import 'package:quran_app/utills/errors/failure.dart';
import 'package:quran_app/model/prayer_times_model.dart';
import 'package:quran_app/shared/network/remote/dio_helper.dart';
import 'package:quran_app/shared/services/services_location.dart';

import 'prayer_states.dart';

class PrayerCubit extends Cubit<PrayerStates> {
  PrayerCubit() : super(InitailPrayerState());

  static PrayerCubit get(BuildContext context) => BlocProvider.of(context);

  DateTime currentDate = DateTime.now();
  //DateTime currentDate1=DateTime.parse("${DateTime.now().year}-${DateTime.now().month}-31 00:00:00.000");

  DateTime firstData = DateTime(1999);
  DateTime sectData = DateTime(2033);

  ServicesLocation servicesLocation = ServicesLocation();

  double lat = 0;
  double lang = 0;

  Future<void> getLoc() async {
    emit(ServicesLocationLoadingState());
    try {
      final position = await servicesLocation.getPosition();
      lat = position.latitude;
      lang = position.longitude;
      emit(ServicesLocationSuccessState());
    } on LocationException catch (e) {
      emit(ServicesLocationErrorState(message: e.message));
    } catch (e) {
      emit(ServicesLocationErrorState(message: 'Could not get your location.'));
    }
  }

  late PrayerTimesModel prayerTimesModel;
  bool isPrayer = false;
  void getTimingPrayer({
    required double lat,
    required double long,
    required int day,
    required int month,
    required int year,
  }) {
    emit(PrayerLoadingState());
    DioHelper.getData(
          url:
              "https://api.aladhan.com/v1/calendar?latitude=$lat&longitude=$long&method=2&month=$month&year=$year",
        )
        .then((value) {
          prayerTimesModel = PrayerTimesModel.fromJson(value.data);
          isPrayer = true;
          if (!isClosed) emit(PrayerSuccessState());
        })
        .catchError((e) {
          isPrayer = false;
          if (isClosed) return;
          debugPrint("pr= $e");
          emit(
            PrayerErrorState(
              message: e is DioException
                  ? ServiceFailure.fromDioError(e).errorMessage
                  : 'Could not load prayer times.',
            ),
          );
        });
  }
}
