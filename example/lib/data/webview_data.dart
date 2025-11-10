import 'package:ffigen_app_example/enum/webview_data_enum.dart';

class WebviewData {
  final WebviewDataEnum type;
  final int? renderPage;
  final dynamic note;
  const WebviewData({required this.type, this.renderPage, this.note});
}
