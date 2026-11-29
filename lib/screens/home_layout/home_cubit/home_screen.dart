import 'package:material_ui/material_ui.dart';
import 'package:quran_app/screens/search_screen.dart';
import 'package:quran_app/shared/component/constains.dart';
import 'package:quran_app/utills/errors/colors.dart';
import 'package:quran_app/utills/errors/diminsions.dart';
import 'package:quran_app/widget/custom_app_bar.dart';
import 'package:quran_app/widget/custom_card.dart';
import 'package:quran_app/widget/custom_tab_bar.dart';
import 'package:quran_app/widget/small_text.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      //crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomAppBar(
          searchOnPress: () {
            showSearch(
              context: context,
              delegate: DataSearch(arabicName: arabicName),
            );
          },
        ),
        Container(
          padding: EdgeInsets.only(
            left: Dimensions.height20,
            top: Dimensions.height20,
          ),
          child: SmallText(
            text: " Asalamu Alaikum !!!",
            color: AppColor.textColor,
            size: Dimensions.font15 + 1,
          ),
        ),

        CustomCard(
          title: "${arabicName[bookmarkedSura - 1]['name']}",
          numberOfAyah: "Ayah no. $bookmarkedAyah",
        ),

        const CustomTabBar(),
      ],
    );
  }
}
