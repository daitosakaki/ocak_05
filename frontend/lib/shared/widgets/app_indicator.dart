import 'package:flutter/material.dart';

class AppIndicator extends StatelessWidget {
  final double? size;

  const AppIndicator({
    super.key,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: const CircularProgressIndicator(),
      ),
    );
  }
}
