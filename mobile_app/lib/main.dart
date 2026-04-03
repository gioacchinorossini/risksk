import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// --- CONFIG ---
const String baseUrl = "http://10.0.2.2:3000/api"; // Default for Android Emulator

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MapViewerApp());
}

class MapViewerApp extends StatelessWidget {
  const MapViewerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Map Viewer',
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

// --- AuthService ---
class AuthService {
  static Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prefs = await SharedPreferences.getInstance();
        // Capture cookies or extract user data as needed
        // For simplicity, we assume user data is in the response body
        await prefs.setString('user', jsonEncode(data['user']));
        return data['user'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  static Future<bool> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );
      return response.statusCode == 201;
    } catch (e) {
      return false;
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('user');
    if (userStr != null) {
      return jsonDecode(userStr);
    }
    return null;
  }
}

// --- Screens ---

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  Future<void> _handleLogin() async {
    setState(() => _loading = true);
    final user = await AuthService.login(_emailController.text, _passwordController.text);
    setState(() => _loading = false);

    if (user != null && mounted) {
      Navigator.pop(context, user);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Login Failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 24),
            _loading 
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: _handleLogin,
                  style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                  child: const Text('Login'),
                ),
            TextButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const RegisterScreen())),
              child: const Text('Need an account? Register here'),
            ),
          ],
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _loading = false;

  Future<void> _handleRegister() async {
    setState(() => _loading = true);
    final success = await AuthService.register(_nameController.text, _emailController.text, _passwordController.text);
    setState(() => _loading = false);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Success! Please Login.')));
      Navigator.pop(context);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Registration Failed')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: _passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 24),
            _loading 
              ? const CircularProgressIndicator()
              : ElevatedButton(
                  onPressed: _handleRegister,
                  style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                  child: const Text('Sign Up'),
                ),
          ],
        ),
      ),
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
  Map<String, dynamic>? _user;

  @override
  void initState() {
    super.initState();
    _checkUser();
    _determinePosition();
  }

  Future<void> _checkUser() async {
    final user = await AuthService.getUser();
    setState(() => _user = user);
  }

  // --- Mock Data ---
  final List<MapMarker> _govFacilities = [
    MapMarker(id: 'bcgc', position: const LatLng(10.6622, 122.9754), name: 'Bacolod City Gov Center', type: 'Admin Hub', color: Colors.orange),
    MapMarker(id: 'malacanang', position: const LatLng(14.5936, 120.9934), name: 'Malacañang Palace', type: 'National Gov', color: Colors.orange),
  ];

  final List<MapMarker> _evacuationCenters = [
    MapMarker(id: 'panaad', position: const LatLng(10.6384, 122.9642), name: 'Panaad Stadium', type: 'Regional Shelter', color: const Color(0xFF10B981)),
    MapMarker(id: 'red-cross', position: const LatLng(14.5888, 121.0333), name: 'Red Cross HQ', type: 'Logistics Hub', color: const Color(0xFF10B981)),
  ];

  final List<HazardZone> _hazardZones = [
    HazardZone(id: 'taal', type: ZoneType.circle, center: const LatLng(14.0113, 120.9977), radius: 7000, color: Colors.red, title: 'Taal Risk'),
    HazardZone(id: 'flood', type: ZoneType.polygon, positions: [const LatLng(10.665, 122.938), const LatLng(10.675, 122.935), const LatLng(10.680, 122.945), const LatLng(10.670, 122.950)], color: Colors.cyan, title: 'Coastal Flood'),
  ];

  Future<void> _determinePosition() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.deniedForever) return;

    setState(() => _isLocating = true);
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
      drawer: SidebarDrawer(user: _user, onAuthChanged: _checkUser),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: const LatLng(12.8797, 121.7740),
              initialZoom: 6,
            ),
            children: [
              TileLayer(urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png', subdomains: const ['a', 'b', 'c', 'd']),
              CircleLayer(circles: _hazardZones.where((z) => z.type == ZoneType.circle).map((z) => CircleMarker(point: z.center!, radius: z.radius!, useRadiusInMeter: true, color: z.color.withOpacity(0.3), borderColor: z.color, borderStrokeWidth: 2)).toList()),
              PolygonLayer(polygons: _hazardZones.where((z) => z.type == ZoneType.polygon).map((z) => Polygon(points: z.positions!, color: z.color.withOpacity(0.2), borderColor: z.color, borderStrokeWidth: 2)).toList()),
              MarkerLayer(markers: [
                ..._govFacilities.map((m) => _buildMarker(m, LucideIcons.building2)),
                ..._evacuationCenters.map((m) => _buildMarker(m, LucideIcons.home)),
                if (_userLocation != null) Marker(point: _userLocation!, width: 24, height: 24, child: const UserLocationPulse()),
              ]),
            ],
          ),
          // Custom Header
          Positioned(
            top: 40, left: 16, right: 16,
            child: Row(
              children: [
                Builder(builder: (context) => IconButton.filled(onPressed: () => Scaffold.of(context).openDrawer(), icon: const Icon(LucideIcons.menu), style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF1E293B), elevation: 4))),
                const SizedBox(width: 12),
                Expanded(child: Container(height: 48, padding: const EdgeInsets.symmetric(horizontal: 16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2))]), child: const Row(children: [Icon(LucideIcons.search, size: 18, color: Color(0xFF64748B)), SizedBox(width: 8), Text('Search areas or facilities', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 13))]))),
              ],
            ),
          ),
          const Positioned(bottom: 100, right: 16, child: LegendCard()),
          Positioned(
            bottom: 32, left: 16, right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FloatingActionButton.extended(onPressed: _determinePosition, backgroundColor: _isLocating ? Colors.cyan : Colors.white, foregroundColor: _isLocating ? Colors.white : const Color(0xFF1E293B), label: Text(_isLocating ? 'Locating...' : 'Find Me'), icon: Icon(LucideIcons.locateFixed, size: 18, color: _isLocating ? Colors.white : Colors.cyan)),
                FloatingActionButton(onPressed: () {}, backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white, child: const Icon(LucideIcons.layers)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Marker _buildMarker(MapMarker m, IconData icon) => Marker(point: m.position, width: 32, height: 32, child: GestureDetector(onTap: () => _showPopup(m), child: Container(decoration: BoxDecoration(color: m.color, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white, width: 2)), child: Icon(icon, color: Colors.white, size: 16))));

  void _showPopup(MapMarker m) => showModalBottomSheet(context: context, backgroundColor: Colors.transparent, builder: (context) => Container(padding: const EdgeInsets.all(24), decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(32))), child: Column(mainAxisSize: MainAxisSize.min, children: [Row(children: [Container(width: 48, height: 48, decoration: BoxDecoration(color: m.color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(iconForMarker(m), color: m.color)), const SizedBox(width: 16), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(m.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)), Text(m.type, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13))]))]), const SizedBox(height: 24), ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: m.color, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 54), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))), child: const Text('Directions', style: TextStyle(fontWeight: FontWeight.bold)))])));

  IconData iconForMarker(MapMarker m) => m.color == Colors.orange ? LucideIcons.building2 : LucideIcons.home;
}

