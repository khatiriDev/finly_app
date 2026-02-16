import 'package:financial_app/Data/Models/transaction.dart';
import 'package:financial_app/Screens/add_transaction.dart';
import 'package:financial_app/Screens/all_transactions.dart';
import 'package:financial_app/Screens/savings.dart';
import 'package:financial_app/Screens/settings.dart';
import 'package:financial_app/Widgets/custom_tabbar.dart';
import 'package:financial_app/Widgets/transaction.dart';
import 'package:financial_app/Widgets/exit_dialog.dart';

import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:page_transition/page_transition.dart';
import 'package:persian_number_utility/persian_number_utility.dart';
import 'package:financial_app/Widgets/earning_spending_chart.dart';
import 'package:financial_app/Widgets/savings_summary.dart';
import 'package:financial_app/Data/Models/saving_goal.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final box = Hive.box<Transaction>('transactions');
  final savingBox = Hive.box<SavingGoal>('saving_goals');
  bool isSearching = false;
  TextEditingController searchController = TextEditingController();
  List<Transaction> filteredTransactions = [];
  int selectedPeriod = 1;
  final PageController _carouselController = PageController(initialPage: 1000);
  int _carouselIndex = 0; // logical index (0..pages-1)
  Timer? _carouselTimer;

  List<Transaction> sortByProximity(List<Transaction> list) {
    DateTime now = DateTime.now();
    final sorted = List<Transaction>.from(list);
    sorted.sort((a, b) {
      final da = now.difference(a.date).inMilliseconds.abs();
      final db = now.difference(b.date).inMilliseconds.abs();
      return da.compareTo(db);
    });
    return sorted;
  }

  @override
  void initState() {
    super.initState();
    searchController.addListener(filterTransactions);
    filteredTransactions = sortByProximity(box.values.toList());

    _carouselTimer = Timer.periodic(Duration(seconds: 16), (timer) {
      if (!_carouselController.hasClients) return;
      final current = (_carouselController.page ?? 1000).round();
      final next = current + 1;
      _carouselController.animateToPage(
        next,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    searchController.removeListener(filterTransactions);
    searchController.dispose();
    _carouselController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return WillPopScope(
      onWillPop: () async {
        final result = await ExitDialog.show(
          context,

          onConfirm: () {
            SystemNavigator.pop();
          },
        );
        return result ?? false;
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarIconBrightness: theme.brightness == Brightness.light
              ? Brightness.dark
              : Brightness.light,
          statusBarColor: theme.scaffoldBackgroundColor,
        ),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            child: Scaffold(
              backgroundColor: theme.scaffoldBackgroundColor,
              floatingActionButtonLocation:
                  FloatingActionButtonLocation.centerFloat,
              floatingActionButton: Visibility(
                visible: !isSearching,
                child: ElevatedButton(
                  onPressed: () {
                    context.pushTransition(
                      type: PageTransitionType.bottomToTop,
                      child: AddTransactionScreen(),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 12.h,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'افزودن تراکنش',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18.sp,
                          ),
                        ),
                        Icon(Icons.add, size: 28.sp),
                      ],
                    ),
                  ),
                ),
              ),
              body: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    title: isSearching
                        ? TextField(
                            controller: searchController,
                            decoration: InputDecoration(
                              hintText: "جستجو در تراکنش‌ها...",
                              hintStyle: TextStyle(
                                color: theme.colorScheme.secondary.withOpacity(
                                  0.8,
                                ),
                              ),
                              border: InputBorder.none,
                            ),
                            style: TextStyle(
                              fontSize: 18.sp,
                              color: theme.colorScheme.secondary,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "فینلی",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 22.5.sp,
                                  color: theme.primaryColor,
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Image.asset(
                                "assets/images/financial_logo.png",
                                height: 45.w,
                                width: 45.w,
                                color: theme.colorScheme.primary,
                              ),
                            ],
                          ),
                    centerTitle: true,
                    backgroundColor: theme.scaffoldBackgroundColor,
                    leading: IconButton(
                      onPressed: () {
                        context.pushTransition(
                          type: PageTransitionType.rightToLeft,
                          child: SavingsScreen(),
                        );
                      },
                      icon: SvgPicture.asset(
                        "assets/images/savings.svg",
                        color: theme.colorScheme.secondary,
                        width: 28.w,
                      ),
                    ),
                    actions: [
                      Visibility(
                        visible: box.values.toList().isNotEmpty,
                        child: IconButton(
                          icon: isSearching
                              ? Icon(
                                  Icons.close,
                                  color: theme.colorScheme.secondary,
                                )
                              : SvgPicture.asset(
                                  "assets/images/search.svg",
                                  width: 26.w,
                                  color: theme.colorScheme.secondary,
                                ),
                          onPressed: () {
                            setState(() {
                              isSearching = !isSearching;
                              if (!isSearching) {
                                searchController.clear();
                                filteredTransactions = sortByProximity(
                                  box.values.toList(),
                                );
                              }
                            });
                          },
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          context.pushTransition(
                            type: PageTransitionType.leftToRight,
                            child: SettingsScreen(),
                          );
                        },
                        icon: SvgPicture.asset(
                          "assets/images/settings.svg",
                          color: theme.colorScheme.secondary,

                          width: 28.w,
                        ),
                      ),
                    ],
                  ),

                  SliverToBoxAdapter(
                    child: ValueListenableBuilder(
                      valueListenable: box.listenable(),
                      builder: (context, tBox, child) {
                        List<Transaction> transactions = filterByPeriod(
                          tBox.values.toList(),
                        );

                        return Visibility(
                          visible: transactions.isNotEmpty,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              24.w,
                              20.h,
                              24.w,
                              24.h,
                            ),
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 200.h,
                                  child: PageView.builder(
                                    controller: _carouselController,
                                    onPageChanged: (index) => setState(
                                      () => _carouselIndex = index % 2,
                                    ),
                                    itemBuilder: (context, index) {
                                      final pageIndex = index % 2;
                                      if (pageIndex == 0) {
                                        return Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8.w,
                                          ),
                                          child: Center(
                                            child: SizedBox(
                                              height: 165.h,
                                              child: EarningSpendingChart(
                                                transactions: transactions,
                                                selectedPeriod: selectedPeriod,
                                              ),
                                            ),
                                          ),
                                        );
                                      }

                                      // pageIndex == 1
                                      return Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 8.w,
                                        ),
                                        child: Center(
                                          child: SizedBox(
                                            height: 165.h,
                                            child: ValueListenableBuilder(
                                              valueListenable: savingBox
                                                  .listenable(),
                                              builder: (context, sBox, child) {
                                                final goals = sBox.values
                                                    .toList();
                                                final totalTarget = goals.fold(
                                                  0,
                                                  (sum, goal) =>
                                                      sum + goal.targetAmount,
                                                );
                                                final totalSaved = goals.fold(
                                                  0,
                                                  (sum, goal) =>
                                                      sum + goal.currentAmount,
                                                );

                                                return SavingsSummary(
                                                  totalSaved: totalSaved,
                                                  totalTarget: totalTarget,
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(2, (i) {
                                    final active = _carouselIndex == i;
                                    return GestureDetector(
                                      onTap: () {
                                        if (!_carouselController.hasClients) {
                                          return;
                                        }
                                        final current =
                                            (_carouselController.page ?? 1000)
                                                .round();
                                        final target =
                                            current - (current % 2) + i;
                                        _carouselController.animateToPage(
                                          target,
                                          duration: Duration(milliseconds: 300),
                                          curve: Curves.easeInOut,
                                        );
                                      },
                                      child: Container(
                                        width: active ? 10.w : 6.w,
                                        height: active ? 10.w : 6.w,
                                        margin: EdgeInsets.symmetric(
                                          horizontal: 6.w,
                                        ),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: active
                                              ? theme.primaryColor
                                              : Colors.grey[350],
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  ValueListenableBuilder(
                    valueListenable: box.listenable(),
                    builder: (context, tBox, child) {
                      List<Transaction> all = filterByPeriod(
                        tBox.values.toList(),
                      );

                      if (all.isEmpty) {
                        return SliverToBoxAdapter(child: SizedBox());
                      }

                      return SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 28.w),
                        sliver: SliverGrid.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 16,
                              ),
                          itemBuilder: (context, index) {
                            return earningAndSpending(index == 0, all);
                          },
                          itemCount: 2,
                        ),
                      );
                    },
                  ),
                  SliverToBoxAdapter(
                    child: CustomTabBar(
                      onTabChanged: (index) =>
                          setState(() => selectedPeriod = index),
                    ),
                  ),
                  ValueListenableBuilder(
                    valueListenable: box.listenable(),
                    builder: (context, tBox, child) {
                      List<Transaction> transactions = isSearching
                          ? filteredTransactions
                          : sortByProximity(
                              filterByPeriod(tBox.values.toList()),
                            );

                      if (!isSearching && transactions.isEmpty) {
                        return SliverPadding(
                          padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 0),
                          sliver: SliverToBoxAdapter(
                            child: Column(
                              children: [
                                SvgPicture.asset(
                                  "assets/images/empty-state.svg",
                                  width: 175.w,
                                ),
                                SizedBox(height: 16.h),
                                Text(
                                  "هیچ تراکنشی وجود ندارد. برای افزودن تراکنش روی دکمه زیر کلیک کنید.",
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

                      if (transactions.isNotEmpty) {
                        return SliverPadding(
                          padding: EdgeInsets.only(bottom: 78.h),
                          sliver: SliverList.builder(
                            itemBuilder: (context, index) {
                              return TransactionWidget(transactions[index]);
                            },
                            itemCount: transactions.length,
                          ),
                        );
                      }

                      return SliverPadding(
                        padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 0),
                        sliver: SliverToBoxAdapter(
                          child: Text(
                            "با توجه به جستجوی شما نتیجه ای یافت نشد!!!",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 22.sp,
                              color: theme.colorScheme.secondary,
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
        ),
      ),
    );
  }

  Padding earningAndSpending(bool earning, List<Transaction> transactions) {
    int price = transactions
        .where((t) => earning ? t.isIncome : !t.isIncome)
        .fold(0, (sum, t) => sum + t.price);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: 16.h),
      child: InkWell(
        borderRadius: BorderRadius.circular(12.r),
        onTap: () {
          Navigator.of(context).push(
            PageTransition(
              type: PageTransitionType.rightToLeft,
              child: AllTransactionsScreen(isIncome: earning),
            ),
          );
        },
        child: Container(
          padding: EdgeInsets.fromLTRB(12.w, 4.h, 12.w, 4.h),
          decoration: BoxDecoration(
            color: earning
                ? theme.colorScheme.primary.withOpacity(0.16)
                : theme.colorScheme.error.withOpacity(0.16),
            borderRadius: BorderRadius.circular(16.r),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    earning ? 'درآمد ها' : 'هزینه ها',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.sp,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Icon(
                    earning
                        ? Icons.trending_up_rounded
                        : Icons.trending_down_rounded,
                    size: 24.sp,
                    color: earning
                        ? theme.primaryColor
                        : theme.colorScheme.error,
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              Text(
                price == 0
                    ? "صفر"
                    : price.toString().toPersianDigit().seRagham(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: price == 0
                      ? 15.sp
                      : price > 10
                      ? 16.sp
                      : 17.sp,
                  color: theme.colorScheme.secondary,
                ),
              ),
              SizedBox(height: 1.5.h),
              Text(
                ' تومان',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12.sp,
                  color: earning ? theme.primaryColor : theme.colorScheme.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void filterTransactions() {
    String query = searchController.text.trim();

    if (query.isEmpty) {
      filteredTransactions = sortByProximity(box.values.toList());
    } else {
      filteredTransactions = sortByProximity(
        box.values.where((t) {
          final q = query.toLowerCase();

          return t.category.toLowerCase().contains(q) ||
              t.description.toLowerCase().contains(q) ||
              t.price.toString().contains(q);
        }).toList(),
      );
    }

    setState(() {});
  }

  List<Transaction> filterByPeriod(List<Transaction> list) {
    DateTime now = DateTime.now();

    return list.where((t) {
      Duration diff = now.difference(t.date);

      if (selectedPeriod == 0) {
        return diff.inDays <= 7;
      } else if (selectedPeriod == 1) {
        return diff.inDays <= 30;
      } else {
        return diff.inDays <= 365;
      }
    }).toList();
  }
}
