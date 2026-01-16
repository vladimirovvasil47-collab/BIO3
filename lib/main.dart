import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    print("Firebase error: $e");
  }
  runApp(const BioApp());
}

class BioApp extends StatefulWidget {
  const BioApp({super.key});

  @override
  State<BioApp> createState() => _BioAppState();
}

class _BioAppState extends State<BioApp> {
  bool _isDarkMode = true;
  User? _currentUser;

  // Дефинираме GoogleSignIn веднъж тук
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().listen((User? user) {
      setState(() => _currentUser = user);
    });
  }

  Future<void> _signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);
    } catch (e) {
      print("Login failed: $e");
    }
  }

  Future<void> _signOut() async {
    await _googleSignIn.signOut();
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BIO',
      theme: _isDarkMode
          ? ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        colorScheme: const ColorScheme.dark(primary: Colors.blueAccent),
      )
          : ThemeData.light(),
      home: MainShell(
        user: _currentUser,
        isDarkMode: _isDarkMode,
        onThemeToggle: () => setState(() => _isDarkMode = !_isDarkMode),
        onLogin: _signInWithGoogle,
        onLogout: _signOut,
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  final User? user;
  final bool isDarkMode;
  final VoidCallback onThemeToggle;
  final VoidCallback onLogin;
  final VoidCallback onLogout;

  const MainShell({super.key, required this.user, required this.isDarkMode, required this.onThemeToggle, required this.onLogin, required this.onLogout});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> _screens = [
      const HomeScreen(),
      const SearchScreen(),
      const UploadScreen(),
      AccountScreen(user: widget.user, isDarkMode: widget.isDarkMode, onThemeToggle: widget.onThemeToggle, onLogin: widget.onLogin, onLogout: widget.onLogout),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('BIO', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 4)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blueAccent,
        backgroundColor: widget.isDarkMode ? const Color(0xFF1E293B) : Colors.white,
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: 'BIO'),
          const BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Търси'),
          const BottomNavigationBarItem(icon: Icon(Icons.add_box), label: 'Качи'),
          BottomNavigationBarItem(
            icon: Icon(widget.user != null ? Icons.person : Icons.login),
            label: widget.user != null ? 'Акаунт' : 'Вход',
          ),
        ],
      ),
    );
  }
}

// --- ЕКРАНИ ---

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('BIO\nДобре дошли', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)));
  }
}

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Търси подкасти...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }
}

class UploadScreen extends StatelessWidget {
  const UploadScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Качи нов Podcast', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          _uploadButton(Icons.image, 'Thumbnail', Colors.orange),
          _uploadButton(Icons.mic, 'Audio', Colors.purple),
          _uploadButton(Icons.videocam, 'Video', Colors.blue),
        ],
      ),
    );
  }

  Widget _uploadButton(IconData icon, String label, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text('Качи $label'),
        trailing: const Icon(Icons.cloud_upload_outlined),
        onTap: () {},
      ),
    );
  }
}

class AccountScreen extends StatelessWidget {
  final User? user;
  final bool isDarkMode;
  final VoidCallback onThemeToggle;
  final VoidCallback onLogin;
  final VoidCallback onLogout;

  const AccountScreen({super.key, this.user, required this.isDarkMode, required this.onThemeToggle, required this.onLogin, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    if (user == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('BIO се използва най-добре с профил'),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: onLogin, child: const Text('Влез с Google')),
            const SizedBox(height: 40),
            SwitchListTile(title: const Text('Тъмен режим'), value: isDarkMode, onChanged: (v) => onThemeToggle()),
          ],
        ),
      );
    }
    return Column(
      children: [
        const SizedBox(height: 20),
        CircleAvatar(radius: 40, backgroundImage: NetworkImage(user!.photoURL ?? '')),
        Text(user!.displayName ?? 'BIO Потребител', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const Divider(),
        ListTile(leading: const Icon(Icons.settings), title: const Text('Настройки'), onTap: () {}),
        SwitchListTile(title: const Text('Тъмен режим'), value: isDarkMode, onChanged: (v) => onThemeToggle()),
        const Spacer(),
        ListTile(leading: const Icon(Icons.logout, color: Colors.red), title: const Text('Изход'), onTap: onLogout),
      ],
    );
  }
}