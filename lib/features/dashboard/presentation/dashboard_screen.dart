import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';

/// ---------------------------------------------------------------------------
/// Stats Model
/// ---------------------------------------------------------------------------
class StatsModel {
  final int totalStudents;
  final int totalTeachers;
  final int totalGroups;
  final int pendingPayments;

  const StatsModel({
    required this.totalStudents,
    required this.totalTeachers,
    required this.totalGroups,
    required this.pendingPayments,
  });

  factory StatsModel.fromJson(Map<String, dynamic> json) {
    return StatsModel(
      totalStudents: json['totalStudents'] as int,
      totalTeachers: json['totalTeachers'] as int,
      totalGroups: json['totalGroups'] as int,
      pendingPayments: json['pendingPayments'] as int,
    );
  }
}

/// ---------------------------------------------------------------------------
/// Stats Provider
/// ---------------------------------------------------------------------------
final statsProvider = FutureProvider<StatsModel>((ref) async {
  final dio = ref.read(dioProvider);

  final response = await dio.get('/stats/overview');

  /// Si ton backend retourne:
  /// {
  ///   success: true,
  ///   data: {...}
  /// }

  final data = response.data['data'] as Map<String, dynamic>;

  return StatsModel.fromJson(data);
});

/// ---------------------------------------------------------------------------
/// Dashboard Screen
/// ---------------------------------------------------------------------------
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
      ),

      body: statsAsync.when(
        /// -------------------------------------------------------------------
        /// Loading
        /// -------------------------------------------------------------------
        loading: () {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },

        /// -------------------------------------------------------------------
        /// Error
        /// -------------------------------------------------------------------
        error: (error, _) {
          return Center(
            child: Text(
              'Erreur : $error',
              style: const TextStyle(color: Colors.red),
            ),
          );
        },

        /// -------------------------------------------------------------------
        /// Success
        /// -------------------------------------------------------------------
        data: (stats) {
          final isWideScreen =
              MediaQuery.sizeOf(context).width > 600;

          return Padding(
            padding: const EdgeInsets.all(16),

            child: GridView.count(
              crossAxisCount: isWideScreen ? 4 : 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,

              children: [
                StatCard(
                  label: 'Étudiants',
                  value: stats.totalStudents,
                  icon: Icons.people,
                  color: Colors.blue,
                ),

                StatCard(
                  label: 'Enseignants',
                  value: stats.totalTeachers,
                  icon: Icons.person,
                  color: Colors.green,
                ),

                StatCard(
                  label: 'Groupes',
                  value: stats.totalGroups,
                  icon: Icons.group_work,
                  color: Colors.orange,
                ),

                StatCard(
                  label: 'Impayés',
                  value: stats.pendingPayments,
                  icon: Icons.warning_amber,
                  color: Colors.red,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// Stat Card
/// ---------------------------------------------------------------------------
class StatCard extends StatelessWidget {
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,

      child: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(
              icon,
              size: 32,
              color: color,
            ),

            const SizedBox(height: 12),

            Text(
              '$value',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}