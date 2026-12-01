import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  final AuthService authService;

  const ProfileScreen({
    super.key,
    required this.authService,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isLoading = true;

  bool _autoRefresh = true;
  bool _showHints = true;
  bool _demoMode = false;

  static const _autoRefreshKey = 'settings_auto_refresh';
  static const _showHintsKey = 'settings_show_hints';
  static const _demoModeKey = 'settings_demo_mode';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      _autoRefresh = prefs.getBool(_autoRefreshKey) ?? true;
      _showHints = prefs.getBool(_showHintsKey) ?? true;
      _demoMode = prefs.getBool(_demoModeKey) ?? false;
      _isLoading = false;
    });
  }

  Future<void> _saveBool(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _toggleAutoRefresh(bool value) async {
    setState(() => _autoRefresh = value);
    await _saveBool(_autoRefreshKey, value);
  }

  Future<void> _toggleShowHints(bool value) async {
    setState(() => _showHints = value);
    await _saveBool(_showHintsKey, value);
  }

  Future<void> _toggleDemoMode(bool value) async {
    setState(() => _demoMode = value);
    await _saveBool(_demoModeKey, value);
  }

  Future<void> _sendPasswordReset() async {
    final user = widget.authService.currentUser;

    try {
      if (user?.email != null) {
        await widget.authService.sendPasswordResetEmail(user!.email!);

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Лист для скидання пароля надіслано на ${user.email}',
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Помилка: $e')),
      );
    }
  }

  Future<void> _signOut() async {
    await widget.authService.signOut();
    if (!mounted) return;
    Navigator.pop(context);
  }

  Widget _sectionCard({
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: Colors.white.withOpacity(0.22),
        border: Border.all(
          color: Colors.white.withOpacity(0.28),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4A5335).withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.20),
        borderRadius: BorderRadius.circular(20),
      ),
      child: SwitchListTile(
        secondary: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authService.currentUser;
    final email = user?.email ?? 'Невідомий користувач';

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF8CDC7),
              Color(0xFFF6D8D3),
              Color(0xFFF9E7E3),
            ],
          ),
        ),
        child: SafeArea(
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
                  children: [
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back_ios_new),
                        ),
                        Expanded(
                          child: Text(
                            'Мій акаунт',
                            style: Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    _sectionCard(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 42,
                            backgroundColor:
                                const Color(0xFF4A5335).withOpacity(0.12),
                            child: Text(
                              email.isNotEmpty ? email[0].toUpperCase() : '?',
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Профіль користувача',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            email,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4A5335).withOpacity(0.10),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text('Авторизовано'),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    _sectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Налаштування',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 14),

                          _settingsTile(
                            icon: Icons.sync,
                            title: 'Автооновлення',
                            subtitle:
                                'Автоматично оновлювати дані про рослини',
                            value: _autoRefresh,
                            onChanged: _toggleAutoRefresh,
                          ),

                          _settingsTile(
                            icon: Icons.lightbulb_outline,
                            title: 'Підказки в інтерфейсі',
                            subtitle:
                                'Показувати рекомендації та пояснення в додатку',
                            value: _showHints,
                            onChanged: _toggleShowHints,
                          ),

                          _settingsTile(
                            icon: Icons.smart_toy_outlined,
                            title: 'Демо-режим',
                            subtitle:
                                'Використовувати додаток у режимі демонстрації',
                            value: _demoMode,
                            onChanged: _toggleDemoMode,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    _sectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Дії',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 14),

                          Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.20),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: ListTile(
                              leading: const Icon(Icons.lock_reset),
                              title: const Text('Скинути пароль'),
                              subtitle: const Text(
                                'Надіслати лист для зміни пароля',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: _sendPasswordReset,
                            ),
                          ),

                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.20),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: ListTile(
                              leading: const Icon(Icons.info_outline),
                              title: const Text('Про додаток'),
                              subtitle: const Text(
                                'PlantCare — догляд за рослинами з ESP32 і Firebase',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                showAboutDialog(
                                  context: context,
                                  applicationName: 'PlantCare',
                                  applicationVersion: '1.0',
                                  applicationLegalese:
                                      'Flutter + ESP32 + Firebase',
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    FilledButton.icon(
                      onPressed: _signOut,
                      icon: const Icon(Icons.logout),
                      label: const Text('Вийти з акаунта'),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}