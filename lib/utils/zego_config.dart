import 'package:flutter/material.dart';
import 'package:zego_express_engine/zego_express_engine.dart' show ZegoScenario, ZegoVideoMirrorMode;

class ZegoConfig {
  static final ZegoConfig instance = ZegoConfig._internal();
  ZegoConfig._internal();

  // int appID = 691259825; // Your AppID
  int appID = 2050296620; // Your AppID
  // String appSign = '9893ecd97509574b1511c211c3b0b38c29fece9cdc2ad18e4b2163f3e41404ea'; // Your AppSign
  String appSign = 'd83af5e7e14e214f8b997b9504dae5ee18f4608a6783ad3d9a01f8d8769cfc9a'; // Your AppSign
  String token = '';
  ZegoScenario scenario = ZegoScenario.Broadcast;
  bool enablePlatformView = false;
  String userID = 'host1234';
  String userName = 'M Irfan';

  // Mirror mode configurations
  ZegoVideoMirrorMode previewMirrorMode = ZegoVideoMirrorMode.OnlyPreviewMirror;
  ZegoVideoMirrorMode publishMirrorMode = ZegoVideoMirrorMode.NoMirror;

  bool enableHardwareEncoder = false;
}

class ZegoUtils {
  static showAlert(BuildContext context, String message) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Tips'),
            content: Text(message),
            actions: <Widget>[
              TextButton(
                child: Text('OK'),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              )
            ],
          );
        });
  }
}