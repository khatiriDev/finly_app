import 'dart:io';

import 'package:financial_app/Widgets/back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FullImageScreen extends StatelessWidget {
  final String path;
  const FullImageScreen(this.path, {super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: theme.scaffoldBackgroundColor,
          foregroundColor: theme.colorScheme.secondary,
          title: Text(
            "مشاهده تصویر",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20.sp,
              color: theme.colorScheme.secondary,
            ),
          ),
          leading: BackButtonWidget(color: theme.colorScheme.secondary),
        ),
        body: Padding(
          padding: EdgeInsets.fromLTRB(1, 4.h, 1, 16.h),
          child: InteractiveViewer(
            minScale: 0.5,
            maxScale: 5.0,
            child: Center(
              child: ClipRRect(
                borderRadius: BorderRadiusGeometry.circular(16.r),
                child: Image.file(File(path), fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
