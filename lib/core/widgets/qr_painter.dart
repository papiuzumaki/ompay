import 'package:flutter/material.dart';

class QrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.black;
    final c = size.width / 21;
    void r(int x, int y, int w, int h) =>
        canvas.drawRect(Rect.fromLTWH(x*c, y*c, w*c, h*c), p);
    void w(int x, int y, int ww, int h) =>
        canvas.drawRect(Rect.fromLTWH(x*c, y*c, ww*c, h*c), Paint()..color=Colors.white);

    w(0,0,21,21);
    r(0,0,7,7);w(1,1,5,5);r(2,2,3,3);
    r(14,0,7,7);w(15,1,5,5);r(16,2,3,3);
    r(0,14,7,7);w(1,15,5,5);r(2,16,3,3);
    r(8,6,1,1);r(10,6,1,1);r(12,6,1,1);
    r(6,8,1,1);r(6,10,1,1);r(6,12,1,1);
    r(7,7,1,1);r(8,8,2,1);r(11,8,1,1);r(13,8,1,1);
    r(8,9,1,1);r(10,9,2,1);r(9,10,1,1);r(11,10,2,1);
    r(8,11,2,1);r(12,11,1,1);r(8,12,1,1);r(10,12,1,1);r(12,12,1,1);
    r(7,13,1,1);r(9,13,2,1);r(14,7,2,1);r(17,7,1,1);r(19,7,1,1);
    r(14,8,1,1);r(16,8,2,1);r(15,9,1,1);r(18,9,2,1);
    r(14,10,2,1);r(17,10,1,1);r(14,11,1,1);r(16,11,1,1);r(19,11,1,1);
    r(15,12,2,1);r(18,12,1,1);r(7,14,1,1);r(9,14,2,1);r(12,14,1,1);
    r(8,15,1,1);r(11,15,1,1);r(13,15,1,1);r(7,16,2,1);r(10,16,2,1);
    r(8,17,1,1);r(11,17,1,1);r(13,17,1,1);r(7,18,1,1);r(9,18,2,1);r(12,18,2,1);
    r(8,19,1,1);r(10,19,1,1);r(7,20,1,1);r(9,20,1,1);r(11,20,2,1);
  }
  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
