import 'package:farmer/features/statistics/util/compact_stat_card.dart';
import 'package:farmer/features/statistics/util/distribution_card.dart';
import 'package:farmer/features/statistics/util/empty_statistics.dart';
import 'package:farmer/features/statistics/util/overview_row.dart';
import 'package:farmer/features/statistics/util/stat_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../statistics/util/latest_activity_card.dart';
import '../activities/domain/activity_record.dart';
import '../activities/presentation/activity_cubit.dart';
import '../../core/constants/app_constants.dart';

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farm Statistics'),
        backgroundColor: const Color(0xFF12B981).withValues(alpha: 0.12),
      ),
      body: BlocBuilder<ActivityCubit, ActivityState>(
        builder: (context, state) {
          final plantingRecords = state.recordsOf(ActivityType.planting);
          final harvestingRecords = state.recordsOf(ActivityType.harvesting);

          final planting = plantingRecords.length;
          final harvesting = harvestingRecords.length;
          final total = planting + harvesting;

          final allRecords = [
            ...plantingRecords,
            ...harvestingRecords,
          ]..sort((a, b) => b.date.compareTo(a.date));

          final latestRecord = allRecords.isEmpty ? null : allRecords.first;

          final plantingPercentage = total == 0 ? 0.0 : planting / total;

          final harvestingPercentage = total == 0 ? 0.0 : harvesting / total;

          if (state.loading && total == 0) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              // ActivityCubit manages the activity data lifecycle.
              // Pull-to-refresh UI is provided without assuming
              // a repository method that may not exist.
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _header(context),
                const SizedBox(height: 22),
                StatCard(
                  title: 'Total activities',
                  value: total,
                  subtitle: 'All recorded farm activities',
                  icon: Icons.analytics_outlined,
                  color: AppConstants.brandGreen,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: CompactStatCard(
                        title: 'Planting',
                        value: planting,
                        icon: Icons.spa_outlined,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CompactStatCard(
                        title: 'Harvesting',
                        value: harvesting,
                        icon: Icons.agriculture_outlined,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 26),
                _sectionTitle(context, 'Activity distribution'),
                const SizedBox(height: 14),
                DistributionCard(
                  planting: planting,
                  harvesting: harvesting,
                  plantingPercentage: plantingPercentage,
                  harvestingPercentage: harvestingPercentage,
                ),
                const SizedBox(height: 26),
                _sectionTitle(context, 'Latest activity'),
                const SizedBox(height: 14),
                if (latestRecord == null)
                  const EmptyStatistics()
                else
                  LatestActivityCard(record: latestRecord),
                const SizedBox(height: 26),
                _sectionTitle(context, 'Statistics overview'),
                const SizedBox(height: 14),
                OverviewRow(
                  title: 'Planting records',
                  value: '$planting',
                  icon: Icons.grass_outlined,
                ),
                OverviewRow(
                  title: 'Harvesting records',
                  value: '$harvesting',
                  icon: Icons.inventory_2_outlined,
                ),
                OverviewRow(
                  title: 'Total records',
                  value: '$total',
                  icon: Icons.summarize_outlined,
                ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppConstants.brandGreen.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppConstants.brandGreen,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Statistics are calculated from the activity records currently available to your account.',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _header(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Farm overview',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppConstants.ink,
              ),
        ),
        const SizedBox(height: 7),
        Text(
          'Track your planting and harvesting activities.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey.shade600,
              ),
        ),
      ],
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppConstants.ink,
          ),
    );
  }
}
