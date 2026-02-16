import 'package:financial_app/Constants/categories.dart';
import 'package:financial_app/Data/Models/transaction.dart';
import 'package:financial_app/Screens/edit_transaction.dart';
import 'package:financial_app/Screens/my_cards.dart';
import 'package:financial_app/Widgets/transaction.dart';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:iranian_banks/iranian_banks.dart';
import 'package:page_transition/page_transition.dart';
import 'package:persian_number_utility/persian_number_utility.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:financial_app/Widgets/full_image.dart';

class TransactionInfoScreen extends StatefulWidget {
  final Transaction transaction;
  const TransactionInfoScreen(this.transaction, {super.key});

  @override
  State<TransactionInfoScreen> createState() => _TransactionInfoScreenState();
}

class _TransactionInfoScreenState extends State<TransactionInfoScreen> {
  final box = Hive.box<Transaction>('transactions');
  bool showDescription = false;
  bool showImages = false;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.light,
          statusBarColor: widget.transaction.isIncome
              ? theme.primaryColor
              : theme.colorScheme.error,
        ),
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Container(
                  margin: EdgeInsets.only(bottom: 24.h),
                  padding: EdgeInsets.fromLTRB(24.w, 42.h, 24.w, 32.h),
                  decoration: BoxDecoration(
                    color: widget.transaction.isIncome
                        ? theme.primaryColor
                        : theme.colorScheme.error,
                    boxShadow: [
                      BoxShadow(
                        color: widget.transaction.isIncome
                            ? theme.primaryColor.withOpacity(0.12)
                            : theme.colorScheme.error.withOpacity(0.12),
                        blurRadius: 10.r,
                        offset: Offset(0, 16.h),
                      ),
                    ],
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(42.r),
                      bottomRight: Radius.circular(42.r),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                        decoration: BoxDecoration(
                          color: theme.scaffoldBackgroundColor,
                          borderRadius: BorderRadius.circular(32.r),
                        ),
                        child: Column(
                          children: [
                            Builder(
                              builder: (context) {
                                final isIncome = widget.transaction.isIncome;
                                final categoryName =
                                    widget.transaction.category;
                                final idx = isIncome
                                    ? incomeCategories.indexOf(categoryName)
                                    : costCategories.indexOf(categoryName);

                                IconData icon;
                                if (isIncome) {
                                  icon =
                                      (idx >= 0 &&
                                          idx < incomeIconCategories.length)
                                      ? incomeIconCategories[idx]
                                      : CupertinoIcons.tag;
                                } else {
                                  icon =
                                      (idx >= 0 &&
                                          idx < costIconCategories.length)
                                      ? costIconCategories[idx]
                                      : CupertinoIcons.tag;
                                }

                                return Container(
                                  padding: EdgeInsets.all(12.w),
                                  decoration: BoxDecoration(
                                    color: isIncome
                                        ? theme.primaryColor
                                        : theme.colorScheme.error,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    icon,
                                    color: Colors.white,
                                    size: 48.sp,
                                  ),
                                );
                              },
                            ),
                            SizedBox(height: 4.h),
                            Text(
                              widget.transaction.category,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 22.sp,
                                color: widget.transaction.isIncome
                                    ? theme.primaryColor
                                    : theme.colorScheme.error,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 10.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.transaction.price
                                .toString()
                                .toPersianDigit()
                                .seRagham(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 26.sp,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            "تومان",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            size: 20.sp,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            Jalali.fromDateTime(
                              widget.transaction.date,
                            ).formatShortDate().toPersianDigit(),
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    actionButton(
                      "ویرایش",
                      Icons.mode_edit_outline_outlined,
                      () {
                        final keyId = box.keys.firstWhere(
                          (k) => box.get(k) == widget.transaction,
                          orElse: () => null,
                        );

                        context.pushTransition(
                          type: PageTransitionType.rightToLeft,
                          child: EditTransactionScreen(
                            transaction: widget.transaction,
                            keyId: keyId,
                          ),
                        );
                      },
                    ),
                    actionButton("توضیحات", Icons.description_outlined, () {
                      setState(() {
                        showDescription = !showDescription;
                      });
                    }),
                    actionButton("تصاویر", Icons.image_outlined, () {
                      setState(() {
                        showImages = !showImages;
                      });
                    }),
                    actionButton("حذف", Icons.delete_outline_rounded, () {
                      showDialog(
                        context: context,
                        builder: (context) => Directionality(
                          textDirection: TextDirection.rtl,
                          child: AlertDialog(
                            title: Text(
                              "حذف تراکنش",
                              style: TextStyle(
                                fontSize: 20.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            content: Text(
                              "آیا از حذف این تراکنش اطمینان دارید؟",
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: theme.colorScheme.secondary.withOpacity(
                                  0.9,
                                ),
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  "خیر",
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    color: theme.colorScheme.secondary,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () async {
                                  final key = box.keys.firstWhere(
                                    (k) => box.get(k) == widget.transaction,
                                    orElse: () => null,
                                  );

                                  if (key != null) {
                                    await box.delete(key);
                                  }
                                  Navigator.pop(context);
                                  Navigator.pop(context);
                                },
                                child: Text(
                                  "بله",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16.sp,
                                    color: widget.transaction.isIncome
                                        ? theme.primaryColor
                                        : theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              descriptionView(),
              paymentMethodView(),
              imagesView(),
              ValueListenableBuilder(
                valueListenable: box.listenable(),
                builder: (context, tBox, child) {
                  List<Transaction> all = tBox.values
                      .toList()
                      .reversed
                      .toList();
                  List<Transaction> filtered = all
                      .where(
                        (t) =>
                            t.category == widget.transaction.category &&
                            t != widget.transaction,
                      )
                      .toList();
                  if (filtered.isEmpty) {
                    return SliverPadding(
                      padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 16.h),
                      sliver: SliverToBoxAdapter(
                        child: Column(
                          children: [
                            SvgPicture.asset(
                              widget.transaction.isIncome
                                  ? "assets/images/empty-state.svg"
                                  : "assets/images/empty-state-red.svg",
                              width: 150.w,
                            ),
                            SizedBox(height: 8.h),
                            Text(
                              "تراکنش دیگری در این دسته‌بندی وجود ندارد.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return SliverVisibility(
                    visible: filtered.isNotEmpty,
                    sliver: SliverPadding(
                      padding: EdgeInsets.only(top: 24.h, bottom: 24.h),
                      sliver: SliverList.builder(
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: EdgeInsets.only(
                                right: 24.w,
                                bottom: 16.h,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.file_copy_outlined,
                                    size: 20.sp,
                                    color: theme.colorScheme.secondary,
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    "سایر تراکنش های این دسته بندی",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16.sp,
                                      color: theme.colorScheme.secondary,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          return TransactionWidget(
                            filtered[index - 1],
                            infoPage: true,
                          );
                        },
                        itemCount: filtered.length + 1,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverVisibility descriptionView() {
    final theme = Theme.of(context);
    return SliverVisibility(
      visible: showDescription,
      sliver: SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 0.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 20.sp,
                    color: theme.colorScheme.secondary,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    "توضیحات",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.sp,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  widget.transaction.description.isNotEmpty
                      ? widget.transaction.description
                      : "هیچ توضیحی برای این تراکنش ثبت نشده است!!!",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: theme.colorScheme.secondary.withOpacity(0.85),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverVisibility paymentMethodView() {
    final theme = Theme.of(context);
    final bankInfo = IranianBanks.getBankFromCard(
      widget.transaction.paymentMethod,
    );
    return SliverVisibility(
      visible: true,
      sliver: SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 0.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.payment_outlined,
                    size: 20.sp,
                    color: theme.colorScheme.secondary,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    "روش پرداخت",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.sp,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              GestureDetector(
                onTap: () {
                  if (widget.transaction.paymentMethod != "cash") {
                    context.pushTransition(
                      type: PageTransitionType.rightToLeft,
                      child: MyCardsScreen(),
                    );
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: widget.transaction.isIncome
                        ? theme.primaryColor.withOpacity(0.08)
                        : theme.colorScheme.error.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: widget.transaction.isIncome
                          ? theme.primaryColor.withOpacity(0.24)
                          : theme.colorScheme.error.withOpacity(0.24),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        widget.transaction.paymentMethod == "cash"
                            ? Icons.attach_money
                            : Icons.credit_card,
                        size: 24.sp,
                        color: widget.transaction.isIncome
                            ? theme.primaryColor
                            : theme.colorScheme.error,
                      ),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.transaction.paymentMethod == "cash"
                                  ? "نقدی"
                                  : widget.transaction.cartName,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15.sp,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                            if (widget.transaction.paymentMethod != "cash")
                              Padding(
                                padding: EdgeInsets.only(top: 4.h),
                                child: Text(
                                  "${bankInfo?.title ?? "نامشخص"} ${widget.transaction.paymentMethod.substring(widget.transaction.paymentMethod.length - 4)}",
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: theme.colorScheme.secondary
                                        .withOpacity(0.75),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  SliverVisibility imagesView() {
    final theme = Theme.of(context);
    return SliverVisibility(
      visible: showImages,
      sliver: SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 8.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.image_outlined,
                    size: 20.sp,
                    color: theme.colorScheme.secondary,
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    "تصاویر",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.sp,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Builder(
                builder: (context) {
                  final path = widget.transaction.imagePath;
                  if (path.isEmpty) {
                    return Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        "هیچ تصویری برای این تراکنش ثبت نشده است!!!",
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: theme.colorScheme.secondary.withOpacity(0.85),
                        ),
                      ),
                    );
                  }

                  final file = File(path);

                  return Center(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => FullImageScreen(path),
                          ),
                        );
                      },
                      child: Container(
                        width: 160.w,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12.r),
                          color: theme.colorScheme.secondary.withOpacity(0.1),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.r),
                          child: Image.file(file, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget actionButton(String title, IconData icon, void Function()? onTap) {
    final theme = Theme.of(context);
    return Column(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(8.r),
          onTap: onTap,
          child: Container(
            width: 64.w,
            height: 64.w,
            padding: EdgeInsets.all(15.w),
            decoration: BoxDecoration(
              color: widget.transaction.isIncome
                  ? theme.primaryColor
                  : theme.colorScheme.error,
              boxShadow: [
                BoxShadow(
                  color: widget.transaction.isIncome
                      ? theme.primaryColor.withOpacity(0.12)
                      : theme.colorScheme.error.withOpacity(0.12),
                  blurRadius: 10.r,
                  offset: Offset(8, 8.h),
                ),
                BoxShadow(
                  color: theme.colorScheme.surface.withOpacity(0.12),
                  blurRadius: 10.r,
                  offset: Offset(-8, -8.h),
                ),
              ],
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Icon(icon, color: Colors.white, size: 32.sp),
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14.sp,
            color: widget.transaction.isIncome
                ? theme.primaryColor
                : theme.colorScheme.error,
          ),
        ),
      ],
    );
  }
}
