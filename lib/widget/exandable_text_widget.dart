import 'package:material_ui/material_ui.dart';
import 'package:quran_app/utills/errors/colors.dart';
import 'package:quran_app/utills/errors/diminsions.dart';
import 'package:quran_app/widget/small_text.dart';

class ExpandableTextWidget extends StatefulWidget {
  final String text;

  const ExpandableTextWidget({super.key, required this.text});

  @override
  State<ExpandableTextWidget> createState() => _ExpandableTextWidgetState();
}

class _ExpandableTextWidgetState extends State<ExpandableTextWidget> {
  late String firstHalf;
  late String secondHalf;
  bool hiddenText = true;
  double textHeight = Dimensions.screenHeight / 7;

  @override
  void initState() {
    super.initState();
    if (widget.text.length > textHeight) {
      firstHalf = widget.text.substring(0, textHeight.toInt());
      secondHalf = widget.text.substring(
        textHeight.toInt() + 1,
        widget.text.length,
      );
    } else {
      firstHalf = widget.text;
      secondHalf = "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: secondHalf.isEmpty
          ? SmallText(text: firstHalf, maxLine: 3, height: 1.8, size: 16)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SmallText(
                  text: hiddenText ? ("$firstHalf...") : firstHalf + secondHalf,
                  maxLine: textHeight.toInt(),
                  height: 1.8,
                  size: 16,
                ),
                InkWell(
                  onTap: () {
                    setState(() {
                      hiddenText = !hiddenText;
                      debugPrint('$hiddenText');
                      // debugPrint(secondHalf);
                      debugPrint(firstHalf);
                    });
                  },
                  child: Row(
                    children: [
                      SmallText(
                        text: hiddenText ? "Show more" : "Show less",
                        color: AppColor.mainColor,
                        height: 1.8,
                        size: 16,
                      ),
                      Icon(
                        hiddenText
                            ? Icons.arrow_drop_down
                            : Icons.arrow_drop_up_rounded,
                        color: AppColor.mainColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
