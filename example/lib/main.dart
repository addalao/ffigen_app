import 'dart:async';

import 'package:ffigen_app/ffigen_app.dart';
import 'package:ffigen_app_example/data/webview_data.dart';
import 'package:ffigen_app_example/enum/webview_data_enum.dart';
import 'package:ffigen_app_example/widget/music_webview.dart';
import 'package:ffigen_app_example/widget/split_compare.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await vrvTool.initialize();
  runApp(MaterialApp(home: const MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with TickerProviderStateMixin {
  final _streamController = StreamController<WebviewData>.broadcast();
  late final AnimationController _splitController = AnimationController(
    duration: const Duration(seconds: 1),
    vsync: this,
    value: 0,
  );
  // SplitCompareController(initialPosition: 0);

  _onLoad(int maxPage, int currentPage) {
    final page = currentPage + 1;
    if (page > maxPage) {
      return;
    }

    /// 渲染第二个页面
    _streamController.sink.add(
      WebviewData(type: WebviewDataEnum.renderFake, renderPage: page),
    );
  }

  _onMiddleNext(int nextPage) {
    _streamController.sink.add(
      WebviewData(type: WebviewDataEnum.renderFake, renderPage: nextPage),
    );
    _splitController.animateTo(.5);
  }

  _updateNote(dynamic note) {
    _streamController.sink.add(
      WebviewData(type: WebviewDataEnum.setFake, note: note),
    );
  }

  /// 已经翻页
  _onNext() {
    _splitController.animateTo(1);
  }

  _listener() {
    // if(_splitController.value == .5){

    // }else
    if (_splitController.value == 1.0) {
      _streamController.sink.add(WebviewData(type: WebviewDataEnum.resetFake));
      _splitController.value = 0;
    }
    // else if (_splitController.value == 0) {}
  }

  @override
  void initState() {
    _splitController.addListener(_listener);
    super.initState();
  }

  @override
  void dispose() {
    _splitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: GestureDetector(
          onTap: () async {
            _streamController.sink.add(WebviewData(type: WebviewDataEnum.play));
            // _splitController.value = 1;
            // await _splitController.animateTo(.5);
            // await _splitController.animateTo(1);
            // _splitController.animateTo(0);
          },
          child: const Text('Native Packages'),
        ),
      ),
      body: SizedBox(
        height: double.infinity,
        width: double.infinity,
        child: SplitCompare(
          left: MusicWebview(
            streamController: _streamController,
            key: ValueKey("value2"),
            fakePage: true,
          ),
          right: MusicWebview(
            key: ValueKey("value1"),
            streamController: _streamController,
            onLoad: _onLoad,
            onMiddleNext: _onMiddleNext,
            updateNote: _updateNote,
            onNext: _onNext,
          ),
          controller: _splitController,
        ),
      ),
    );
  }
}
