import 'package:get/get.dart';
import 'package:get/get_connect/http/src/request/request.dart';

import '../utils/preference_manager.dart';


class AttendanceApiProvider<T> extends GetConnect{
  String apiKey = "123456";
  String liveUrl = "http://pvvnl.atil.info:7016/";
  String dvvnlLiveUrl = "http://dvvnl.atil.info:7020/";

  @override
  Future<void> onInit() async {
    final preferenceManager = Get.put(PreferenceManager());
    final entity = await preferenceManager.getValue("entity") ?? "PVVNL";
    httpClient.baseUrl = entity == "PVVNL" ? liveUrl : dvvnlLiveUrl;

    httpClient.defaultContentType = "application/json";
    httpClient.timeout = const Duration(seconds: 100);
    httpClient.addRequestModifier<T>((request) async {
      final preferenceManager = Get.put(PreferenceManager());
      final token = await preferenceManager.getValue("token") ?? "";
      final modifiedRequest = request as Request<T>;
      modifiedRequest.headers['Authorization'] = token;
      modifiedRequest.headers['apiKey'] = apiKey;
      return modifiedRequest;
    });
    super.onInit();
  }

  void changeBaseUrl(String entity) {
    httpClient.baseUrl = entity == "PVVNL" ? liveUrl : dvvnlLiveUrl;
  }

}