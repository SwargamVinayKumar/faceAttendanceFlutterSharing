import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:face_attendance_flutter/components/label_value_txt.dart';
import 'package:face_attendance_flutter/request_model/attedance_request_model.dart';
import 'package:face_attendance_flutter/utils/preference_manager.dart';
import 'package:face_attendance_flutter/utils/statefullwrapper.dart';
import 'package:face_attendance_flutter/view_model/attendance_view_model.dart';
import 'package:facesdk_plugin/facedetection_interface.dart';
import 'package:facesdk_plugin/facesdk_plugin.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../components/heading.dart';
import '../components/primary_button.dart';
import '../person.dart';
import '../utils/custom_colors.dart';


class FaceAttendancePage extends StatefulWidget {
  final bool isSso;
  final List<Person> personList;
  FaceDetectionViewController? faceDetectionViewController;
  FaceAttendancePage({super.key, required this.personList, required this.isSso});

  @override
  State<FaceAttendancePage> createState() => _FaceAttendancePageState();
}

class _FaceAttendancePageState extends State<FaceAttendancePage> {

  final player = AudioPlayer();

  dynamic _faces;
  final attendanceViewModel = Get.put(AttendanceViewModel());
  double _livenessThreshold = 0;
  double _identifyThreshold = 0;
  bool _recognized = false;
  String _identifiedName = "";
  String _identifiedPersonalId = "";
  String _attendanceMarked = "";
  String _identifiedSimilarity = "";
  String _identifiedLiveness = "";
  String _identifiedYaw = "";
  String _identifiedRoll = "";
  String _identifiedPitch = "";
  // ignore: prefer_typing_uninitialized_variables
  var _identifiedFace;
  // ignore: prefer_typing_uninitialized_variables
  var _enrolledFace;
  final _facesdkPlugin = FacesdkPlugin();
  final preferenceManager = Get.put(PreferenceManager());
  RxBool faceDetected = true.obs;
  FaceDetectionViewController? faceDetectionViewController;
  Timer? _timer;



  @override
  void initState() {
    super.initState();
    faceDetected.value = true;
    loadSettings();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    player.dispose();
  }


