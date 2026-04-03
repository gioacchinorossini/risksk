import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String baseUrl = "http://10.0.2.2:3000/api";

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
          surface: Colors.white,
        ),
        useMaterial3: true,
        textTheme: GoogleFonts.plusJakartaSansTextTheme(),
      ),
      home: const RootNavigation(),
    );
  }
}

class RootNavigation extends StatefulWidget {
  const RootNavigation({super.key});

  @override
  State<RootNavigation> createState() => _RootNavigationState();
}

class _RootNavigationState extends State<RootNavigation> {
  int _selectedIndex = 0;
  final List<Widget> _screens = [
    const MainMapScreen(),
    const ReportsScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, -5))],
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
          backgroundColor: Colors.white,
          indicatorColor: Colors.cyan.withOpacity(0.1),
          destinations: const [
            NavigationDestination(icon: Icon(LucideIcons.map), label: 'Map'),
            NavigationDestination(icon: Icon(LucideIcons.activity), label: 'Reports'),
            NavigationDestination(icon: Icon(LucideIcons.user), label: 'Profile'),
          ],
        ),
      ),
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
        await prefs.setString('user', jsonEncode(data['user']));
        return data['user'];
      }
      return null;
    } catch (e) { return null; }
  }

  static Future<bool> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      );
      return response.statusCode == 201;
    } catch (e) { return false; }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString('user');
    return userStr != null ? jsonDecode(userStr) : null;
  }
}

// --- Screens ---

class MainMapScreen extends StatefulWidget {
  const MainMapScreen({super.key});
  @override
  State<MainMapScreen> createState() => _MainMapScreenState();
}

