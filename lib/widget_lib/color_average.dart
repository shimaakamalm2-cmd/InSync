import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:image/image.dart';

Future<ui.Color> getAverageColor() async {

  Image bitmap = decodeImage((await PlatformAssetBundle().load('assets/images/logo.png')).buffer.asUint8List())!;
  var blurred = gaussianBlur(bitmap, radius: 20);


  int redBucket = 0;
  int greenBucket = 0;
  int blueBucket = 0;
  int pixelCount = 0;

  for (var pixel in blurred) {

    int red = pixel.r.toInt();
    int green = pixel.g.toInt();
    int blue = pixel.b.toInt();

    // if (!((red <= 125 && blue <= 20 && green <= 100) || (red >= 180 && blue >= 200 && green >= 185))) {
      redBucket += red;
      greenBucket += green;
      blueBucket += blue;
      pixelCount++;
    // }
  }
  
  return ui.Color.fromRGBO(redBucket ~/ pixelCount, blueBucket ~/ pixelCount, greenBucket ~/ pixelCount, 1);
}