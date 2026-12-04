import 'package:flutter/material.dart';

/// Logo ResepKita (aset yang sama dengan ikon launcher).
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 40});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: Image.asset(
        'assets/icons/logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: 'Logo ResepKita',
      ),
    );
  }
}
