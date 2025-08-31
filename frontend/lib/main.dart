import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:math';
import 'package:shimmer/shimmer.dart';
import 'package:provider/provider.dart';

// ===== 1. THEME MANAGEMENT =====
class ThemeNotifier with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeNotifier(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeNotifier>(
      builder: (context, theme, child) {
        return MaterialApp(
          title: 'Sunshine App',
          debugShowCheckedModeBanner: false,
          themeMode: theme.themeMode,
          theme: ThemeData( // Light Theme
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF0F2F5),
            primarySwatch: Colors.blue,
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Colors.black87),
              titleLarge: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            iconTheme: const IconThemeData(color: Colors.black54),
          ),
          darkTheme: ThemeData( // Dark Theme
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF1C1C2E),
            textTheme: const TextTheme(
              bodyMedium: TextStyle(color: Colors.white),
              titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            iconTheme: const IconThemeData(color: Colors.white70),
          ),
          home: const SunshineDashboard(),
        );
      },
    );
  }
}

// ===== 2. DATA MODEL =====
class SunshineDataPoint {
  final String day;
  final double duration;
  final List<double> hourlyBreakdown;

  SunshineDataPoint({
    required this.day,
    required this.duration,
    required this.hourlyBreakdown,
  });
}

// ===== 3. MAIN DASHBOARD WIDGET =====
class SunshineDashboard extends StatefulWidget {
  const SunshineDashboard({super.key});
  @override
  State<SunshineDashboard> createState() => _SunshineDashboardState();
}

class _SunshineDashboardState extends State<SunshineDashboard> {
  bool _isLoading = true;
  bool _hasError = false;
  String _currentRange = '7days';
  List<SunshineDataPoint> _dailyData = [];
  String _dailyAverage = 'N/A';
  String _weeklyHigh = 'N/A';
  String _weeklyLow = 'N/A';
  String _comparison = 'N/A';

  @override
  void initState() {
    super.initState();
    _fetchSunshineData();
  }

  Future<void> _fetchSunshineData() async {
    if (!mounted) return;
    setState(() { _isLoading = true; _hasError = false; });
    await Future.delayed(const Duration(seconds: 1)); // Ensure shimmer is visible

    try {
      final url = Uri.parse('http://127.0.0.1:8000/sunshine-duration?time_range=$_currentRange');
      final response = await http.get(url).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final decodedData = jsonDecode(response.body);
        final List<dynamic> dailyDataList = decodedData['daily_data'];
        final List<SunshineDataPoint> loadedData = dailyDataList.map((data) {
          final List<dynamic> hourlyRaw = data['hourly_breakdown'];
          return SunshineDataPoint(
            day: data['day'],
            duration: (data['duration_hours'] as num).toDouble(),
            hourlyBreakdown: hourlyRaw.map((h) => (h as num).toDouble()).toList(),
          );
        }).toList();

        final double historicalAvg = (decodedData['historical_average'] as num).toDouble();
        final double totalDuration = loadedData.fold(0, (sum, item) => sum + item.duration);
        final double currentAverage = loadedData.isEmpty ? 0 : totalDuration / loadedData.length;
        final double maxDuration = loadedData.isEmpty ? 0 : loadedData.map((d) => d.duration).reduce(max);
        final double minDuration = loadedData.isEmpty ? 0 : loadedData.map((d) => d.duration).reduce(min);
        final double percentageDiff = historicalAvg == 0 ? 0 : ((currentAverage - historicalAvg) / historicalAvg) * 100;

        if (!mounted) return;
        setState(() {
          _dailyData = loadedData;
          _dailyAverage = '${currentAverage.toStringAsFixed(1)}h';
          _weeklyHigh = '${maxDuration.toStringAsFixed(1)}h';
          _weeklyLow = '${minDuration.toStringAsFixed(1)}h';
          _comparison = '${percentageDiff.toStringAsFixed(0)}%';
        });
      } else {
        if (!mounted) return;
        setState(() => _hasError = true);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _hasError = true);
      print(e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeNotifier = Provider.of<ThemeNotifier>(context);
    final isDarkMode = themeNotifier.themeMode == ThemeMode.dark;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _isLoading
              ? const DashboardShimmer()
              : _hasError
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Failed to load data.', style: TextStyle(fontSize: 18)),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: _fetchSunshineData,
                            child: const Text('Retry'),
                          )
                        ],
                      ),
                    )
                  : Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text('Sunshine Analysis', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 28)),
                            IconButton(
                              icon: Icon(isDarkMode ? Icons.wb_sunny_outlined : Icons.nights_stay_outlined),
                              onPressed: () => themeNotifier.toggleTheme(),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SegmentedButton<String>(
                           style: SegmentedButton.styleFrom(
                            backgroundColor: isDarkMode ? const Color(0xFF2C2C44) : Colors.white,
                            foregroundColor: isDarkMode ? Colors.white70 : Colors.black54,
                            selectedForegroundColor: isDarkMode ? Colors.white : Theme.of(context).primaryColor,
                            selectedBackgroundColor: isDarkMode ? Theme.of(context).primaryColor.withOpacity(0.3) : Theme.of(context).primaryColor.withOpacity(0.1),
                          ),
                          segments: const <ButtonSegment<String>>[
                            ButtonSegment<String>(value: '7days', label: Text('7 Days')),
                            ButtonSegment<String>(value: '30days', label: Text('30 Days')),
                          ],
                          selected: {_currentRange},
                          onSelectionChanged: (Set<String> newSelection) {
                            setState(() {
                              _currentRange = newSelection.first;
                              _fetchSunshineData();
                            });
                          },
                        ),
                        const SizedBox(height: 24),
                        SizedBox(height: 250, child: SunshineBarChart(data: _dailyData, key: ValueKey(_currentRange))),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                             StatCard(icon: Icons.wb_sunny_outlined, title: 'Daily Average', value: _dailyAverage),
                             StatCard(icon: Icons.arrow_upward_rounded, title: 'Period High', value: _weeklyHigh),
                             StatCard(icon: Icons.arrow_downward_rounded, title: 'Period Low', value: _weeklyLow),
                             StatCard(icon: Icons.history_toggle_off_rounded, title: 'vs Average', value: _comparison),
                          ],
                        ),
                      ],
                    ),
        ),
      ),
    );
  }
}

