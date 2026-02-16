import 'package:financial_app/Data/Models/saving_goal.dart';
import 'package:financial_app/Data/Utils/number_formatter.dart';
import 'package:financial_app/Widgets/back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:persian_number_utility/persian_number_utility.dart';
import 'package:uuid/uuid.dart';

class CreateGoalScreen extends StatefulWidget {
  const CreateGoalScreen({super.key});

  @override
  State<CreateGoalScreen> createState() => _CreateGoalScreenState();
}

class _CreateGoalScreenState extends State<CreateGoalScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController targetAmountController = TextEditingController();
  final TextEditingController currentAmountController = TextEditingController();

  String targetAmountInWords = "";
  String currentAmountInWords = "";
  DateTime targetDate = DateTime.now().add(Duration(days: 182));
  String selectedCategory = 'خانه';
  String selectedIcon = 'house';

  late final box = Hive.box<SavingGoal>('saving_goals');

  final List<Map<String, String>> goalCategories = [
    {'name': 'خانه', 'icon': 'house'},
    {'name': 'ماشین', 'icon': 'car'},
    {'name': 'تحصیل', 'icon': 'books'},
    {'name': 'سفر', 'icon': 'airplane'},
    {'name': 'ازدواج', 'icon': 'ring'},
    {'name': 'موبایل', 'icon': 'mobile'},
    {'name': 'لپ تاپ', 'icon': 'laptop'},
    {'name': 'سرمایه گذاری', 'icon': 'bitcoin'},
    {'name': 'کسب و کار', 'icon': 'briefcase'},
    {'name': 'سلامت', 'icon': 'heart'},
    {'name': 'لوازم خانه', 'icon': 'bed-double'},
    {'name': 'سایر', 'icon': 'star'},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarColor: theme.primaryColor,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          appBar: AppBar(
            backgroundColor: theme.primaryColor,
            elevation: 0,
            title: Text(
              'هدف جدید',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            centerTitle: true,
            leading: BackButtonWidget(),
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (targetAmountController.text.isNotEmpty)
                  _buildProgressPreview(),
                if (targetAmountController.text.isNotEmpty)
                  SizedBox(height: 20.h),

                _buildCategorySelector(),
                SizedBox(height: 16.h),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCompactLabel('عنوان هدف:'),
                    SizedBox(height: 8.h),
                    _buildCompactTextField(
                      controller: titleController,
                      hint: 'مثال: خرید خانه',
                    ),
                    SizedBox(height: 12.h),
                    _buildCompactLabel('مبلغ هدف:'),
                    SizedBox(height: 8.h),
                    _buildCompactAmountField(
                      controller: targetAmountController,
                      hint: '0',
                      onChanged: (value) {
                        setState(() {
                          targetAmountInWords = _formatAmountInWords(value);
                        });
                      },
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCompactLabel('موجودی فعلی:'),
                          SizedBox(height: 6.h),
                          _buildCompactAmountField(
                            controller: currentAmountController,
                            hint: '0',
                            onChanged: (value) {
                              setState(() {
                                currentAmountInWords = _formatAmountInWords(
                                  value,
                                );
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildCompactLabel('برای تاریخ:'),
                          SizedBox(height: 6.h),
                          _buildCompactDatePicker(),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCompactLabel('توضیحات:'),
                    SizedBox(height: 6.h),
                    _buildCompactTextField(
                      controller: descriptionController,
                      hint: 'توضیحاتی برای این هدف...',
                      maxLines: 2,
                    ),
                  ],
                ),
                SizedBox(height: 100.h),
              ],
            ),
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: Padding(
            padding: EdgeInsets.all(16.w),
            child: ElevatedButton(
              onPressed: () async {
                await _saveGoal();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.primaryColor,
                minimumSize: Size(double.infinity, 56.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              child: Text(
                'ایجاد هدف',
                style: TextStyle(
                  fontSize: 17.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCompactLabel(String label) {
    final color = Theme.of(context).colorScheme.secondary;
    return Text(
      label,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w600,
        color: color,
      ),
    );
  }

  Widget _buildCompactTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      maxLines: maxLines,
      textDirection: TextDirection.rtl,
      style: TextStyle(fontSize: 14.sp),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: theme.colorScheme.secondary.withOpacity(0.75),
          fontSize: 13.sp,
        ),
        filled: true,
        fillColor: theme.colorScheme.surface.withOpacity(0.25),
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: theme.colorScheme.surface),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: theme.colorScheme.surface),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: theme.primaryColor, width: 2),
        ),
      ),
    );
  }

  Widget _buildCompactAmountField({
    required TextEditingController controller,
    required String hint,
    required Function(String) onChanged,
  }) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      inputFormatters: [
        NumberSeparatorFormatter(),
        LengthLimitingTextInputFormatter(13),
      ],
      onChanged: (value) {
        String cleanedNumber = value
            .replaceAll(RegExp(r','), '')
            .replaceAll('٫', '')
            .toEnglishDigit();

        if (cleanedNumber.isNotEmpty) {
          try {
            int.parse(cleanedNumber);
            onChanged(cleanedNumber);
          } catch (e) {
            onChanged('');
          }
        } else {
          onChanged('');
        }
      },
      textDirection: TextDirection.ltr,
      style: TextStyle(fontSize: 14.sp),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: theme.colorScheme.secondary.withOpacity(0.75),
          fontSize: 13.sp,
        ),
        filled: true,
        fillColor: theme.colorScheme.surface.withOpacity(0.25),
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: theme.colorScheme.surface),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: theme.colorScheme.surface),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: theme.primaryColor, width: 2),
        ),
      ),
    );
  }

  Widget _buildCompactDatePicker() {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () async {
        final picked = await showPersianDatePicker(
          context: context,
          initialDate: Jalali.fromDateTime(targetDate),
          firstDate: Jalali.now(),
          lastDate: Jalali.now().addYears(10),
          textDirection: TextDirection.rtl,
          initialEntryMode: PersianDatePickerEntryMode.calendarOnly,
          builder: (context, child) {
            return Theme(
              data: ThemeData(
                fontFamily: "iransans",
                datePickerTheme: DatePickerThemeData(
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
                  backgroundColor: theme.scaffoldBackgroundColor,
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
              child: child!,
            );
          },
        );

        if (picked != null) {
          setState(() {
            targetDate = picked.toDateTime();
          });
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withOpacity(0.25),

          border: Border.all(color: theme.colorScheme.surface),
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(Icons.calendar_today, color: theme.primaryColor, size: 18.sp),
            Expanded(
              child: Text(
                Jalali.fromDateTime(
                  targetDate,
                ).formatCompactDate().toPersianDigit(),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'دسته‌بندی:',
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.secondary,
          ),
        ),
        SizedBox(height: 12.h),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: goalCategories.map((category) {
              final isSelected = category['name'] == selectedCategory;
              return Padding(
                padding: EdgeInsets.only(left: 10.w),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedCategory = category['name']!;
                      selectedIcon = category['icon']!;
                    });
                  },
                  child: Container(
                    width: 75.w,
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? LinearGradient(
                              colors: [
                                theme.primaryColor,
                                theme.primaryColor.withOpacity(0.8),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : null,
                      color: isSelected
                          ? null
                          : theme.colorScheme.surface.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12.r),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: theme.primaryColor.withOpacity(0.3),
                                blurRadius: 8.r,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : [],
                      border: !isSelected
                          ? Border.all(
                              color: theme.colorScheme.surface,
                              width: 1,
                            )
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.asset(
                          "assets/images/Goals/${category['icon']}.svg",
                          width: 32.w,
                          height: 32.h,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          category['name']!,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: isSelected
                                ? Colors.white
                                : theme.colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildProgressPreview() {
    final theme = Theme.of(context);
    String cleanTarget = targetAmountController.text
        .replaceAll(RegExp(r'[^\d۰-۹]'), '')
        .toEnglishDigit();
    String cleanCurrent = currentAmountController.text
        .replaceAll(RegExp(r'[^\d۰-۹]'), '')
        .toEnglishDigit();

    final targetAmount = int.tryParse(cleanTarget) ?? 0;
    final currentAmount = int.tryParse(cleanCurrent) ?? 0;
    final progress = targetAmount == 0
        ? 0.0
        : (currentAmount / targetAmount).clamp(0.0, 1.0);
    final remaining = (targetAmount - currentAmount).clamp(0, targetAmount);
    final daysRemaining = targetDate.difference(DateTime.now()).inDays;
    final progressPercent = (progress * 100).toStringAsFixed(0);

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: theme.primaryColor.withOpacity(0.06),
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: theme.colorScheme.surface.withOpacity(0.75),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'پیش‌نمایش',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.secondary,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: theme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(5.r),
                ),
                child: Text(
                  '$progressPercent%',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: theme.primaryColor,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          ClipRRect(
            borderRadius: BorderRadius.circular(5.r),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8.h,
              backgroundColor: theme.colorScheme.secondary.withOpacity(0.75),
              valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'مانده: ${remaining.toString().seRagham().toPersianDigit()} تومان',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: theme.colorScheme.secondary.withOpacity(0.9),
                ),
              ),
              Text(
                '$daysRemaining روز',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: theme.colorScheme.secondary.withOpacity(0.9),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatAmountInWords(String amount) {
    if (amount.isEmpty) return "";

    final cleanedNumber = amount
        .replaceAll(RegExp(r','), '')
        .replaceAll('٫', '')
        .toEnglishDigit();
    final num = int.tryParse(cleanedNumber) ?? 0;
    if (num == 0) return "";

    final persianNum = num.toString().toPersianDigit();
    return 'معادل $persianNum تومان';
  }

  Future<void> _saveGoal() async {
    if (titleController.text.isEmpty) {
      _showErrorSnackbar('لطفا عنوان هدف را وارد کنید');
      return;
    }

    if (targetAmountController.text.isEmpty) {
      _showErrorSnackbar('لطفا مبلغ هدف را وارد کنید');
      return;
    }

    final cleanTargetAmount = targetAmountController.text
        .replaceAll(RegExp(r','), '')
        .replaceAll('٫', '')
        .toEnglishDigit();
    final targetAmount = int.tryParse(cleanTargetAmount);

    if (targetAmount == null || targetAmount <= 0) {
      _showErrorSnackbar('مبلغ هدف باید بیشتر از صفر باشد');
      return;
    }

    if (targetDate.isBefore(DateTime.now())) {
      _showErrorSnackbar('تاریخ هدف باید در آینده باشد');
      return;
    }

    final cleanCurrentAmount = currentAmountController.text
        .replaceAll(RegExp(r','), '')
        .replaceAll('٫', '')
        .toEnglishDigit();
    final currentAmount = int.tryParse(cleanCurrentAmount) ?? 0;

    if (currentAmount > targetAmount) {
      _showErrorSnackbar('مبلغ فعلی نمی‌تواند از مبلغ هدف بیشتر باشد');
      return;
    }

    try {
      final newGoal = SavingGoal(
        id: const Uuid().v4(),
        title: titleController.text,
        description: descriptionController.text,
        targetAmount: targetAmount,
        currentAmount: currentAmount,
        createdDate: DateTime.now(),
        targetDate: targetDate,
        category: selectedCategory,
        icon: selectedIcon,
      );

      await box.add(newGoal);

      if (mounted) {
        _showSuccessSnackbar('هدف با موفقیت ایجاد شد');
        Future.delayed(const Duration(milliseconds: 1500), () {
          Navigator.pop(context);
        });
      }
    } catch (e) {
      _showErrorSnackbar('خطا در ایجاد هدف: ${e.toString()}');
    }
  }

  void _showErrorSnackbar(String message) {
    final color = Theme.of(context).colorScheme.error;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: Colors.white)),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    final color = Theme.of(context).primaryColor;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: Colors.white)),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    targetAmountController.dispose();
    currentAmountController.dispose();
    super.dispose();
  }
}
