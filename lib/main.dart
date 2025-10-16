import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_map/flutter_map.dart';
// ignore: depend_on_referenced_packages
// import 'package:flutter_map_geojson/flutter_map_geojson.dart';
import 'package:healthapp/old.dart';
import 'dart:math' as math;
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
// import 'dart:typed_data';
// import 'package:http/http.dart' as http;

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      showPerformanceOverlay: false, // Ensure this is set to false
      debugShowCheckedModeBanner: false,
       // Optional, to remove the debug banner
      home: WelcomeScreen(),
    );
  }
}
bool showPerformanceOverlayOverride = false;

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.fromARGB(255, 176, 169, 169), // Light Cool Grey
              Color.fromARGB(255, 94, 94, 108), // Soft Blue Grey
            ],
          ),
        ),
        child: SingleChildScrollView( // Wrap content to make it scrollable
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 80), // Space from top
              // Animated Logos
              TweenAnimationBuilder(
                tween: Tween<double>(begin: 0.8, end: 1.0),
                duration: const Duration(seconds: 2),
                curve: Curves.easeInOut,
                builder: (context, value, child) {
                  return Transform.scale(
                    scale: value,
                    child: child,
                  );
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/nyuadlogo.png',
                      width: 150,
                      height: 150,
                    ),
                    const SizedBox(width: 20), // Spacing between logos
                    Image.asset(
                      'assets/lablogo.png',
                      width: 150,
                      height: 150,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              // Welcome text
              Container(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Welcome to the Health App!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.health_and_safety, color: Colors.white, size: 28),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            '"Your health is your wealth. Keep it monitored, keep it safe."',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.white.withOpacity(0.9),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),
              // Welcome button with shadow and rounded corners
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const HealthApp()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 8,
                ),
                child: const Text(
                  'GET STARTED',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 40),
              // Additional info or tagline at the bottom
              const Text(
                'Your personal health companion.',
                style: TextStyle(
                  fontSize: 16,
                  color: Color.fromARGB(211, 255, 255, 255),
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


class HealthApp extends StatefulWidget {
  const HealthApp({super.key});

  @override
  _HealthAppState createState() => _HealthAppState();
}

class _HealthAppState extends State<HealthApp> {
  List<Map<String, String>> healthData = [];
  final TextEditingController pidController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  Map<String, String>? foundRecord;
  String? userName;
  
  get initialTime => null;

  @override
  void initState() {
    super.initState();
    loadTextFile();
  }

Future<void> loadTextFile() async {
  final String loadedData = await rootBundle.loadString('assets/finaldata.txt');
  setState(() {
    healthData = parseData(loadedData);
  });
}

List<Map<String, String>> parseData(String data) {
  List<Map<String, String>> records = [];
  List<String> lines = data.split('\n');

  for (var line in lines) {
    if (line.isNotEmpty) {
      List<String> values = line.split('\t');
      records.add({
        'PID': values[0],
        'POP': values[1],                 // Ethnicity/Population
        'ETH': values[2],                 // Ethnicity group
        'DOB_BS': values[3],              // Date of Birth in BS
        'SEX': values[4],                 // Gender
        'EDU': values[5],   // Highest level of education
        'HouseholdSize': values[6],      // Household Size
        'HGT': values[7],
        'WGT': values[8],
        'BMI': values[9],
        'SYS': values[10],
        'DIA': values[11],
        'BPM': values[12],
        'LAT': values[13],
        'LOG': values[14],
        'ALT': values[15],
      });
    }
  }
  return records;
}

  int? calculateAgeNepaliCalendar(String dobYear) {
    if (dobYear == 'NA') {
      return null; // Return null if DOB is not available
    }

    int birthYear = int.parse(dobYear);
    const int currentYearBS = 2081; // Current Nepali calendar year
    int age = currentYearBS - birthYear;
    return age;
  }

  void searchData() {
    String enteredPID = pidController.text;
    String enteredName = nameController.text.isEmpty ? "Guest" : nameController.text;

    setState(() {
      foundRecord = healthData.firstWhere(
        (record) => record['PID'] == enteredPID,
        orElse: () => {},
      );
      userName = enteredName;
    });

    if (foundRecord == null || foundRecord!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No data found for this PID')),
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => HelloPage(name: userName!, healthMetrics: foundRecord!),
        ),
      );
    }
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    body: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 50), // Top spacing
            Center(
              child: Column(
                children: [
                  // Add logos
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/nyuadlogo.png',
                        width: 100,
                        height: 100,
                      ),
                      const SizedBox(width: 10), // Space between logos
                      Image.asset(
                        'assets/lablogo.png',
                        width: 100,
                        height: 100,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20), // Spacing before "Welcome Back"
                  const Text(
                    'Welcome Back',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Enter your credential to login',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
            ),
            const SizedBox(height: 40),
            // Username Input Field
            Text(
              'Full Name',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Color(0xFFF5F5F5),
                hintText: 'Enter your Full Name',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: Icon(Icons.person, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 20),
            // Password Input Field
            Text(
              'PID',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: pidController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Color(0xFFF5F5F5),
                hintText: 'Enter your PID',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                prefixIcon: Icon(Icons.lock, color: Colors.grey),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 20),
Center(
  child: TextButton(
    onPressed: () {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text(
              'Forgot PID ',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: const Text(
              'Please email the following details to nyuad.geneticheritagegroup@nyu.edu:\n\n'
              '- Full Name\n'
              '- Ethnicity\n'
              '- Date of Birth\n'
              '- Educational Level\n\n'
              'We will assist you in providing you a PID. Have patience and wait for our team to get back to you. ',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text(
                  'OK',
                  style: TextStyle(color: Colors.blue),
                ),
              ),
            ],
          );
        },
      );
    },
                child: Text(
                  'Forgot PID?',
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            // Login Button
            
Center(
  child: TextButton(
    onPressed: () {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Continue as Guest"),
            content: const Text("Select a guest profile:"),
            actions: [
              TextButton(
  onPressed: () => NavigateToGuestPage.go(context, "Male"),
  child: const Text("Male"),
),

TextButton(
  onPressed: () => NavigateToGuestPage.go(context, "Female"),
  child: const Text("Female"),
),]
          );
        },
      );
    },
    style: TextButton.styleFrom(
      foregroundColor: Colors.purple,
    ),
    child: const Text(
      'Continue as Guest',
      style: TextStyle(
        fontSize: 16,
        decoration: TextDecoration.underline,
      ),
    ),
  ),
),

            Center(
              child: ElevatedButton(
                onPressed: searchData,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.purple,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 80, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Login',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Sign-up Option
            
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Don’t have an account?',
                    style: TextStyle(fontSize: 14, color: Colors.black54),
                  ),
                    TextButton(
                      onPressed: () async {
                        const url = 'https://forms.gle/39xAAFNKBkcF77Lv5';
                        if (await canLaunchUrl(Uri.parse(url))) {
                          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                        } else {
                          // Optionally show an error message if the URL cannot be launched
                          throw 'Could not launch $url';
                        }
                      },
                      child: const Text(
                        'Sign Up',
                        style: TextStyle(fontSize: 14, color: Colors.purple),
                      ),
                    )
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}

class NavigateToGuestPage {
  static void go(BuildContext context, String userType) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GuestPage(userType: userType),
      ),
    );
  }
}

