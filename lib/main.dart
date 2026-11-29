import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_app/check_internet/internet_cubit/check_internet_cubit.dart';
import 'package:quran_app/check_internet/internet_cubit/check_internet_states.dart';
import 'package:quran_app/utills/errors/colors.dart';

import 'screens/home_layout/home_cubit/start_screen.dart';
import 'shared/bloc_observer.dart';
import 'shared/network/local/cache_helper.dart';
import 'shared/network/remote/dio_helper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _waitForViewSize();

  Bloc.observer = MyBlocObserver();
  DioHelper.init();
  // Widget widget;

  await CacheHelper.init();
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  final navigatorKey = GlobalKey<NavigatorState>();

  MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CheckInternetCubit()..checkInternet(),
      child: MaterialApp(
        title: 'Quran',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          // is not restarted.
          scaffoldBackgroundColor: AppColor.mainColor,
          colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.indigo)
              .copyWith(surface: AppColor.buttonBackgroundColor),
        ),
        home: BlocListener<CheckInternetCubit, CheckInternetState>(
          listener: (context, state) {
            if (state is InternetNotConnectedState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  padding: const EdgeInsets.all(20),
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            } else if (state is InternetConnectedState) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  padding: const EdgeInsets.all(20),
                  content: Text(state.message),
                  backgroundColor: Colors.green,
                ),
              );
            }
          },
          child: const FirstScreen(),
        ),
      ),
    );
  }
}

/// Dimensions reads the view size once. On the web the size can still be
/// settling when main() starts, so wait until two reads agree (max ~2s).
Future<void> _waitForViewSize() async {
  final view = PlatformDispatcher.instance.views.first;
  Size last = view.physicalSize;
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final now = view.physicalSize;
    if (now == last && now.width > 0) return;
    last = now;
  }
}
