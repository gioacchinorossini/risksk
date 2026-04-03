import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const GeoIntelligenceApp());
}

class GeoIntelligenceApp extends StatelessWidget {
  const GeoIntelligenceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GeoIntelligence',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF06B6D4),
          primary: const Color(0xFF06B6D4),
          surface: const Color(0xFFF8FAFC),
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.interTextTheme(),
      ),
      home: const MainMapScreen(),
    );
  }
}

class MainMapScreen extends StatefulWidget {
  const MainMapScreen({super.key});

  @override
  State<MainMapScreen> createState() => _MainMapScreenState();
}

class _MainMapScreenState extends State<MainMapScreen> {
  final MapController _mapController = MapController();
  LatLng? _userLocation;
  bool _isLocating = false;

  // --- Mock Data ---
  final List<MapMarker> _govFacilities = [
    MapMarker(id: 'bcgc', position: const LatLng(10.6622, 122.9754), name: 'Bacolod City Gov Center', type: 'Admin Hub', color: Colors.orange),
    MapMarker(id: 'prov-capitol', position: const LatLng(10.6784, 122.9515), name: 'Provincial Capitol', type: 'Provincial Seat', color: Colors.orange),
    MapMarker(id: 'malacanang', position: const LatLng(14.5936, 120.9934), name: 'Malacañang Palace', type: 'National Gov', color: Colors.orange),
  ];

  final List<MapMarker> _evacuationCenters = [
    MapMarker(id: 'bacolod-high', position: const LatLng(10.6622, 122.9515), name: 'Bacolod City Nat\'l HS', type: 'School Shelter', color: const Color(0xFF10B981)),
    MapMarker(id: 'panaad', position: const LatLng(10.6384, 122.9642), name: 'Panaad Stadium', type: 'Regional Shelter', color: const Color(0xFF10B981)),
    MapMarker(id: 'red-cross', position: const LatLng(14.5888, 121.0333), name: 'Red Cross HQ', type: 'Logistics Hub', color: const Color(0xFF10B981)),
  ];

  final List<MapMarker> _landmarks = [
    MapMarker(id: 'rizal', position: const LatLng(14.5826, 120.9787), name: 'Rizal Park', type: 'Manila City Park', color: Colors.blue),
    MapMarker(id: 'chocolate', position: const LatLng(9.9167, 124.1667), name: 'Chocolate Hills', type: 'Bohol Geology', color: Colors.blue),
    MapMarker(id: 'ruins', position: const LatLng(10.7088, 122.9818), name: 'The Ruins', type: 'Talisay Landmark', color: Colors.blue),
  ];

