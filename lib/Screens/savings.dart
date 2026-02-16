import 'package:financial_app/Data/Models/saving_goal.dart';
import 'package:financial_app/Screens/create_goal.dart';
import 'package:financial_app/Widgets/back_button.dart';
import 'package:financial_app/Widgets/savings_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter/services.dart';
import 'package:financial_app/Data/Utils/number_formatter.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:page_transition/page_transition.dart';
import 'package:persian_number_utility/persian_number_utility.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({super.key});

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  final box = Hive.box<SavingGoal>('saving_goals');

  String _formatNumberWithSeparator(int number) {
    return number
        .toString()
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',')
        .toPersianDigit();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          title: Text(
            "هدف های من",
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.secondary,
            ),
          ),
          centerTitle: true,
          automaticallyImplyLeading: true,
          leading: BackButtonWidget(color: theme.colorScheme.secondary),
        ),
        body: ValueListenableBuilder(
          valueListenable: box.listenable(),
          builder: (context, Box<SavingGoal> box, _) {
            final goals = box.values.toList();
            int totalTarget = goals.fold(
              0,
              (sum, goal) => sum + goal.targetAmount,
            );
            int totalSaved = goals.fold(
              0,
              (sum, goal) => sum + goal.currentAmount,
            );

            if (goals.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SvgPicture.asset(
                      'assets/images/empty-state.svg',
                      width: 120.w,
                      height: 120.h,
                    ),
                    SizedBox(height: 20.h),
                    Text(
                      'هنوز هدفی ایجاد نشده!',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.5.sp,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      'اولین هدف پس‌انداز خود را ایجاد کنید.',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: theme.colorScheme.secondary.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Column(
                children: [
                  SavingsSummary(
                    totalSaved: totalSaved,
                    totalTarget: totalTarget,
                  ),
                  SizedBox(height: 24.h),

                  Text(
                    'اهداف فعال(${goals.length})',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  ...goals.map((goal) => _buildGoalCard(goal)),
                  SizedBox(height: MediaQuery.of(context).size.height * 0.1),
                ],
              ),
            );
          },
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: Padding(
          padding: EdgeInsets.all(12.w),
          child: ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                PageTransition(
                  type: PageTransitionType.rightToLeft,
                  child: CreateGoalScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              minimumSize: Size(double.infinity, 52.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: Text(
              'افزودن هدف جدید',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGoalCard(SavingGoal goal) {
    final theme = Theme.of(context);
    final progress = goal.getProgress();
    final remaining = goal.getRemainingAmount();
    final daysLeft = goal.getDaysRemaining();

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(
          color: theme.colorScheme.surface.withOpacity(0.7),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      goal.description,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: theme.colorScheme.secondary.withOpacity(0.6),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                width: 48.w,
                height: 48.w,
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: SvgPicture.asset(
                  "assets/images/Goals/${goal.icon}.svg",
                  width: 24.w,
                  height: 24.h,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          ClipRRect(
            borderRadius: BorderRadius.circular(8.r),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8.h,
              backgroundColor: theme.colorScheme.surface.withOpacity(0.85),
              valueColor: AlwaysStoppedAnimation<Color>(
                theme.colorScheme.primary,
              ),
            ),
          ),
          SizedBox(height: 12.h),

          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'پس‌انداز شده:',
                    style: TextStyle(fontSize: 11.sp, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '${_formatNumberWithSeparator(goal.currentAmount)} تومان',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,

                children: [
                  Text(
                    'هدف:',
                    style: TextStyle(fontSize: 11.sp, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    '${_formatNumberWithSeparator(goal.targetAmount)} تومان',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,

                children: [
                  Text(
                    'باقی‌مانده:',
                    style: TextStyle(fontSize: 11.sp, color: Colors.grey[600]),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    remaining == 0
                        ? "تکمیل شده"
                        : '${_formatNumberWithSeparator(remaining)} تومان',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),

          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'زمان باقی‌مانده:',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: theme.colorScheme.secondary.withOpacity(0.75),
                  ),
                ),
                Text(
                  daysLeft > 0 ? '$daysLeft روز' : 'مهلت گذشته',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.bold,
                    color: daysLeft > 0
                        ? theme.colorScheme.primary
                        : theme.colorScheme.error,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  InkWell(
                    onTap: () => _showDeleteConfirmationDialog(goal),
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                        size: 26.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "حذف هدف",
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: theme.colorScheme.secondary.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  InkWell(
                    onTap: () => _showEditGoalBottomSheet(goal),
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Icon(
                        Icons.edit_outlined,
                        color: Colors.white,
                        size: 26.sp,
                      ),
                    ),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    "ویرایش هدف",
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: theme.colorScheme.secondary.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
              if (remaining > 0)
                Column(
                  children: [
                    InkWell(
                      onTap: () => _showAddAmountBottomSheet(goal),
                      child: Container(
                        padding: EdgeInsets.all(8.w),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 26.sp,
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      "افزودن مبلغ",
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: theme.colorScheme.secondary.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(SavingGoal goal) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: theme.scaffoldBackgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.r),
          ),
          title: Text(
            'حذف هدف',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.secondary,
            ),
          ),
          content: Text(
            'آیا مطمئن هستید که می‌خواهید این هدف را حذف کنید؟',
            style: TextStyle(
              fontSize: 14.sp,
              color: theme.colorScheme.secondary.withOpacity(0.75),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'لغو',
                style: TextStyle(
                  color: theme.colorScheme.secondary,
                  fontSize: 14.sp,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              onPressed: () {
                final index = box.values.toList().indexOf(goal);
                if (index != -1) {
                  box.deleteAt(index);
                }
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'هدف حذف شد',
                      style: TextStyle(color: Colors.white),
                    ),
                    backgroundColor: theme.colorScheme.primary,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                );
              },
              child: Text(
                'حذف',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddAmountBottomSheet(SavingGoal goal) {
    final theme = Theme.of(context);
    final amountController = TextEditingController();
    final remaining = goal.getRemainingAmount();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 5.h,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
                SizedBox(height: 20.h),

                Center(
                  child: Text(
                    'افزودن مبلغ',
                    style: TextStyle(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    NumberSeparatorFormatter(),
                    LengthLimitingTextInputFormatter(13),
                  ],
                  textAlign: TextAlign.center,
                  onChanged: (_) {},
                  decoration: InputDecoration(
                    hintText: _formatNumberWithSeparator(0),
                    hintStyle: TextStyle(color: Colors.grey[400]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: BorderSide(
                        color: theme.colorScheme.secondary.withOpacity(0.8),
                        width: 2,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: BorderSide(
                        color: theme.colorScheme.secondary.withOpacity(0.8),
                        width: 2,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14.r),
                      borderSide: BorderSide(
                        color: theme.colorScheme.primary,
                        width: 2,
                      ),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 14.h,
                      horizontal: 16.w,
                    ),
                    suffixText: 'تومان',
                    suffixStyle: TextStyle(
                      fontSize: 14.sp,
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.secondary,
                  ),
                ),
                SizedBox(height: 20.h),

                Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'کامل کردن هدف',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: theme.colorScheme.secondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          amountController.text = _formatNumberWithSeparator(
                            remaining,
                          );
                        },
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            'انتخاب',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20.h),

                ElevatedButton(
                  onPressed: () {
                    final rawInput = amountController.text;
                    final english = rawInput.toEnglishDigit();
                    final cleaned = english.replaceAll(RegExp(r'[^0-9]'), '');
                    final added = int.tryParse(cleaned) ?? 0;

                    if (added <= 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'لطفاً مبلغی را وارد کنید',
                            style: TextStyle(color: Colors.white),
                          ),
                          backgroundColor: theme.colorScheme.error,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                      );
                      Navigator.pop(context);
                      return;
                    }

                    if (added > remaining) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'مبلغ وارد شده بیش از باقی‌مانده است',
                            style: TextStyle(color: Colors.white),
                          ),
                          backgroundColor: theme.colorScheme.error,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                        ),
                      );
                      Navigator.pop(context);
                      return;
                    }

                    goal.currentAmount = (goal.currentAmount + added).clamp(
                      0,
                      goal.targetAmount,
                    );

                    final index = box.values.toList().indexOf(goal);
                    if (index != -1) box.putAt(index, goal);

                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          '✓ مبلغ ${_formatNumberWithSeparator(added)} تومان اضافه شد',
                          style: TextStyle(color: Colors.white),
                        ),
                        backgroundColor: theme.colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    minimumSize: Size(double.infinity, 56.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    elevation: 4,
                  ),
                  child: Text(
                    'افزودن مبلغ',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditGoalBottomSheet(SavingGoal goal) {
    final theme = Theme.of(context);
    final titleController = TextEditingController(text: goal.title);
    final targetController = TextEditingController(
      text: _formatNumberWithSeparator(goal.targetAmount),
    );
    DateTime selectedDate = goal.targetDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: StatefulBuilder(
            builder: (context, setState) => Container(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 5.h,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  Center(
                    child: Text(
                      'ویرایش هدف',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ),

                  SizedBox(height: 16.h),

                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: 'عنوان',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),

                  TextField(
                    controller: targetController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      NumberSeparatorFormatter(),
                      LengthLimitingTextInputFormatter(13),
                    ],
                    decoration: InputDecoration(
                      labelText: 'مبلغ هدف',
                      suffixText: 'تومان',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 16.h),

                  GestureDetector(
                    onTap: () async {
                      final initialJalali =
                          selectedDate.isBefore(DateTime.now())
                          ? Jalali.now()
                          : Jalali.fromDateTime(selectedDate);

                      final picked = await showPersianDatePicker(
                        context: context,
                        initialDate: initialJalali,
                        firstDate: Jalali.now(),
                        lastDate: Jalali.now().addYears(10),
                        textDirection: TextDirection.rtl,
                        initialEntryMode:
                            PersianDatePickerEntryMode.calendarOnly,
                        builder: (context, child) => Theme(
                          data: ThemeData(
                            fontFamily: "iransans",
                            datePickerTheme: DatePickerThemeData(
                              backgroundColor: theme.scaffoldBackgroundColor,
                              confirmButtonStyle: ButtonStyle(
                                foregroundColor: MaterialStatePropertyAll(
                                  theme.colorScheme.primary,
                                ),
                                textStyle: WidgetStatePropertyAll(
                                  TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "iransans",
                                  ),
                                ),
                              ),
                              cancelButtonStyle: ButtonStyle(
                                foregroundColor: MaterialStatePropertyAll(
                                  theme.colorScheme.secondary,
                                ),
                                textStyle: WidgetStatePropertyAll(
                                  TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "iransans",
                                  ),
                                ),
                              ),
                            ),
                            colorScheme: ColorScheme.light(
                              primary: theme.colorScheme.primary,
                              onPrimary: Colors.white,
                              surface: Colors.white,
                              onSurface: theme.colorScheme.secondary,
                              error: theme.colorScheme.error,
                            ),
                            textButtonTheme: TextButtonThemeData(
                              style: TextButton.styleFrom(
                                foregroundColor: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          child: child ?? const SizedBox.shrink(),
                        ),
                      );

                      if (picked != null) {
                        setState(() => selectedDate = picked.toDateTime());
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 14.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(color: theme.colorScheme.primary),
                      ),
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'تاریخ هدف',
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            Text(
                              Jalali.fromDateTime(
                                selectedDate,
                              ).formatCompactDate().toPersianDigit(),
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 18.h),

                  ElevatedButton(
                    onPressed: () {
                      final raw = targetController.text;
                      final english = raw.toEnglishDigit();
                      final cleaned = english.replaceAll(RegExp(r'[^0-9]'), '');
                      final parsed = int.tryParse(cleaned) ?? 0;

                      if (titleController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'عنوان را وارد کنید',
                              style: TextStyle(color: Colors.white),
                            ),
                            backgroundColor: theme.colorScheme.error,
                          ),
                        );
                        return;
                      }

                      if (parsed <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'مبلغ هدف را وارد کنید',
                              style: TextStyle(color: Colors.white),
                            ),
                            backgroundColor: theme.colorScheme.error,
                          ),
                        );
                        return;
                      }

                      if (parsed < goal.currentAmount) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'مبلغ هدف باید بزرگ‌تر یا مساوی مبلغ پس‌انداز شده باشد',
                              style: TextStyle(color: Colors.white),
                            ),
                            backgroundColor: theme.colorScheme.error,
                          ),
                        );
                        return;
                      }

                      goal.title = titleController.text.trim();
                      goal.targetAmount = parsed;
                      goal.targetDate = selectedDate;

                      final index = box.values.toList().indexOf(goal);
                      if (index != -1) box.putAt(index, goal);

                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'تغییرات ذخیره شد',
                            style: TextStyle(color: Colors.white),
                          ),
                          backgroundColor: theme.colorScheme.primary,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      minimumSize: Size(double.infinity, 52.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      'ذخیره تغییرات',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
