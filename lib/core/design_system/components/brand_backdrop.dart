import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// ألوان هوية فانوسي.
abstract final class Brand {
  static const green = Color(0xFF0F6B4F);
  static const deep = Color(0xFF0A4F3A);
  static const mint = Color(0xFFDDF3EA);
  static const gold = Color(0xFFF2B544);
}

/// خلفية شاشات الدخول: أخضر الهوية، وحرف الفاء كبير وباهت في الزاوية كعلامة مائية.
class BrandBackdrop extends StatelessWidget {
  final Widget child;
  const BrandBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: Brand.green,
        child: Stack(children: [
          Positioned(
            left: -120,
            bottom: -80,
            child: Opacity(
              opacity: 0.07,
              child: SvgPicture.asset('assets/brand/fanoos_mark.svg', width: 460, height: 460, excludeFromSemantics: true),
            ),
          ),
          Positioned(top: 0, left: 0, right: 0, height: 6, child: const ColoredBox(color: Brand.gold)),
          SafeArea(child: child),
        ]),
      );
}
