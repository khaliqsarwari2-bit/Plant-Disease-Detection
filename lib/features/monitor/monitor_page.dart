import 'package:farmer/features/monitor/util/feature_tile.dart';
import 'package:farmer/features/monitor/util/metric_card.dart';
import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

class MonitorPage extends StatelessWidget {
  const MonitorPage({super.key});

  static const Color _green = AppConstants.brandGreen;
  static const Color _ink = AppConstants.ink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        children: [
          _buildHeader(),
          const SizedBox(height: 24),
          _buildDeviceStatus(),
          const SizedBox(height: 26),
          _buildSectionTitle(
            'Environmental Overview',
            'Live readings from your farm sensors',
          ),
          const SizedBox(height: 14),
          _buildMetrics(),
          const SizedBox(height: 26),
          _buildSectionTitle(
            'Monitoring Features',
            'Environmental conditions you can track',
          ),
          const SizedBox(height: 14),
          _buildFeatureList(),
          const SizedBox(height: 22),
          _buildInformationCard(theme),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Expanded(
              child: Text(
                'Farm Monitoring',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: _ink,
                ),
              ),
            ),
            CircleAvatar(
              radius: 23,
              backgroundColor: Color(0xFFE7F6EE),
              child: Icon(
                Icons.sensors_outlined,
                color: _green,
                size: 25,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Monitor your farm environment and sensor activity.',
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceStatus() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [
            Color(0xFF176B4A),
            Color(0xFF12B981),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.sensors_off_outlined,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: Color(0xFFFFD166),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Offline',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'No sensors connected',
            style: TextStyle(
              fontSize: 21,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Connect an IoT monitoring device to start receiving '
            'environmental data from your farm.',
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.25),
              ),
            ),
            child: const Center(
              child: Text(
                'Waiting for device connection',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: _ink,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildMetrics() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 12) / 2;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: width,
              child: const MetricCard(
                icon: Icons.water_drop_outlined,
                title: 'Soil moisture',
                value: '--',
                unit: '%',
                description: 'No data available',
                color: Color(0xFF3998D4),
              ),
            ),
            SizedBox(
              width: width,
              child: const MetricCard(
                icon: Icons.thermostat_outlined,
                title: 'Temperature',
                value: '--',
                unit: '°C',
                description: 'No data available',
                color: Color(0xFFE58B4A),
              ),
            ),
            SizedBox(
              width: width,
              child: const MetricCard(
                icon: Icons.air_outlined,
                title: 'Air humidity',
                value: '--',
                unit: '%',
                description: 'No data available',
                color: Color(0xFF8A78D6),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFeatureList() {
    return Column(
      children: const [
        FeatureTile(
          icon: Icons.water_drop_outlined,
          title: 'Soil moisture',
          subtitle: 'Track water levels in your soil.',
          color: Color(0xFF3998D4),
        ),
        SizedBox(height: 10),
        FeatureTile(
          icon: Icons.thermostat_outlined,
          title: 'Temperature',
          subtitle: 'Monitor surrounding temperature.',
          color: Color(0xFFE58B4A),
        ),
        SizedBox(height: 10),
        FeatureTile(
          icon: Icons.air_outlined,
          title: 'Air humidity',
          subtitle: 'Track moisture levels in the air.',
          color: Color(0xFF8A78D6),
        ),
      ],
    );
  }

  Widget _buildInformationCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6EF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.lightbulb_outline,
            color: _green,
            size: 25,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'About farm monitoring',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _ink,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Sensor readings will appear here after an IoT device '
                  'is connected and configured. No live measurements '
                  'are currently available.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    height: 1.6,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
