import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../utils/video_url.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool playing = false;
  MethodChannel? _channel; // bound per-platform-view

  void _bindChannel(int id) {
    _channel = MethodChannel('native_video_$id'); // must match native
  }

  Future<void> _togglePlay() async {
    if (_channel == null) return;
    final next = !playing;
    setState(() => playing = next);
    await _channel!.invokeMethod(next ? 'play' : 'pause');
  }

  @override
  Widget build(BuildContext context) {
    final view = Platform.isAndroid
        ? AndroidView(
      viewType: 'NativeVideoView',
      onPlatformViewCreated: _bindChannel,
      creationParams: {'url': videoUrl, 'autoPlay': true},
      creationParamsCodec: const StandardMessageCodec(),
    )
        : UiKitView(
      viewType: 'NativeVideoView',
      onPlatformViewCreated: _bindChannel,
      creationParams: {'url': videoUrl, 'autoPlay': true},
      creationParamsCodec: const StandardMessageCodec(),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Chorki Task'),
      ),
      body: view,
    );
  }
}