// Example Guest Page
class GuestPage extends StatelessWidget {
  final String userType;

  const GuestPage({Key? key, required this.userType}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Guest Page")),
      body: Center(
        child: Text("Welcome, $userType Guest!", style: TextStyle(fontSize: 20)),
      ),
    );
  }
}



class HelloPage extends StatelessWidget {
  final String name;
  final Map<String, String> healthMetrics;

  const HelloPage({super.key, required this.name, required this.healthMetrics});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [const Color.fromARGB(255, 112, 123, 133), const Color.fromARGB(255, 96, 103, 106)],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundImage: AssetImage(
                      healthMetrics['SEX'] == 'M'
                          ? 'assets/avatar.png'
                          : 'assets/avatar1.png',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Welcome to your dashboard',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.home,
              title: 'Home',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => HelloPage(
                    name: name,
                    healthMetrics: healthMetrics,
                  ),
                ),
              ),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.report,
              title: 'Reports',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OutputPage(
                    healthMetrics: healthMetrics,
                    name: name,
                  ),
                ),
              ),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.health_and_safety,
              title: 'Health Tips',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      HealthTipsPage(healthMetrics: healthMetrics),
                ),
              ),
            ),
            _buildDrawerItem(
              context,
              icon: Icons.map,
              title: 'Maps',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => NepalMapPage()),
              ),
            ),
           _buildDrawerItem(
              context,
              icon: Icons.contact_emergency,
              title: 'Contact US',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => HelloPage(name: name, healthMetrics: healthMetrics) ),
              ),
            ),
            const Divider(color: Colors.grey),
            _buildDrawerItem(
              context,
              icon: Icons.logout,
              title: 'Log Out',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => WelcomeScreen()),
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          _buildGradientBackground(),
          Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              _buildPersonalDetailsCard(),
              const SizedBox(height: 40),
              _buildNavigationCards(context),
            ],
          ),
        ],
      ),
    );
  }

  // Drawer Item Helper
  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color.fromARGB(255, 116, 135, 150)),
      title: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
      onTap: onTap,
    );
  }

  // Gradient Background
  Widget _buildGradientBackground() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFD3D3D3), Color(0xFFB0C4DE)],
        ),
      ),
    );
  }

  // Header with Progress Indicator
