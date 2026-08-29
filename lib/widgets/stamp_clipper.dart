import 'dart:math' as math;
import 'package:flutter/material.dart';

class StampClipper extends CustomClipper<Path> {
  final double holeRadius;
  final double spacing;

  const StampClipper({
    this.holeRadius = 5.0,
    this.spacing = 18.0,
  });

  @override
  Path getClip(Size size) {
    final path = Path();
    final double w = size.width;
    final double h = size.height;
    final double r = holeRadius;

    path.moveTo(0, 0);

    // Top edge scallops
    int topHoles = (w / spacing).floor();
    double topRemaining = w - (topHoles * spacing);
    double topStart = topRemaining / 2;

    double currX = 0;
    while (currX < w) {
      if (currX >= topStart && (currX - topStart) % spacing < 1 && (currX + r * 2) <= w) {
        path.arcToPoint(
          Offset(currX + r * 2, 0),
          radius: Radius.circular(r),
          clockwise: false,
        );
        currX += r * 2;
      } else {
        currX += 2;
        path.lineTo(math.min(currX, w), 0);
      }
    }

    // Right edge scallops
    int rightHoles = (h / spacing).floor();
    double rightRemaining = h - (rightHoles * spacing);
    double rightStart = rightRemaining / 2;

    double currY = 0;
    while (currY < h) {
      if (currY >= rightStart && (currY - rightStart) % spacing < 1 && (currY + r * 2) <= h) {
        path.arcToPoint(
          Offset(w, currY + r * 2),
          radius: Radius.circular(r),
          clockwise: false,
        );
        currY += r * 2;
      } else {
        currY += 2;
        path.lineTo(w, math.min(currY, h));
      }
    }

    // Bottom edge scallops
    currX = w;
    while (currX > 0) {
      if (currX <= (w - topStart) && ((w - topStart) - currX) % spacing < 1 && (currX - r * 2) >= 0) {
        path.arcToPoint(
          Offset(currX - r * 2, h),
          radius: Radius.circular(r),
          clockwise: false,
        );
        currX -= r * 2;
      } else {
        currX -= 2;
        path.lineTo(math.max(currX, 0), h);
      }
    }

    // Left edge scallops
    currY = h;
    while (currY > 0) {
      if (currY <= (h - rightStart) && ((h - rightStart) - currY) % spacing < 1 && (currY - r * 2) >= 0) {
        path.arcToPoint(
          Offset(0, currY - r * 2),
          radius: Radius.circular(r),
          clockwise: false,
        );
        currY -= r * 2;
      } else {
        currY -= 2;
        path.lineTo(0, math.max(currY, 0));
      }
    }

    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant StampClipper oldClipper) =>
      oldClipper.holeRadius != holeRadius || oldClipper.spacing != spacing;
}