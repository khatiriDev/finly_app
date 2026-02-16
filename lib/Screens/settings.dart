import 'package:financial_app/Data/Services/biometric.dart';
import 'package:financial_app/Data/Services/theme_service.dart';
import 'package:financial_app/Widgets/Settings/security_bottom_sheet.dart';
import 'package:financial_app/Widgets/Settings/theme_bottom_sheet.dart';
import 'package:financial_app/Widgets/Settings/reports_bottom_sheet.dart';
import 'package:financial_app/Widgets/Settings/backup_restore_bottom_sheet.dart';
import 'package:financial_app/Screens/about_us.dart';
import 'package:financial_app/Data/Services/report_service.dart';
import 'package:financial_app/Widgets/back_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:page_transition/page_transition.dart';
import 'package:financial_app/Screens/my_cards.dart';
import 'package:financial_app/Data/Utils/app_info.dart';
import 'package:provider/provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isFingerprintEnabled = false;
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadBiometricState();
    _loadAppVersion();
  }

  Future<void> _loadBiometricState() async {
    final enabled = await BiometricServices().isEnabled();
    if (mounted) {
      setState(() {
        _isFingerprintEnabled = enabled;
      });
    }
  }

  Future<void> _loadAppVersion() async {
    final v = await AppInfo.getVersion();
    if (mounted) {
      setState(() => _appVersion = 'version $v');
    }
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
                    "تنظیمات",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20.sp,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  leading: BackButtonWidget(color: theme.colorScheme.secondary),
                ),
                finlyBrandBanner(context),
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      settingItem(
                        "کارت های من",
                        Icons.credit_card_outlined,
                        () {
                          Navigator.of(context).push(
                            PageTransition(
                              type: PageTransitionType.leftToRight,
                              child: MyCardsScreen(),
                            ),
                          );
                        },
                      ),
                      settingItem(
                        "تم برنامه",
                        Icons.color_lens_outlined,
                        () => _showThemeBottomSheet(),
                      ),
                      settingItem(
                        "امنیت برنامه",
                        Icons.lock_outline,
                        () => _showSecurityBottomSheet(),
                      ),
                      settingItem(
                        "گزارشات",
                        Icons.unarchive_outlined,
                        () => _showReportsBottomSheet(),
                      ),
                      settingItem(
                        "بازیابی و پشتیبان‌گیری",
                        Icons.backup_outlined,
                        () => _showBackupRestoreBottomSheet(),
                      ),
                      settingItem(
                        "درباره فینلی",
                        Icons.info_outline,
                        () => _showAboutUsBottomSheet(),
                      ),
                    ],
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    child: Column(
                      children: [
                        Text(
                          "Developed With 💚 by KhatiriDev",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5.sp,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          _appVersion.isEmpty ? 'version ...' : _appVersion,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: theme.colorScheme.secondary.withOpacity(0.7),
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
      ),
    );
  }

  Widget settingItem(String title, IconData icon, VoidCallback? onTap) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: InkWell(
            borderRadius: BorderRadius.circular(8.r),
            onTap: onTap,
            child: Row(
              children: [
                Container(
                  margin: EdgeInsets.fromLTRB(8.w, 4.h, 0, 4.h),
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.r),
                    color: theme.colorScheme.surface.withOpacity(0.4),
                  ),
                  child: Icon(
                    icon,
                    color: theme.colorScheme.primary,
                    size: 24.sp,
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                    color: theme.colorScheme.secondary,
                  ),
                ),
                Spacer(),
                Icon(
                  CupertinoIcons.forward,
                  size: 20.sp,
                  color: theme.colorScheme.secondary.withOpacity(0.75),
                ),
              ],
            ),
          ),
        ),
        Divider(
          indent: 24.w,
          endIndent: 24.w,
          thickness: 0.3,
          color: theme.colorScheme.secondary.withOpacity(0.1),
        ),
      ],
    );
  }

  SliverToBoxAdapter finlyBrandBanner(BuildContext context) {
    final theme = Theme.of(context);
    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 24.h),
        padding: EdgeInsets.all(12.w),
        width: double.infinity,
        height: 128.h,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.primary,
              theme.colorScheme.primary.withOpacity(0.8),
              theme.colorScheme.primary.withOpacity(0.7),
            ],
          ),

          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Row(
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "فینلی",
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.green[800]!,
                        offset: Offset(2, 1),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  "همراه مالی هوشمندت",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  "در یک نگاه بفهم پولت کجا میره!",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
            SizedBox(width: 2.w),
            Expanded(child: Image.asset("assets/images/financial_logo.png")),
          ],
        ),
      ),
    );
  }

  void _showThemeBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (BuildContext context) {
        final themeProvider = Provider.of<ThemeProvider>(
          context,
          listen: false,
        );
        String currentThemeName = themeProvider.isDarkMode ? 'dark' : 'light';

        return ThemeBottomSheet(
          selectedTheme: currentThemeName,
          onThemeSelected: (theme) {
            themeProvider.toggleTheme(theme);
            setState(() {});
          },
        );
      },
    );
  }

  void _showSecurityBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (BuildContext context) {
        return SecurityBottomSheet(
          isFingerprintEnabled: _isFingerprintEnabled,
          onFingerprintChanged: (enabled) {
            setState(() {
              _isFingerprintEnabled = enabled;
            });
          },
        );
      },
    );
  }

  void _showAboutUsBottomSheet() {
    Navigator.of(context).push(
      PageTransition(
        type: PageTransitionType.leftToRight,
        child: const AboutUsScreen(),
      ),
    );
  }

  void _showReportsBottomSheet() {
    final reports = ReportService().getAllReports();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (BuildContext context) {
        return ReportsBottomSheet(reports: reports);
      },
    );
  }

  void _showBackupRestoreBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (BuildContext context) {
        return BackupRestoreBottomSheet();
      },
    );
  }
}
