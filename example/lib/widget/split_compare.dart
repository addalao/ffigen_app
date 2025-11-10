// import 'package:ffigen_app_example/widget/split_compare_controller.dart';
import 'package:flutter/material.dart';

class SplitCompare extends StatelessWidget {
  final Widget left;
  final Widget right;
  final AnimationController controller;
  final void Function()? onEnd;
  const SplitCompare({
    super.key,
    required this.left,
    required this.right,
    required this.controller,
    this.onEnd,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;

        return AnimatedBuilder(
          builder: (context, w) {
            return Stack(
              fit: StackFit.expand,
              children: [
                /// 底层 Widget
                right,

                /// 上层裁剪 Widget
                ClipRect(
                  clipper: _LeftClipper(controller.value),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    widthFactor: controller.value,
                    child: left,
                  ),
                ),

                /// 中间可拖动分割线
                Positioned(
                  left: controller.value * width - 1,
                  // onEnd: onEnd,
                  top: 0,
                  bottom: 0,
                  // duration: Duration(milliseconds: 5000),
                  child: Container(
                    width: 3,
                    color: Colors.white,
                    child: Center(
                      child: Container(width: 3, color: Colors.black),
                    ),
                  ),
                ),

                /// 拖动手柄
                Positioned(
                  left: controller.value * width - 20,
                  top: 0,
                  bottom: 0,
                  width: 40,
                  child: MouseRegion(
                    cursor: SystemMouseCursors.resizeLeftRight,
                    child: Container(color: Colors.transparent),
                  ),
                ),
              ],
            );
          },
          animation: controller,
        );
      },
    );
  }
}

class _LeftClipper extends CustomClipper<Rect> {
  final double position; // 0~1

  _LeftClipper(this.position);

  @override
  Rect getClip(Size size) {
    return Rect.fromLTRB(0, 0, size.width * position, size.height);
  }

  @override
  bool shouldReclip(_LeftClipper oldClipper) => oldClipper.position != position;
}
