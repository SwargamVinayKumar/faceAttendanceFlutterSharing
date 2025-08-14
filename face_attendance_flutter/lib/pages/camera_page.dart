//
// import 'package:camerawesome/camerawesome_plugin.dart';
// import 'package:camerawesome/pigeon.dart';
// import 'package:face_attendance_flutter/components/heading.dart';
// import 'package:face_attendance_flutter/view_model/auth_view_model.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'dart:io';
// import '../utils/image_picker_controller.dart';
//
// class CameraPage extends StatelessWidget {
//   final String? label;
//   final VoidCallback? onbackClick;
//   final VoidCallback? onSubmit;
//   CameraPage({super.key,required this.label,required this.onbackClick,this.onSubmit});
//
//   final authViewModel = Get.put(AuthViewModel());
//   final hlImageController = Get.put(ImagePickerControllerComponent());
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         top:true,
//         child: Container(
//           color: Colors.white,
//           child: Column(
//             children: [
//               Heading(buttonTxt:label ?? "",buttonClick:onbackClick),
//               Expanded(
//                 child: CameraAwesomeBuilder.awesome(
//                   topActionsBuilder: (state) {
//                     state.captureState$.listen((MediaCapture? mediaCapture) {
//                       if (mediaCapture != null) {
//                         switch (mediaCapture.status) {
//                           case MediaCaptureStatus.success:
//                             mediaCapture.captureRequest.when(
//                               single: (single)  async {
//                                 File? capturedFile = single.file != null
//                                     ? File(single.file?.path ?? '')
//                                     : null;
//                                 if(capturedFile != null){
//                                   hlImageController.cameraFile.value = await authViewModel.getCorrectedFile(capturedFile);
//                                   onSubmit?.call();
//                                   // hlImageController.isCameraOpen.value = false;
//                                 }
//                                 // Get.back(result: capturedFile);
//                               },
//                             );
//                             break;
//                           case MediaCaptureStatus.capturing:
//                             break;
//                           case MediaCaptureStatus.failure:
//                             break;
//                         }
//                       }
//                     });
//                     return Container();
//                   },
//                   saveConfig: SaveConfig.photo(
//                     mirrorFrontCamera: true,
//                     exifPreferences: ExifPreferences(saveGPSLocation: true),
//                   ),
//                   sensorConfig: SensorConfig.single(
//                     sensor: Sensor.position(SensorPosition.front),
//                     flashMode: FlashMode.auto,
//                     aspectRatio: CameraAspectRatios.ratio_16_9,
//                     zoom: 0.0,
//                   ),
//                   enablePhysicalButton: true,
//                   previewFit: CameraPreviewFit.contain,
//                   onMediaTap: (mediaCapture) {
//                     mediaCapture.captureRequest.when(
//                       single: (single) async {
//                         debugPrint('single: ${single.file?.path}');
//                         File? capturedFile = single.file != null
//                             ? File(single.file?.path ?? '')
//                             : null;
//                         if(capturedFile != null){
//                           hlImageController.cameraFile.value = await authViewModel.getCorrectedFile(capturedFile);
//                           onSubmit?.call();
//                         }
//                         //   Get.back(result: capturedFile);
//                       },
//                     );
//                   },
//                   availableFilters: awesomePresetFiltersList,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
// }
//
