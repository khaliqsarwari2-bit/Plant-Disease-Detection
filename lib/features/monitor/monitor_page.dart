import 'package:flutter/material.dart';
import '../../core/constants/app_constants.dart';

class MonitorPage extends StatelessWidget {
  const MonitorPage({super.key});
  @override
  Widget build(BuildContext context) => SafeArea(
          child: ListView(padding: const EdgeInsets.all(22), children: [
        const Text('Farm Monitoring',
            style: TextStyle(
                fontSize: 31,
                fontWeight: FontWeight.bold,
                color: AppConstants.ink)),
        const SizedBox(height: 22),
        Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: const Column(children: [
              Icon(Icons.sensors, size: 70, color: AppConstants.brandGreen),
              SizedBox(height: 12),
              Text('No sensors connected',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text(
                  'Connect an IoT device to monitor soil moisture, temperature, humidity, and other farm conditions.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54))
            ])),
        const SizedBox(height: 18),
        const _SensorTile(
            icon: Icons.water_drop_outlined,
            title: 'Soil moisture',
            value: '-- %'),
        const _SensorTile(
            icon: Icons.thermostat, title: 'Temperature', value: '-- °C'),
        const _SensorTile(
            icon: Icons.air, title: 'Air humidity', value: '-- %'),
      ]));
}

class _SensorTile extends StatelessWidget {
  final IconData icon;
  final String title, value;
  const _SensorTile(
      {required this.icon, required this.title, required this.value});
  @override
  Widget build(BuildContext context) => Card(
      child: ListTile(
          leading: Icon(icon, color: AppConstants.brandGreen, size: 30),
          title: Text(title),
          trailing: Text(value,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))));
}
