import 'package:financial_app/Data/Models/report.dart';
import 'package:financial_app/Data/Models/transaction.dart' show Transaction;
import 'package:financial_app/Data/Services/report_service.dart';
import 'package:financial_app/Screens/create_report.dart';
import 'package:financial_app/Widgets/back_button.dart';
import 'package:financial_app/Widgets/transaction.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:page_transition/page_transition.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:persian_number_utility/persian_number_utility.dart';
import 'package:share_plus/share_plus.dart';

String _formatNumberWithSeparators(int number) {
  final formatter = NumberFormat('#,###');
  final formattedEnglish = formatter.format(number);
  return formattedEnglish.toPersianDigit();
}

Widget _metaChip(BuildContext context, String label, String value) {
  final theme = Theme.of(context);
  return Container(
    padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
    decoration: BoxDecoration(
      color: Colors.grey.withOpacity(0.06),
      borderRadius: BorderRadius.circular(20.r),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: TextStyle(
            color: theme.colorScheme.secondary.withOpacity(0.7),
            fontSize: 12.sp,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: theme.colorScheme.secondary,
            fontSize: 12.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

Widget _statCard(BuildContext context, String label, int value) {
  final theme = Theme.of(context);
  final color = label == 'هزینه' ? Colors.red : theme.colorScheme.primary;
  return Container(
    padding: EdgeInsets.all(10.w),
    decoration: BoxDecoration(
      color: color.withOpacity(0.06),
      borderRadius: BorderRadius.circular(10.r),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: theme.colorScheme.secondary.withOpacity(0.7),
            fontSize: 12.sp,
          ),
        ),
        SizedBox(height: 6.h),
        Text(
          _formatNumberWithSeparators(value),
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.secondary,
          ),
        ),
      ],
    ),
  );
}

class ReportsBottomSheet extends StatefulWidget {
  final List<Report> reports;

  const ReportsBottomSheet({super.key, required this.reports});

  @override
  State<ReportsBottomSheet> createState() => _ReportsBottomSheetState();
}