Widget _buildHeader(BuildContext context) {
  return Container(
    height: 200,
    decoration: const BoxDecoration(
      color: Color.fromARGB(255, 115, 128, 138),
      borderRadius: BorderRadius.only(
        bottomLeft: Radius.circular(50),
        bottomRight: Radius.circular(50),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 70),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(Icons.menu, color: Colors.white),
                onPressed: () {
                  Scaffold.of(context).openDrawer();
                },
              );
            },
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 16.0), // Add spacing
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hi, $name',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    overflow: TextOverflow.ellipsis, // Prevent overflow
                    maxLines: 1,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Your personalized health services',
                    style: TextStyle(fontSize: 13, color: Colors.white70),
                    overflow: TextOverflow.ellipsis, // Prevent overflow
                    maxLines: 1,
                  ),
                ],
              ),
            ),
          ),
          CircleAvatar(
            radius: 30,
            backgroundImage: AssetImage(
              healthMetrics['SEX'] == 'M'
                  ? 'assets/avatar.png'
                  : 'assets/avatar1.png',
            ),
          ),
        ],
      ),
    ),
  );
}

  // Personal Details Card
  Widget _buildPersonalDetailsCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 10),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: const [
                  Icon(Icons.person, color: Colors.blue),
                  SizedBox(width: 8),
                  Text(
                    'Personal Details',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text('Name: $name', style: const TextStyle(fontSize: 16)),
              Text(
                'DOB: ${healthMetrics['DOB_BS']}',
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                'Age: ${_calculateAgeNepaliCalendar(healthMetrics['DOB_BS']!)} years',
                style: const TextStyle(fontSize: 16),
              ),
              Text('Sex: ${healthMetrics['SEX']}', style: const TextStyle(fontSize: 16)),
              Text('Ethnicity: ${healthMetrics['POP']}', style: const TextStyle(fontSize: 16)),
              Text('Education Level: ${_getEducationLevel(healthMetrics['Highest_level_edu'])}',
                  style: const TextStyle(fontSize: 16)),
              Text('Household Size: ${healthMetrics['HouseholdSize']}',
                  style: const TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
      
    );
  }

  // Navigation Cards
  Widget _buildNavigationCards(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 20,
      runSpacing: 20,
      children: [
        _buildNavigationCard(
          context,
          title: "Report",
          icon: Icons.report,
          color: Colors.lightBlueAccent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OutputPage(healthMetrics: healthMetrics, name: name),
            ),
          ),
        ),
        _buildNavigationCard(
          context,
          title: "Health Tips",
          icon: Icons.health_and_safety,
          color: Colors.greenAccent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => HealthTipsPage(healthMetrics: healthMetrics),
            ),
          ),
        ),
        _buildNavigationCard(
          context,
          title: "Map",
          icon: Icons.map,
          color: Colors.orangeAccent,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => NepalMapPage()),
          ),
        ),
        _buildNavigationCard(
      context,
      title: 'Contact Us',
      icon: Icons.contact_emergency,
      color: Color.fromARGB(255, 176, 5, 8),
      onTap: () {
        _showContactDialog(context);
      },
    ),
      ],
    );
  }

void _showContactDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: const Text(
          'Contact Us',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Text(
              'For any inquiries, you can reach us at:',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text(
              'Email:\ninfo@geneticheritage.org',
              style: TextStyle(fontSize: 16, ),
            ),
            SizedBox(height: 10),
            Text(
              'Phone: +971-1234-56789',
              style: TextStyle(fontSize: 16,),
            ),
            SizedBox(height: 10),
            Text(
              'Location:\nNYUAD, Building C1, Room 026',
              style: TextStyle(fontSize: 16,),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Close the dialog
            },
            child: const Text('OK', style: TextStyle(color: Colors.blue)),
          ),
        ],
      );
    },
  );
}

  // Single Navigation Card
Widget _buildNavigationCard(
  BuildContext context, {
  required String title,
  required IconData icon,
  required Color color,
  required VoidCallback onTap,
}) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      width: 80, // Adjusted for better spacing
      height: 80,
      margin: const EdgeInsets.symmetric(horizontal: 8.0), // Add spacing between cards
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
            spreadRadius: 1,
            offset: const Offset(2, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 30, color: Colors.white),
          const SizedBox(height: 5),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12, // Reduced font size to prevent overflow
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );
}

// Helpers
double calculateHealthScore(Map<String, String> healthMetrics) {
  double bmi = double.tryParse(healthMetrics['BMI'] ?? '0') ?? 0;
  double bpm = double.tryParse(healthMetrics['BPM'] ?? '0') ?? 0;
  double sys = double.tryParse(healthMetrics['SYS'] ?? '0') ?? 0;
  double dia = double.tryParse(healthMetrics['DIA'] ?? '0') ?? 0;

  // Example scoring logic (you can adjust based on actual requirements):
  double bmiScore = (bmi >= 18.5 && bmi <= 24.9) ? 25 : 10; // 25 points for normal BMI
  double bpmScore = (bpm >= 60 && bpm <= 100) ? 25 : 10; // 25 points for normal BPM
  double bpScore = ((sys >= 90 && sys <= 120) && (dia >= 60 && dia <= 80)) ? 50 : 20; // 50 points for normal BP

  return (bmiScore + bpmScore + bpScore) / 100; // Returns a percentage between 0 and 1
}


  int? _calculateAgeNepaliCalendar(String dobYear) {
    if (dobYear == 'NA') return null;
    int birthYear = int.parse(dobYear);
    const int currentYearBS = 2081;
    return currentYearBS - birthYear;
  }

  String _getEducationLevel(String? eduLevel) {
    int level = int.tryParse(eduLevel ?? '0') ?? 0;
    if (level == 0) return 'No Education';
    if (level <= 5) return 'Preprimary Education';
    if (level <= 10) return 'Primary Education';
    if (level <= 12) return 'High School Education';
    return 'University';
  }
}

class NepalMapPage extends StatefulWidget {
  @override
  _NepalMapPageState createState() => _NepalMapPageState();
}

