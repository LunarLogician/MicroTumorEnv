// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

Future<({String name, Uint8List bytes})?> pickWebImageFile() async => null;

/// Places a real `<input type="file">` DOM element over [child] and listens for
/// window-level drag-and-drop and clipboard paste while mounted.
class WebFileInputOverlay extends StatefulWidget {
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
  State<WebFileInputOverlay> createState() => _WebFileInputOverlayState();
}

class _WebFileInputOverlayState extends State<WebFileInputOverlay> {
  static int _counter = 0;
  late final String _viewType;
  late final html.FileUploadInputElement _input;
  StreamSubscription<html.Event>? _changeSub;
  StreamSubscription<html.MouseEvent>? _dragOverSub;
  StreamSubscription<html.MouseEvent>? _dropSub;
  StreamSubscription<html.ClipboardEvent>? _pasteSub;

  @override
  void initState() {
    super.initState();
    _viewType = 'tme-web-file-input-${_counter++}';
    _input = html.FileUploadInputElement()
      ..accept = 'image/*,.png,.jpg,.jpeg,.tif,.tiff'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.opacity = '0'
      ..style.cursor = 'pointer'
      ..style.position = 'absolute'
      ..style.top = '0'
      ..style.left = '0';

    _changeSub = _input.onChange.listen((_) {
      _readFiles(_input.files);
      _input.value = '';
    });

    _dragOverSub = html.window.onDragOver.listen((event) {
      event.preventDefault();
    });

    _dropSub = html.window.onDrop.listen((event) {
      event.preventDefault();
      if (!widget.enabled) return;
      _readFiles(event.dataTransfer.files);
    });

    _pasteSub = html.document.onPaste.listen((event) {
      if (!widget.enabled) return;
      final files = event.clipboardData?.files;
      if (files != null && files.isNotEmpty) {
        _readFiles(files);
      }
    });

    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int viewId) => _input,
    );
  }

  void _readFiles(List<html.File>? files) {
    if (files == null || files.isEmpty) return;
    final file = files.first;
    final reader = html.FileReader();
    reader.onLoadEnd.listen((_) {
      final result = reader.result;
      Uint8List? bytes;
      if (result is Uint8List) {
        bytes = result;
      } else if (result is ByteBuffer) {
        bytes = result.asUint8List();
      }
      if (bytes != null && mounted) {
        widget.onFilePicked((name: file.name, bytes: bytes));
      }
    });
    reader.readAsArrayBuffer(file);
  }

  @override
  void dispose() {
    _changeSub?.cancel();
    _dragOverSub?.cancel();
    _dropSub?.cancel();
    _pasteSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.enabled)
          Positioned.fill(
            child: HtmlElementView(viewType: _viewType),
          ),
      ],
    );
  }
}
