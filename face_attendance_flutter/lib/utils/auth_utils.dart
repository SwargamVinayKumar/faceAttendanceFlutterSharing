import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'dart:typed_data';

class AuthUtils {
  AuthUtils._();
  static String formatPrice(double price) => '\$${price.toStringAsFixed(2)}';
  static String formatDate(DateTime date) => DateFormat.yMd().format(date);


  static bool isValidBase64(String base64Str) {
    final base64Pattern = RegExp(r'^[A-Za-z0-9+/]+={0,2}$');
    return base64Pattern.hasMatch(base64Str) && (base64Str.length % 4 == 0);
  }

  static String repairBase64(String base64Str) {
    base64Str = base64Str.replaceAll(RegExp(r'[^A-Za-z0-9+/=]'), '');
    int mod = base64Str.length % 4;
    if (mod > 0) {
      base64Str += "=" * (4 - mod);
    }

    return base64Str;
  }


  static Future<bool> hasInternetConnection() async {
    var connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  static Future<String> compressFile(File file, {int maxSizeKB = 200}) async {
    if (!file.existsSync()){
      final base64String = await base64Encode(file.readAsBytesSync());
      return base64String;
    };

    int originalSizeKB = file.lengthSync() ~/ 1024;
    print('Original file size: ${originalSizeKB} KB');

    Directory tempDir = await getTemporaryDirectory();
    String newFilePath = path.join(tempDir.path, 'compressed_${path.basename(file.path)}');

    int quality = 90;
    File compressedFile = file;

    while (quality > 10) {
      List<int> compressedBytes = await FlutterImageCompress.compressWithList(
        await file.readAsBytes(),
        quality: quality,
      );

      compressedFile = File(newFilePath);
      await compressedFile.writeAsBytes(compressedBytes);

      int fileSizeKB = compressedFile.lengthSync() ~/ 1024;
      print('Compressed file size: ${fileSizeKB} KB');

      if (fileSizeKB <= maxSizeKB) break;

      quality -= 10;
    }
    final base64String = await base64Encode(compressedFile.readAsBytesSync());
    return base64String;
  }


  static Uint8List? decodeBase64Image(String base64Str) {
    try {
      if(base64Str.trim().isEmpty){
        return null;
      }
      else if (!isValidBase64(base64Str)) {
        base64Str = repairBase64(base64Str);
      }
      return base64Decode(base64Str);
    } catch (e) {
      print("Error decoding Base64: $e");
      return null;
    }
  }



  static int getDiscountPercentage(int mrp,int discount) {
    if (mrp <= 0) return 0;
    return ((discount / mrp) * 100).round();
  }

  static String calculateDistanceInKm({
    required double startLatitude,
    required double startLongitude,
    required double endLatitude,
    required double endLongitude
  }) {
    final lat1 = double.parse(startLatitude.toStringAsFixed(6));
    final lon1 = double.parse(startLongitude.toStringAsFixed(6));
    final lat2 = double.parse(endLatitude.toStringAsFixed(6));
    final log2 = double.parse(endLongitude.toStringAsFixed(6));

    const double earthRadius = 6371.0;
    final double dLat = _toRadians(lat2 - lat1);
    final double dLon = _toRadians(log2 - lon1);

    final double a =
        (sin(dLat / 2) * sin(dLat / 2)) +
            (cos(_toRadians(lat1)) * cos(_toRadians(lat2)) *
                sin(dLon / 2) * sin(dLon / 2));

    final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return "${(earthRadius * c).toStringAsFixed(2)}Km";

  }

  static double _toRadians(double degrees) {
    return degrees * pi / 180;
  }



  static String formatAsShortAmount(int amount) {
    if (amount < 1000) {
      return amount.toString(); // Return as-is for amounts less than 1000
    } else if (amount < 100000) {
      return (amount / 1000).toStringAsFixed(amount % 1000 == 0 ? 0 : 1) + "k"; // Thousands
    } else if (amount < 10000000) {
      return (amount / 100000).toStringAsFixed(amount % 100000 == 0 ? 0 : 1) + "L"; // Lakhs
    } else {
      return (amount / 10000000).toStringAsFixed(amount % 10000000 == 0 ? 0 : 1) + "Cr"; // Crores
    }
  }

  static String formatIndianCurrency(int amount) {
    final formatter = NumberFormat.decimalPattern('en_IN');
    return formatter.format(amount);
  }


  static String? validateRequestFields(List<String> requiredFields, Map<String, dynamic> body) {
    if (requiredFields.contains('mobile') && body['mobile']?.toString().length != 10) {
      return 'Check Your Mobile Number';
    }

    if (requiredFields.contains('otp') && body['otp']?.toString().length != 6) {
      return 'Check Your Otp';
    }

    if (requiredFields.contains('email') && !(body['email']?.toString().contains('@gmail.com') ?? false)) {
      return 'Check Your Email Id';
    }

    List<String> missingFields = requiredFields.where((field) {
      var value = body[field];
      return value == null ||
          value == '' ||
          (value is List && value.isEmpty);
    }).toList();

    if (missingFields.isNotEmpty) {
      return 'Missing required fields: ${missingFields.join(", ")}';
    }

    return null;
  }

  static Future<String?>  getAppVersion() async {
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  static Future<String?> getDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor;
    }
    return null;
  }


  static Future<Map<String, String?>> getDeviceDetails() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    String? imei;
    String? deviceVersion;
    String? deviceId;

    if (Platform.isAndroid) {
      // Request Permission
      if (await Permission.phone.request().isGranted) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        imei = androidInfo.id; // IMEI
        deviceVersion = androidInfo.version.release; // Android version
        deviceId = androidInfo.id; // Device ID
      }
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      imei = iosInfo.identifierForVendor; // No IMEI on iOS, so use identifierForVendor
      deviceVersion = iosInfo.systemVersion; // iOS version
      deviceId = iosInfo.identifierForVendor;
    }

    return {
      "imei": imei,
      "deviceVersion": deviceVersion,
      "deviceId": deviceId
    };
  }

  static String  getSource(){
    return Platform.isAndroid ? "android" : "ios";
  }



  static String convertDate(String? timestamp) {
    DateTime dateTime;

    if (timestamp == null || timestamp.trim().isEmpty) {
      dateTime = DateTime.now().toUtc();
    } else {
      dateTime = DateTime.parse(timestamp).toUtc();
    }

    DateTime istDateTime = dateTime.add(Duration(hours: 5, minutes: 30));
    String formattedDate = DateFormat('MMMM dd | yyyy | hh:mm a').format(istDateTime);

    return formattedDate;
  }


}