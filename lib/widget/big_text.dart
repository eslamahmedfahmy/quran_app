import 'package:material_ui/material_ui.dart';

class BigText extends StatelessWidget {
  final Color? color;
  final String text;
  final double size;
  final TextOverflow overflow;
  final FontWeight fontWeight;

  const BigText({
    super.key,
    this.overflow = TextOverflow.visible,
    this.size = 20,
    this.color = const Color(0xFF332d2b),
    required this.text,
    this.fontWeight = FontWeight.w400,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      overflow: overflow,
      style: TextStyle(color: color, fontSize: size, fontWeight: fontWeight),
    );
  }
}