class _NepalMapPageState extends State<NepalMapPage> {
  List<Polygon> polygons = [];
  List<Marker> markers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadGeoJson();
    _loadCoordinates();
  }

  Future<void> _loadGeoJson() async {
    try {
      final String geoJsonData = await rootBundle.loadString('assets/nepal1.geojson');
      final Map<String, dynamic> json = jsonDecode(geoJsonData);

      List<Polygon> tempPolygons = [];
      for (var feature in json['features']) {
        final geometry = feature['geometry'];
        if (geometry['type'] == 'MultiPolygon') {
          for (var polygon in geometry['coordinates']) {
            List<LatLng> points = polygon[0]
                .map<LatLng>((coord) => LatLng(coord[1], coord[0]))
                .toList();
            tempPolygons.add(Polygon(
              points: points,
              color: Colors.blue.withOpacity(0.4),
              borderColor: Colors.black,
              borderStrokeWidth: 1.0,
            ));
          }
        }
      }

      setState(() {
        polygons = tempPolygons;
      });
    } catch (e) {
      print("Error loading GeoJSON: $e");
    }
  }

  Future<void> _loadCoordinates() async {
    try {
      final String fileData = await rootBundle.loadString('assets/finaldata.txt');
      final List<String> lines = fileData.split('\n');

      List<Marker> tempMarkers = [];

      for (var line in lines.skip(1)) {
        if (line.isNotEmpty) {
          final List<String> values = line.split('\t');
          if (values.length > 14) {
            final double? lat = double.tryParse(values[13]); // LAT column
            final double? lon = double.tryParse(values[14]); // LON column

            if (lat != null && lon != null) {
              tempMarkers.add(
                Marker(
                  point: LatLng(lat, lon),
                  width: 40.0,
                  height: 40.0,
                  builder: (ctx) => const Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 20,
                  ),
                ),
              );
            }
          }
        }
      }

      setState(() {
        markers = tempMarkers;
        isLoading = false;
      });
    } catch (e) {
      print("Error loading coordinates: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Distribution of Data in Nepal"),
        backgroundColor: const Color.fromARGB(255, 69, 137, 181),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
              options: MapOptions(
                center: LatLng(28.0, 84.2),
                zoom:7.5,
              ),
              children: [
                TileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  // attributionBuilder: (_) => const Text(
                  //   "© OpenStreetMap contributors",
                  //   style: TextStyle(fontSize: 10),
                  // ),
                ),
                PolygonLayer(polygons: polygons),
                MarkerLayer(markers: markers),
              ],
            ),
    );
  }
}



class HealthTipsPage extends StatelessWidget {
  final Map<String, dynamic> healthMetrics;

  const HealthTipsPage({Key? key, required this.healthMetrics}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Health Tips", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF4589B5),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildHealthTip(
              icon: Icons.monitor_weight,
              title: "BMI (Body Mass Index)",
              value: healthMetrics['BMI'],
              advice: _getBmiAdvice(healthMetrics['BMI']),
              link: "https://www.who.int/data/gho/data/themes/topics/topic-details/GHO/body-mass-index",
            ),
            _buildHealthTip(
              icon: Icons.favorite,
              title: "Heart Rate (BPM)",
              value: healthMetrics['BPM'],
              advice: _getHeartRateAdvice(healthMetrics['BPM']),
              link: "https://www.heart.org/en/healthy-living/fitness/fitness-basics/target-heart-rates",
            ),
            _buildHealthTip(
              icon: Icons.bloodtype,
              title: "Systolic Blood Pressure",
              value: healthMetrics['SYS'],
              advice: _getBloodPressureAdvice(healthMetrics['SYS'], "Systolic"),
              link: "https://www.heart.org/en/health-topics/high-blood-pressure",
            ),
            _buildHealthTip(
              icon: Icons.water_drop,
              title: "Hydration Level",
              value: "${_calculateWaterIntake(healthMetrics['WGT']).toStringAsFixed(2)} liters/day",
              advice: "Drink at least ${_calculateWaterIntake(healthMetrics['WGT']).toStringAsFixed(2)} liters of water daily.",
              link: "https://www.nutrition.org.uk/nutritional-information/hydration/",
            ),

            _buildHealthTip(
              icon: Icons.run_circle,
              title: "Daily Exercise",
              value: "30-60 min",
              advice: "Aim for 30-60 minutes of moderate exercise daily.",
              link: "https://www.who.int/news-room/fact-sheets/detail/physical-activity",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHealthTip({
    required IconData icon,
    required String title,
    required dynamic value,
    required String advice,
    required String link,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue, size: 28),
                const SizedBox(width: 10),
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            Text("Your Value: $value", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(advice, style: const TextStyle(fontSize: 14, color: Color.fromARGB(255, 12, 12, 12))),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () => _launchURL(link),
                  style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 223, 225, 227)),
                  child: const Text("Learn More"),
                ),
                const SizedBox(width: 10),
                IconButton(
                  icon: const Icon(Icons.share, color: Colors.blue),
                  onPressed: () {
                    // Add share functionality
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _launchURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  String _getBmiAdvice(dynamic bmiValue) {
    double bmi = _parseDouble(bmiValue);
    if (bmi < 18.5) {
      return "Your BMI is below normal. Eat more protein-rich and healthy-fat foods.";
    } else if (bmi < 24.9) {
      return "Your BMI is normal. Maintain a healthy lifestyle.";
    } else if (bmi < 29.9) {
      return "Overweight: Reduce calorie intake and increase exercise.";
    } else {
      return "Obese: Consider professional guidance for weight management.";
    }
  }

  String _getHeartRateAdvice(dynamic bpmValue) {
    double bpm = _parseDouble(bpmValue);
    if (bpm < 60) {
      return "Low heart rate. Consult a doctor if you feel fatigued.";
    } else if (bpm <= 100) {
      return "Normal heart rate. Stay active and maintain good health.";
    } else {
      return "High heart rate. Reduce stress and stay hydrated.";
    }
  }

  String _getBloodPressureAdvice(dynamic value, String type) {
    double pressure = _parseDouble(value);
    if (type == "Systolic") {
      if (pressure < 90) {
        return "Low systolic pressure. Stay hydrated and eat salt-rich foods.";
      } else if (pressure <= 120) {
        return "Normal systolic pressure. Keep a healthy lifestyle.";
      } else {
        return "High systolic pressure. Reduce salt intake and exercise regularly.";
      }
    } else {
      if (pressure < 60) {
        return "Low diastolic pressure. Monitor for dizziness and increase hydration.";
      } else if (pressure <= 80) {
        return "Normal diastolic pressure. Maintain balanced habits.";
      } else {
        return "High diastolic pressure. Manage stress and reduce sodium intake.";
      }
    }
  }

  double _calculateWaterIntake(dynamic weight) {
    double weightKg = _parseDouble(weight);
    return weightKg > 0 ? (weightKg * 0.035) : 2.0; // Approx 35ml per kg of body weight
  }

  double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }
}

class OutputPage extends StatelessWidget {
  final Map<String, dynamic> healthMetrics;
  final String name; // Add name as a field

