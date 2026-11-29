import 'package:material_ui/material_ui.dart';
import 'package:quran_app/utills/errors/colors.dart';
import 'package:quran_app/utills/errors/diminsions.dart';

import 'big_text.dart';
import 'icon_and_text_widget.dart';
import 'small_text.dart';

class AppColumn extends StatelessWidget {
  final String text;
  final double size;

  const AppColumn({super.key, required this.text, this.size = 26});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BigText(text: text, size: size),
        SizedBox(height: Dimensions.height10),
        Row(
          children: [
            Wrap(
              children: List.generate(5, (index) {
                return Icon(
                  Icons.star,
                  color: AppColor.mainColor,
                  size: Dimensions.font15,
                );
              }),
            ),
            SizedBox(width: Dimensions.width10),
            SmallText(text: "4.5"),
            SizedBox(width: Dimensions.width10),
            SmallText(text: "1287"),
            SizedBox(width: Dimensions.width10),
            SmallText(text: "Comment"),
          ],
        ),
        SizedBox(height: Dimensions.height10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconAndTextWidget(
              text: "Normal",
              icon: Icons.circle_sharp,
              iconColor: AppColor.iconColor1,
            ),

            IconAndTextWidget(
              text: "1.7km",
              icon: Icons.location_on,
              iconColor: AppColor.mainColor,
            ),

            IconAndTextWidget(
              text: "32 min",
              icon: Icons.access_time_rounded,
              iconColor: AppColor.iconColor2,
            ),
          ],
        ),
      ],
    );
  }
}
