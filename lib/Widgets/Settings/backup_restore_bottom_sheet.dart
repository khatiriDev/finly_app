import 'package:financial_app/Data/Services/backup_service.dart';
import 'package:financial_app/Data/Services/restore_service.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import 'package:persian_number_utility/persian_number_utility.dart';
import 'dart:io';

class BackupRestoreBottomSheet extends StatefulWidget {
  const BackupRestoreBottomSheet({super.key});

  @override
  State<BackupRestoreBottomSheet> createState() =>
      _BackupRestoreBottomSheetState();
}

class _BackupRestoreBottomSheetState extends State<BackupRestoreBottomSheet> {
  late final BackupService _backupService;
  late final RestoreService _restoreService;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _backupService = BackupService();
    _restoreService = RestoreService();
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
        child: SingleChildScrollView(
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
                  "بازیابی و پشتیبان‌گیری",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18.sp,
                    color: theme.colorScheme.secondary,
                  ),
                ),
                SizedBox(height: 24.h),
                _buildOptionTile(
                  icon: Icons.backup_outlined,
                  title: "پشتیبان‌گیری",
                  description: "تمام اطلاعات خود را محفوظ کنید",
                  onTap: _handleBackup,
                ),
                SizedBox(height: 12.h),
                _buildOptionTile(
                  icon: Icons.restore_outlined,
                  title: "بازیابی",
                  description: "اطلاعات پشتیبانی شده را بازیابی کنید",
                  onTap: _handleRestore,
                ),
                SizedBox(height: 12.h),
                _buildOptionTile(
                  icon: Icons.delete_forever_outlined,
                  title: "حذف تمامی اطلاعات",
                  description: "تمام اطلاعات برنامه را پاک کنید",
                  onTap: _handleDeleteAllData,
                  isDestructive: true,
                ),
                SizedBox(height: 8.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String title,
    required String description,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: _isLoading ? null : onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: theme.colorScheme.secondary.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8.w),
              decoration: BoxDecoration(
                color: isDestructive
                    ? Colors.red[100]
                    : theme.colorScheme.primary.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                icon,
                color: isDestructive
                    ? Colors.red[700]
                    : theme.colorScheme.primary,
                size: 24.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.sp,
                      color: isDestructive
                          ? Colors.red[700]
                          : theme.colorScheme.secondary,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: isDestructive
                          ? Colors.red[600]
                          : theme.colorScheme.secondary.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.forward,
              size: 18.sp,
              color: isDestructive
                  ? Colors.red[700]
                  : theme.colorScheme.primary,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleBackup() async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      _showLoadingDialog('در حال ایجاد پشتیبان‌گیری...');
      final file = await _backupService.createAndSaveBackup();
      Navigator.pop(context);
      _showBackupSuccessDialog(file);
    } catch (e) {
      Navigator.pop(context);
      _showErrorDialog('خطا در پشتیبان‌گیری', e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleRestore() async {
    if (_isLoading) return;

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );

      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.first.path!);
        _showRestoreConfirmDialog(file);
      }
    } catch (e) {
      _showErrorDialog('خطا', e.toString());
    }
  }

  Future<void> _handleDeleteAllData() async {
    if (_isLoading) return;
    _showDeleteConfirmDialog();
  }

  void _showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          content: Row(
            children: [
              SizedBox(
                width: 30.w,
                height: 30.w,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation(
                    Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              SizedBox(width: 16.w),
              Text(message, style: TextStyle(fontSize: 14.sp)),
            ],
          ),
        ),
      ),
    );
  }

  void _showBackupSuccessDialog(File file) {
    final theme = Theme.of(context).colorScheme.primary;
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 24.sp),
                  SizedBox(width: 8.w),
                  Text(
                    'پشتیبان‌گیری موفق',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16.sp,
                    ),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                },
                child: Icon(
                  Icons.close,
                  size: 24.sp,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'اطلاعات شما به طور ایمن پشتیبان‌گیری شدند.',
                style: TextStyle(
                  fontSize: 13.sp,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: Colors.blue[300]!, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18.sp,
                          color: Colors.blue[700],
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'نحوه استفاده',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[900],
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'فایل پشتیبان‌گیری را می‌توانید به اشتراک بگذارید تا در دستگاه دیگر بازیابی کنید.',
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: Colors.blue[800],
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  padding: EdgeInsets.symmetric(vertical: 10.h),
                ),
                icon: const Icon(Icons.share, color: Colors.white),
                label: const Text(
                  'اشتراک‌گذاری',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onPressed: () {
                  _shareBackupFile(file);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showRestoreConfirmDialog(File file) async {
    final theme = Theme.of(context);
    try {
      final summary = await _restoreService.getBackupSummary(file);

      showDialog(
        context: context,
        builder: (context) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'تایید بازیابی',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16.sp,
                    color: theme.colorScheme.secondary,
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(
                    Icons.close,
                    size: 24.sp,
                    color: theme.colorScheme.secondary,
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'آیا می‌خواهید اطلاعات را بازیابی کنید؟',
                    style: TextStyle(fontSize: 13.sp),
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'فایل:',
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: theme.colorScheme.secondary.withOpacity(0.6),
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          file.path.split('/').last,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'خلاصه اطلاعات:',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  SizedBox(height: 8.h),

                  _buildSummaryItem(
                    'تراکنش‌ها',
                    (summary['transactionsCount'] ?? 0)
                        .toString()
                        .toPersianDigit(),
                  ),
                  _buildSummaryItem(
                    'کارت‌ها',
                    (summary['cartsCount'] ?? 0).toString().toPersianDigit(),
                  ),
                  _buildSummaryItem(
                    'گزارش‌ها',
                    (summary['reportsCount'] ?? 0).toString().toPersianDigit(),
                  ),
                  _buildSummaryItem(
                    'اهداف پس‌انداز',
                    (summary['savingsCount'] ?? 0).toString().toPersianDigit(),
                  ),
                  _buildSummaryItem(
                    'موجودی کل',
                    _formatNumber(summary['balance'] ?? 0),
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: Colors.red[400]!, width: 1),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_outlined,
                          size: 18.sp,
                          color: Colors.red[800],
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            'تمام اطلاعات فعلی حذف شده و جایگزین خواهند شد.',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: Colors.red[900],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _performRestore(file);
                },
                child: const Text(
                  'بازیابی',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      _showErrorDialog('خطا', e.toString());
    }
  }

  Widget _buildSummaryItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12.sp)),
          Text(
            value,
            style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Future<void> _performRestore(File file) async {
    _showLoadingDialog('در حال بازیابی...');

    try {
      await _restoreService.restoreFromFile(file, clearExisting: true);
      Navigator.pop(context);
      _showRestoreSuccessDialog();
    } catch (e) {
      Navigator.pop(context);
      _showErrorDialog('خطا', e.toString());
    }
  }

  void _showRestoreSuccessDialog() {
    final theme = Theme.of(context).colorScheme.primary;
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle, color: theme, size: 24.sp),
              SizedBox(width: 8.w),
              Text(
                'بازیابی موفق',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
              ),
            ],
          ),
          content: Text(
            'اطلاعات با موفقیت بازیابی شدند. برنامه را ببندید و دوباره باز کنید.',
            style: TextStyle(fontSize: 13.sp),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: theme),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text(
                'تایید',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red, size: 24.sp),
              SizedBox(width: 8.w),
              Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          content: Text(message, style: TextStyle(fontSize: 13.sp)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('تایید'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatNumber(int number) {
    String formatted;
    if (number >= 1000000) {
      formatted = '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      formatted = '${(number / 1000).toStringAsFixed(1)}K';
    } else {
      formatted = number.toString();
    }

    return formatted.toPersianDigit();
  }

  Future<void> _shareBackupFile(File file) async {
    try {
      await Share.shareXFiles(
        [XFile(file.path)],
        subject: 'فایل پشتیبان‌گیری فینلی',
        text: 'فایل پشتیبان‌گیری برنامه فینلی.',
      );
    } catch (e) {
      _showErrorDialog('خطا', 'خطا در اشتراک‌گذاری فایل: $e');
    }
  }

  void _showDeleteConfirmDialog() {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning_rounded, color: Colors.red[700], size: 28.sp),
              SizedBox(width: 8.w),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'حذف تمامی اطلاعات',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.sp,
                        color: Colors.red[700],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(
                        Icons.close,
                        size: 24.sp,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'آیا مطمئن هستید که می‌خواهید تمام اطلاعات را حذف کنید؟',
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w500),
              ),
              SizedBox(height: 16.h),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: Colors.red[300]!, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16.sp,
                          color: Colors.red[800],
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: Text(
                            'موارد حذف شده:',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.red[800],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    _buildDeleteItem('تمام تراکنش‌ها'),
                    _buildDeleteItem('تمام کارت‌های بانکی'),
                    _buildDeleteItem('تمام گزارش‌های ایجاد شده'),
                    _buildDeleteItem('تمام اهداف پس‌انداز'),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[700],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                _performDeleteAllData();
              },
              child: Text(
                'حذف تمام اطلاعات',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeleteItem(String item) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        children: [
          Icon(Icons.circle, size: 6.sp, color: Colors.red[600]),
          SizedBox(width: 6.w),
          Text(
            item,
            style: TextStyle(fontSize: 11.sp, color: Colors.red[900]),
          ),
        ],
      ),
    );
  }

  Future<void> _performDeleteAllData() async {
    _showLoadingDialog('در حال حذف اطلاعات...');

    try {
      setState(() => _isLoading = true);
      await _restoreService.deleteAllData();
      Navigator.pop(context);
      _showDeleteSuccessDialog();
    } catch (e) {
      Navigator.pop(context);
      _showErrorDialog('خطا', e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showDeleteSuccessDialog() {
    final theme = Theme.of(context).colorScheme.primary;
    showDialog(
      context: context,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: Row(
            children: [
              Icon(Icons.check_circle, color: theme, size: 24.sp),
              SizedBox(width: 8.w),
              Text(
                'حذف موفق',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16.sp),
              ),
            ],
          ),
          content: Text(
            'تمام اطلاعات با موفقیت حذف شدند.',
            style: TextStyle(fontSize: 14.sp),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: theme),
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: const Text(
                'تایید',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
