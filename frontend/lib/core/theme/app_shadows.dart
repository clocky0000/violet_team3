import 'package:flutter/material.dart';

class AppShadows {
  const AppShadows._();

  static const selected = BoxShadow(
    color: Color(0x296F4FC3),
    offset: Offset.zero,
    blurRadius: 4,
    spreadRadius: 0,
  );

  static const floating = BoxShadow(
    color: Color(0x2E000000),
    offset: Offset.zero,
    blurRadius: 4,
    spreadRadius: 0,
  );
}
