import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/firestore_service.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = FirestoreService();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Fitness Dashboard", style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 0,
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            tooltip: 'History',
            onPressed: () => Navigator.pushNamed(context, '/history'),
            icon: const Icon(Icons.history, color: Colors.white),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacementNamed(context, '/login');
            },
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/add'),
        backgroundColor: Colors.blueAccent,
        icon: const Icon(Icons.add, size: 26),
        label: const Text("Add Activity"),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: svc.getActivities(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snap.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset("assets/empty.png", height: 150), // <-- Add a small illustration
                  const SizedBox(height: 12),
                  const Text(
                    "No activity yet!",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  const Text("Click the + button to add your first activity."),
                ],
              ),
            );
          }

          // Date-based calculations
          final today = DateTime.now();
          final todayDocs = docs.where((d) {
            final date = (d.data()['date'] as Timestamp?)?.toDate();
            return date != null &&
                date.year == today.year &&
                date.month == today.month &&
                date.day == today.day;
          }).toList();

          final todaySteps = todayDocs.fold<int>(
            0,
                (sum, d) => sum + ((d.data()['steps'] as num?)?.toInt() ?? 0),
          );

          final todayCalories = todayDocs.fold<int>(
            0,
                (sum, d) => sum + ((d.data()['calories'] as num?)?.toInt() ?? 0),
          );

          final now = DateTime.now();
          final weekStart = now.subtract(Duration(days: now.weekday - 1));
          final weeklyDocs = docs.where((d) {
            final date = (d.data()['date'] as Timestamp?)?.toDate();
            return date != null && date.isAfter(weekStart);
          }).toList();

          final weeklySteps = weeklyDocs.fold<int>(
            0,
                (sum, d) => sum + ((d.data()['steps'] as num?)?.toInt() ?? 0),
          );

          final weeklyCalories = weeklyDocs.fold<int>(
            0,
                (sum, d) => sum + ((d.data()['calories'] as num?)?.toInt() ?? 0),
          );

          const dailyStepGoal = 8000;
          const dailyCalorieGoal = 2000;

          final List<FlSpot> stepSpots = [];
          final List<FlSpot> calorieSpots = [];

          for (int i = 0; i < 7; i++) {
            final date = weekStart.add(Duration(days: i));
            final dayDocs = weeklyDocs.where((d) {
              final dDate = (d.data()['date'] as Timestamp?)?.toDate();
              return dDate != null &&
                  dDate.year == date.year &&
                  dDate.month == date.month &&
                  dDate.day == date.day;
            }).toList();

            final daySteps = dayDocs.fold<int>(
              0,
                  (sum, d) => sum + ((d.data()['steps'] as num?)?.toInt() ?? 0),
            );
            final dayCalories = dayDocs.fold<int>(
              0,
                  (sum, d) => sum + ((d.data()['calories'] as num?)?.toInt() ?? 0),
            );

            stepSpots.add(FlSpot(i.toDouble(), daySteps.toDouble()));
            calorieSpots.add(FlSpot(i.toDouble(), dayCalories.toDouble()));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _animatedProgressCard("Today's Steps", todaySteps, dailyStepGoal, Colors.blue),
                const SizedBox(height: 12),
                _animatedProgressCard("Today's Calories", todayCalories, dailyCalorieGoal, Colors.orange),
                const SizedBox(height: 20),
                _weeklyChart(stepSpots, calorieSpots, weeklySteps, weeklyCalories),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _animatedProgressCard(String title, int value, int goal, Color color) {
    final progress = min(value / goal, 1.0);
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: progress,
              color: color,
              backgroundColor: color.withOpacity(0.2),
              minHeight: 10,
            ),
            const SizedBox(height: 10),
            Text('$value / $goal', style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _weeklyChart(List<FlSpot> stepSpots, List<FlSpot> calorieSpots, int weeklySteps, int weeklyCalories) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text("Weekly Progress", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
                          return Text(days[value.toInt()]);
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: stepSpots,
                      isCurved: true,
                      color: Colors.blue,
                      dotData: const FlDotData(show: false),
                      barWidth: 3,
                    ),
                    LineChartBarData(
                      spots: calorieSpots,
                      isCurved: true,
                      color: Colors.orange,
                      dotData: const FlDotData(show: false),
                      barWidth: 3,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text("Total Steps: $weeklySteps | Total Calories: $weeklyCalories",
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
