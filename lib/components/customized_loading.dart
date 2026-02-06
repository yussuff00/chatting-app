import 'package:flutter/material.dart';
import 'package:liquid_glass_renderer/liquid_glass_renderer.dart';
import 'package:lottie/lottie.dart';

class CustomizedLoading extends StatelessWidget {
  const CustomizedLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: const Color.fromARGB(104, 0, 0, 0),
      child: Center(
        child: LiquidGlassLayer(
          child: LiquidGlass(
            shape: LiquidRoundedSuperellipse(borderRadius: 10),

            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Lottie.asset("assets/animations/loader.json", width: 50),
            ),
          ),
        ),
      ),
    );
  }
}
