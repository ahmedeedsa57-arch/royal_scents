import 'package:flutter/material.dart';
import 'brand.dart';

/// صورة هاتف الجائزة بإطار ذهبي
class PrizeImage extends StatelessWidget {
  const PrizeImage({super.key, this.width, required this.height, this.alignment = Alignment.center});
  final double? width;
  final double height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: lightGold, width: 1.5),
          image: DecorationImage(
            image: const AssetImage('assets/images/prize_phone.jpg'),
            fit: BoxFit.cover,
            alignment: alignment,
          ),
        ),
      );
}
