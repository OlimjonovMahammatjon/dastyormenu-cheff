import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/routing/app_router.dart';
import '../../auth/providers/auth_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppTheme.headerBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              color: AppTheme.cardBackground,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 14),
              child: const Row(
                children: [
                  Icon(Icons.person_rounded,
                      color: AppTheme.cooking, size: 22),
                  SizedBox(width: 10),
                  Text(
                    'Profil',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    // Avatar
                    Container(
                      width: 88,
                      height: 88,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppTheme.cooking.withValues(alpha: 0.12),
                        border: Border.all(
                            color: AppTheme.cooking.withValues(alpha: 0.4),
                            width: 2),
                      ),
                      child: const Icon(Icons.person_rounded,
                          size: 44, color: AppTheme.cooking),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Akmal Toshmatov',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Colors.white),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.cooking.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Bosh oshpaz',
                        style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.cooking,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Stats
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            icon: Icons.restaurant_menu_rounded,
                            label: 'Bugungi',
                            value: '47',
                            color: AppTheme.cooking,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.check_circle_rounded,
                            label: 'Tayyor',
                            value: '42',
                            color: AppTheme.ready,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.access_time_rounded,
                            label: 'O\'rtacha',
                            value: '14m',
                            color: AppTheme.pending,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            icon: Icons.star_rounded,
                            label: 'Reyting',
                            value: '4.8',
                            color: Colors.amber,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Menu
                    _MenuItem(
                      icon: Icons.history_rounded,
                      title: 'Buyurtmalar tarixi',
                      subtitle: 'Barcha o\'tgan buyurtmalar',
                      onTap: () {},
                    ),
                    _MenuItem(
                      icon: Icons.bar_chart_rounded,
                      title: 'Statistika',
                      subtitle: 'Ish ko\'rsatkichlari',
                      onTap: () {},
                    ),
                    _MenuItem(
                      icon: Icons.badge_outlined,
                      title: 'Ma\'lumotlarni tahrirlash',
                      subtitle: 'Ism, lavozim, parol',
                      onTap: () {},
                    ),
                    _MenuItem(
                      icon: Icons.help_outline_rounded,
                      title: 'Yordam',
                      subtitle: 'Qo\'llanma va qo\'llab-quvvatlash',
                      onTap: () {},
                    ),
                    const SizedBox(height: 4),
                    _MenuItem(
                      icon: Icons.logout_rounded,
                      title: 'Chiqish',
                      subtitle: 'Hisobdan chiqish',
                      color: AppTheme.delayed,
                      onTap: () async {
                        final authService = ref.read(authServiceProvider);
                        await authService.logout();
                        if (context.mounted) {
                          ref.invalidate(authStateProvider);
                          context.go(AppRoutes.login);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final Color color;
  const _StatCard(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: color)),
          const SizedBox(height: 3),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 10, color: Color(0xFF6B6B8A))),
        ],
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Color? color;
  final VoidCallback onTap;
  const _MenuItem(
      {required this.icon,
      required this.title,
      required this.subtitle,
      this.color,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Colors.white70;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: AppTheme.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: color != null
                  ? color!.withValues(alpha: 0.25)
                  : Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: c, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: c)),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 11, color: Color(0xFF6B6B8A))),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: Colors.white.withValues(alpha: 0.2), size: 18),
          ],
        ),
      ),
    );
  }
}
