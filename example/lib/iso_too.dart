import 'dart:async';
import 'dart:ffi';
import 'dart:isolate';
import 'package:ffigen_app/ffigen_app.dart' as ffigen_app;
import 'package:flutter/foundation.dart';

class DemoData {
  String name;
  List<String> names;
  int age;
  DemoData({required this.name, required this.names, required this.age});
}

class IsoToo {
  final _rec = ReceivePort();
  StreamSubscription<dynamic>? _recSub;
  Isolate? _iso;
  SendPort? _handleProt;
  Future thread(int numData) async {
    _recSub = _rec.listen((data) {
      if (data is Pointer<Void>) {
        _handleProt?.send(data);
        return;
      }

      /// 这里是主线程,第一次
      if (data is SendPort) {
        if (kDebugMode) {
          print(1);
        }
        _handleProt = data;
        data.send(DemoData(name: "DemoData", names: ["1", "2"], age: 300));

        return;
      }
      if (_handleProt == null) return;
      data as String;
      if (data == "suicide") {
        _recSub?.cancel();
        _iso?.kill();
        _handleProt = null;
        return;
      }
    });

    _iso = await Isolate.spawn((sendProt) async {
      StreamSubscription<dynamic>? rs;
      final handle = ReceivePort();

      rs = handle.listen((data) {
        if (data is DemoData) {
          if (kDebugMode) {
            print(2);
          }
          final obj = ffigen_app.createObj();
          sendProt.send(obj);

          return;
        }
        if (data is Pointer<Void>) {
          ffigen_app.removeMyObj(data);
          rs?.cancel();
          rs = null;
          sendProt.send('suicide');
          return;
        }
        data as String;
        if (data == "stop") {
          /// 停止线程
          rs?.cancel();
          rs = null;
          sendProt.send("suicide");
          return;
        }
      });
      sendProt.send(handle.sendPort);
    }, _rec.sendPort);
  }

  stop() {
    _handleProt?.send("stop");
  }
}
