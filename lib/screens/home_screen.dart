import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'profile_screen.dart';
import 'package:language_project/screens/game_screen.dart';
import 'package:language_project/screens/AllUsersPage.dart';
import 'package:language_project/screens/chat_screen.dart';

class GamifiedHomePage extends StatefulWidget {
  const GamifiedHomePage({super.key});

  @override
  State<GamifiedHomePage> createState() => _GamifiedHomePageState();
}

class _GamifiedHomePageState extends State<GamifiedHomePage> {
  String username = '';
  List<Map<String, dynamic>> allUsers = [];
  int _currentIndex = 0;
  Timer? _activityTimer;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadAllUsers();
    _updateUserLastActive();

    _activityTimer = Timer.periodic(const Duration(minutes: 2), (_) {
      _updateUserLastActive();
    });
  }

  @override
  void dispose() {
    _activityTimer?.cancel();
    super.dispose();
  }

  Future<void> _updateUserLastActive() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;

    await Supabase.instance.client.from('profiles').update(
        {'last_active': DateTime.now().toIso8601String()}).eq('id', user.id);
  }

  Future<void> _loadUserData() async {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final profile = await supabase
          .from('profiles')
          .select('full_name')
          .eq('id', user.id)
          .single();

      setState(() {
        username = profile['full_name'] ?? 'User';
      });
    } catch (e) {
      debugPrint('Error loading user data: $e');
    }
  }

  Future<void> _loadAllUsers() async {
    final supabase = Supabase.instance.client;
    try {
      final now = DateTime.now();
      final fiveMinutesAgo = now.subtract(const Duration(minutes: 5));

      final response = await supabase
          .from('profiles')
          .select()
          .gt('last_active', fiveMinutesAgo.toIso8601String());

      setState(() {
        allUsers = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      debugPrint('Error loading all users: $e');
    }
  }

  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LanguageGamesPage()),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfilePage()),
      );
    }
  }

  void _navigateToAllUsers() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AllUsersPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        Image.asset(
          'lib/assets/images/hills.jpeg',
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        ),
        SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xAA56CCF2), Color(0xAA2F80ED)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius:
                      BorderRadius.vertical(bottom: Radius.circular(30)),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 30,
                      backgroundImage:
                          AssetImage('lib/assets/images/user_icon.png'),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Text("Welcome, $username",
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          )),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Active Learners",
                        style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)),
                    TextButton(
                      onPressed: _navigateToAllUsers,
                      child: const Text(
                        "View All",
                        style: TextStyle(
                            color: Colors.black,
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            decoration: TextDecoration.underline),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      )
                    ],
                  ),
                  child: ListView.builder(
                    itemCount: allUsers.length > 5 ? 5 : allUsers.length,
                    itemBuilder: (context, index) {
                      final user = allUsers[index];
                      return _userCard(user);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: "XP"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  Widget _userCard(Map<String, dynamic> user) {
    final fullName = user['full_name'];
    final lastActiveStr = user['last_active'];
    final lastActive = DateTime.tryParse(lastActiveStr ?? '');
    final isActive = lastActive != null &&
        DateTime.now().difference(lastActive).inMinutes < 5;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundImage: AssetImage('lib/assets/images/user_icon.png'),
              ),
              if (isActive)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                Text(
                  fullName,
                  style: GoogleFonts.poppins(
                      fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 6),
                if (isActive)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "Active now",
                      style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.green[800],
                          fontWeight: FontWeight.w500),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chat, color: Colors.deepPurple),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WhatsAppChatPage(otherUserId: user['id']),
                ),
              );
            },
          ),
        ],
      ),
    ).animate().fade(duration: 400.ms).slideX(begin: 0.2);
  }
}
