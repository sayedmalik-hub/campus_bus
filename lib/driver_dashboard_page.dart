import 'package:flutter/material.dart';

class DriverDashboardPage extends StatefulWidget {
  const DriverDashboardPage({super.key});
  @override
  State<DriverDashboardPage> createState() => _DriverDashboardPageState();
}
class _DriverDashboardPageState extends State<DriverDashboardPage> {
  bool tripStarted = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Driver dashboard')),
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 560),
      child: ListView(padding: const EdgeInsets.all(20), children: [
        Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: const Color(0xFF1859BA), borderRadius: BorderRadius.circular(20)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.directions_bus, size: 40, color: Colors.white),
          SizedBox(height: 16),
          Text('Bus 1', style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.bold)),
          Text('Demo driver • DRV001', style: TextStyle(color: Colors.white70)),
        ])),
        const SizedBox(height: 24),
        const Text('Trip controls', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(child: ListTile(leading: Icon(tripStarted ? Icons.play_circle : Icons.pause_circle_outline), title: Text(tripStarted ? 'Demo trip started' : 'No active demo trip'), subtitle: const Text('Local preview only'))),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: () => setState(() => tripStarted = !tripStarted), icon: Icon(tripStarted ? Icons.stop : Icons.play_arrow), label: Text(tripStarted ? 'End demo trip' : 'Start demo trip')),
        const SizedBox(height: 24),
        const Card(child: ListTile(leading: Icon(Icons.location_off_outlined), title: Text('GPS sharing unavailable'), subtitle: Text('Verified driver authentication and database access controls are required before sharing real locations.'))),
        const Card(child: ListTile(leading: Icon(Icons.route), title: Text('Route and schedule'), subtitle: Text('Awaiting verified route information'))),
      ]),
    ))),
  );
}