  OutputPage({required this.healthMetrics, required this.name});

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Health Report'),
      backgroundColor: Color.fromARGB(255, 69, 137, 181),
    ),
    body: SingleChildScrollView(
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildUserInfo(),

          const SizedBox(height: 20),

          _buildHealthMetricCard(
            context: context,
            title: "Height",
            userValue: _parseDouble(healthMetrics["HGT"]),
            nepalAverage: healthMetrics["SEX"] == "M" ? 161.48 : 151.28,
            globalAverage: 165.0,
            unit: "cm",
            metric: "HGT", // Pass the metric for height
          ),

          _buildHealthMetricCard(
            context: context,
            title: "Weight",
            userValue: _parseDouble(healthMetrics["WGT"]),
            nepalAverage: healthMetrics["SEX"] == "M" ? 56.68 : 49.05,
            globalAverage: 62.0,
            unit: "kg",
            metric: "WGT", // Pass the metric for weight
          ),

          _buildHealthMetricCard(
            context: context,
            title: "BMI",
            userValue: _parseDouble(healthMetrics["BMI"]),
            nepalAverage: healthMetrics["SEX"] == "M" ? 21.88 : 21.42,
            globalAverage: 24.0,
            unit: "",
            metric: "BMI", // Pass the metric for BMI
          ),

          _buildHealthMetricCard(
            context: context,
            title: "Heart Rate (BPM)",
            userValue: _parseDouble(healthMetrics["BPM"]),
            nepalAverage: healthMetrics["SEX"] == "M" ? 77.45 : 78.29,
            globalAverage: 89.2,
            unit: "BPM",
            metric: "BPM", // Pass the metric for heart rate
          ),

          _buildHealthMetricCard(
            context: context,
            title: "Systolic Pressure (SYS)",
            userValue: _parseDouble(healthMetrics["SYS"]),
            nepalAverage: healthMetrics["SEX"] == "M" ? 130.20 : 117.60,
            globalAverage: 120.82,
            unit: "mm Hg",
            metric: "SYS", // Pass the metric for systolic pressure
          ),

          _buildHealthMetricCard(
            context: context,
            title: "Diastolic Pressure (DIA)",
            userValue: _parseDouble(healthMetrics["DIA"]),
            nepalAverage: healthMetrics["SEX"] == "M" ? 85.62 : 80.55,
            globalAverage: 80.14,
            unit: "mm Hg",
            metric: "DIA", // Pass the metric for diastolic pressure
          ),

          Padding(
            padding: const EdgeInsets.only(top: 20.0),
            child: Text(
              'Info: Average data of Nepal is based on our report of 346 Nepalese and global average is based on google.',
              style: TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),
        ],
      ),
    ),
  ),
  );
}

  Widget _buildUserInfo() {
    return Card(
      color: Color.fromARGB(255, 157, 150, 153),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: AssetImage(healthMetrics['SEX'] == 'M' ? 'assets/avatar.png' : 'assets/avatar1.png',),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Health Report of "$name"',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 0, 0, 0),
                    ),
                  ),
                  Text(
                    'PID: ${healthMetrics["PID"] ?? "Unknown"}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  Text(
                    'Age: ${calculateAgeNepaliCalendar(healthMetrics['DOB_BS']!) != null ? '${calculateAgeNepaliCalendar(healthMetrics['DOB_BS']!)} years' : 'NA'}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  Text(
                    'Sex: ${healthMetrics["SEX"] ?? "Unknown"}',
                    style: const TextStyle(fontSize: 13),
                  ),
                  Text(
                    'Ethnicity: ${healthMetrics["POP"] ?? "Unknown"}',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }


  double _parseDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is String) return double.tryParse(value) ?? 0.0;
  return 0.0;
}

