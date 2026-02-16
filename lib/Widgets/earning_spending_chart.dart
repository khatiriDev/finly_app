import 'package:fl_chart/fl_chart.dart';
import 'package:financial_app/Data/Models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:persian_number_utility/persian_number_utility.dart';
import 'package:intl/intl.dart';

class _CompressedResult {
  final List<double> values;
  final List<DateTime> dates;
  _CompressedResult(this.values, this.dates);
}

_CompressedResult _compressWithDates(
  List<double> list,
  List<DateTime> dates,
  int target,
) {
  if (list.isEmpty) return _CompressedResult([], []);
  double step = list.length / target;
  List<double> out = [];
  List<DateTime> outDates = [];
  for (int i = 0; i < target; i++) {
    int startIdx = (i * step).floor();
    int endIdx = (((i + 1) * step).floor() - 1);
    if (startIdx < 0) startIdx = 0;
    if (endIdx < startIdx) endIdx = startIdx;
    if (endIdx >= list.length) endIdx = list.length - 1;

    double sum = 0;
    for (int j = startIdx; j <= endIdx; j++) {
      sum += list[j];
    }

    out.add(sum);
    int mid = ((startIdx + endIdx) / 2).floor();
    outDates.add(dates[mid]);
  }

  return _CompressedResult(out, outDates);
}

class EarningSpendingChart extends StatelessWidget {
  final List<Transaction> transactions;
  final int selectedPeriod;

  const EarningSpendingChart({
    super.key,
    required this.transactions,
    required this.selectedPeriod,
  });

