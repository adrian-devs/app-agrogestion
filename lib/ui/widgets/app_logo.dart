import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/brand.dart';
import '../../core/logo_data.dart';

/// Logo oficial de agrogestion.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 40});

  final double size;

  static final Uint8List _bytes = base64Decode(kLogoBase64);

  @override
  Widget build(BuildContext context) {
    return Image.memory(
      _bytes,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      semanticLabel: 'Logo de $kAppName',
    );
  }
}