Widget _buildHealthMetricCard({
  required BuildContext context,
  required String title,
  required double userValue,
  required double nepalAverage,
  required double globalAverage,
  required String unit,
  required String metric,
}) {
// Default to Male if unknown

  return Card(
    margin: EdgeInsets.symmetric(vertical: 10),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.blueGrey,
            ),
          )
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetricColumn("Nepal Avg", "$nepalAverage $unit ", Colors.black),
              _buildMetricColumn("Your Value", "$userValue $unit ", Colors.black),
              _buildMetricColumn("Global Avg", "$globalAverage $unit ", Colors.black),
            ],
          ),
          const SizedBox(height: 8),
          // Add range indicator with regions
          _buildRangeIndicatorWithRegions(
            userValue: userValue,
            gender: healthMetrics["SEX"] ?? "M",
            metric: metric,
          ),

          Align(
            alignment: Alignment.bottomRight,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EthnicityMetricChart(
                      pid: healthMetrics["PID"] ?? "Unknown",
                      metric: metric,
                      healthMetrics: healthMetrics
                    ),
                  ),
                );
              },
              child: const Text('Learn More'),
            ),
          ),
        ],
      ),
    ),
  );
}
Widget _buildRangeIndicatorWithRegions({
  required double userValue,
  required String gender,
  required String metric,
}) {
  // Define metric-specific ranges
  final middle10Ranges = {
    "HGT": gender == "M"
        ? [160.185, 162.4]
        : [150.6, 152.3],
    "WGT": gender == "M"
        ? [52.9, 56.21]
        : [48.2, 49.5],
    "BMI": gender == "M"
        ? [20.76201355, 21.4447168365]
        : [20.9149367975, 21.819091659],
    "SYS": gender == "M"
        ? [125.76, 128.24]
        : [112.64, 115.9],
    "DIA": gender == "M"
        ? [83, 86.5]
        : [78.2, 80.6],
    "BPM": gender == "M"
        ? [74.68, 77.0]
        : [75.64, 78.96],
  };

  final oneSDRanges = {
    "HGT": gender == "M"
        ? [155.51765881715252, 167.43818533869162]
        : [146.09478318873542, 156.46103076475296],
    "WGT": gender == "M"
        ? [46.41341290019431, 66.95345826544985]
        : [41.62066664460362, 56.47700777400105],
    "BMI": gender == "M"
        ? [18.36826334282007, 25.401205320816295]
        : [18.43415436585168, 24.40120748310181],
    "SYS": gender == "M"
        ? [110.26783896751601, 150.11322612124138]
        : [99.60060606524698, 135.6039137087643],
    "DIA": gender == "M"
        ? [73.95527632973516, 97.27904319689203]
        : [69.2331069427303, 91.87084785952956],
    "BPM": gender == "M"
        ? [64.94075275309983, 89.95747209897117]
        : [66.68634805925967, 89.87523386164429],
  };

  final low = oneSDRanges[metric]![0];
  final high = oneSDRanges[metric]![1];
  final normalLow = middle10Ranges[metric]![0];
  final normalHigh = middle10Ranges[metric]![1];

  // Ensure user value is clamped within overall range
  final clampedValue = userValue.clamp(low, high);

  // Determine the user's status
  String status;
  Color statusColor;
  if (userValue < normalLow) {
    status = "Low";
    statusColor = Colors.blue;
  } else if (userValue > normalHigh) {
    status = "High";
    statusColor = Colors.red;
  } else {
    status = "Normal";
    statusColor = Colors.green;
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Display user value and status
      Text(
        "${userValue.toStringAsFixed(1)}",
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: statusColor,
        ),
      ),
      Text(
        status,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: statusColor,
        ),
      ),
      const SizedBox(height: 8),
      Stack(
        children: [
          // Full bar with three colored regions
          Container(
            height: 20,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                colors: [
                  Colors.blue, // Low
                  Colors.green, // Normal
                  Colors.red, // High
                ],
                stops: [
                  (normalLow - low) / (high - low), // Start of Normal
                  (normalHigh - low) / (high - low), // End of Normal
                  1.0,
                ],
              ),
            ),
          ),
          // User marker
          Positioned(
            left: ((clampedValue - low) / (high - low) * 300).clamp(0.0, 300.0),
            child: Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: statusColor, width: 2),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      // Region labels
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Low",
            style: TextStyle(color: Colors.blue, fontSize: 12),
          ),
          Text(
            "Normal",
            style: TextStyle(color: Colors.green, fontSize: 12),
          ),
          Text(
            "High",
            style: TextStyle(color: Colors.red, fontSize: 12),
          ),
        ],
      ),
    ],
  );
}

// // Helper function to determine color based on health ranges
// Color _getValueColor(double value, double nepalAvg, double globalAvg) {
//   if (value < nepalAvg - 3) return Colors.red; // High-risk lower bound
//   if (value > globalAvg + 3) return Colors.red; // High-risk upper bound
//   if ((value >= nepalAvg - 3 && value < nepalAvg) || 
//       (value > globalAvg && value <= globalAvg + 3)) {
//     return const Color.fromARGB(255, 10, 6, 235); // Borderline
//   }
//   return Colors.green; // Healthy range
}

// Helper function to give a health recommendation based on metric title and user value
String _getHealthRecommendation(String title, double userValue) {
  switch (title) {
    case "Height":
      return "Maintaining a balanced diet helps in overall growth.";
    case "Weight":
      return userValue < 50 ? "Consider a nutrient-dense diet to reach a healthier weight." :
             userValue > 75 ? "Regular exercise can help manage weight effectively." : 
             "Your weight is within a healthy range!";
    case "Systolic Pressure (SYS)":
        return userValue < 109.7
            ? "Your systolic pressure is below normal. Ensure you're well-hydrated and consult a healthcare provider if necessary."
            : userValue > 132.8
                ? "Your systolic pressure is above normal. Consider reducing salt intake and managing stress levels."
                : "Your systolic pressure is within a healthy range!";
    case "Diastolic Pressure (DIA)":
        return userValue < 75.05
            ? "Your diastolic pressure is below normal. Stay hydrated and monitor for any symptoms."
            : userValue > 89.0
                ? "Your diastolic pressure is above normal. Regular physical activity may help manage it."
                : "Your diastolic pressure is within the normal range.";
    case "Heart Rate (BPM)":
        return userValue < 69.42
            ? "Your heart rate is below normal. If you experience fatigue, consult a doctor."
            : userValue > 85.2
                ? "Your heart rate is above normal. Consider relaxation techniques and regular exercise."
                : "Your heart rate is in a healthy range!";
    case "BMI":
        if (userValue < 18.5) {
          return "Your BMI indicates you are underweight. Consider a balanced diet to gain weight healthily.";
        } else if (userValue >= 18.5 && userValue < 24.9) {
          return "Your BMI is within a healthy range. Maintain your current lifestyle!";
        } else if (userValue >= 25 && userValue < 29.9) {
          return "Your BMI indicates you are overweight. Consider regular exercise and a balanced diet.";
        } else {
          return "Your BMI indicates obesity. Consult a healthcare provider for personalized guidance.";
        }
    default:
      return "Keep up the good work and monitor your health regularly!";
  }
}