// ===== 4. UI COMPONENTS (Shimmer, Chart, Card) =====

class DashboardShimmer extends StatelessWidget {
  const DashboardShimmer({super.key});
  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeNotifier>(context).themeMode == ThemeMode.dark;
    final baseColor = isDarkMode ? const Color(0xFF2C2C44) : Colors.grey.shade300;
    final highlightColor = isDarkMode ? const Color(0xFF444466) : Colors.grey.shade100;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(width: 250, height: 28, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
              Container(width: 32, height: 32, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8))),
            ],
          ),
          const SizedBox(height: 16),
          Center(child: Container(width: 200, height: 40, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 24),
          Container(height: 250, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20))),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(4, (index) => Expanded(child: Container(height: 120, margin: const EdgeInsets.symmetric(horizontal: 4.0), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20))))),
          )
        ],
      ),
    );
  }
}

class SunshineBarChart extends StatelessWidget {
  final List<SunshineDataPoint> data;
  const SunshineBarChart({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeNotifier>(context).themeMode == ThemeMode.dark;
    final textColor = isDarkMode ? Colors.grey.shade400 : Colors.black54;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) => null,
          ),
          touchCallback: (event, response) {
            if (response == null || response.spot == null || event is! FlTapUpEvent) {
              return;
            }
            final index = response.spot!.touchedBarGroupIndex;
            _showHourlyDetail(context, data[index]);
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) => getBottomTitles(value, meta, data, textColor),
              reservedSize: 38,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: data.isEmpty ? 2 : (data.map((d) => d.duration).reduce(max) / 4).ceilToDouble(),
              getTitlesWidget: (val, meta) => getLeftTitles(val, meta, textColor),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        barGroups: data.asMap().entries.map((entry) {
          int index = entry.key;
          SunshineDataPoint point = entry.value;
          return makeGroupData(index, point.duration);
        }).toList(),
        maxY: data.isEmpty ? 10 : data.map((d) => d.duration).reduce(max).ceilToDouble() + 2,
      ),
      // CORRECT LOCATION FOR ANIMATION PROPERTIES
      swapAnimationDuration: const Duration(milliseconds: 750),
      swapAnimationCurve: Curves.easeInOut,
    );
  }

  void _showHourlyDetail(BuildContext context, SunshineDataPoint point) {
    final isDarkMode = Provider.of<ThemeNotifier>(context, listen: false).themeMode == ThemeMode.dark;
    final dialogBgColor = isDarkMode ? const Color(0xFF2C2C44) : Colors.white;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: dialogBgColor,
        title: Text('Hourly Detail - ${point.day}'),
        content: SizedBox(
          width: double.maxFinite,
          height: 200,
          child: HourlyDataChart(hourlyData: point.hourlyBreakdown),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  
  BarChartGroupData makeGroupData(int x, double y) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: Colors.yellow.shade700,
          width: 16,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }

  Widget getBottomTitles(double value, TitleMeta meta, List<SunshineDataPoint> data, Color textColor) {
    final style = TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12);
    String text = data.length > value.toInt() ? data[value.toInt()].day : '';
    return SideTitleWidget(axisSide: meta.axisSide, child: Text(text, style: style));
  }

  Widget getLeftTitles(double value, TitleMeta meta, Color textColor) {
    final style = TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12);
    String text;
    if (value == 0) {
      text = '0';
    } else if (value == meta.max) {
      text = '${meta.max.toInt()}h';
    } else if (value % meta.appliedInterval == 0) {
      text = value.toInt().toString();
    } else {
      return Container();
    }
    return SideTitleWidget(axisSide: meta.axisSide, space: 8, child: Text(text, style: style));
  }
}
class StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  const StatCard({super.key, required this.icon, required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeNotifier>(context).themeMode == ThemeMode.dark;
    final cardColor = isDarkMode ? const Color(0xFF2C2C44) : Colors.white;
    final iconColor = isDarkMode ? Colors.yellow.shade600 : Theme.of(context).primaryColor;
    
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4.0),
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isDarkMode ? null : [
            BoxShadow(color: Colors.grey.withOpacity(0.1), spreadRadius: 1, blurRadius: 5)
          ]
        ),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}

class HourlyDataChart extends StatelessWidget {
  final List<double> hourlyData;
  const HourlyDataChart({super.key, required this.hourlyData});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Provider.of<ThemeNotifier>(context).themeMode == ThemeMode.dark;
    final lineColor = isDarkMode ? Colors.yellow.shade600 : Theme.of(context).primaryColor;
    final textColor = isDarkMode ? Colors.grey.shade400 : Colors.black54;

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, getTitlesWidget: (val, meta) {
            if (val.toInt() % 4 == 0) return Text('${val.toInt()}h', style: TextStyle(color: textColor, fontSize: 10));
            return const Text('');
          } , reservedSize: 30, interval: 1)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: hourlyData.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList(),
            isCurved: true,
            color: lineColor,
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: true, color: lineColor.withOpacity(0.3)),
          )
        ],
      ),
    );
  }
}