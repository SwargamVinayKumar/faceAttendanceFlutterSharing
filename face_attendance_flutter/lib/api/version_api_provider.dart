import 'package:get/get.dart';
import 'package:get/get_connect/http/src/request/request.dart';

import '../utils/preference_manager.dart';


class VersionApiProvider<T> extends GetConnect{
  String apiKey = "123456";
  String liveUrl = true ? "https://kinzconstruction.el.r.appspot.com/dealer/" : "http://192.168.0.218:3053/dealer/";

  @override
  Future<void> onInit() async {
    final preferenceManager = Get.put(PreferenceManager());
    httpClient.baseUrl = liveUrl;
    httpClient.defaultContentType = "application/json";
    httpClient.timeout = const Duration(seconds: 100);
    httpClient.addRequestModifier<T>((request) async {
      final token = await preferenceManager.getValue("token") ?? "";
      final modifiedRequest = request as Request<T>;
      modifiedRequest.headers['Authorization'] = token;
      modifiedRequest.headers['apiKey'] = apiKey;
      return modifiedRequest;
    });
    super.onInit();
  }

}