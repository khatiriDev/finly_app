import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomTabBar extends StatefulWidget {
  final Function(int) onTabChanged;

  const CustomTabBar({super.key, required this.onTabChanged});

  @override
  CustomTabBarState createState() => CustomTabBarState();
}

class CustomTabBarState extends State<CustomTabBar> {
  int selectedIndex = 1;

  final tabs = ["هفتگی", "ماهانه", "سالانه"];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 24.h),
      padding: EdgeInsets.all(6.w),
      height: 48.h,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: selectedIndex == 0
                ? Alignment.centerRight
                : selectedIndex == 1
                ? Alignment.center
                : Alignment.centerLeft,
            child: Container(
              width: (MediaQuery.of(context).size.width - 64) / 3,
              margin: EdgeInsets.symmetric(horizontal: 2.w),

              decoration: BoxDecoration(
                color: theme.brightness == Brightness.light
                    ? Colors.white
                    : Colors.black.withOpacity(0.40),
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(
              tabs.length,
              (index) => Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() => selectedIndex = index);
                    widget.onTabChanged(index);
                  },
                  child: Container(
                    alignment: Alignment.center,
                    child: Text(
                      tabs[index],
                      style: TextStyle(
                        color: selectedIndex == index
                            ? theme.primaryColor
                            : Colors.grey,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
