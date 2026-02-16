import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

class SavingsSummary extends StatelessWidget {
  final int totalSaved;
  final int totalTarget;

  const SavingsSummary({
    super.key,
    required this.totalSaved,
    required this.totalTarget,
  });

  String _formatNumberWithSeparator(int number) {
    if (number == 0) {
      return 'صفر';
    }
    return number
        .toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',')
        .toPersianDigit();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withOpacity(0.82),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10.r),
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.1),
            blurRadius: 10.r,
          ),
        ],
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'خلاصه هدف های شما',
            style: TextStyle(fontSize: 13.sp, color: Colors.white70),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'کل پس‌انداز شده',
                    style: TextStyle(fontSize: 11.sp, color: Colors.white70),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${_formatNumberWithSeparator(totalSaved)} تومان',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'کل اهداف',
                    style: TextStyle(fontSize: 11.sp, color: Colors.white70),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '${_formatNumberWithSeparator(totalTarget)} تومان',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: LinearProgressIndicator(
              value: totalTarget == 0 ? 0 : totalSaved / totalTarget,
              minHeight: 6.h,
              backgroundColor: Colors.white24,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            '${(totalTarget == 0 ? 0 : (totalSaved / totalTarget * 100).truncate()).toString().toPersianDigit()}% از اهداف کامل شده است.',
            style: TextStyle(fontSize: 11.sp, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}