class _ReportsBottomSheetState extends State<ReportsBottomSheet> {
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
                "گزارشات",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18.sp,
                  color: theme.colorScheme.secondary,
                ),
              ),
              SizedBox(height: 16.h),
              widget.reports.isEmpty
                  ? _buildEmptyState(context)
                  : _buildReportsList(context),
              SizedBox(height: 12.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: 20.h),
        Icon(
          Icons.article_outlined,
          size: 60.sp,
          color: theme.colorScheme.primary.withOpacity(0.6),
        ),
        SizedBox(height: 16.h),
        Text(
          "هنوز گزارشی ایجاد نشده",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16.sp,
            color: theme.colorScheme.secondary,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          "یک گزارش مالی جامع بسازید و تاریخچه مخارج خود را مشاهده کنید",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.sp,
            color: theme.colorScheme.secondary.withOpacity(0.8),
          ),
        ),
        SizedBox(height: 24.h),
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
              Navigator.pop(context);
              Navigator.of(context).push(
                PageTransition(
                  type: PageTransitionType.leftToRight,
                  child: const CreateReportScreen(),
                ),
              );
            },
            child: Text(
              "ایجاد گزارش",
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReportsList(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          constraints: BoxConstraints(maxHeight: 300.h),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: widget.reports.length,
            itemBuilder: (context, index) {
              final report = widget.reports[index];
              return _reportItem(context, report, index);
            },
          ),
        ),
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
              Navigator.pop(context);
              Navigator.of(context).push(
                PageTransition(
                  type: PageTransitionType.leftToRight,
                  child: const CreateReportScreen(),
                ),
              );
            },
            child: Text(
              "ایجاد گزارش جدید",
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _reportItem(BuildContext context, Report report, int index) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: InkWell(
        onTap: () {
          Navigator.pop(context);
          Navigator.of(context).push(
            PageTransition(
              type: PageTransitionType.leftToRight,
              child: ReportDetailsScreen(report: report),
            ),
          );
        },
        child: Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: theme.colorScheme.primary.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  Icons.assessment_outlined,
                  color: theme.colorScheme.primary,
                  size: 20.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.title.isNotEmpty
                          ? report.title
                          : 'گزارش ${index + 1}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.sp,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      Jalali.fromDateTime(
                        report.createdDate,
                      ).formatShortDate().toPersianDigit(),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: theme.colorScheme.secondary.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.forward,
                size: 18.sp,
                color: theme.colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ReportDetailsScreen extends StatefulWidget {
  final Report report;

  const ReportDetailsScreen({super.key, required this.report});

  @override
  State<ReportDetailsScreen> createState() => _ReportDetailsScreenState();
}

class _ReportDetailsScreenState extends State<ReportDetailsScreen> {
  final ReportService _reportService = ReportService();
  bool _isDeleting = false;
  List<Transaction> _transactions = [];

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _loadTransactions() {
    try {
      final txs = _reportService.getTransactionsInRange(
        widget.report.startDate,
        widget.report.endDate,
      );
      setState(() => _transactions = txs);
    } catch (_) {
      setState(() => _transactions = []);
    }
  }

  String _buildShareText() {
    // Header
    final title = widget.report.title.isNotEmpty
        ? widget.report.title
        : 'گزارش';

    final created = Jalali.fromDateTime(
      widget.report.createdDate,
    ).formatFullDate().toPersianDigit();

    final rangeStart = Jalali.fromDateTime(
      widget.report.startDate,
    ).formatShortDate().toPersianDigit();
    final rangeEnd = Jalali.fromDateTime(
      widget.report.endDate,
    ).formatShortDate().toPersianDigit();

    final income = _formatNumberWithSeparators(widget.report.totalIncome);
    final expense = _formatNumberWithSeparators(widget.report.totalExpense);
    final balance = _formatNumberWithSeparators(widget.report.balance);

    final buffer = StringBuffer();
    buffer.writeln('🔖 $title');
    buffer.writeln('تاریخ ایجاد: $created');
    buffer.writeln('بازه: $rangeStart ─ $rangeEnd');
    buffer.writeln('');
    buffer.writeln('مجموع درآمد: $income');
    buffer.writeln('مجموع هزینه: $expense');
    buffer.writeln('مانده: $balance');
    buffer.writeln('');

    if (widget.report.description.isNotEmpty) {
      buffer.writeln('توضیحات:');
      buffer.writeln(widget.report.description);
      buffer.writeln('');
    }

    buffer.writeln(
      'تعداد تراکنش‌ها: ${_transactions.length.toString().toPersianDigit()}',
    );

    if (_transactions.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('نمونه تراکنش‌ها:');
      // include up to 5 transactions with useful fields
      final sample = _transactions.take(5).toList();
      for (final tx in sample) {
        final date = Jalali.fromDateTime(
          tx.date,
        ).formatShortDate().toPersianDigit();
        final amount = _formatNumberWithSeparators(tx.price);
        final type = tx.isIncome ? 'درآمد' : 'هزینه';
        final cat = tx.category.isNotEmpty ? tx.category : '-';
        final desc = tx.description.isNotEmpty ? ' — ${tx.description}' : '';
        buffer.writeln('- [$date] $type: $amount تومان | دسته: $cat$desc');
      }
      if (_transactions.length > 5) {
        buffer.writeln(
          '... و ${(_transactions.length - 5).toString().toPersianDigit()} تراکنش دیگر',
        );
      }
    }

    buffer.writeln('');
    buffer.writeln('این گزارش توسط Finly تولید شد.');
    return buffer.toString();
  }

  Future<void> _onSharePressed() async {
    final text = _buildShareText();
    await Share.share(text);
  }

  Future<void> _deleteReport() async {
    final theme = Theme.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Text('حذف گزارش'),
          content: Text('آیا مطمئن هستید که می‌خواهید این گزارش را حذف کنید؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'لغو',
                style: TextStyle(color: theme.colorScheme.secondary),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'حذف',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true) {
      setState(() => _isDeleting = true);
      try {
        await _reportService.deleteReport(widget.report.id);
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('گزارش با موفقیت حذف شد'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isDeleting = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('خطا در حذف گزارش'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: theme.scaffoldBackgroundColor,
          elevation: 0,
          title: Text('جزئیات گزارش'),
          leading: BackButtonWidget(color: theme.colorScheme.secondary),
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Container(
                  color: theme.scaffoldBackgroundColor,
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 28.h,
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 12.h,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withOpacity(
                                0.06,
                              ),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: theme.colorScheme.primary.withOpacity(
                                  0.12,
                                ),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.assessment,
                                      color: theme.colorScheme.primary,
                                    ),
                                    SizedBox(width: 4.w),
                                    Expanded(
                                      child: Text(
                                        widget.report.title.isNotEmpty
                                            ? widget.report.title
                                            : 'گزارش',
                                        style: TextStyle(
                                          fontSize: 18.sp,
                                          fontWeight: FontWeight.bold,
                                          color: theme.colorScheme.secondary,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      Jalali.fromDateTime(
                                        widget.report.createdDate,
                                      ).formatFullDate().toPersianDigit(),
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        color: theme.colorScheme.secondary
                                            .withOpacity(0.7),
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 12.h),
                                Wrap(
                                  spacing: 12.w,
                                  runSpacing: 6.h,
                                  children: [
                                    _metaChip(
                                      context,
                                      'نوع',
                                      widget.report.reportTypeLabel,
                                    ),
                                    _metaChip(
                                      context,
                                      'بازه',
                                      '${Jalali.fromDateTime(widget.report.startDate).formatShortDate().toPersianDigit()} - ${Jalali.fromDateTime(widget.report.endDate).formatShortDate().toPersianDigit()}',
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 16.h),
                          Row(
                            children: [
                              Expanded(
                                child: _statCard(
                                  context,
                                  'درآمد',
                                  widget.report.totalIncome,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: _statCard(
                                  context,
                                  'هزینه',
                                  widget.report.totalExpense,
                                ),
                              ),
                              SizedBox(width: 12.w),
                              Expanded(
                                child: _statCard(
                                  context,
                                  'مانده',
                                  widget.report.balance,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 12.h),
                          Divider(color: Colors.grey.withOpacity(0.1)),
                          SizedBox(height: 12.h),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'توضیحات',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16.sp,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.report.description.isNotEmpty
                                    ? widget.report.description
                                    : 'توضیحی برای این گزارش ثبت نشده است!',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: theme.colorScheme.secondary
                                      .withOpacity(0.8),
                                ),
                              ),
                              SizedBox(height: 20.h),
                              if (_transactions.isNotEmpty) ...[
                                Text(
                                  'تراکنش‌های این بازه',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.sp,
                                    color: theme.colorScheme.secondary,
                                  ),
                                ),
                                SizedBox(height: 12.h),
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount: _transactions.length,
                                  itemBuilder: (context, index) {
                                    final tx = _transactions[index];
                                    return TransactionWidget(tx);
                                  },
                                ),
                              ] else
                                Center(
                                  child: Text(
                                    'هیچ تراکنشی در این بازه ثبت نشده است',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      color: theme.colorScheme.secondary
                                          .withOpacity(0.5),
                                    ),
                                  ),
                                ),
                              SizedBox(height: 20.h),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: theme.colorScheme.primary,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        onPressed: _onSharePressed,
                        child: Text(
                          'اشتراک گذاری',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.red,
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                        ),
                        onPressed: _isDeleting ? null : _deleteReport,
                        child: Text(
                          'حذف گزارش',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }
}
