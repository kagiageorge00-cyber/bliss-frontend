import 'package:flutter/material.dart';
import 'package:bliss_mobile/theme.dart';
import 'package:bliss_mobile/staff_portal/services/staff_api_service.dart';

class StaffPerformanceScreen extends StatefulWidget {
  const StaffPerformanceScreen({super.key});

  @override
  State<StaffPerformanceScreen> createState() => _StaffPerformanceScreenState();
}

class _StaffPerformanceScreenState extends State<StaffPerformanceScreen> {
  late Future<Map<String, dynamic>> _performanceFuture;

  @override
  void initState() {
    super.initState();
    _performanceFuture = StaffApiService.fetchPerformance();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Performance Insights')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _performanceFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final data = snapshot.data ?? {};
          final metrics = [
            {
              'label': 'Avg. response time',
              'value': data['averageResponseTime']?.toString() ?? 'N/A'
            },
            {
              'label': 'Resolution time',
              'value': data['averageResolutionTime']?.toString() ?? 'N/A'
            },
            {
              'label': 'Customer satisfaction',
              'value': data['customerSatisfaction']?.toString() ?? 'N/A'
            },
            {
              'label': 'Cases resolved',
              'value': data['casesResolved']?.toString() ?? 'N/A'
            },
            {
              'label': 'Daily performance',
              'value': '${data['dailyPerformance']?.toString() ?? 'N/A'}%'
            },
            {
              'label': 'Monthly performance',
              'value': '${data['monthlyPerformance']?.toString() ?? 'N/A'}%'
            },
          ];
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
            ),
            itemCount: metrics.length,
            itemBuilder: (context, index) {
              final metric = metrics[index];
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        metric['value']!,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: BrandColors.green,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(metric['label']!),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
