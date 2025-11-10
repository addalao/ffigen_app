/// 需要对照c_wrapper.h进行观看
library;

import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:ffigen_app/type/type.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'dart:ffi' as ffi;

import 'package:path_provider/path_provider.dart';

typedef _VrvToolkitConstructorResourcePathNative =
    ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Char>);
typedef _VrvToolkitConstructorResourcePathDart =
    ffi.Pointer<ffi.Void> Function(ffi.Pointer<ffi.Char>);

class VrvTool {
  late final LookUp _verovioLookup;

  /// 整个操作核心
  ffi.Pointer<ffi.Void>? tk;

  VrvTool({required ffi.DynamicLibrary verovioLibrary}) {
    _verovioLookup = verovioLibrary.lookup;
  }

  /// 防止多次调用
  bool initializeing = false;

  /// 初始化，获取核心
  Future initialize() async {
    if (initializeing) return;
    initializeing = true;
    if (tk != null) return;
    try {
      await _copyAssetDataFolder();
      final appDir = await getApplicationSupportDirectory();
      final resourcePath = '${appDir.path}/data';
      tk = _getVrvToolkitForResourcePath(resourcePath);
    } catch (e) {
      initializeing = false;
      log("初始化失败");
    }
  }

  /// 复制数据文件到c可以访问的沙盒环境中
  /// 还缺少缓存判断，现在每一次都会删除文件重新复制
  Future<void> _copyAssetDataFolder() async {
    // 获取应用私有目录 (/data/data/<package>/files)
    final Directory appDir = await getApplicationSupportDirectory();
    final Directory targetDir = Directory('${appDir.path}/data');
    final exists = await targetDir.exists();
    if (exists) return;

    // if (kDebugMode && await targetDir.exists()) {
    //   return;

    //   /// TOOD 暂时先不复制了
    //   await targetDir.delete(recursive: true); // 递归删除整个目录
    //   print("目录存在，删除");
    // }
    await targetDir.create(recursive: true);

    // 使用官方 AssetManifest API 获取所有资源
    final AssetManifest manifest = await AssetManifest.loadFromAssetBundle(
      rootBundle,
    );
    final List<String> assetPaths =
        manifest.listAssets().where((path) {
          return path.startsWith('packages/ffigen_app/assets/data/') &&
              !path.split('/').last.startsWith('.'); // 忽略隐藏文件，如 .DS_Store
        }).toList();

    if (kDebugMode) {
      print('📦 共找到 ${assetPaths.length} 个资源文件');
    }
    // 遍历复制
    for (var i = 0; i < assetPaths.length; i++) {
      final assetPath = assetPaths[i];
      final relativePath = assetPath.substring(
        'packages/ffigen_app/assets/'.length,
      ); // 去掉 assets/ 前缀
      final File outFile = File('${appDir.path}/$relativePath');

      await outFile.parent.create(recursive: true);

      final data = await rootBundle.load(assetPath);
      await outFile.writeAsBytes(data.buffer.asUint8List());
      if (i < 3) print('复制示例: $assetPath -> ${outFile.path}');
    }

    if (kDebugMode) {
      print('✅ 已成功复制所有文件到: ${targetDir.path}');
      final testRs = await _verifyAssetCopied('data/Bravura.xml');
      print(
        "复制结果 data/Bravura.xml 是否存在：${testRs}",
      ); // 这里输出复制结果 data/Bravura.xml 是否存在：true
    }
  }

  Future<bool> _verifyAssetCopied(String relativePath) async {
    // 获取应用私有目录
    final Directory appDir = await getApplicationSupportDirectory();

    // 目标文件完整路径
    final File file = File('${appDir.path}/$relativePath');

    // 返回是否存在
    return file.existsSync();
  }