  void tryAgainPopUp(){
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Text("Employee not matched,\n please try again",style: TextStyle(fontSize: 16,fontWeight: FontWeight.w600,color: CustomColors.textColor)),
                const SizedBox(height: 20),
                PrimaryButton(buttonTxt: "Close", buttonClick: () async {
                  Get.close(1);
                }),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }



  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    String? livenessThreshold = prefs.getString("liveness_threshold");
    String? identifyThreshold = prefs.getString("identify_threshold");
    setState(() {
      _livenessThreshold = double.parse(livenessThreshold ?? "0.85");
      _identifyThreshold = double.parse(identifyThreshold ?? "0.8");
    });
  }

  Future<void> faceRecognitionStart() async {
    final prefs = await SharedPreferences.getInstance();
    var cameraLens = prefs.getInt("camera_lens");

    setState(() {
      _faces = null;
      _recognized = false;
    });

    await faceDetectionViewController?.startCamera(cameraLens ?? 1);
  }

  Future<bool> onFaceDetected(faces) async {
    // if(Get.currentRoute != '/FaceAttendancePage'){
    //   return false;
    // }

    if(faceDetected.value == false){
      return false;
    }

    if (_recognized == true) {
      return false;
    }

    if (!mounted) return false;

    setState(() {
      _faces = faces;
    });

    bool recognized = false;
    double maxSimilarity = -1;
    String maxSimilarityName = "";
    String maxSimilarityId = "";
    double maxLiveness = -1;
    double maxYaw = -1;
    double maxRoll = -1;
    double maxPitch = -1;
    var enrolledFace, identifedFace;
    if (faces.length > 0) {
      var face = faces[0];
      for (var person in widget.personList) {
        double similarity = await _facesdkPlugin.similarityCalculation(
            face['templates'],person.templates) ??
            -1;
        if (maxSimilarity < similarity) {
          maxSimilarity = similarity;
          maxSimilarityName = person.name ?? "";
          maxSimilarityId = person.personnelId ?? "";
          maxLiveness = face['liveness'];
          maxYaw = face['yaw'];
          maxRoll = face['roll'];
          maxPitch = face['pitch'];
          identifedFace = face['faceJpg'];
          enrolledFace = person.faceJpg;
        }
      }

      if (maxSimilarity > _identifyThreshold && maxLiveness > _livenessThreshold) {
        recognized = true;
      }
      else if(maxSimilarity < _identifyThreshold && maxLiveness > _livenessThreshold){
        faceDetected.value = false;
      }
    }

    Future.delayed(const Duration(milliseconds: 100), () async {
      if (!mounted) return false;
      setState(() {
        _recognized = recognized;
        _identifiedName = maxSimilarityName;
        _identifiedPersonalId = maxSimilarityId;
        _identifiedSimilarity = maxSimilarity.toString();
        _identifiedLiveness = maxLiveness.toString();
        _identifiedYaw = maxYaw.toString();
        _identifiedRoll = maxRoll.toString();
        _identifiedPitch = maxPitch.toString();
        _enrolledFace = enrolledFace;
        _identifiedFace = identifedFace;
      });
      if (recognized) {
        faceDetectionViewController?.stopCamera();
        DateTime now = DateTime.now().toUtc().add(Duration(hours: 5, minutes: 30));

        String formattedDate =
            "${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year} "
            "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";

        setState(() {
          _attendanceMarked = formattedDate;
          _faces = null;
        });

        attendanceViewModel.faceDetected.value = true;
        attendanceViewModel.identifiedName = _identifiedName;
        attendanceViewModel.identifiedPersonalId = _identifiedPersonalId;
        attendanceViewModel.attendanceMarked = formattedDate;
        await successPlaySound();
        await attendanceViewModel.markAttendance(MarkAttendanceRequestModel(empid: maxSimilarityId, attendanceDate: formattedDate, latitude: attendanceViewModel.latitude.value.toString(), longitude: attendanceViewModel.longitude.value.toString(), geostatus: attendanceViewModel.geoStatus.value.toString(), reason: attendanceViewModel.remark.value, inserteddate: formattedDate),true,false,widget.isSso);
      }
      else if(faceDetected.value == false){
        await failPlaySound();
        attendanceViewModel.faceDetected.value = false;
        Future.delayed(const Duration(seconds: 2),(){
          Get.close(1);
        });
        // Get.close(1);
      }
    });

    return recognized;
  }


  Future<void> successPlaySound() async {
    await player.play(AssetSource('sounds/success.mp3'));
  }

  Future<void> failPlaySound() async {
    await player.play(AssetSource('sounds/fail.mp3'));
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        faceDetectionViewController?.stopCamera();
        return true;
      },
      child: StatefulWrapper(
        onInit: (){
          // remarkDialog();
          _timer = Timer(const Duration(seconds: 10), () {
            if (!mounted) return;
            faceDetectionViewController?.stopCamera();
            setState(() {
              _faces = null;
            });
            Get.snackbar("","Mark Time Out!",backgroundColor: CustomColors.primary,colorText: CustomColors.white,snackPosition: SnackPosition.BOTTOM);
            Get.close(2);
          });
        },
        onEnd:(){
          faceDetectionViewController?.stopCamera();
          _timer?.cancel();
        },
        child: Scaffold(
          body: SafeArea(
            top:true,
            child: Column(
              children: [
                _recognized == false ? Heading(buttonTxt: "Facial Attendance",buttonClick: (){
                  Get.back();
                }) : Heading(buttonTxt: "Attendance Marked",buttonClick: (){
                  Get.close(2);
                }),
                Expanded(
                  child: Stack(
                    children: <Widget>[
                      Visibility(visible:_recognized == false,child: FaceDetectingView(faceAttendancePageState: this)),
                      Visibility(visible:_recognized == false,
                        child: SizedBox(
                          width: double.infinity,
                          height: double.infinity,
                          child: CustomPaint(
                            painter: FacePainter(
                                faces: _faces, livenessThreshold: _livenessThreshold),
                          ),
                        ),
                      ),
                      Visibility(
                          visible: _recognized,
                          child: Container(decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [CustomColors.primary, CustomColors.secondary], // Define your gradient colors
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                          ),height: double.infinity,width: double.infinity,child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Expanded(child: SizedBox()),
                                SizedBox(width: MediaQuery.sizeOf(context).width * 0.7,child: Text("Attendance Registered Successfully",style: TextStyle(fontSize: 40,color: CustomColors.white,fontWeight: FontWeight.w600))),
                                const SizedBox(height: 20),
                                const Expanded(child: SizedBox()),
                                LabelValueTxt(label: "Employ Name", value: _identifiedName,textColor: CustomColors.white),
                                LabelValueTxt(label: "Personal Id", value: _identifiedPersonalId,textColor: CustomColors.white),
                                LabelValueTxt(label: "Attendance Time", value: _attendanceMarked,textColor: CustomColors.white),
                                SizedBox(width:200,height: 200,child: Image.asset("assets/images/success.png")),
                                const Expanded(child: SizedBox()),
                                const SizedBox(height: 20),
                              ],
                            ),
                          ))),
                      Obx(() => Visibility(
                            visible: _recognized == false && faceDetected.value == false,
                            child: Container(decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [CustomColors.failed, CustomColors.secondary], // Define your gradient colors
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),height: double.infinity,width: double.infinity,child: Padding(
                              padding: const EdgeInsets.all(15),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Expanded(child: SizedBox()),
                                  SizedBox(width: MediaQuery.sizeOf(context).width * 0.7,child: Text("Attendance Registered Failed",style: TextStyle(fontSize: 40,color: CustomColors.white,fontWeight: FontWeight.w600))),
                                  const SizedBox(height: 20),
                                  const Expanded(child: SizedBox()),
                                  Text("Employee Not Matched ,Please Try Again",style: TextStyle(fontSize: 20,color: CustomColors.white,fontWeight: FontWeight.w600)),
                                  const Expanded(child: SizedBox()),
                                  SizedBox(width:100,height: 100,child: Image.asset("assets/images/error.png")),
                                  const Expanded(child: SizedBox()),
                                  const SizedBox(height: 20),
                                ],
                              ),
                            ))),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FaceDetectingView extends StatefulWidget
    implements FaceDetectionInterface {
  _FaceAttendancePageState faceAttendancePageState;

  FaceDetectingView({super.key, required this.faceAttendancePageState});

  @override
  Future<void> onFaceDetected(faces) async {
    await faceAttendancePageState.onFaceDetected(faces);
  }

  @override
  State<StatefulWidget> createState() => _FaceDetectingViewState();
}

class _FaceDetectingViewState extends State<FaceDetectingView> {
  @override
  Widget build(BuildContext context) {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidView(
        viewType: 'facedetectionview',
        onPlatformViewCreated: _onPlatformViewCreated,
      );
    } else {
      return UiKitView(
        viewType: 'facedetectionview',
        onPlatformViewCreated: _onPlatformViewCreated,
      );
    }
  }

  void _onPlatformViewCreated(int id) async {
    final prefs = await SharedPreferences.getInstance();
    var cameraLens = prefs.getInt("camera_lens");

    widget.faceAttendancePageState.faceDetectionViewController = FaceDetectionViewController(id, widget);

    await widget.faceAttendancePageState.faceDetectionViewController
        ?.initHandler();

    int? livenessLevel = prefs.getInt("liveness_level");
    await widget.faceAttendancePageState._facesdkPlugin
        .setParam({'check_liveness_level': livenessLevel ?? 0});

    await widget.faceAttendancePageState.faceDetectionViewController
        ?.startCamera(cameraLens ?? 1);
  }
}

class FacePainter extends CustomPainter {
  dynamic faces;
  double livenessThreshold;
  FacePainter({required this.faces, required this.livenessThreshold});

  @override
  void paint(Canvas canvas, Size size) {
    if (faces != null) {
      var paint = Paint();
      paint.color = const Color.fromARGB(0xff, 0xff, 0, 0);
      paint.style = PaintingStyle.stroke;
      paint.strokeWidth = 3;

      for (var face in faces) {
        double xScale = face['frameWidth'] / size.width;
        double yScale = face['frameHeight'] / size.height;

        String title = "";
        Color color = const Color.fromARGB(0xff, 0xff, 0, 0);
        if (face['liveness'] < livenessThreshold) {
          color = const Color.fromARGB(0xff, 0xff, 0, 0);
          title = "Spoof" + face['liveness'].toString();
        } else {
          color = const Color.fromARGB(0xff, 0, 0xff, 0);
          title = "Real " + face['liveness'].toString();
        }

        TextSpan span =
        TextSpan(style: TextStyle(color: color, fontSize: 20), text: title);
        TextPainter tp = TextPainter(
            text: span,
            textAlign: TextAlign.left,
            textDirection: TextDirection.ltr);
        tp.layout();
        tp.paint(canvas, Offset(face['x1'] / xScale, face['y1'] / yScale - 30));

        paint.color = color;
        canvas.drawRect(
            Offset(face['x1'] / xScale, face['y1'] / yScale) &
            Size((face['x2'] - face['x1']) / xScale,
                (face['y2'] - face['y1']) / yScale),
            paint);
      }
    }
  }


  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}

