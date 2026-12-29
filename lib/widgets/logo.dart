import 'package:flutter/material.dart';

/// Logo Satuara: lima batang gelombang suara
class SatuaraLogo extends StatelessWidget {
  const SatuaraLogo({super.key, this.size = 88});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.3),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF25C975), Color(0xFF0B5E3C)],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final h in const [0.2, 0.38, 0.56, 0.38, 0.2])
            Container(
              width: size * 0.08,
              height: size * h,
              margin: EdgeInsets.symmetric(horizontal: size * 0.025),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(size),
              ),
            ),
        ],
      ),
    );
  }
}