Widget _buildMetricColumn(String label, String value, Color color) {
  return Column(
    children: [
      Text(
        label,
        style: TextStyle(fontSize: 14, color: Colors.black54),
      ),
      const SizedBox(height: 4),
      Text(
        value,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
      ),
    ],
  );
}

class EthnicityMetricChart extends StatefulWidget {
  final String pid;
  final String metric;
  final Map<String, dynamic> healthMetrics; // Add healthMetrics as a required field


  EthnicityMetricChart({required this.pid, required this.metric, required this.healthMetrics,});

  @override
  _EthnicityMetricChartState createState() => _EthnicityMetricChartState();
}

class _EthnicityMetricChartState extends State<EthnicityMetricChart> {
  Map<String, List<double>> ethnicityAllMetrics = {};
  String? pidEthnicity;
  double? pidMetricValue;
  bool isLoading = true;

  final Map<String, List<double>> metricRanges = {
    "HGT": [135, 180],
    "WGT": [35, 105],
    "BMI": [16, 25],
    "SYS": [80, 200],
    "DIA": [55, 125],
    "BPM": [55, 140],
  };

  final TransformationController _transformationController =
      TransformationController();

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final String fileData = await rootBundle.loadString('assets/finaldata.txt');
    final List<String> lines = fileData.split('\n');

    Map<String, List<double>> tempData = {};

    for (var line in lines.skip(1)) {
      if (line.isNotEmpty) {
        final List<String> values = line.split('\t');
        if (values.length < 8) continue;

        final String ethnicity = values[2];
        final String pid = values[0];
        final double? metricValue =
            double.tryParse(values[_getMetricColumnIndex(widget.metric)]);

        if (metricValue != null) {
          if (!tempData.containsKey(ethnicity)) {
            tempData[ethnicity] = [metricValue];
          } else {
            tempData[ethnicity]!.add(metricValue);
          }

          if (pid == widget.pid) {
            pidMetricValue = metricValue;
            pidEthnicity = ethnicity;
          }
        }
      }
    }

    ethnicityAllMetrics = tempData;

