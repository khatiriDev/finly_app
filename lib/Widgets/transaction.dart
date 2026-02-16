import 'dart:math';
import 'package:financial_app/Data/Models/transaction.dart';
import 'package:financial_app/Screens/transaction_info.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:page_transition/page_transition.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

class TransactionWidget extends StatelessWidget {
  final Transaction transaction;
  final bool? infoPage;
  const TransactionWidget(this.transaction, {super.key, this.infoPage});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      child: InkWell(
        borderRadius: BorderRadius.circular(8.r),
        overlayColor: MaterialStatePropertyAll(
          transaction.isIncome
              ? theme.colorScheme.primary.withOpacity(0.06)
              : theme.colorScheme.error.withOpacity(0.06),
        ),
        onTap: () {
          if (infoPage == true) {
            context.pushAndRemoveUntilTransition(
              type: PageTransitionType.rightToLeft,
              child: TransactionInfoScreen(transaction),
              predicate: (route) => route.isFirst,
            );
          } else {
            context.pushTransition(
              type: PageTransitionType.rightToLeft,
              child: TransactionInfoScreen(transaction),
            );
          }
        },
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: transaction.isIncome
                    ? theme.colorScheme.primary.withOpacity(0.16)
                    : theme.colorScheme.error.withOpacity(0.16),
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: transaction.isIncome
                        ? theme.colorScheme.primary.withOpacity(0.05)
                        : theme.colorScheme.error.withOpacity(0.05),
                    blurRadius: 5.r,
                    offset: Offset(0, 3.h),
                  ),
                ],
              ),
              child: Transform.rotate(
                angle: (transaction.isIncome ? 90 : 270) * (pi / 180),

                child: Icon(
                  CupertinoIcons.forward,
                  color: transaction.isIncome
                      ? theme.colorScheme.primary
                      : theme.colorScheme.error,
                  size: 32.sp,
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.category,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                    color: theme.colorScheme.secondary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  Jalali.fromDateTime(
                    transaction.date,
                  ).formatShortDate().toPersianDigit(),
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: theme.colorScheme.secondary.withOpacity(0.75),
                  ),
                ),
              ],
            ),
            Spacer(),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  formatPrice(transaction),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14.sp,
                    color: transaction.isIncome
                        ? theme.colorScheme.primary
                        : theme.colorScheme.error,
                  ),
                ),
                Text(
                  "تومان",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.sp,
                    color: theme.colorScheme.secondary.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String formatPrice(Transaction t) {
    final formatted = t.price.toString().toPersianDigit().seRagham();
    return t.isIncome ? "$formatted+" : "$formatted-";
  }
}
