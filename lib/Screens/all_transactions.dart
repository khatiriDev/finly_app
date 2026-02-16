import 'package:financial_app/Widgets/back_button.dart';
import 'package:financial_app/Data/Models/transaction.dart';
import 'package:financial_app/Widgets/transaction.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:persian_number_utility/persian_number_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AllTransactionsScreen extends StatefulWidget {
  final bool isIncome;
  const AllTransactionsScreen({super.key, required this.isIncome});

  @override
  State<AllTransactionsScreen> createState() => _AllTransactionsScreenState();
}

class _AllTransactionsScreenState extends State<AllTransactionsScreen> {
  final box = Hive.box<Transaction>('transactions');
  String selectedCategory = 'همه';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _sortNewest = true;

  String _fmt(DateTime d) =>
      Jalali.fromDateTime(d).formatShortDate().toPersianDigit();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: widget.isIncome
              ? theme.colorScheme.primary
              : theme.colorScheme.error,
          title: Text(
            widget.isIncome ? "درآمد ها" : "هزینه ها",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20.sp,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
          leading: BackButtonWidget(color: Colors.white),
        ),
        body: ValueListenableBuilder(
          valueListenable: box.listenable(),
          builder: (context, boxValue, child) {
            final List<Transaction> all = box.values
                .where((t) => t.isIncome == widget.isIncome)
                .toList();

            final categories = <String>{};
            for (final t in all) {
              categories.add(t.category);
            }
            final categoryList = ['همه', ...categories];

            List<Transaction> filtered = all.where((t) {
              if (selectedCategory != 'همه' && t.category != selectedCategory) {
                return false;
              }
              if (_startDate != null && _endDate != null) {
                if (t.date.isBefore(_startDate!) || t.date.isAfter(_endDate!)) {
                  return false;
                }
              }
              return true;
            }).toList();

            filtered.sort(
              (a, b) => _sortNewest
                  ? b.date.compareTo(a.date)
                  : a.date.compareTo(b.date),
            );

            return Column(
              children: [
                SizedBox(height: 12.h),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            DateTime? tempStart = _startDate;
                            DateTime? tempEnd = _endDate;
                            await showDatePickerDialog(
                              context,
                              theme,
                              tempStart,
                              tempEnd,
                            );
                          },
                          borderRadius: BorderRadius.circular(12.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 8.h,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surface.withOpacity(
                                0.75,
                              ),
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.date_range,
                                  size: 18.sp,
                                  color: theme.colorScheme.secondary,
                                ),
                                SizedBox(width: 8.w),
                                Expanded(
                                  child: Text(
                                    _startDate == null || _endDate == null
                                        ? 'همه تاریخ'
                                        : '${_fmt(_startDate!)} - ${_fmt(_endDate!)}',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: theme.colorScheme.secondary,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (_startDate != null || _endDate != null)
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      _startDate = null;
                                      _endDate = null;
                                    }),
                                    child: Padding(
                                      padding: EdgeInsets.only(left: 8.w),
                                      child: Icon(
                                        Icons.clear,
                                        size: 18.sp,
                                        color: theme.colorScheme.secondary,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),

                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface.withOpacity(0.75),
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: PopupMenuButton<bool>(
                          color: theme.colorScheme.surface,

                          padding: EdgeInsets.zero,
                          onSelected: (v) => setState(() => _sortNewest = v),
                          itemBuilder: (ctx) => [
                            PopupMenuItem(
                              value: true,
                              child: Text(
                                'جدیدترین',
                                style: TextStyle(
                                  color: theme.colorScheme.secondary,
                                ),
                              ),
                            ),
                            PopupMenuItem(
                              value: false,
                              child: Text('قدیمی‌ترین'),
                            ),
                          ],
                          child: Row(
                            children: [
                              Icon(
                                Icons.sort,
                                size: 18.sp,
                                color: theme.colorScheme.secondary,
                              ),
                              SizedBox(width: 6.w),
                              Text(
                                _sortNewest ? 'جدیدترین' : 'قدیمی‌ترین',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  color: theme.colorScheme.secondary,
                                ),
                              ),
                              SizedBox(width: 6.w),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 12.h),

                SizedBox(
                  height: 48.h,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                    child: Row(
                      children: categoryList.map((cat) {
                        final bool isSel = cat == selectedCategory;
                        return Padding(
                          padding: EdgeInsets.only(left: 8.w, right: 4.w),
                          child: InkWell(
                            onTap: () => setState(() => selectedCategory = cat),
                            borderRadius: BorderRadius.circular(20.r),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 14.w,
                                vertical: 8.h,
                              ),
                              decoration: BoxDecoration(
                                color: isSel
                                    ? widget.isIncome
                                          ? theme.colorScheme.primary
                                          : theme.colorScheme.error
                                    : theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: widget.isIncome
                                      ? theme.colorScheme.primary.withOpacity(
                                          0.15,
                                        )
                                      : theme.colorScheme.error.withOpacity(
                                          0.15,
                                        ),
                                ),
                              ),
                              child: Text(
                                cat,
                                style: TextStyle(
                                  color: isSel
                                      ? Colors.white
                                      : theme.colorScheme.secondary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),

                Expanded(
                  child: filtered.isEmpty
                      ? Center(
                          child: Text(
                            'هیچ تراکنشی در این دسته وجود ندارد.',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.sp,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.only(bottom: 20.h),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            return TransactionWidget(filtered[index]);
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<dynamic> showDatePickerDialog(
    BuildContext context,
    ThemeData theme,
    DateTime? tempStart,
    DateTime? tempEnd,
  ) {
    return showDialog(
      context: context,
      builder: (ctx) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            insetPadding: EdgeInsets.symmetric(
              horizontal: 24.w,
              vertical: 24.h,
            ),
            contentPadding: EdgeInsets.all(12.w),
            backgroundColor: theme.scaffoldBackgroundColor,
            content: StatefulBuilder(
              builder: (context, setDialogState) {
                String fmtDate(DateTime? d) => d == null
                    ? 'انتخاب نشده'
                    : Jalali.fromDateTime(d).formatShortDate().toPersianDigit();

                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'تاریخ شروع',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                      subtitle: Text(
                        fmtDate(tempStart),
                        style: TextStyle(fontSize: 13.sp),
                      ),
                      trailing: Icon(Icons.calendar_month_outlined),
                      onTap: () async {
                        final picked = await showPersianDatePicker(
                          context: context,
                          initialDate: tempStart != null
                              ? Jalali.fromDateTime(tempStart!)
                              : Jalali.now(),
                          firstDate: Jalali(1380, 1, 1),
                          lastDate: Jalali.now(),
                          textDirection: TextDirection.rtl,
                          initialEntryMode:
                              PersianDatePickerEntryMode.calendarOnly,
                          builder: (context, child) {
                            return Theme(
                              data: ThemeData(
                                fontFamily: 'iransans',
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
                                  backgroundColor:
                                      theme.scaffoldBackgroundColor,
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
                          setDialogState(() {
                            tempStart = picked.toDateTime();
                          });
                        }
                      },
                    ),
                    SizedBox(height: 8.h),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'تاریخ پایان',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        fmtDate(tempEnd),
                        style: TextStyle(fontSize: 13.sp),
                      ),
                      trailing: Icon(Icons.calendar_month_outlined),
                      onTap: () async {
                        final picked = await showPersianDatePicker(
                          context: context,
                          initialDate: tempEnd != null
                              ? Jalali.fromDateTime(tempEnd!)
                              : Jalali.now(),
                          firstDate: Jalali(1380, 1, 1),
                          lastDate: Jalali.now(),
                          textDirection: TextDirection.rtl,
                          initialEntryMode:
                              PersianDatePickerEntryMode.calendarOnly,

                          builder: (context, child) {
                            return Theme(
                              data: ThemeData(
                                fontFamily: 'iransans',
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
                                  backgroundColor:
                                      theme.scaffoldBackgroundColor,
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
                          setDialogState(() {
                            tempEnd = picked.toDateTime();
                          });
                        }
                      },
                    ),
                  ],
                );
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(
                  'انصراف',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _startDate = tempStart;
                    _endDate = tempEnd;
                  });
                  Navigator.of(ctx).pop();
                },
                child: Text(
                  'تایید',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: widget.isIncome
                        ? theme.colorScheme.primary
                        : theme.colorScheme.error,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
