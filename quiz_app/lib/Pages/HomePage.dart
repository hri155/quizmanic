import 'package:flutter/material.dart';
import '../services/main_ui.dart';
import '../services/catagorypicker.dart';
import 'ProfilePage.dart';
import 'AdminDashboard.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final user = Supabase.instance.client.auth.currentUser;
    
    if (user != null) {
      // User is logged in, sign them out
      try {
        await Supabase.instance.client.auth.signOut();
        Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error signing out: $e')),
        );
      }
    } else {
      // Guest user, just navigate back to welcome page
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    
    return OrangeScaffold(
      title: 'QuizManic',
      child: Column(
        children: [
          const SizedBox(height: 20),
          
          // Welcome message
          Text(
            user != null ? 'Welcome back!' : 'Welcome, Guest!',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          if (user != null)
            Text(
              user.email ?? 'User',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            )
          else
            const Text(
              'Explore quizzes and manage your profile',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
          const SizedBox(height: 30),
          
          // Play Quiz Card
          RoundedCardButton(
            label: 'Play Quiz',
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFF8A3D).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.play_circle_fill,
                color: Color(0xFFFF8A3D),
                size: 28,
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFF888888),
              size: 16,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const CatagoryPicker(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          
          // Profile Card
          RoundedCardButton(
            label: 'My Profile',
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFF8A3D).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.person,
                color: Color(0xFFFF8A3D),
                size: 24,
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFF888888),
              size: 16,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfilePage(),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          
          // Admin Dashboard Card (only show if user is admin)
          RoundedCardButton(
            label: 'Admin Dashboard',
            leading: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFF8A3D).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.admin_panel_settings,
                color: Color(0xFFFF8A3D),
                size: 24,
              ),
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              color: Color(0xFF888888),
              size: 16,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminDashboard(),
                ),
              );
            },
          ),
          const SizedBox(height: 40),
          
          // Settings Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                const Text(
                  'Settings',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                
                // Sign Out / Back Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _signOut(context),
                    icon: Icon(
                      user != null ? Icons.logout : Icons.arrow_back,
                      color: Colors.white,
                    ),
                    label: Text(
                      user != null ? 'Sign Out' : 'Back to Login',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size(0, 50),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
