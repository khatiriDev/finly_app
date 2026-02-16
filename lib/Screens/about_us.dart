import 'package:financial_app/Widgets/back_button.dart';
import 'package:financial_app/Data/Utils/app_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  static const String developerName = "امیرمهدی خطیری";
  static const String experience =
      "بیش از 4 سال سابقه در تولید برنامه های موبایلی";
  static const String websiteUrl = "https://amirkhatiri.ir";
  static const String websiteName = "سایت شخصی";
  static const String whatsappUrl =
      "https://wa.me/989196486910?text=سلام، من از برنامه Finly استفاده می‌کنم";
  static const String instagramUrl = 'https://www.instagram.com/khatiri_dev/';
  static const String aboutFull =
      '''فینلی همراهی ساده و هوشمند برای مدیریت مالی شخصی است. با آن می‌توانید هزینه‌ها و درآمدهای روزانه را سریع ثبت کنید، برای تراکنش‌ها دسته‌بندی بسازید و گزارش‌های شفاف دریافت کنید تا بدانید پول‌تان کجا می‌رود.
فینلی به بهبود عادت‌های مالی کمک می‌کند؛ از کاهش هزینه‌های اضافی تا برنامه‌ریزی برای پس‌انداز و تعیین اهداف مالی. می‌توانید برای آینده هدف بسازید، مبلغ دلخواه را کنار بگذارید و روند پیشرفت خود را به‌صورت شفاف دنبال کنید.
رابط کاربری سبک و روان، استفادهٔ روزمره را آسان می‌سازد. حریم خصوصی شما کاملاً محفوظ است — داده‌ها فقط روی دستگاه ذخیره می‌شوند.
فینلی انتخابی مناسب برای هرکسی است که می‌خواهد مدیریت مالی دقیق‌تر و تصمیم‌های آگاهانه‌تری در زندگی روزمره داشته باشد.''';

  Future<void> _launchUrl(BuildContext context, String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    }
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
          centerTitle: true,
          iconTheme: IconThemeData(color: theme.colorScheme.secondary),
          title: Text(
            "درباره فینلی",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18.sp,
              color: theme.colorScheme.secondary,
            ),
          ),
          leading: BackButtonWidget(color: theme.colorScheme.secondary),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(20.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: EdgeInsets.all(14.w),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "درباره برنامه",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15.sp,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        aboutFull,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: theme.colorScheme.secondary.withOpacity(0.8),
                          height: 1.6,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      Row(
                        children: [
                          Text(
                            "نسخه: ",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12.sp,
                              color: theme.colorScheme.secondary,
                            ),
                          ),
                          FutureBuilder<String>(
                            future: AppInfo.getVersion(),
                            builder: (context, snapshot) {
                              final text = snapshot.hasData
                                  ? snapshot.data!
                                  : snapshot.connectionState ==
                                        ConnectionState.waiting
                                  ? '...'
                                  : '---';
                              return Text(
                                text,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: theme.colorScheme.secondary
                                      .withOpacity(0.8),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 22.h),

                Text(
                  "ارتباط با توسعه‌دهنده",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.sp,
                    color: theme.colorScheme.secondary,
                  ),
                ),
                SizedBox(height: 12.h),

                _contactTile(
                  context,
                  icon: Icons.language,
                  title: websiteName,
                  subtitle: websiteUrl,
                  onTap: () => _launchUrl(context, websiteUrl),
                ),

                SizedBox(height: 12.h),

                _contactTile(
                  context,
                  icon: Icons.chat_bubble_outline,
                  title: "واتساپ",
                  subtitle: "پیام مستقیم در واتساپ",
                  onTap: () => _launchUrl(context, whatsappUrl),
                ),

                SizedBox(height: 12.h),

                // Instagram button
                _contactTile(
                  context,
                  icon: Icons.camera_alt,
                  title: "اینستاگرام",
                  subtitle: "مشاهده نمونه کار ها",
                  onTap: () => _launchUrl(context, instagramUrl),
                ),

                SizedBox(height: 28.h),

                // Footer
                Center(
                  child: Text(
                    "ساخته شده با 💚 توسط $developerName",
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.secondary.withOpacity(0.8),
                    ),
                  ),
                ),
                SizedBox(height: 8.h),
                Center(
                  child: Text(
                    "تمام حقوق محفوظ است.",
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: theme.colorScheme.secondary.withOpacity(0.65),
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

  Widget _contactTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.18)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    icon,
                    color: theme.colorScheme.primary,
                    size: 22.sp,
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
                          fontSize: 15.sp,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: theme.colorScheme.secondary.withOpacity(0.75),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 16.sp,
                  color: theme.colorScheme.primary.withOpacity(0.6),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
