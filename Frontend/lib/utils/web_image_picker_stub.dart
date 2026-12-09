import 'dart:typed_data';
import 'package:flutter/material.dart';

Future<({String name, Uint8List bytes})?> pickWebImageFile() async => null;

class WebFileInputOverlay extends StatelessWidget {
  final Widget child;
  final ValueChanged<({String name, Uint8List bytes})> onFilePicked;
  final bool enabled;

  const WebFileInputOverlay({
    super.key,
    required this.child,
    required this.onFilePicked,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) => child;
}