class UserLocationPulse extends StatelessWidget {
  const UserLocationPulse({super.key});
  @override
  Widget build(BuildContext context) => Container(width: 24, height: 24, decoration: BoxDecoration(color: Colors.cyan.withOpacity(0.3), shape: BoxShape.circle), child: Center(child: Container(width: 10, height: 10, decoration: BoxDecoration(color: Colors.cyan, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))));
}

class LegendCard extends StatelessWidget {
  const LegendCard({super.key});
  @override
  Widget build(BuildContext context) => Container(width: 180, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('MAP LEGEND', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Color(0xFF64748B))), const Divider(), _item(Colors.red, 'High Risk'), _item(const Color(0xFF10B981), 'Evacuation Shelter'), _item(Colors.orange, 'Gov. Facility')]));
  Widget _item(Color c, String l) => Row(children: [Container(width: 12, height: 12, decoration: BoxDecoration(color: c, shape: BoxShape.circle)), const SizedBox(width: 8), Text(l, style: const TextStyle(fontSize: 11))]);
}

class SidebarDrawer extends StatelessWidget {
  final Map<String, dynamic>? user;
  final VoidCallback onAuthChanged;
  const SidebarDrawer({super.key, this.user, required this.onAuthChanged});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF06B6D4), Color(0xFF2563EB)])),
            child: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(LucideIcons.map, color: Colors.white, size: 40), const SizedBox(height: 12), Text('Map Viewer', style: GoogleFonts.outfit(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold))])),
          ),
          if (user != null) ...[
            ListTile(leading: const Icon(LucideIcons.user), title: Text(user!['name'] ?? 'User'), subtitle: Text(user!['email'] ?? '')),
            const Divider(),
          ],
          _drawerItem(LucideIcons.layoutDashboard, 'Dashboard'),
          _drawerItem(LucideIcons.map, 'Map Filters', isSelected: true),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(20),
            child: ElevatedButton.icon(
              onPressed: () async {
                if (user == null) {
                  final result = await Navigator.push(context, MaterialPageRoute(builder: (c) => const LoginScreen()));
                  if (result != null) onAuthChanged();
                } else {
                  await AuthService.logout();
                  onAuthChanged();
                }
              },
              icon: Icon(user == null ? LucideIcons.logIn : LucideIcons.logOut),
              label: Text(user == null ? 'Sign In' : 'Sign Out'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String label, {bool isSelected = false}) => ListTile(leading: Icon(icon, color: isSelected ? Colors.cyan : Colors.slateGrey), title: Text(label, style: TextStyle(color: isSelected ? Colors.cyan : Colors.slateGrey, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)), isSelected: isSelected);
}

// --- Models ---
enum ZoneType { circle, polygon }
class HazardZone { final String id; final ZoneType type; final LatLng? center; final double? radius; final List<LatLng>? positions; final Color color; final String title; HazardZone({required this.id, required this.type, this.center, this.radius, this.positions, required this.color, required this.title}); }
class MapMarker { final String id; final LatLng position; final String name; final String type; final Color color; MapMarker({required this.id, required this.position, required this.name, required this.type, required this.color}); }
