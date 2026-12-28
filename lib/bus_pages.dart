import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';


class BusSelectionPage extends StatelessWidget {
  const BusSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Your Bus"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          busButton(context, "Bus 1"),
          busButton(context, "Bus 2"),
          busButton(context, "Bus 3"),
          busButton(context, "Bus 4"),
        ],
      ),
    );
  }
Widget busButton(BuildContext context, String busName) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 15),
    child: SizedBox(
      width: double.infinity,
      height: 68,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BusTrackingPage(
                busName: busName,
              ),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.blue,
          elevation: 2,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: const Color.fromRGBO(33, 150, 243, 1),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.directions_bus_rounded,
              size: 28,
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Text(
                busName,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 17,
            ),
          ],
        ),
      ),
    ),
  );
}
}
 
class BusTrackingPage extends StatefulWidget {
  final String busName;

  const BusTrackingPage({
    super.key,
    required this.busName,
  });

  @override
  State<BusTrackingPage> createState() => _BusTrackingPageState();
}

class _BusTrackingPageState extends State<BusTrackingPage> {
  StreamSubscription<DatabaseEvent>? subscription;
  LatLng? position;
  bool loading = true;
  String? error;
  final mapController = MapController();

  @override
  void initState() {
    super.initState();
    connect();
  }

  void connect() {
    subscription?.cancel();
    final id = widget.busName.replaceAll(' ', '').toLowerCase();
    subscription = FirebaseDatabase.instance.ref('buses/$id').onValue.listen((event) {
      if (!mounted) return;
      final data = event.snapshot.value;
      LatLng? next;
      if (data is Map) {
        final lat = data['latitude'];
        final lng = data['longitude'];
        if (lat is num && lng is num && lat.isFinite && lng.isFinite &&
            lat.abs() <= 90 && lng.abs() <= 180) {
          next = LatLng(lat.toDouble(), lng.toDouble());
        }
      }
      setState(() {
        position = next;
        loading = false;
        error = null;
      });
    }, onError: (Object e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        position = null;
        error = 'Unable to connect to bus location.';
      });
    });
  }

  @override
  void dispose() {
    subscription?.cancel();
    mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF1859BA);
    final point = position;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(title: Text(widget.busName), centerTitle: false),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(color: blue, borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.directions_bus, color: Colors.white, size: 36),
                      const SizedBox(height: 12),
                      Text(widget.busName, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(loading ? 'Connecting...' : error ?? (point == null ? 'No location available' : 'Location received'), style: const TextStyle(color: Colors.white)),
                      const SizedBox(height: 16),
                      const Text('Arrival estimate', style: TextStyle(color: Colors.white70)),
                      const Text('Not available yet', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text('Bus location', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                if (point == null)
                  Container(
                    height: 220,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (loading) const CircularProgressIndicator() else const Icon(Icons.location_off_outlined, size: 40, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text(loading ? 'Waiting for location' : 'No bus position to display'),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    height: 320,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: FlutterMap(
                        mapController: mapController,
                        options: MapOptions(initialCenter: point, initialZoom: 15),
                        children: [
                          TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.campus_bus'),
                          MarkerLayer(markers: [
                            Marker(point: point, width: 48, height: 48, child: const CircleAvatar(backgroundColor: blue, child: Icon(Icons.directions_bus, color: Colors.white))),
                          ]),
                          RichAttributionWidget(attributions: [TextSourceAttribution('OpenStreetMap contributors')]),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                if (point != null)
                  OutlinedButton.icon(onPressed: () => mapController.move(point, 15), icon: const Icon(Icons.my_location), label: const Text('Center on bus')),
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() { loading = true; error = null; position = null; });
                    connect();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reconnect'),
                ),
                const SizedBox(height: 24),
                const Text('Route timeline', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                const Text('Sample layout only — not a verified bus route.', style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 12),
                Card(child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    for (var i = 0; i < 3; i++)
                      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Column(children: [
                          const Icon(Icons.radio_button_unchecked, color: blue),
                          if (i < 2) Container(width: 2, height: 46, color: const Color(0xFFCBD5E1)),
                        ]),
                        const SizedBox(width: 14),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(['Starting stop', 'Intermediate stop', 'Destination'][i], style: const TextStyle(fontWeight: FontWeight.bold)),
                          const Text('Time not configured'),
                        ])),
                      ]),
                  ]),
                )),
                const SizedBox(height: 12),
                const Text('Location may be from an earlier trip. Live status is not verified.', style: TextStyle(color: Colors.black54)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
