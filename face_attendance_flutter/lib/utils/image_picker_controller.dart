
import 'package:flutter/material.dart';
import 'dart:io';
import 'package:get/get.dart';
import 'package:hl_image_picker/hl_image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../view_model/auth_view_model.dart';
import 'custom_colors.dart';


class ImagePickerControllerComponent extends GetxController {
  Rx<File> uploadingFile = File('').obs;
  Rx<File> cameraFile = File('').obs;
  Rx<File> modifiedCameraFile = File('').obs;
  final authViewModel = Get.put(AuthViewModel());
  final _picker = HLImagePicker();

  final bool _isCroppingEnabled = false;
  final bool _isExportThumbnail = true;
  final bool _enablePreview = false;
  final int _numberOfColumn = 3;
  final bool _includePrevSelected = false;
  CropAspectRatio? _aspectRatio;
  List<CropAspectRatioPreset>? _aspectRatioPresets;
  final double _compressQuality = 0.9;
  final CroppingStyle _croppingStyle = CroppingStyle.normal;


  Future<bool> openPicker(MediaType mediaType) async {
    try {
      await _requestStoragePermission();
      List<HLPickerItem> resultItems;
      resultItems = await _picker.openPicker(
        cropping: _isCroppingEnabled,
        selectedIds: _includePrevSelected ? [uploadingFile.value.path] : null,
        pickerOptions: HLPickerOptions(
          mediaType: mediaType,
          enablePreview: _enablePreview,
          isExportThumbnail: _isExportThumbnail,
          thumbnailCompressFormat: CompressFormat.jpg,
          thumbnailCompressQuality: 0.9,
          numberOfColumn: _numberOfColumn,
          isGif: true,
        ),
        cropOptions: HLCropOptions(
          aspectRatio: _aspectRatio,
          aspectRatioPresets: _aspectRatioPresets,
          compressQuality: _compressQuality,
          compressFormat: CompressFormat.jpg,
          croppingStyle: _croppingStyle,
        ),
      );
      if (resultItems.isNotEmpty) {
        final selectedImageFile = File(resultItems.first.path);
        if (await selectedImageFile.exists()) {
          uploadingFile.value = selectedImageFile;
        } else {
          Get.snackbar("Selected file does not exist at the specified path.",'',snackPosition: SnackPosition.BOTTOM,backgroundColor: Colors.red,colorText: Colors.white);
          return false;
        }
      }
      return resultItems.isNotEmpty;
    } catch (e) {
      debugPrint(e.toString());
      return false;
    }
  }






  Future _requestStoragePermission() async {
    final status = await Permission.storage.status;
    if (!status.isGranted) {
      await Permission.storage.request();
    }
  }

  Future<bool> requestCameraPermission() async {
    var status = await Permission.camera.status;
    if (!status.isGranted) {
      status = await Permission.camera.request();
    }
    return status.isGranted;
  }

  Future captureSelfie() async {
    requestCameraPermission();
    try {
      final image = await _picker.openCamera(
        cropping: false,
        cameraOptions: const HLCameraOptions(
          cameraType: CameraType.image,
          recordVideoMaxSecond: 40,
          isExportThumbnail: false,
          thumbnailCompressFormat: CompressFormat.jpg,
          thumbnailCompressQuality: 0.9,
        ),
        cropOptions: HLCropOptions(
          aspectRatio: _aspectRatio,
          aspectRatioPresets: _aspectRatioPresets,
          croppingStyle: _croppingStyle,
        ),
      );
      print("Hello Frud ${image.path}");
      cameraFile.value = File(image.path);
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  Future captureImage() async {
    requestCameraPermission();
    try {
      final image = await _picker.openCamera(
        cropping: false,
        cameraOptions: const HLCameraOptions(
          cameraType: CameraType.image,
          recordVideoMaxSecond: 40,
          isExportThumbnail: false,
          thumbnailCompressFormat: CompressFormat.jpg,
          thumbnailCompressQuality: 0.9,
        ),
        cropOptions: HLCropOptions(
          aspectRatio: _aspectRatio,
          aspectRatioPresets: _aspectRatioPresets,
          croppingStyle: _croppingStyle,
        ),
      );
      cameraFile.value = File(image.path);
    } catch (e) {
      debugPrint(e.toString());
    }
  }



// Future<Rx<PostMediaType>?> setUploadType(PostMediaType type) async {
  //   mediaUploadType.value = type;
  // }

}