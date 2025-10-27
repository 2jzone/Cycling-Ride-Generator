import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/custom_header.dart';
import '../providers/theme_provider.dart';
import '../services/user_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  double _volumeLevel = 0.5;
  final _userService = UserService();

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const CustomHeader(title: 'App Settings'),
              const SizedBox(height: 30),
              
              // Settings options using ListTiles in Cards
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.notifications, color: Colors.green),
                      title: const Text('Enable Notifications'),
                      subtitle: const Text('Receive app notifications'),
                      trailing: Switch(
                        value: _notificationsEnabled,
                        onChanged: (bool value) {
                          setState(() {
                            _notificationsEnabled = value;
                          });
                        },
                        activeColor: Colors.green,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.dark_mode, color: Colors.green),
                      title: const Text('Dark Mode'),
                      subtitle: const Text('Switch to dark theme'),
                      trailing: Switch(
                        value: themeProvider.mode == ThemeMode.dark,
                        onChanged: (bool value) {
                          themeProvider.setMode(value ? ThemeMode.dark : ThemeMode.light);
                        },
                        activeColor: Colors.green,
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.volume_up, color: Colors.green),
                      title: const Text('Volume Level'),
                      subtitle: Slider(
                        value: _volumeLevel,
                        onChanged: (double value) {
                          setState(() {
                            _volumeLevel = value;
                          });
                        },
                        activeColor: Colors.green,
                        inactiveColor: Colors.green.withOpacity(0.3),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Additional settings card
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.help, color: Colors.green),
                      title: const Text('Help & Support'),
                      subtitle: const Text('Get help with the app'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Help section coming soon!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.info, color: Colors.green),
                      title: const Text('About'),
                      subtitle: const Text('App version and info'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('About This App'),
                              content: const Text('Enhanced Flutter App\nVersion 2.0.0\n\nBuilt with Flutter and lots of love! 💜'),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: const Text('OK', style: TextStyle(color: Colors.green)),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.person, color: Colors.green),
                      title: const Text('Profile'),
                      subtitle: const Text('View your profile information'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () {
                        Navigator.pushNamed(context, '/profile');
                      },
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.logout, color: Colors.red),
                      title: const Text('Logout'),
                      subtitle: const Text('Sign out of your account'),
                      trailing: const Icon(Icons.arrow_forward_ios),
                      onTap: () async {
                        // Show confirmation dialog
                        final shouldLogout = await showDialog<bool>(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('Logout'),
                              content: const Text('Are you sure you want to logout?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(false),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(true),
                                  child: const Text('Logout', style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            );
                          },
                        );

                        if (shouldLogout == true) {
                          await _userService.logout();
                          if (mounted) {
                            Navigator.pushReplacementNamed(context, '/login');
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}