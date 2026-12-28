import 'package:flutter/material.dart';
import 'package:farmer/features/statistics/util/distribution_row.dart';
class DistributionCard extends StatelessWidget {
  final int planting;
  final int harvesting;
  final double plantingPercentage;
  final double harvestingPercentage;

  const DistributionCard({
    required this.planting,
    required this.harvesting,
    required this.plantingPercentage,
    required this.harvestingPercentage,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Row(
                children: [
                  Expanded(
                    flex: planting,
                    child: Container(
                      height: 13,
                      color: Colors.green,
                    ),
                  ),
                  Expanded(
                    flex: harvesting,
                    child: Container(
                      height: 13,
                      color: Colors.orange,
                    ),
                  ),
                  if (planting == 0 && harvesting == 0)
                    Expanded(
                      child: Container(
                        height: 13,
                        color: Colors.grey.shade300,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            DistributionRow(
              title: 'Planting',
              count: planting,
              percentage: plantingPercentage,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            DistributionRow(
              title: 'Harvesting',
              count: harvesting,
              percentage: harvestingPercentage,
              color: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }
}
