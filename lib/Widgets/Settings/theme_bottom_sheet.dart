import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ThemeBottomSheet extends StatefulWidget {
  final String selectedTheme;
  final Function(String) onThemeSelected;

  const ThemeBottomSheet({
    super.key,
    required this.selectedTheme,
    required this.onThemeSelected,
  });

  @override
  State<ThemeBottomSheet> createState() => _ThemeBottomSheetState();
}

class _ThemeBottomSheetState extends State<ThemeBottomSheet> {
  late String _localSelectedTheme;

  @override
  void initState() {
    super.initState();
    _localSelectedTheme = widget.selectedTheme;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Padding(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.w,
                height: 4.h,
                margin: EdgeInsets.only(bottom: 16.h),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2.r),
                ),
              ),
              Text(
                "انتخاب تم برنامه",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                  color: theme.colorScheme.secondary,
                ),
              ),
              SizedBox(height: 24.h),
              _themeOption("روشن", Icons.light_mode, "light"),
              SizedBox(height: 8.h),
              _themeOption("تاریک", Icons.dark_mode, "dark"),
              SizedBox(height: 16.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                  ),
                  onPressed: () {
                    widget.onThemeSelected(_localSelectedTheme);
                    Navigator.pop(context);
                  },
                  child: Text(
                    "تایید",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _themeOption(String title, IconData icon, String value) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: _localSelectedTheme == value
            ? theme.colorScheme.primary.withOpacity(0.15)
            : theme.colorScheme.secondary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: _localSelectedTheme == value
              ? theme.colorScheme.primary
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: () {
            setState(() {
              _localSelectedTheme = value;
            });
          },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    icon,
                    color: theme.colorScheme.primary,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.sp,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ),
                if (_localSelectedTheme == value)
                  Icon(
                    Icons.check_circle_rounded,
                    color: theme.colorScheme.primary,
                    size: 24.sp,
                  )
                else
                  Icon(
                    CupertinoIcons.circle,
                    color: Colors.grey[400],
                    size: 24.sp,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
