import 'dart:async';
import 'dart:isolate';

class MyBindings {
  // 假设有一个原生方法 sumLongRunning
  static int sumLongRunning(int a, int b) {
    // 假设调用了某些原生代码
    return a + b;
  }
}

/// 测试dart 隔离
class IsoTest {
  Isolate? iso;
  int _count = 0;

  test(int data) async {
    if (iso != null) return;

    /// 初始化的时候有用，之后没用
    final rec = ReceivePort();

    /// 初始化之前没用，之后提交请求的点
    SendPort? prot;
    StreamSubscription<dynamic>? closeRs;
    closeRs = rec.listen((data) {
      if (data is SendPort) {
        /// 初始化?
        /// 获取到隔离区的操作点
        print("初始化,猜测1");
        prot = data;
        return;
      }
      _count += 1;
      print("这里是主区,收到消息--$data---count--$_count");
      if (data == "allow") {
        print("主区关闭");
        closeRs?.cancel();
        prot?.send("close");
        return;
      }
      print("后续");
    });

    /// 隔离初始化
    iso = await Isolate.spawn<SendPort>(
      (sendProt) async {
        final help = ReceivePort();
        StreamSubscription<dynamic>? rs;
        rs = help.listen((data) {
          if (data == "close") {
            print("隔离区关闭");
            rs?.cancel();
            return;
          }
          // _count += 1; // 这里会报错
          print("这里是隔离区，接收到主区的信号,$data");
          MyBindings.sumLongRunning(1, 2);

          if (data == "suicide") {
            sendProt.send("allow");
            return;
          }
          if (data is! String) return;
          sendProt.send("${data}__callback");
        });

        /// 回传操作点
        sendProt.send(help.sendPort);
      },

      /// 回调点
      rec.sendPort,
    );
    await Future.delayed(Duration(seconds: 2));
    final initRs = prot != null;
    print("等待了两秒，此时拿到了操作点:$initRs");
    if (!initRs) return;
    prot?.send("message1");
    await Future.delayed(Duration(seconds: 2));
    prot?.send("message2");
    await Future.delayed(Duration(seconds: 2));
    prot?.send("message3");
    await Future.delayed(Duration(seconds: 2));
    prot?.send("suicide");
  }

  test2() {
    iso?.kill();
    iso = null;
  }
}