  final List<HazardZone> _hazardZones = [
    HazardZone(id: 'taal', type: ZoneType.circle, center: const LatLng(14.0113, 120.9977), radius: 7000, color: Colors.red, title: 'Taal Risk'),
    HazardZone(id: 'mayon', type: ZoneType.circle, center: const LatLng(13.2548, 123.6851), radius: 6000, color: Colors.orange, title: 'Mayon Alert'),
    HazardZone(
      id: 'flood',
      type: ZoneType.polygon,
      positions: [
        const LatLng(10.665, 122.938),
        const LatLng(10.675, 122.935),
        const LatLng(10.680, 122.945),
        const LatLng(10.670, 122.950),
      ],
      color: Colors.cyan,
      title: 'Coastal Flood',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    setState(() => _isLocating = true);

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => _isLocating = false);
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() => _isLocating = false);
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() => _isLocating = false);
      return;
    }

    final position = await Geolocator.getCurrentPosition();
    setState(() {
      _userLocation = LatLng(position.latitude, position.longitude);
      _isLocating = false;
    });

    _mapController.move(_userLocation!, 13);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const SidebarDrawer(),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(12.8797, 121.7740),
              initialZoom: 6,
              minZoom: 6,
              maxZoom: 18,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
              ),
              // Hazard Circles
              CircleLayer(
                circles: _hazardZones
                    .where((z) => z.type == ZoneType.circle)
                    .map<CircleMarker>((z) => CircleMarker(
                          point: z.center!,
                          radius: z.radius!,
                          useRadiusInMeter: true,
                          color: z.color.withOpacity(0.3),
                          borderColor: z.color,
                          borderStrokeWidth: 2,
                        ))
                    .toList(),
              ),
              // Hazard Polygons
              PolygonLayer(
                polygons: _hazardZones
                    .where((z) => z.type == ZoneType.polygon)
                    .map<Polygon>((z) => Polygon(
                          points: z.positions!,
                          color: z.color.withOpacity(0.2),
                          borderColor: z.color,
                          borderStrokeWidth: 2,
                        ))
                    .toList(),
              ),
              // Markers
              MarkerLayer(
                markers: [
                  ..._govFacilities.map((m) => _buildMarker(m, LucideIcons.building2)),
                  ..._evacuationCenters.map((m) => _buildMarker(m, LucideIcons.home)),
                  ..._landmarks.map((m) => _buildMarker(m, LucideIcons.mapPin)),
                  if (_userLocation != null)
                    Marker(
                      point: _userLocation!,
                      width: 24,
                      height: 24,
                      child: const UserLocationPulse(),
                    ),
                ],
              ),
            ],
          ),
          // Custom Header
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Row(
              children: [
                Builder(builder: (context) {
                  return IconButton.filled(
                    onPressed: () => Scaffold.of(context).openDrawer(),
                    icon: const Icon(LucideIcons.menu),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF1E293B),
                      elevation: 4,
                    ),
                  );
                }),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        const Icon(LucideIcons.search, size: 18, color: Color(0xFF64748B)),
                        const SizedBox(width: 8),
                        Text(
                          'Search hazard, area or facility',
                          style: GoogleFonts.inter(color: const Color(0xFF94A3B8), fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Legend
          const Positioned(
            bottom: 100,
            right: 16,
            child: LegendCard(),
          ),
          // Actions
          Positioned(
            bottom: 32,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FloatingActionButton.extended(
                  onPressed: _determinePosition,
                  backgroundColor: _isLocating ? Colors.cyan[600] : Colors.white,
                  foregroundColor: _isLocating ? Colors.white : const Color(0xFF1E293B),
                  label: Text(_isLocating ? 'Locating...' : 'Find Me'),
                  icon: Icon(
                    LucideIcons.locateFixed,
                    size: 18,
                    color: _isLocating ? Colors.white : Colors.cyan[500],
                  ),
                ),
                FloatingActionButton(
                  onPressed: () {},
                  backgroundColor: const Color(0xFF0F172A),
                  foregroundColor: Colors.white,
                  child: const Icon(LucideIcons.layers),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Marker _buildMarker(MapMarker m, IconData icon) {
    return Marker(
      point: m.position,
      width: 32,
      height: 32,
      child: GestureDetector(
        onTap: () => _showPopup(m),
        child: Container(
          decoration: BoxDecoration(
            color: m.color,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
      ),
    );
  }

  void _showPopup(MapMarker m) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: m.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    m.color == Colors.orange
                        ? LucideIcons.building2
                        : m.color == const Color(0xFF10B981)
                            ? LucideIcons.home
                            : LucideIcons.mapPin,
                    color: m.color,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        m.name,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        m.type,
                        style: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: m.color,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text('Get Directions', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}

class UserLocationPulse extends StatelessWidget {
  const UserLocationPulse({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: Colors.cyan.withOpacity(0.3),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: Colors.cyan[500],
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
        ),
      ),
    );
  }
}

class LegendCard extends StatelessWidget {
  const LegendCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'MAP INTELLIGENCE',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Color(0xFF64748B)),
          ),
          const Divider(height: 16),
          _legendItem(Colors.red, 'High Risk', isCircle: true),
          _legendItem(Colors.orange, 'Alert Area', isCircle: true),
          _legendItem(Colors.cyan, 'Flood Zone', isCircle: false),
          const SizedBox(height: 12),
          _legendItem(const Color(0xFF10B981), 'Evacuation', isMarker: true, icon: LucideIcons.home),
          _legendItem(Colors.orange, 'Gov. Facility', isMarker: true, icon: LucideIcons.building2),
          _legendItem(Colors.blue, 'Landmark', isMarker: true, icon: LucideIcons.mapPin),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String label, {bool isCircle = false, bool isMarker = false, IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          if (isMarker)
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
              child: Icon(icon, color: Colors.white, size: 10),
            )
          else
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color.withOpacity(0.5),
                shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
                border: Border.all(color: color, width: 1.5),
              ),
            ),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class SidebarDrawer extends StatelessWidget {
  const SidebarDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF06B6D4), Color(0xFF2563EB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(LucideIcons.globe, color: Colors.white, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    'GeoIntelligence',
                    style: GoogleFonts.outfit(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _statusCard('Active Hazards', '3', Colors.red),
          _statusCard('Safe Shelters', '4', const Color(0xFF10B981)),
          const Divider(indent: 20, endIndent: 20, height: 40),
          _drawerItem(LucideIcons.layoutDashboard, 'Dashboard'),
          _drawerItem(LucideIcons.activity, 'Risk Analytics'),
          _drawerItem(LucideIcons.map, 'Map Filters', isSelected: true),
          _drawerItem(LucideIcons.settings, 'Settings'),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'INTELLIGENCE NODE',
                    style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Baclod-PH Node 01',
                    style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(color: Colors.green, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 8),
                      const Text('Syncing Live Data...', style: TextStyle(color: Color(0xFF64748B), fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusCard(String title, String count, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.1)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
            Text(count, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20)),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, {bool isSelected = false}) {
    return ListTile(
      leading: Icon(icon, color: isSelected ? const Color(0xFF06B6D4) : const Color(0xFF475569)),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? const Color(0xFF06B6D4) : const Color(0xFF1E293B),
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      onTap: () {},
    );
  }
}

// --- Models ---

enum ZoneType { circle, polygon }

class HazardZone {
  final String id;
  final ZoneType type;
  final LatLng? center;
  final double? radius;
  final List<LatLng>? positions;
  final Color color;
  final String title;

  HazardZone({
    required this.id,
    required this.type,
    this.center,
    this.radius,
    this.positions,
    required this.color,
    required this.title,
  });
}

class MapMarker {
  final String id;
  final LatLng position;
  final String name;
  final String type;
  final Color color;

  MapMarker({
    required this.id,
    required this.position,
    required this.name,
    required this.type,
    required this.color,
  });
}
