import 'dart:async';
import 'dart:convert';
import 'package:ffigen_app/ffigen_app.dart';
import 'package:ffigen_app_example/data/webview_data.dart';
import 'package:ffigen_app_example/enum/webview_data_enum.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

class MusicWebview extends StatefulWidget {
  final Function(int maxPage, int currentPage)? onLoad;
  final Function(int nextPage)? onMiddleNext;
  final Function()? onNext;
  final Function(dynamic note)? updateNote;
  final StreamController<WebviewData> streamController;
  final bool fakePage;
  const MusicWebview({
    super.key,
    this.onLoad,
    required this.streamController,
    this.fakePage = false,
    this.onMiddleNext,
    this.onNext,
    this.updateNote,
  });

  @override
  State<MusicWebview> createState() => _MusicWebviewState();
}

class _MusicWebviewState extends State<MusicWebview> {
  late final WebViewController _controller;
  final GlobalKey _key = GlobalKey();
  int? maxPage;
  int page = 1;
  bool playing = false;
  bool setFake = false;

  _load() async {
    final testFileStr = await rootBundle.loadString(
      "packages/ffigen_app/assets/test.musicxml",
    );

    final rs = vrvTool.loadData(testFileStr);
    if (!rs) {
      throw "load Err";
    }
  }

  _initVrvTool() async {
    _setOption();
    await _load();
    maxPage = vrvTool.vrvToolkitGetPageCount();
  }

  _handleMiddleNext(double time, int currentPage) {
    final nextElements = vrvTool.vrvToolkitGetElementsAtTime(
      (time * 1000).toInt() + 2000,
    );
    if (nextElements == null) return;
    final map = jsonDecode(nextElements);
    final int? nextPage = map["page"];
    if (nextPage != null && nextPage > currentPage) {
      widget.onMiddleNext?.call(nextPage);
    }
  }

  _handleNext() {
    widget.onNext?.call();
  }

  _init() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _initVrvTool();
      if (widget.onLoad == null || maxPage == null) return;
      widget.onLoad?.call(maxPage!, page);
      await _render();
    });

    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }
    _controller =
        WebViewController.fromPlatformCreationParams(params)
          ..setJavaScriptMode(JavaScriptMode.unrestricted)
          ..loadFlutterAsset("assets/test.html")
          ..addJavaScriptChannel(
            "Hightlighting",
            onMessageReceived: (msg) async {
              final time = double.tryParse(msg.message);
              if (time == null) return;
              final currentElements = vrvTool.vrvToolkitGetElementsAtTime(
                (time * 1000).toInt(),
              );
              if (currentElements == null) return;
              final map = jsonDecode(currentElements);
              final int? msgPage = map["page"];
              if (msgPage != null) {
                if (msgPage != page) {
                  /// 翻页了
                  page = msgPage;
                  setFake = true;
                  // await _render();
                  _handleNext();
                } else {
                  /// 当前还没有翻页，判断一段时间后需不需要翻页
                  _handleMiddleNext(time, msgPage);
                }
              }
              final List<dynamic>? notes = map["notes"];
              if (notes == null) return;
              for (var note in notes) {
                if (setFake) {
                  widget.updateNote?.call(note);
                } else {
                  await _controller.runJavaScript("""
                    noteElement = document.getElementById("$note");
                    if (noteElement){
                      noteElement.classList.add("playing");
                      console.log("find ------");
                    }else {
                      console.log("not find ------");
                    }
                    
                """);
                }
              }
            },
          )
          ..setNavigationDelegate(
            NavigationDelegate(
              onPageFinished: (url) {
                _render();
              },
            ),
          );
  }

  _rset() async {
    page = 1;
    await _stop();
    await _render();
  }

  _setOption() {
    final RenderBox renderBox =
        _key.currentContext!.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final h = 2100 * size.height / size.width;
    final opMap = {
      "pageHeight": h,
      "svgViewBox": true,
      "scaleToPageSize": true,
      "adjustPageHeight": true,
      "fontTextLiberation": true,
      "scale": 200,
    };
    final rs = vrvTool.vrvToolkitSetOptions(jsonEncode(opMap));
    if (!rs) {
      throw "set options err";
    }
  }

  _playMidi() async {
    if (playing || widget.fakePage) return;
    playing = true;
    try {
      final midi = vrvTool.vrvToolkitRenderToMIDI();
      final midiRs = jsonEncode(midi);
      await _controller.runJavaScript("""
      paly($midiRs)
    """);
    } catch (e) {
      playing = false;
    }
  }

  Future _render() async {
    if (maxPage == null || maxPage == 0) {
      return;
    }

    final rs = vrvTool.renderSvg(pageNo: page);
    if (rs == null) return;
    final cRs = jsonEncode(rs);
    await _controller.runJavaScript("""
      run(${cRs})
    """);

    await Future.delayed(Duration(seconds: 1));

    final der = vrvTool.getAllTime();
    print("总长度：$der");
  }

  Future _stop() async {
    if (widget.fakePage) return;
    await _controller.runJavaScript("""
MIDIjs.stop();
""");
  }

  _onData(WebviewData data) async {
    switch (data.type) {
      case WebviewDataEnum.renderFake:
        if (!widget.fakePage) return;
        final renderPage = data.renderPage;
        if (renderPage != null && renderPage != 0) {
          page = renderPage;
        }
        _render();
        break;
      case WebviewDataEnum.play:
        await _render();
        await _playMidi();
        break;
      case WebviewDataEnum.reset:
        _rset();
        break;
      case WebviewDataEnum.setFake:
        if (!widget.fakePage || data.note == null) return;
        await _controller.runJavaScript("""
            let playingNotes = document.querySelectorAll("g.note.playing");
                for (let playingNote of playingNotes) {
                  playingNote.classList.remove("playing");
                }
              noteElement = document.getElementById("${data.note}");
              if (noteElement){
                noteElement.classList.add("playing");
                console.log("find ------");
              }else {
                console.log("not find ------");
              }
              
                """);
        break;
      case WebviewDataEnum.resetFake:
        if (widget.fakePage) return;
        setFake = false;
        await _render();
        break;
    }
  }

  late final StreamSubscription<WebviewData> _subscription;

  @override
  void initState() {
    super.initState();
    _init();
    _subscription = widget.streamController.stream.listen(_onData);
  }

  @override
  void dispose() {
    _stop();

    /// 有两个实例的情况下手动父级清除
    // vrvTool.vrvToolkitDestructor();
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: WebViewWidget(key: _key, controller: _controller),
    );
  }
}
