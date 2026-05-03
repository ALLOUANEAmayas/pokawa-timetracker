import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class WeeklyTrendsChartWidget extends StatefulWidget {
  final List<Map<String, dynamic>> weeklyData;
  final bool isLoading;

  const WeeklyTrendsChartWidget({
    Key? key,
    required this.weeklyData,
    this.isLoading = false,
  }) : super(key: key);

  @override
  State<WeeklyTrendsChartWidget> createState() =>
      _WeeklyTrendsChartWidgetState();
}

class _WeeklyTrendsChartWidgetState extends State<WeeklyTrendsChartWidget> {
  int _selectedDataIndex = 0;
  final List<String> _dataTypes = ['Heures totales', 'Heures sup.', 'Présence'];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.all(4.w),
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.shadowColor,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          SizedBox(height: 2.h),
          _buildDataTypeSelector(),
          SizedBox(height: 3.h),
          widget.isLoading ? _buildLoadingChart() : _buildChart(),
          SizedBox(height: 2.h),
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        CustomIconWidget(
          iconName: 'trending_up',
          color: AppTheme.lightTheme.primaryColor,
          size: 24,
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: Text(
            'Tendances hebdomadaires',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
        ),
        if (widget.isLoading)
          SizedBox(
            width: 5.w,
            height: 5.w,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppTheme.lightTheme.primaryColor,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDataTypeSelector() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _dataTypes.asMap().entries.map((entry) {
          final index = entry.key;
          final type = entry.value;
          final isSelected = _selectedDataIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedDataIndex = index;
              });
            },
            child: Container(
              margin: EdgeInsets.only(right: 2.w),
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppTheme.lightTheme.primaryColor
                    : AppTheme.lightTheme.colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppTheme.lightTheme.primaryColor
                      : AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Text(
                type,
                style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                  color: isSelected
                      ? AppTheme.lightTheme.colorScheme.onPrimary
                      : AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLoadingChart() {
    return Container(
      height: 30.h,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                AppTheme.lightTheme.primaryColor,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Chargement des données...',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChart() {
    if (widget.weeklyData.isEmpty) {
      return _buildEmptyChart();
    }

    return Container(
      height: 30.h,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: _getHorizontalInterval(),
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.2),
                strokeWidth: 1,
              );
            },
          ),
          titlesData: FlTitlesData(
            show: true,
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (double value, TitleMeta meta) {
                  if (value.toInt() >= 0 &&
                      value.toInt() < widget.weeklyData.length) {
                    final weekData = widget.weeklyData[value.toInt()];
                    return SideTitleWidget(
                      axisSide: meta.axisSide,
                      child: Text(
                        weekData['weekLabel'] as String,
                        style:
                            AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: _getHorizontalInterval(),
                reservedSize: 40,
                getTitlesWidget: (double value, TitleMeta meta) {
                  return SideTitleWidget(
                    axisSide: meta.axisSide,
                    child: Text(
                      _formatYAxisLabel(value),
                      style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          borderData: FlBorderData(
            show: true,
            border: Border.all(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.2),
            ),
          ),
          minX: 0,
          maxX: (widget.weeklyData.length - 1).toDouble(),
          minY: 0,
          maxY: _getMaxY(),
          lineBarsData: [
            LineChartBarData(
              spots: _getSpots(),
              isCurved: true,
              gradient: LinearGradient(
                colors: [
                  AppTheme.lightTheme.primaryColor,
                  AppTheme.lightTheme.primaryColor.withValues(alpha: 0.7),
                ],
              ),
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: AppTheme.lightTheme.primaryColor,
                    strokeWidth: 2,
                    strokeColor: AppTheme.lightTheme.colorScheme.surface,
                  );
                },
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
                    AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            enabled: true,
            touchTooltipData: LineTouchTooltipData(
              tooltipBgColor: AppTheme.lightTheme.colorScheme.surface,
              getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                return touchedBarSpots.map((barSpot) {
                  final weekData = widget.weeklyData[barSpot.x.toInt()];
                  return LineTooltipItem(
                    '${weekData['weekLabel']}\n${_formatTooltipValue(barSpot.y)}',
                    AppTheme.lightTheme.textTheme.bodySmall!.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                }).toList();
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyChart() {
    return Container(
      height: 30.h,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'bar_chart',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 48,
            ),
            SizedBox(height: 2.h),
            Text(
              'Aucune donnée disponible',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 1.h),
            Text(
              'Les données apparaîtront ici une fois disponibles',
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 4.w,
          height: 0.5.h,
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.primaryColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        SizedBox(width: 2.w),
        Text(
          _dataTypes[_selectedDataIndex],
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  List<FlSpot> _getSpots() {
    return widget.weeklyData.asMap().entries.map((entry) {
      final index = entry.key;
      final weekData = entry.value;

      double value;
      switch (_selectedDataIndex) {
        case 0: // Total hours
          value = (weekData['totalHours'] as double);
          break;
        case 1: // Overtime hours
          value = (weekData['overtimeHours'] as double);
          break;
        case 2: // Attendance rate
          value = (weekData['attendanceRate'] as double) * 100;
          break;
        default:
          value = 0;
      }

      return FlSpot(index.toDouble(), value);
    }).toList();
  }

  double _getMaxY() {
    if (widget.weeklyData.isEmpty) return 100;

    double maxValue = 0;
    for (final weekData in widget.weeklyData) {
      double value;
      switch (_selectedDataIndex) {
        case 0: // Total hours
          value = (weekData['totalHours'] as double);
          break;
        case 1: // Overtime hours
          value = (weekData['overtimeHours'] as double);
          break;
        case 2: // Attendance rate
          value = (weekData['attendanceRate'] as double) * 100;
          break;
        default:
          value = 0;
      }
      if (value > maxValue) maxValue = value;
    }

    return maxValue * 1.2; // Add 20% padding
  }

  double _getHorizontalInterval() {
    final maxY = _getMaxY();
    if (maxY <= 50) return 10;
    if (maxY <= 100) return 20;
    if (maxY <= 200) return 50;
    return 100;
  }

  String _formatYAxisLabel(double value) {
    switch (_selectedDataIndex) {
      case 0: // Total hours
      case 1: // Overtime hours
        return '${value.toInt()}h';
      case 2: // Attendance rate
        return '${value.toInt()}%';
      default:
        return value.toInt().toString();
    }
  }

  String _formatTooltipValue(double value) {
    switch (_selectedDataIndex) {
      case 0: // Total hours
      case 1: // Overtime hours
        return '${value.toStringAsFixed(1)}h';
      case 2: // Attendance rate
        return '${value.toStringAsFixed(1)}%';
      default:
        return value.toStringAsFixed(1);
    }
  }
}