  @override
  Widget build(BuildContext context) {
    int periodDays = selectedPeriod == 0 ? 7 : (selectedPeriod == 1 ? 30 : 365);

    DateTime now = DateTime.now();
    DateTime start = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: periodDays - 1));

    List<double> incomeValues = [];
    List<double> expenseValues = [];

    List<DateTime> dates = [];

    for (int i = 0; i < periodDays; i++) {
      DateTime d = start.add(Duration(days: i));

      int inc = transactions
          .where((t) => t.isIncome && _sameDay(t.date, d))
          .fold(0, (s, e) => s + e.price);

      int exp = transactions
          .where((t) => !t.isIncome && _sameDay(t.date, d))
          .fold(0, (s, e) => s + e.price);

      incomeValues.add(inc.toDouble());
      expenseValues.add(exp.toDouble());
      dates.add(d);
    }

    int maxPoints = 80;
    List<DateTime> labelDates = dates;
    if (periodDays > maxPoints) {
      final compressedIncome = _compressWithDates(
        incomeValues,
        dates,
        maxPoints,
      );
      final compressedExpense = _compressWithDates(
        expenseValues,
        dates,
        maxPoints,
      );
      incomeValues = compressedIncome.values;
      expenseValues = compressedExpense.values;
      labelDates = compressedIncome.dates;
      periodDays = maxPoints;
    }

    final Set<int> monthLabelIndices = {};
    final Set<int> spacedMonthLabelIndices = {};
    if (selectedPeriod != 0 && labelDates.isNotEmpty) {
      for (int i = 0; i < labelDates.length; i++) {
        if (i == 0) {
          monthLabelIndices.add(i);
          continue;
        }
        final curr = Jalali.fromDateTime(labelDates[i]);
        final prev = Jalali.fromDateTime(labelDates[i - 1]);
        if (curr.month != prev.month || curr.year != prev.year) {
          monthLabelIndices.add(i);
        }
      }

      final ordered = monthLabelIndices.toList()..sort();
      if (ordered.isEmpty) {
      } else if (ordered.length <= 3) {
        int? lastAddedMonthNum;
        for (final idx in ordered) {
          final jm = Jalali.fromDateTime(labelDates[idx]);
          final monthNum = jm.month;
          if (monthNum != lastAddedMonthNum) {
            spacedMonthLabelIndices.add(idx);
            lastAddedMonthNum = monthNum;
          }
        }
      } else {
        int? lastAddedMonthNum;
        for (int m = 0; m < ordered.length; m++) {
          if (m % 3 != 0) continue;
          final idx = ordered[m];
          final jm = Jalali.fromDateTime(labelDates[idx]);
          final monthNum = jm.month;
          if (monthNum == lastAddedMonthNum) continue;
          spacedMonthLabelIndices.add(idx);
          lastAddedMonthNum = monthNum;
        }

        final lastIdx = ordered.last;
        final lastJ = Jalali.fromDateTime(labelDates[lastIdx]);
        final lastMonthNum = lastJ.month;
        if (spacedMonthLabelIndices.isEmpty ||
            Jalali.fromDateTime(
                  labelDates[spacedMonthLabelIndices.last],
                ).month !=
                lastMonthNum) {
          spacedMonthLabelIndices.add(lastIdx);
        }
      }
    }

    if (transactions.isEmpty) {
      return const SizedBox();
    }

    List<double> merged = List.generate(
      periodDays,
      (i) => incomeValues[i] - expenseValues[i],
    );

    double minY = merged.isNotEmpty
        ? merged.reduce((a, b) => a < b ? a : b)
        : 0.0;
    double maxY = merged.isNotEmpty
        ? merged.reduce((a, b) => a > b ? a : b)
        : 0.0;
    if (minY == maxY) {
      if (minY == 0) {
        minY = -1;
        maxY = 1;
      } else {
        minY = minY * 0.9;
        maxY = maxY * 1.1;
      }
    } else {
      final pad = (maxY - minY) * 0.1;
      minY -= pad;
      maxY += pad;
    }
    List<FlSpot> mergedSpots = List.generate(
      periodDays,
      (i) => FlSpot(i.toDouble(), merged[i]),
    );
    final theme = Theme.of(context);
    return Column(
      children: [
        Container(
          height: 165.h,
          padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 2.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.primary,
                theme.colorScheme.primary.withOpacity(0.82),
              ],
            ),
            boxShadow: [
              BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10.r),
              BoxShadow(
                color: theme.colorScheme.primary.withOpacity(0.1),
                blurRadius: 10.r,
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 6.h),
                  child: LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: periodDays.toDouble() - 1,
                      minY: minY,
                      maxY: maxY,
                      lineTouchData: LineTouchData(
                        enabled: true,
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (spots) {
                            return spots.map((s) {
                              final raw = s.y.toInt();
                              final sign = raw < 0 ? '-' : '';
                              final absVal = raw.abs();
                              final grouped = NumberFormat.decimalPattern(
                                'en_US',
                              ).format(absVal);
                              final persian = (sign + grouped).toPersianDigit();
                              return LineTooltipItem(
                                persian,
                                TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10.sp,
                                ),
                              );
                            }).toList();
                          },
                        ),
                      ),
                      gridData: FlGridData(show: false),
                      titlesData: FlTitlesData(
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,

                            interval: 1.0,
                            getTitlesWidget: (value, meta) {
                              int idx = value.toInt();
                              if (idx < 0 || idx >= periodDays) {
                                return const SizedBox();
                              }
                              DateTime labelDate = labelDates[idx];
                              String label = '';
                              bool shouldShow = false;

                              if (selectedPeriod == 0) {
                                final weekdays = [
                                  '',
                                  'دوشنبه',
                                  'سه‌شنبه',
                                  'چهارشنبه',
                                  'پنجشنبه',
                                  'جمعه',
                                  'شنبه',
                                  'یکشنبه',
                                ];
                                label = weekdays[labelDate.weekday];
                                shouldShow = true;
                              } else {
                                final months = [
                                  '',
                                  'فروردین',
                                  'اردیبهشت',
                                  'خرداد',
                                  'تیر',
                                  'مرداد',
                                  'شهریور',
                                  'مهر',
                                  'آبان',
                                  'آذر',
                                  'دی',
                                  'بهمن',
                                  'اسفند',
                                ];
                                final j = Jalali.fromDateTime(labelDate);
                                label = months[j.month];

                                if (spacedMonthLabelIndices.isNotEmpty) {
                                  shouldShow = spacedMonthLabelIndices.contains(
                                    idx,
                                  );
                                } else {
                                  if (idx == 0) {
                                    shouldShow = true;
                                  } else {
                                    final prevDate = labelDates[idx - 1];
                                    final prevJ = Jalali.fromDateTime(prevDate);
                                    if (j.month != prevJ.month ||
                                        j.year != prevJ.year) {
                                      shouldShow = true;
                                    }
                                  }
                                }
                              }

                              if (!shouldShow) {
                                return const SizedBox();
                              }

                              return Text(
                                label,
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color: Colors.white,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: mergedSpots,
                          isCurved: true,
                          color: Colors.white,
                          barWidth: 2.2,
                          belowBarData: BarAreaData(show: false),
                          dotData: FlDotData(show: false),
                        ),
                      ],
                      borderData: FlBorderData(show: false),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
