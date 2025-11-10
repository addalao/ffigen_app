import 'dart:ffi' as ffi;

typedef LookUp =
    ffi.Pointer<T> Function<T extends ffi.NativeType>(String symbolName);

typedef VrvToolkitRenderToSVGNative =
    ffi.Pointer<ffi.Char> Function(
      ffi.Pointer<ffi.Void> tkPtr,
      ffi.Int32 pageNo,
      ffi.Int8 xmlDeclaration, // bool 传给 C 通常用 Int8
    );

typedef VrvToolkitRenderToSVGDart =
    ffi.Pointer<ffi.Char> Function(
      ffi.Pointer<ffi.Void> tkPtr,
      int pageNo,
      int xmlDeclaration,
    );

typedef VrvToolkitRenderDataNative =
    ffi.Pointer<ffi.Char> Function(
      ffi.Pointer<ffi.Void> tkPtr,
      ffi.Pointer<ffi.Char> data,
      ffi.Pointer<ffi.Char> options,
    );

// Dart 侧函数类型（Dart 调用时）
typedef VrvToolkitRenderDataDart =
    ffi.Pointer<ffi.Char> Function(
      ffi.Pointer<ffi.Void> tkPtr,
      ffi.Pointer<ffi.Char> data,
      ffi.Pointer<ffi.Char> options,
    );

typedef VrvToolkitRenderToMIDINative =
    ffi.Pointer<ffi.Char> Function(ffi.Pointer<ffi.Void> tkPtr);

typedef VrvToolkitRenderToMIDIDart =
    ffi.Pointer<ffi.Char> Function(ffi.Pointer<ffi.Void> tkPtr);

typedef VrvToolkitDestructorNative =
    ffi.Void Function(ffi.Pointer<ffi.Void> tkPtr);

typedef VrvToolkitDestructorDart = void Function(ffi.Pointer<ffi.Void> tkPtr);

typedef VrvToolkitGetDescriptiveFeaturesNative =
    ffi.Pointer<ffi.Char> Function(
      ffi.Pointer<ffi.Void> tkPtr,
      ffi.Pointer<ffi.Char> options,
    );

typedef VrvToolkitGetDescriptiveFeaturesDart =
    ffi.Pointer<ffi.Char> Function(
      ffi.Pointer<ffi.Void> tkPtr,
      ffi.Pointer<ffi.Char> options,
    );

typedef VrvToolkitRenderToTimemapNative =
    ffi.Pointer<ffi.Char> Function(
      ffi.Pointer<ffi.Void> tkPtr,
      ffi.Pointer<ffi.Char> cOptions,
    );

typedef VrvToolkitRenderToTimemapDart =
    ffi.Pointer<ffi.Char> Function(
      ffi.Pointer<ffi.Void> tkPtr,
      ffi.Pointer<ffi.Char> cOptions,
    );

typedef VrvToolkitSetOptionsNative =
    ffi.Bool Function(
      ffi.Pointer<ffi.Void> tkPtr,
      ffi.Pointer<ffi.Char> options,
    );

typedef VrvToolkitSetOptionsDart =
    bool Function(ffi.Pointer<ffi.Void> tkPtr, ffi.Pointer<ffi.Char> options);

typedef VrvToolkitGetPageCountNative =
    ffi.Int32 Function(ffi.Pointer<ffi.Void> tkPtr);

typedef VrvToolkitGetPageCountDart = int Function(ffi.Pointer<ffi.Void> tkPtr);

typedef VrvToolkitGetElementsAtTimeNative =
    ffi.Pointer<ffi.Char> Function(
      ffi.Pointer<ffi.Void> tkPtr,
      ffi.Int32 millisec,
    );

typedef VrvToolkitGetElementsAtTimeDart =
    ffi.Pointer<ffi.Char> Function(ffi.Pointer<ffi.Void> tkPtr, int millisec);
