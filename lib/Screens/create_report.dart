import 'package:financial_app/Data/Services/report_service.dart';
import 'package:financial_app/Widgets/back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:persian_number_utility/persian_number_utility.dart';

class CreateReportScreen extends StatefulWidget {
  const CreateReportScreen({super.key});

  @override
  State<CreateReportScreen> createState() => _CreateReportScreenState();
}

class _CreateReportScreenState extends State<CreateReportScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  DateTime? _selectedStartDate;
  DateTime? _selectedEndDate;
  String _reportType = 'monthly';
  final ReportService _reportService = ReportService();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _applyReportTypeDates(_reportType);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarIconBrightness: theme.brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
        statusBarColor: theme.scaffoldBackgroundColor,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Scaffold(
            backgroundColor: theme.scaffoldBackgroundColor,
            body: CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: theme.scaffoldBackgroundColor,
                  centerTitle: true,
                  title: Text(
                    "ایجاد گزارش",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20.sp,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  leading: BackButtonWidget(color: theme.colorScheme.secondary),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: 8.h),
                        _buildSectionTitle("نوع گزارش"),
                        SizedBox(height: 12.h),
                        _buildReportTypeSelector(),
                        SizedBox(height: 24.h),
                        _buildSectionTitle("عنوان گزارش"),
                        SizedBox(height: 8.h),
                        _buildTextField(
                          controller: _titleController,
                          hint: "مثال: گزارش ماهانه شهریور",
                          icon: Icons.title,
                        ),
                        SizedBox(height: 24.h),
                        _buildSectionTitle("بازه زمانی"),
                        SizedBox(height: 12.h),
                        _buildDateRangeSelector(),
                        SizedBox(height: 24.h),
                        _buildSectionTitle("توضیحات (اختیاری)"),
                        SizedBox(height: 8.h),
                        _buildTextField(
                          controller: _descriptionController,
                          hint: "هر یادداشتی برای این گزارش",
                          icon: Icons.description,
                          maxLines: 2,
                        ),
                        SizedBox(
                          height: MediaQuery.sizeOf(context).height * 0.16,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            floatingActionButton: _buildCreateButton(),
            floatingActionButtonLocation:
                FloatingActionButtonLocation.centerFloat,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    final theme = Theme.of(context);
    return Text(
      title,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 15.sp,
        color: theme.colorScheme.secondary,
      ),
    );
  }

  Widget _buildReportTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _reportTypeCard("ماهیانه", Icons.calendar_month, "monthly"),
        ),
        SizedBox(width: 12.w),
        Expanded(child: _reportTypeCard("سالانه", Icons.date_range, "yearly")),
        SizedBox(width: 12.w),
        Expanded(child: _reportTypeCard("سفارشی", Icons.tune, "custom")),
      ],
    );
  }

  Widget _reportTypeCard(String label, IconData icon, String value) {
    final theme = Theme.of(context);
    final isSelected = _reportType == value;
    return InkWell(
      onTap: () {
        setState(() {
          _reportType = value;
          _applyReportTypeDates(value);
        });
      },
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withOpacity(0.15)
              : Colors.grey.withOpacity(0.05),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary
                : Colors.grey.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? theme.colorScheme.primary : Colors.grey,
              size: 28.sp,
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12.sp,
                color: isSelected ? theme.colorScheme.primary : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangeSelector() {
    final theme = Theme.of(context);
    if (_reportType != 'custom') {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.05),
          border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'بازه انتخاب‌شده',
              style: TextStyle(
                fontSize: 11.sp,
                color: theme.colorScheme.secondary.withOpacity(0.8),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              _selectedStartDate != null && _selectedEndDate != null
                  ? "${Jalali.fromDateTime(_selectedStartDate!).formatShortDate().toPersianDigit()}  -  ${Jalali.fromDateTime(_selectedEndDate!).formatShortDate().toPersianDigit()}"
                  : "انتخاب",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.sp,
                color: theme.colorScheme.secondary,
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: _datePickerButton(
            label: "از تاریخ",
            date: _selectedStartDate,
            onTap: () async {
              final picked = await showPersianDatePicker(
                context: context,
                initialDate: _selectedStartDate != null
                    ? Jalali.fromDateTime(_selectedStartDate!)
                    : null,
                firstDate: Jalali(1300),
                lastDate: Jalali(1450),
                builder: (context, child) {
                  return Directionality(
                    textDirection: TextDirection.rtl,
                    child: Theme(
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
                      child: child!,
                    ),
                  );
                },
              );
              if (picked != null) {
                setState(() {
                  _selectedStartDate = picked.toDateTime();
                });
              }
            },
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: _datePickerButton(
            label: "تا تاریخ",
            date: _selectedEndDate,
            onTap: () async {
              final picked = await showPersianDatePicker(
                context: context,
                initialDate: _selectedEndDate != null
                    ? Jalali.fromDateTime(_selectedEndDate!)
                    : null,
                firstDate: Jalali(1300),
                lastDate: Jalali(1450),
                builder: (context, child) {
                  return Directionality(
                    textDirection: TextDirection.rtl,
                    child: Theme(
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
                      child: child!,
                    ),
                  );
                },
              );
              if (picked != null) {
                setState(() {
                  _selectedEndDate = picked.toDateTime();
                });
              }
            },
          ),
        ),
      ],
    );
  }

  void _applyReportTypeDates(String value) {
    if (value == 'custom') {
      _selectedStartDate = null;
      _selectedEndDate = null;
      return;
    }

    final nowJ = Jalali.now();
    if (value == 'monthly') {
      final startJ = Jalali(nowJ.year, nowJ.month, 1);
      final nextMonth = nowJ.month == 12
          ? Jalali(nowJ.year + 1, 1, 1)
          : Jalali(nowJ.year, nowJ.month + 1, 1);
      final endDate = nextMonth.toDateTime().subtract(const Duration(days: 1));
      setState(() {
        _selectedStartDate = startJ.toDateTime();
        _selectedEndDate = endDate;
      });
      return;
    }

    if (value == 'yearly') {
      final startJ = Jalali(nowJ.year, 1, 1);
      final nextYear = Jalali(nowJ.year + 1, 1, 1);
      final endDate = nextYear.toDateTime().subtract(const Duration(days: 1));
      setState(() {
        _selectedStartDate = startJ.toDateTime();
        _selectedEndDate = endDate;
      });
      return;
    }
  }

  Widget _datePickerButton({
    required String label,
    DateTime? date,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.grey.withOpacity(0.05),
          border: Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11.sp,
                color: theme.colorScheme.secondary.withOpacity(0.65),
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              date != null
                  ? Jalali.fromDateTime(date).formatShortDate().toPersianDigit()
                  : "انتخاب",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13.sp,
                color: theme.colorScheme.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
  }) {
    final theme = Theme.of(context);
    return TextField(
      controller: controller,
      maxLines: maxLines,
      textDirection: TextDirection.rtl,
      decoration: InputDecoration(
        hintText: hint,
        hintTextDirection: TextDirection.rtl,
        prefixIcon: Icon(icon, color: theme.colorScheme.primary),
        filled: true,
        fillColor: Colors.grey.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey.withOpacity(0.3), width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey.withOpacity(0.3), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
        ),
      ),
    );
  }

  Widget _buildCreateButton() {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: theme.colorScheme.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            padding: EdgeInsets.symmetric(vertical: 14.h),
          ),
          onPressed: _isLoading ? null : _createReport,
          child: _isLoading
              ? SizedBox(
                  height: 20.h,
                  width: 20.h,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 2,
                  ),
                )
              : Text(
                  "ایجاد گزارش",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
        ),
      ),
    );
  }

  Future<void> _createReport() async {
    if (_titleController.text.isEmpty) {
      _showErrorSnackBar("عنوان گزارش الزامی است");
      return;
    }

    if (_selectedStartDate == null || _selectedEndDate == null) {
      _showErrorSnackBar("انتخاب بازه زمانی الزامی است");
      return;
    }

    if (_selectedStartDate!.isAfter(_selectedEndDate!)) {
      _showErrorSnackBar("تاریخ شروع نمی‌تواند بعد از تاریخ پایان باشد");
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await _reportService.addReport(
        title: _titleController.text,
        description: _descriptionController.text,
        reportType: _reportType,
        startDate: _selectedStartDate!,
        endDate: _selectedEndDate!,
      );

      if (mounted) {
        _showSuccessSnackBar("گزارش با موفقیت ایجاد شد");
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            Navigator.pop(context);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar("خطا: ${e.toString()}");
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorSnackBar(String message) {
    final theme = Theme.of(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textDirection: TextDirection.rtl,
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: theme.colorScheme.error,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    final theme = Theme.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textDirection: TextDirection.rtl,
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: theme.colorScheme.primary,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
