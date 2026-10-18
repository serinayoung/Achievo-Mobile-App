import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/user_provider.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _loginStreak = 0;
  DateTime? _lastLoginDate;
  double _emojiScale = 1.0;

  @override
  void initState() {
    super.initState();
    _loadLoginStreak();
  }

  Future<void> _loadLoginStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final lastLoginMillis = prefs.getInt('lastLoginMillis');
    final streak = prefs.getInt('loginStreak') ?? 0;

    if (lastLoginMillis != null) {
      _lastLoginDate = DateTime.fromMillisecondsSinceEpoch(lastLoginMillis);
    }

    setState(() {
      _loginStreak = streak;
    });
  }

  Future<void> _handleCheckIn() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    DateTime? lastLoginDay = _lastLoginDate != null
        ? DateTime(_lastLoginDate!.year, _lastLoginDate!.month, _lastLoginDate!.day)
        : null;

    if (lastLoginDay == today) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Already checked in today!")),
      );
      return;
    }

    if (lastLoginDay != null) {
      final yesterday = today.subtract(const Duration(days: 1));
      if (lastLoginDay == yesterday) {
        _loginStreak += 1;
      } else {
        _loginStreak = 1;
      }
    } else {
      _loginStreak = 1;
    }

    _lastLoginDate = today;
    await prefs.setInt('lastLoginMillis', today.millisecondsSinceEpoch);
    await prefs.setInt('loginStreak', _loginStreak);

    setState(() {
      _emojiScale = 1.5;
    });
    await Future.delayed(const Duration(milliseconds: 200));
    setState(() {
      _emojiScale = 1.0;
    });

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Check-in successful! Current streak: $_loginStreak days.")),
    );
  }

  String _getProfileImage(String gender) {
    if (gender == 'male') {
      return 'assets/img/male.1.png';
    } else if (gender == 'female') {
      return 'assets/img/female.1.png';
    } else {
      return 'assets/img/male.1.png';
    }
  }

  Widget _buildDayReward(int day, String label) {
    final isActive = day <= _loginStreak;
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? Colors.purple : Colors.grey[300],
          ),
          child: Center(
            child: Text(
              '$day',
              style: TextStyle(
                color: isActive ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final username = userProvider.username;
    final gender = userProvider.gender;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 60,
                backgroundImage: AssetImage(_getProfileImage(gender)),
              ),
              const SizedBox(height: 20),
              Text('Username: $username', style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: gender.isNotEmpty ? gender : null,
                decoration: const InputDecoration(
                  labelText: "Gender",
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('Male')),
                  DropdownMenuItem(value: 'female', child: Text('Female')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    userProvider.setGender(value);
                  }
                },
              ),

              const SizedBox(height: 16),

              // ✅ Total Login Streak Moved Here
              Text('Total Login Streak: $_loginStreak days', style: const TextStyle(fontSize: 16)),

              const SizedBox(height: 20),

              // Daily Login Streak Card
              Card(
                margin: const EdgeInsets.only(bottom: 20),
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AnimatedScale(
                            scale: _emojiScale,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeInOut,
                            child: const Text(
                              '🔥',
                              style: TextStyle(fontSize: 24),
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Daily Login Streak ',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '($_loginStreak days)',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.normal,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(7, (index) {
                          return _buildDayReward(
                            index + 1,
                            'Day ${index + 1}',
                          );
                        }),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _handleCheckIn,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purple,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text(
                            'Check-in today to get 1 coin',
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              ElevatedButton(
                onPressed: () {
                  userProvider.logout();
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                child: const Text('Logout'),
              )
            ],
          ),
        ),
      ),
    );
  }
}