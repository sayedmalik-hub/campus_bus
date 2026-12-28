import 'package:flutter/material.dart';
import 'bus_pages.dart';
import 'driver.login.page.dart';

class ProfileSelectionPage extends StatelessWidget {
  const ProfileSelectionPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(24), children: [
        Container(padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: const Color(0xFF1859BA), borderRadius: BorderRadius.circular(24)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.directions_bus_rounded, color: Colors.white, size: 48),
          SizedBox(height: 24),
          Text('Campus Bus', style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('Your campus commute, simplified.', style: TextStyle(color: Colors.white70, fontSize: 16)),
        ])),
        const SizedBox(height: 28),
        const Text('Continue as', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(child: ListTile(contentPadding: const EdgeInsets.all(16), leading: const Icon(Icons.school_outlined), title: const Text('Student'), subtitle: const Text('Find and track your bus'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StudentLoginPage())))),
        Card(child: ListTile(contentPadding: const EdgeInsets.all(16), leading: const Icon(Icons.directions_bus), title: const Text('Driver'), subtitle: const Text('Manage your trip'), trailing: const Icon(Icons.chevron_right), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DriverLoginPage())))),
        const SizedBox(height: 16),
        const Text('Development preview • Demo accounts only', textAlign: TextAlign.center),
      ]),
    ))),
  );
}

class StudentLoginPage extends StatefulWidget {
  const StudentLoginPage({super.key});
  @override
  State<StudentLoginPage> createState() => _StudentLoginPageState();
}
class _StudentLoginPageState extends State<StudentLoginPage> {
  final id = TextEditingController();
  final password = TextEditingController();
  bool hidden = true;
  @override
  void dispose() { id.dispose(); password.dispose(); super.dispose(); }
  void login() {
    if (id.text.trim() == 'STU001' && password.text == '123456') {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const StudentHomePage()));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid demo credentials')));
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Student login')),
    body: SafeArea(child: Center(child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(24), children: [
        const Icon(Icons.school_outlined, size: 64, color: Color(0xFF1859BA)),
        const SizedBox(height: 20),
        const Text('Welcome, student', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        TextField(controller: id, decoration: const InputDecoration(labelText: 'Student ID', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person_outline))),
        const SizedBox(height: 16),
        TextField(controller: password, obscureText: hidden, onSubmitted: (_) => login(), decoration: InputDecoration(labelText: 'Password', border: const OutlineInputBorder(), suffixIcon: IconButton(onPressed: () => setState(() => hidden = !hidden), icon: Icon(hidden ? Icons.visibility_off : Icons.visibility)))),
        const SizedBox(height: 24),
        FilledButton(onPressed: login, child: const Padding(padding: EdgeInsets.all(12), child: Text('Sign in'))),
        const SizedBox(height: 16),
        const Text('Demo: STU001 / 123456', textAlign: TextAlign.center),
      ]),
    ))),
  );
}
class StudentHomePage extends StatelessWidget {
  const StudentHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF1859BA);
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(title: const Text('Campus Bus'), centerTitle: false),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text('Find your bus', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Choose a college bus to check its location.'),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: blue, borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 40),
                      const SizedBox(height: 16),
                      const Text('Where is my bus?', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text('View the latest available location on the map.', style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: blue),
                        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BusSelectionPage())),
                        icon: const Icon(Icons.search),
                        label: const Text('Find my bus'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                const Text('Available bus options', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                for (var i = 1; i <= 4; i++)
                  Card(
                    color: Colors.white,
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: const CircleAvatar(backgroundColor: Color(0xFFE3EDFF), foregroundColor: blue, child: Icon(Icons.directions_bus)),
                      title: Text('Bus $i', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: const Text('Check location'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BusTrackingPage(busName: 'Bus $i'))),
                    ),
                  ),
                const SizedBox(height: 12),
                const Text('Arrival estimates and route schedules are not available yet.', style: TextStyle(color: Colors.black54)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