class _MainMapScreenState extends State<MainMapScreen> {
  final MapController _mapController = MapController();
  LatLng? _userLocation;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    setState(() => _isLocating = true);
    final pos = await Geolocator.getCurrentPosition();
    setState(() {
      _userLocation = LatLng(pos.latitude, pos.longitude);
      _isLocating = false;
    });
    _mapController.move(_userLocation!, 13);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(initialCenter: const LatLng(12.8797, 121.7740), initialZoom: 6),
          children: [
            TileLayer(urlTemplate: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png', subdomains: const ['a', 'b', 'c', 'd']),
            MarkerLayer(markers: [
              if (_userLocation != null) Marker(point: _userLocation!, width: 40, height: 40, child: const UserLocationPulse()),
            ]),
          ],
        ),
        Positioned(
          top: 60, left: 16, right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 20, offset: const Offset(0, 10))],
            ),
            child: const Row(children: [Icon(LucideIcons.search, size: 20, color: Colors.slateGrey), SizedBox(width: 12), Text('Search resources...', style: TextStyle(color: Colors.slateGrey))]),
          ),
        ),
        Positioned(
          bottom: 24, left: 16,
          child: Column(
            children: [
              FloatingActionButton.small(
                onPressed: _determinePosition,
                backgroundColor: Colors.white,
                child: Icon(_isLocating ? LucideIcons.loader : LucideIcons.navigation, size: 18, color: Colors.cyan),
              ),
              const SizedBox(height: 12),
              FloatingActionButton.small(
                onPressed: () {},
                backgroundColor: const Color(0xFF0F172A),
                child: const Icon(LucideIcons.layers, size: 18, color: Colors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(title: const Text('Live Reports', style: TextStyle(fontWeight: FontWeight.bold)), backgroundColor: Colors.transparent),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: const [
          ReportCard(title: 'Mayon Activity', desc: 'Increased seismic activity detected within designated zone.', time: '2h ago', color: Colors.orange),
          ReportCard(title: 'Coastal Alert', desc: 'High tide alert for coastal roads in Talisay border.', time: '5h ago', color: Colors.blue),
          ReportCard(title: 'System Online', desc: 'Bacolod BAYS center sync complete.', time: '1d ago', color: Colors.green),
        ],
      ),
    );
  }
}

class ReportCard extends StatelessWidget {
  final String title, desc, time;
  final Color color;
  const ReportCard({super.key, required this.title, required this.desc, required this.time, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.bottom(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.slate.withOpacity(0.1))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(width: 4, height: 40, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)), Text(time, style: const TextStyle(color: Colors.slateGrey, fontSize: 12))]),
            const SizedBox(height: 4),
            Text(desc, style: const TextStyle(color: Colors.slateGrey, fontSize: 14)),
          ])),
        ],
      ),
    );
  }
}

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  @override
  void initState() { super.initState(); _load(); }
  _load() async { final u = await AuthService.getUser(); setState(() => _user = u); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Account', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 32),
              if (_user != null) ...[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)]),
                  child: Row(children: [
                    CircleAvatar(radius: 28, backgroundColor: Colors.cyan.withOpacity(0.1), child: const Icon(LucideIcons.user, color: Colors.cyan)),
                    const SizedBox(width: 16),
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(_user!['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)), Text(_user!['email'] ?? '', style: const TextStyle(color: Colors.slateGrey))]),
                  ]),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () async { await AuthService.logout(); _load(); },
                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F172A), foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                  child: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ] else ...[
                const Text('Sign in to stay synchronized with your active regions and reports.', style: TextStyle(color: Colors.slateGrey, fontSize: 16)),
                const Spacer(),
                ElevatedButton(
                  onPressed: () async { final r = await Navigator.push(context, MaterialPageRoute(builder: (c) => const LoginScreen())); if (r != null) _load(); },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
                  child: const Text('Sign In', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => const RegisterScreen())), style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text('Create Account', style: TextStyle(color: Colors.slateGrey, fontWeight: FontWeight.bold))),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override State<LoginScreen> createState() => _LoginScreenState();
}
class _LoginScreenState extends State<LoginScreen> {
  final _e = TextEditingController(), _p = TextEditingController();
  bool _l = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Welcome Back', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 32),
        TextField(controller: _e, decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
        const SizedBox(height: 16),
        TextField(controller: _p, obscureText: true, decoration: InputDecoration(labelText: 'Password', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
        const SizedBox(height: 32),
        _l ? const Center(child: CircularProgressIndicator()) : ElevatedButton(onPressed: () async { setState(()=>_l=true); final u = await AuthService.login(_e.text,_p.text); setState(()=>_l=false); if (u!=null) Navigator.pop(context, u); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text('Login', style: TextStyle(fontWeight: FontWeight.bold))),
      ])),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override State<RegisterScreen> createState() => _RegisterScreenState();
}
class _RegisterScreenState extends State<RegisterScreen> {
  final _n = TextEditingController(), _e = TextEditingController(), _p = TextEditingController();
  bool _l = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(padding: const EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Create Account', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 32),
        TextField(controller: _n, decoration: InputDecoration(labelText: 'Full Name', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
        const SizedBox(height: 16),
        TextField(controller: _e, decoration: InputDecoration(labelText: 'Email Address', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
        const SizedBox(height: 16),
        TextField(controller: _p, obscureText: true, decoration: InputDecoration(labelText: 'Password', border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)))),
        const SizedBox(height: 32),
        _l ? const Center(child: CircularProgressIndicator()) : ElevatedButton(onPressed: () async { setState(()=>_l=true); final s = await AuthService.register(_n.text,_e.text,_p.text); setState(()=>_l=false); if (s) Navigator.pop(context); }, style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))), child: const Text('Register', style: TextStyle(fontWeight: FontWeight.bold))),
      ])),
    );
  }
}

class UserLocationPulse extends StatelessWidget {
  const UserLocationPulse({super.key});
  @override Widget build(BuildContext context) => Stack(alignment: Alignment.center, children: [Container(width: 32, height: 32, decoration: BoxDecoration(color: Colors.cyan.withOpacity(0.2), shape: BoxShape.circle)), Container(width: 14, height: 14, decoration: BoxDecoration(color: Colors.cyan, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)))]);
}
