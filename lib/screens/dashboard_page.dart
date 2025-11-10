import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../data/user_store.dart';

class DashboardPage extends StatefulWidget {
  final String username;
  const DashboardPage({super.key, required this.username});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool _isChatVisible = false;

  final List<Map<String, String>> _chatMessages = [];
  final TextEditingController _chatController = TextEditingController();

  Future<void> _sendChatMessage() async {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _chatMessages.add({'sender': 'user', 'text': text});
      _chatController.clear();
    });

    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:5000/chat'), // Replace with your backend URL
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'message': text}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _chatMessages.add({'sender': 'bot', 'text': data['reply']});
        });
      } else {
        setState(() {
          _chatMessages.add({'sender': 'bot', 'text': '⚠️ Server error, please try again later.'});
        });
      }
    } catch (e) {
      setState(() {
        _chatMessages.add({'sender': 'bot', 'text': '⚠️ Could not connect to server.'});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        title: const Text("Dashboard"),
        centerTitle: true,
        automaticallyImplyLeading: false,
        backgroundColor: const Color(0xFF161B22),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {},
            icon: const Icon(Icons.filter_list, color: Colors.white70),
            itemBuilder: (context) => [
              const PopupMenuItem(value: "All", child: Text("All Data")),
              const PopupMenuItem(value: "Week", child: Text("This Week")),
              const PopupMenuItem(value: "Month", child: Text("This Month")),
            ],
          ),
        ],
      ),
      body: Stack(
        children: [
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: UserStore.activityStream(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                    child: CircularProgressIndicator(color: Colors.green));
              }

              if (snapshot.hasError) {
                return const Center(
                  child: Text('Error loading data ⚠️',
                      style: TextStyle(color: Colors.redAccent)),
                );
              }

              final activities = snapshot.data ?? [];
              if (activities.isEmpty) return _buildEmptyState();

              final totalFootprint = _calculateTotalFootprint(activities);
              final categoryTotals = _calculateCategoryTotals(activities);

              return _buildDashboard(
                  context, totalFootprint, categoryTotals, activities);
            },
          ),

          // 💬 Floating Chat Card (popup)
          if (_isChatVisible)
            Align(
              alignment: Alignment.bottomRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 16, bottom: 80),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 300,
                  height: 380,
                  decoration: BoxDecoration(
                    color: const Color(0xFF161B22),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Header
                      Container(
                        decoration: const BoxDecoration(
                          color: Color(0xFF1E293B),
                          borderRadius:
                          BorderRadius.vertical(top: Radius.circular(16)),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Carbo Chatbot 🤖",
                                style: TextStyle(color: Colors.white)),
                          ],
                        ),
                      ),
                      // Messages
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.all(10),
                          itemCount: _chatMessages.length,
                          itemBuilder: (context, index) {
                            final msg = _chatMessages[index];
                            final isUser = msg['sender'] == 'user';
                            return Align(
                              alignment: isUser
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: Container(
                                margin:
                                const EdgeInsets.symmetric(vertical: 4.0),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isUser
                                      ? Colors.green.shade700
                                      : Colors.blueGrey.shade700,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  msg['text'] ?? '',
                                  style: const TextStyle(color: Colors.white70),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      // Input box
                      Container(
                        decoration: const BoxDecoration(
                          color: Color(0xFF1E293B),
                          borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(16)),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _chatController,
                                style: const TextStyle(color: Colors.white),
                                decoration: const InputDecoration(
                                  hintText: "Ask Carbo something...",
                                  hintStyle: TextStyle(color: Colors.white54),
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.send,
                                  color: Colors.greenAccent),
                              onPressed: _sendChatMessage,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      // 🟢 Floating Button to toggle chatbot
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() => _isChatVisible = !_isChatVisible);
        },
        backgroundColor: const Color(0xFF1E293B),
        elevation: 6,
        shape: const CircleBorder(),
        child: Icon(
          _isChatVisible ? Icons.close : Icons.chat,
          color: Colors.white,
          size: 26,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildDashboard(
      BuildContext context,
      double totalFootprint,
      Map<String, double> categoryTotals,
      List<Map<String, dynamic>> activities) {
    return RefreshIndicator(
      onRefresh: () async => setState(() {}),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Welcome back, ${widget.username}! 🌱",
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white),
            ),
            const SizedBox(height: 20),

            // 🌍 Total & Pie Chart side by side
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildTotalCard(totalFootprint, activities)),
                const SizedBox(width: 12),
                Expanded(child: _buildDataVisualization(categoryTotals)),
              ],
            ),

            const SizedBox(height: 25),

            // 🧩 Category-wise Breakdown section
            _buildCategoryBreakdown(categoryTotals),

            const SizedBox(height: 25),

            // 📈 Weekly / Monthly Trend
            _buildTrendGraph(),

            const SizedBox(height: 25),

            // 🌡 Carbon Intensity Progress
            _buildCarbonProgress(totalFootprint),

            const SizedBox(height: 25),

            // 🤖 Smart Insights
            _buildSmartInsights(totalFootprint),

            const SizedBox(height: 25),

            // ⚖️ Comparison
            _buildComparison(totalFootprint),

            const SizedBox(height: 25),

            // 🔔 Notifications & Tips
            _buildNotifications(),

            const SizedBox(height: 25),

            // 🕹 Future Work / Gamification
            _buildFutureWork(),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalCard(
      double totalFootprint, List<Map<String, dynamic>> activities) {
    return Card(
      color: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.eco, color: Colors.green, size: 60),
            const SizedBox(height: 10),
            const Text("Total Carbon Footprint",
                style: TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 6),
            Text(
              "${totalFootprint.toStringAsFixed(2)} kg CO₂",
              style: const TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 32),
            ),
            const SizedBox(height: 6),
            Text("${activities.length} activities tracked",
                style: const TextStyle(color: Colors.white54)),
          ],
        ),
      ),
    );
  }

  Widget _buildDataVisualization(Map<String, double> data) {
    final total = data.values.fold(0.0, (a, b) => a + b);
    return Card(
      color: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text("Total Carbon Footprint",
                style: TextStyle(color: Colors.white70, fontSize: 18)),
            const SizedBox(height: 12),
            SizedBox(
              height: 140,
              child: PieChart(
                PieChartData(
                  sections: data.entries.map((entry) {
                    final percent =
                    (entry.value / total * 100).toStringAsFixed(1);
                    return PieChartSectionData(
                      value: entry.value,
                      title: "${entry.key}\n$percent%",
                      color: Colors.primaries[data.keys
                          .toList()
                          .indexOf(entry.key) %
                          Colors.primaries.length],
                      radius: 70,
                      titleStyle:
                      const TextStyle(color: Colors.white, fontSize: 12),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _buildCategoryBreakdown(Map<String, double> categoryTotals) {
    return Card(
      color: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Category-wise Breakdown",
              style: TextStyle(color: Colors.white70, fontSize: 18),
            ),
            const SizedBox(height: 10),
            ...categoryTotals.entries.map((entry) {
              final percent = categoryTotals.values.fold(0.0, (a, b) => a + b) == 0
                  ? 0
                  : (entry.value /
                  categoryTotals.values.fold(0.0, (a, b) => a + b) *
                  100)
                  .toStringAsFixed(1);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        entry.key,
                        style: const TextStyle(color: Colors.white70),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: LinearProgressIndicator(
                        value: entry.value /
                            categoryTotals.values.fold(0.0, (a, b) => a + b),
                        color: Colors.green,
                        backgroundColor: Colors.white12,
                        minHeight: 8,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      "$percent%",
                      style: const TextStyle(color: Colors.white54),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildTrendGraph() {
    return Card(
      color: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Weekly Trend",
              style: TextStyle(color: Colors.white70, fontSize: 18),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 220,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 8,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.white10,
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        interval: 2,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const labels = [
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                            'Fri',
                            'Sat',
                            'Sun'
                          ];
                          if (value.toInt() >= 0 && value.toInt() < labels.length) {
                            return Text(
                              labels[value.toInt()],
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 12,
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        },
                        interval: 1,
                      ),
                    ),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 2),
                        FlSpot(1, 4),
                        FlSpot(2, 3.5),
                        FlSpot(3, 5),
                        FlSpot(4, 6.5),
                        FlSpot(5, 4),
                        FlSpot(6, 7),
                      ],
                      isCurved: true,
                      color: Colors.greenAccent,
                      barWidth: 3,
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            Colors.green.withOpacity(0.3),
                            Colors.transparent
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      dotData: FlDotData(show: true),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCarbonProgress(double footprint) {
    double progress = (footprint / 500).clamp(0.0, 1.0);

    // Determine the color dynamically based on the progress
    Color getProgressColor(double value) {
      if (value < 0.4) return Colors.greenAccent;
      if (value < 0.7) return Colors.orangeAccent;
      return Colors.redAccent;
    }

    return Card(
      color: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 6,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.eco, color: Colors.greenAccent, size: 24),
                SizedBox(width: 8),
                Text(
                  "Carbon Intensity",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Animated progress bar
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(seconds: 1),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 18,
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  Container(
                    height: 18,
                    width: MediaQuery.of(context).size.width * 0.7 * value,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        colors: [
                          Colors.greenAccent,
                          if (value > 0.4) Colors.orangeAccent,
                          if (value > 0.7) Colors.redAccent,
                        ],
                        stops: const [0.0, 0.6, 1.0],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: getProgressColor(value).withOpacity(0.4),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            // Info section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "${(progress * 100).toStringAsFixed(1)}% of 500 kg limit",
                  style: const TextStyle(color: Colors.white54, fontSize: 13),
                ),
                Text(
                  "${footprint.toStringAsFixed(1)} kg CO₂",
                  style: TextStyle(
                    color: getProgressColor(progress),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Optional suggestion text
            Text(
              progress < 0.4
                  ? "✅ Great! Your emissions are within a safe range."
                  : progress < 0.7
                  ? "⚠️ Moderate emissions — consider small changes."
                  : "🚨 High emissions! Try reducing travel or energy use.",
              style: const TextStyle(color: Colors.white60, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSmartInsights(double footprint) {
    return FutureBuilder(
      future: _fetchSmartInsight(footprint),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return _buildInsightCard("⚠️ Couldn't load AI insight. Try again!");
        } else {
          final insight = snapshot.data ?? "🌿 Great job!";
          return _buildInsightCard(insight);
        }
      },
    );
  }

  Widget _buildInsightCard(String insight) {
    return Card(
      color: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.lightbulb, color: Colors.green),
            const SizedBox(width: 12),
            Expanded(
              child: Text(insight,
                  style: const TextStyle(color: Colors.white70, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Future<String> _fetchSmartInsight(double footprint) async {
    final response = await http.post(
      Uri.parse("http://127.0.0.1:5000/smart_insight"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"footprint": footprint}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["insight"] ?? "No insight available.";
    } else {
      throw Exception("Failed to fetch insight");
    }
  }

  Widget _buildComparison(double footprint) {
    return FutureBuilder<String>(
      future: _fetchComparisonInsight(footprint),
      builder: (context, snapshot) {
        final communityAvg = 65.0;
        final ratio = (footprint / communityAvg).clamp(0.0, 2.0);

        return Card(
          color: const Color(0xFF161B22),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Community Comparison",
                    style: TextStyle(color: Colors.white70, fontSize: 16)),
                const SizedBox(height: 10),
                Text(
                  "You: ${footprint.toStringAsFixed(1)} kg CO₂\nCommunity Avg: ${communityAvg.toStringAsFixed(1)} kg CO₂",
                  style: const TextStyle(color: Colors.white54),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: ratio,
                    color: Colors.greenAccent,
                    backgroundColor: Colors.white12,
                    minHeight: 10,
                  ),
                ),
                const SizedBox(height: 12),
                if (snapshot.connectionState == ConnectionState.waiting)
                  const Text("⏳ Generating insight...",
                      style: TextStyle(color: Colors.white54))
                else if (snapshot.hasError)
                  const Text("⚠️ Couldn’t load AI insight.",
                      style: TextStyle(color: Colors.white54))
                else
                  Text(
                    snapshot.data ?? "🌱 Keep tracking your progress!",
                    style: const TextStyle(color: Colors.white70),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<String> _fetchComparisonInsight(double footprint) async {
    final response = await http.post(
      Uri.parse("http://127.0.0.1:5000/comparison_insight"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"footprint": footprint}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["insight"] ?? "No insight available.";
    } else {
      throw Exception("Failed to fetch insight");
    }
  }

  Widget _buildNotifications() {
    return FutureBuilder<String>(
      future: _fetchEcoTip(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return _buildNotificationCard("🌱 Stay eco-conscious every day!");
        } else {
          final tip = snapshot.data ?? "🌿 Keep doing your part for the planet!";
          return _buildNotificationCard(tip);
        }
      },
    );
  }

  Widget _buildNotificationCard(String tip) {
    return Card(
      color: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ListTile(
          leading: const Icon(Icons.notifications_active, color: Colors.green),
          title: const Text("Daily Eco Tip",
              style: TextStyle(color: Colors.white70, fontSize: 16)),
          subtitle: Text(tip,
              style: const TextStyle(color: Colors.white54, fontSize: 14)),
        ),
      ),
    );
  }

  Future<String> _fetchEcoTip() async {
    final response = await http.get(Uri.parse("http://127.0.0.1:5000/eco_tip"));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["tip"] ?? "No tip available.";
    } else {
      throw Exception("Failed to fetch eco tip");
    }
  }

  Widget _buildFutureWork() {
    return Card(
      color: const Color(0xFF161B22),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Future Work: Gamification 🎮",
                style: TextStyle(color: Colors.white70, fontSize: 18)),
            SizedBox(height: 10),
            Text("• Earn badges for eco achievements 🏅",
                style: TextStyle(color: Colors.white54)),
            Text("• Set carbon goals and track progress 📊",
                style: TextStyle(color: Colors.white54)),
            Text("• Share your eco-stats card 🌍",
                style: TextStyle(color: Colors.white54)),
          ],
        ),
      ),
    );
  }

  double _calculateTotalFootprint(List<Map<String, dynamic>> activities) {
    return activities.fold<double>(
        0.0, (sum, item) => sum + (item['carbon'] ?? 0).toDouble());
  }

  Map<String, double> _calculateCategoryTotals(
      List<Map<String, dynamic>> activities) {
    final Map<String, double> totals = {};
    for (var activity in activities) {
      final category = activity['category'] ?? 'Unknown';
      final carbon = (activity['carbon'] ?? 0).toDouble();
      totals[category] = (totals[category] ?? 0) + carbon;
    }
    return totals;
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.eco_outlined, size: 80, color: Colors.white24),
          SizedBox(height: 16),
          Text("No activities tracked yet",
              style: TextStyle(fontSize: 18, color: Colors.white54)),
          SizedBox(height: 8),
          Text("Start tracking to see your carbon footprint 🌿",
              style: TextStyle(color: Colors.white38)),
        ],
      ),
    );
  }
}