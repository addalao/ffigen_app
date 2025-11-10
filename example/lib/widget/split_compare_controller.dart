// import 'package:flutter/material.dart';

// class SplitCompareController extends ChangeNotifier {
//   SplitCompareController({double initialPosition = 0.5}) {
//     dividerPosition = initialPosition.clamp(0.0, 1.0);
//   }
//   late double dividerPosition;

//   updatePosition(Offset localPosition, double width) {
//     dividerPosition = (localPosition.dx / width).clamp(0.0, 1.0);
//     notifyListeners();
//   }

//   void setDivider(double position) {
//     dividerPosition = position.clamp(0.0, 1.0);
//     notifyListeners();
//   }
// }
