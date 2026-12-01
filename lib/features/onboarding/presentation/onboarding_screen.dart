import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:rawdah/core/design_system/design_system.dart';
import 'package:rawdah/features/profiles/presentation/add_child_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BrandBackdrop(
        child: ListView(padding: const EdgeInsets.all(22), children: [
          if (_step == 0) ..._welcome(),
          if (_step == 1) ..._addChild(),
        ]),
      ),
    );
  }

  List<Widget> _welcome() => [
        const SizedBox(height: 18),
        // شعار فانوسي (SVG متجه) يظهر بحركة واحدة عند أول فتح
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: A11y.reduceMotionOf(context) ? 1 : 0.6, end: 1),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Transform.rotate(angle: (1 - v) * 0.8, child: Transform.scale(scale: v, child: child)),
            child: Semantics(
              image: true,
              label: 'شعار فانوسي',
              child: SvgPicture.asset('assets/brand/fanoos_mark.svg', width: 200, height: 200),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('فانوسي', textAlign: TextAlign.center, style: RT.display(52, color: Colors.white)),
        Text('قصص ودروس وألعاب ومسابقات لكل العائلة من 4 إلى 40 سنة',
            textAlign: TextAlign.center, style: RT.display(20, color: Brand.mint, weight: FontWeight.w500)),
        const SizedBox(height: 26),
        _card(const [
          _Point(Icons.block_rounded, 'بلا إعلانات وبلا موسيقى'),
          _Point(Icons.landscape_rounded, 'بلا صور لذوات الأرواح'),
          _Point(Icons.forum_outlined, 'لا محادثات ولا رسائل بين الأطفال إطلاقًا'),
          _Point(Icons.verified_rounded, 'آيات من نص المصحف، وأحاديث صحيحة مع تخريجها'),
        ]),
        const SizedBox(height: 22),
        PrimaryButton(label: 'ابدأ', color: Brand.gold, onTap: () => setState(() => _step = 1)),
        const SizedBox(height: 10),
        Text('تقدر تفعل خاصية ولي الأمر لاحقًا من الإعدادات', textAlign: TextAlign.center, style: RT.body(15, color: Brand.mint)),
      ];

  List<Widget> _addChild() => [
        const SizedBox(height: 10),
        Text('عرفنا عليك', style: RT.display(32, color: Colors.white)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: RC.sandDark, width: 2)),
          child: const AddChildForm(),
        ),
      ];

  Widget _card(List<Widget> rows) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(24), border: Border.all(color: RC.sandDark, width: 2)),
        child: Column(children: rows),
      );
}

class _Point extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Point(this.icon, this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          KhatamBadge(icon: icon, color: RC.green, size: 40),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: RT.body(17, weight: FontWeight.w500))),
        ]),
      );
}
