import 'package:material_ui/material_ui.dart';

class SmallText extends StatelessWidget {
  final Color? color;
  final String text;
  final double size;
  final FontWeight fontWeight;
  final double height;
  final int maxLine;

  const SmallText({
    super.key,
    this.size = 12,
    this.color = const Color(0xFFccc7c5),
    required this.text,
    this.fontWeight = FontWeight.normal,
    this.height = 1.2,
    this.maxLine = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,

      style: TextStyle(
        color: color,
        fontSize: size,
        fontWeight: fontWeight,
        height: height,
      ),
      maxLines: maxLine,
    );
  }
}
