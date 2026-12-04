import 'package:flutter/material.dart';

class FaixaAzul extends StatelessWidget {
  final double height;

  const FaixaAzul({super.key, this.height = 7});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1E5C9A), Color(0xFF5B9BE6)],
        ),
      ),
    );
  }
}