    setState(() {
      isLoading = false;
    });
  }

  int _getMetricColumnIndex(String metric) {
    switch (metric) {
      case "HGT":
        return 7;
      case "WGT":
        return 8;
      case "BMI":
        return 9;
      case "SYS":
        return 10;
      case "DIA":
        return 11;
      case "BPM":
        return 12;
      default:
        return 7;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.metric} Distribution by Ethnicity'),
        backgroundColor: const Color.fromARGB(255, 69, 137, 181),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final plotWidth = ethnicityAllMetrics.length * 100.0;
                final plotHeight = 600.0;

                return Stack(
                  children: [
                    InteractiveViewer(
                      transformationController: _transformationController,
                      boundaryMargin: const EdgeInsets.all(20),
                      minScale: 0.5,
                      maxScale: 5.0,
                      onInteractionEnd: (details) {
                        // Constrain the zoom to the plot boundaries
                        final Matrix4 matrix =
                            _transformationController.value;

                        // Clamp scale to valid range
                        final double currentScale =
                            matrix.getMaxScaleOnAxis().clamp(0.5, 5.0);

                        _transformationController.value = Matrix4.identity()
                          ..scale(currentScale)
                          ..translate(
                            matrix.getTranslation().x.clamp(0.4, plotWidth),
                            matrix.getTranslation().y.clamp(0.4, plotHeight),
                          );
                      },
                      child: Center(
                        child: SizedBox(
                          width: plotWidth,
                          height: plotHeight,
                          child: Stack(
  children: [
    // Scatter Plot
    CustomPaint(
      size: Size(plotWidth, plotHeight),
      painter: MetricScatterPlotPainter(
        ethnicityAllMetrics: ethnicityAllMetrics,
        pidEthnicity: pidEthnicity,
        pidMetricValue: pidMetricValue,
        yMin: metricRanges[widget.metric]![0],
        yMax: metricRanges[widget.metric]![1],
        maleAverage: widget.metric == "HGT"
            ? 161.48
            : widget.metric == "WGT"
                ? 56.68
                : widget.metric == "BMI"
                    ? 21.88
                    : widget.metric == "BPM"
                        ? 77.45
                        : widget.metric == "SYS"
                            ? 130.20
                            : 85.62, // Default to DIA
        femaleAverage: widget.metric == "HGT"
            ? 151.28
            : widget.metric == "WGT"
                ? 49.05
                : widget.metric == "BMI"
                    ? 21.42
                    : widget.metric == "BPM"
                        ? 78.29
                        : widget.metric == "SYS"
                            ? 117.60
                            : 80.55, // Default to DIA
      ),
    ),
    // Index Box
    Positioned(
      top: 1, // Adjust for spacing
      right: 1, // Position in the top right corner
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.black, width: 1),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 1,
              blurRadius: 3,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Averages",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  color: Colors.green, // Male average line color
                ),
                const SizedBox(width: 8),
                Text(
                  "Male: ${widget.metric == "HGT" ? 161.48 : widget.metric == "WGT" ? 56.68 : widget.metric == "BMI" ? 21.88 : widget.metric == "BPM" ? 77.45 : widget.metric == "SYS" ? 130.20 : 85.62}",
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  color: Colors.pink, // Female average line color
                ),
                const SizedBox(width: 10),
                Text(
                  "Female: ${widget.metric == "HGT" ? 151.28 : widget.metric == "WGT" ? 49.05 : widget.metric == "BMI" ? 21.42 : widget.metric == "BPM" ? 78.29 : widget.metric == "SYS" ? 117.60 : 80.55}",
                  style: TextStyle(fontSize: 12),
                ),
              ],
            ),
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  color: Colors.pink, // Female average line color
                ),
                const SizedBox(width: 8),
                      Text(
                              "Your Value: ${widget.healthMetrics[widget.metric]}",
                              style: TextStyle(fontSize: 12),
                            ),
              ],
            ),
          ],
        ),
      ),
    ),
  ],
),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 7,
                      left: constraints.maxWidth / 2 - 40,
                      child: Text(
                        "Ethnicity",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ),
                    Positioned(
                      top: constraints.maxHeight / 2 - 100,
                      left: 1,
                      child: RotatedBox(
                        quarterTurns: 3,
                        child: Text(
                          widget.metric,
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

class MetricScatterPlotPainter extends CustomPainter {
  final Map<String, List<double>> ethnicityAllMetrics;
  final String? pidEthnicity;
  final double? pidMetricValue;
  final double yMin;
  final double yMax;
  final double maleAverage; // Nepal's male average
  final double femaleAverage; // Nepal's female average

  MetricScatterPlotPainter({
    required this.ethnicityAllMetrics,
    this.pidEthnicity,
    this.pidMetricValue,
    required this.yMin,
    required this.yMax,
    required this.maleAverage,
    required this.femaleAverage,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()..style = PaintingStyle.fill;

    final double chartWidth = size.width - 40;
    final double chartHeight = size.height - 40;
    final int ethnicityCount = ethnicityAllMetrics.keys.length;

    final double barSpacing = chartWidth / (ethnicityCount + 1);
    final double yScale = chartHeight / (yMax - yMin);

    final TextPainter textPainter = TextPainter(
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );

    // Draw scatter points
int index = 0;
ethnicityAllMetrics.forEach((ethnicity, metrics) {
  final double x = (index + 1) * barSpacing;

  for (var metricValue in metrics) {
    paint.color = (pidEthnicity == ethnicity && pidMetricValue == metricValue)
        ? Colors.red
        : Colors.blue;

    final double y = chartHeight - ((metricValue - yMin) * yScale);

    // Set the circle radius based on the condition
    final double radius = (pidEthnicity == ethnicity && pidMetricValue == metricValue)
        ? 3.0 // Larger circle for matching condition
        : 1.5; // Smaller circle otherwise

    // Draw the circle
    canvas.drawCircle(Offset(x, y), radius, paint);
  }

  // Render the vertical label for each ethnicity
  final TextSpan span = TextSpan(
    text: ethnicity,
    style: const TextStyle(fontSize: 10, color: Colors.black),
  );
  textPainter.text = span;
  textPainter.layout();

  // Rotate the text vertically
  canvas.save();
  canvas.translate(x, chartHeight + 20); // Position text below the chart
  canvas.rotate(-math.pi / 2); // Rotate text 90 degrees counter-clockwise
  textPainter.paint(canvas, Offset(-textPainter.width / 2, 0));
  canvas.restore();

  index++;
});

    // Draw horizontal grid lines
    final int ySteps = 5;
    for (int i = 0; i <= ySteps; i++) {
      final double yValue = yMin + ((yMax - yMin) / ySteps) * i;
      final double y = chartHeight - ((yValue - yMin) * yScale);

      paint.color = Colors.grey.withOpacity(0.5);
      paint.strokeWidth = 0.5;
      canvas.drawLine(Offset(40, y), Offset(chartWidth + 40, y), paint);

      final TextSpan span = TextSpan(
        text: yValue.toStringAsFixed(1),
        style: const TextStyle(fontSize: 10, color: Colors.black),
      );
      textPainter.text = span;
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(10, y - textPainter.height / 2),
      );
    }

    // Draw Nepal's male and female average lines
    final Paint averagePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw male average line
    if (maleAverage > 0) {
      final double maleY = chartHeight - ((maleAverage - yMin) * yScale);
      averagePaint.color = Colors.green;
      canvas.drawLine(Offset(40, maleY), Offset(chartWidth + 40, maleY), averagePaint);

      final TextSpan span = TextSpan(
        // text: 'Male Avg: ${maleAverage.toStringAsFixed(1)}',
        style: const TextStyle(fontSize: 12, color: Colors.green),
      );
      textPainter.text = span;
      textPainter.layout();
      textPainter.paint(canvas, Offset(chartWidth - textPainter.width - 20, maleY - 10));
    }

    // Draw female average line
    if (femaleAverage > 0) {
      final double femaleY = chartHeight - ((femaleAverage - yMin) * yScale);
      averagePaint.color = Colors.pink;
      canvas.drawLine(Offset(40, femaleY), Offset(chartWidth + 40, femaleY), averagePaint);

      final TextSpan span = TextSpan(
        // text: 'Female Avg: ${femaleAverage.toStringAsFixed(1)}',
        style: const TextStyle(fontSize: 12, color: Colors.pink),
      );
      textPainter.text = span;
      textPainter.layout();
      textPainter.paint(canvas, Offset(chartWidth - textPainter.width - 20, femaleY - 10));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}