  /// 获取c函数，对应 vrvToolkit_constructorResourcePath
  /// 初始化句柄，并且指定资源文件
  late final _vrvToolkitConstructorResourcePath =
      _verovioLookup<
        ffi.NativeFunction<_VrvToolkitConstructorResourcePathNative>
      >(
        'vrvToolkit_constructorResourcePath',
      ).asFunction<_VrvToolkitConstructorResourcePathDart>();

  /// 对于 [_vrvToolkitConstructorResourcePath] 的实际应用
  /// ```dart
  /// final appDir = await getApplicationSupportDirectory();
  /// final resourcePath = '${appDir.path}/data';
  /// final tk = _getVrvToolkitForResourcePath(resourcePath);
  /// ```
  ffi.Pointer<ffi.Void> _getVrvToolkitForResourcePath(String resourcePath) {
    final pathPtr = resourcePath.toNativeUtf8();

    final toolkitPtr = _vrvToolkitConstructorResourcePath(
      pathPtr.cast<ffi.Char>(),
    );
    malloc.free(pathPtr);
    return toolkitPtr;
  }

  late final _vrvToolkitLoadData =
      _verovioLookup<
            ffi.NativeFunction<
              ffi.Bool Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>)
            >
          >('vrvToolkit_loadData')
          .asFunction<
            bool Function(ffi.Pointer<ffi.Void>, ffi.Pointer<ffi.Char>)
          >();
  bool _checkTk() {
    final rs = tk != null && tk!.address != 0;
    if (!rs && kDebugMode) {
      print("还未初始化，请调用 initialize");
    }
    return rs;
  }

  /// 加载数据
  bool loadData(String data) {
    try {
      if (!_checkTk()) return false;
      final xmlCString = data.toNativeUtf8();
      final rs = _vrvToolkitLoadData(tk!, xmlCString.cast<ffi.Char>());
      calloc.free(xmlCString);

      return rs;
    } catch (e) {
      return false;
    }
  }

  late final _vrvToolkitRenderToSVG =
      _verovioLookup<ffi.NativeFunction<VrvToolkitRenderToSVGNative>>(
        'vrvToolkit_renderToSVG',
      ).asFunction<VrvToolkitRenderToSVGDart>();

  String? renderSvg({pageNo = 1, bool xmlDeclaration = false}) {
    if (!_checkTk()) return null;
    final ptr = _vrvToolkitRenderToSVG(tk!, pageNo, xmlDeclaration ? 1 : 0);
    final svgString = ptr.cast<Utf8>().toDartString();
    return svgString;
  }

  late final _vrvToolkitRenderData =
      _verovioLookup<ffi.NativeFunction<VrvToolkitRenderDataNative>>(
        'vrvToolkit_renderData',
      ).asFunction<VrvToolkitRenderDataDart>();

  String? vrvToolkitRenderData(String data, String options) {
    if (!_checkTk()) return null;
    final dataPtr = data.toNativeUtf8().cast<ffi.Char>();
    final optPtr = options.toNativeUtf8().cast<ffi.Char>();

    final resultPtr = _vrvToolkitRenderData(tk!, dataPtr, optPtr);

    // 将返回的 C 字符串转为 Dart String
    final result = resultPtr.cast<Utf8>().toDartString();

    calloc.free(dataPtr);
    calloc.free(optPtr);

    return result;
  }

  late final _vrvToolkitRenderToMIDI =
      _verovioLookup<ffi.NativeFunction<VrvToolkitRenderToMIDINative>>(
        'vrvToolkit_renderToMIDI',
      ).asFunction<VrvToolkitRenderToMIDIDart>();

  String? vrvToolkitRenderToMIDI() {
    if (!_checkTk()) return null;
    final resultPtr = _vrvToolkitRenderToMIDI(tk!);

    // 转成Dart字符串
    final result = resultPtr.cast<Utf8>().toDartString();

    return result;
  }

  late final _vrvToolkitDestructor =
      _verovioLookup<ffi.NativeFunction<VrvToolkitDestructorNative>>(
        'vrvToolkit_destructor',
      ).asFunction<VrvToolkitDestructorDart>();

  /// 销毁实例
  void vrvToolkitDestructor() {
    if (!_checkTk()) return;
    if (tk!.address != 0) {
      _vrvToolkitDestructor(tk!);
    }
  }

  late final _vrvToolkitGetDescriptiveFeatures =
      _verovioLookup<
        ffi.NativeFunction<VrvToolkitGetDescriptiveFeaturesNative>
      >(
        'vrvToolkit_getDescriptiveFeatures',
      ).asFunction<VrvToolkitGetDescriptiveFeaturesDart>();

  String? vrvToolkitGetDescriptiveFeatures({String options = "{}"}) {
    if (!_checkTk()) return null;
    final optPtr = options.toNativeUtf8().cast<ffi.Char>();

    final resultPtr = _vrvToolkitGetDescriptiveFeatures(tk!, optPtr);

    final result = resultPtr.cast<Utf8>().toDartString();

    calloc.free(optPtr);

    return result;
  }

  late final _vrvToolkitRenderToTimemap =
      _verovioLookup<ffi.NativeFunction<VrvToolkitRenderToTimemapNative>>(
        'vrvToolkit_renderToTimemap',
      ).asFunction<VrvToolkitRenderToTimemapDart>();

  String? vrvToolkitRenderToTimemap({String options = "{}"}) {
    if (!_checkTk()) return null;
    final optPtr = options.toNativeUtf8().cast<ffi.Char>();

    final resultPtr = _vrvToolkitRenderToTimemap(tk!, optPtr);

    final result = resultPtr.cast<Utf8>().toDartString();

    calloc.free(optPtr);

    return result;
  }

  String? getAllTime() {
    final str = vrvToolkitRenderToTimemap();
    if (str == null) return null;
    final List<dynamic> timemap = jsonDecode(str);
    if (timemap.isEmpty) return null;
    double maxTimeMs = 0.0;
    for (final entry in timemap) {
      if (entry['tstamp'] != null) {
        final t = (entry['tstamp'] as num).toDouble();
        if (t > maxTimeMs) maxTimeMs = t;
      }
    }
    return (maxTimeMs / 1000.0).toString();
  }

  /// 设置渲染等选项
  late final _vrvToolkitSetOptions =
      _verovioLookup<ffi.NativeFunction<VrvToolkitSetOptionsNative>>(
        'vrvToolkit_setOptions',
      ).asFunction<VrvToolkitSetOptionsDart>();

  bool vrvToolkitSetOptions(String options) {
    if (!_checkTk()) {
      return false;
    }
    final optionsPtr = options.toNativeUtf8().cast<ffi.Char>();
    final result = _vrvToolkitSetOptions(tk!, optionsPtr);
    malloc.free(optionsPtr);
    return result;
  }

  late final _vrvToolkitGetPageCount =
      _verovioLookup<ffi.NativeFunction<VrvToolkitGetPageCountNative>>(
        'vrvToolkit_getPageCount',
      ).asFunction<VrvToolkitGetPageCountDart>();

  /// 获取一共有多少页
  int? vrvToolkitGetPageCount() {
    if (!_checkTk()) return null;
    return _vrvToolkitGetPageCount(tk!);
  }

  late final _vrvToolkitGetElementsAtTime =
      _verovioLookup<ffi.NativeFunction<VrvToolkitGetElementsAtTimeNative>>(
        'vrvToolkit_getElementsAtTime',
      ).asFunction<VrvToolkitGetElementsAtTimeDart>();

  String? vrvToolkitGetElementsAtTime(int millisec) {
    if (!_checkTk()) return null;
    final ptr = _vrvToolkitGetElementsAtTime(tk!, millisec);
    if (ptr == ffi.nullptr) return '';
    return ptr.cast<Utf8>().toDartString();
  }
}
