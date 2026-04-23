import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);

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
                  Icon(Icons.settings_rounded,
                      color: AppTheme.cooking, size: 22),
                  SizedBox(width: 10),
                  Text(
                    'Sozlamalar',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: Colors.white),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(14),
                children: [
                  _Section('Bildirishnomalar'),
                  _SwitchTile(
                    icon: Icons.notifications_active_outlined,
                    title: 'Bildirishnomalar',
                    subtitle: 'Buyurtma tayyor bo\'lganda xabar',
                    value: s.notificationsEnabled,
                    onChanged: n.setNotifications,
                  ),
                  _SwitchTile(
                    icon: Icons.volume_up_outlined,
                    title: 'Ovozli signal',
                    subtitle: 'Yangi buyurtmada ovoz',
                    value: s.soundEnabled,
                    onChanged: n.setSound,
                  ),
                  const SizedBox(height: 8),
                  _Section('Buyurtmalar'),
                  _CounterTile(
                    icon: Icons.timer_outlined,
                    title: 'Kechikish chegarasi',
                    subtitle: 'Qizil rang uchun daqiqa',
                    value: s.delayThreshold,
                    onDecrement: () {
                      if (s.delayThreshold > 5) {
                        n.setDelayThreshold(s.delayThreshold - 5);
                      }
                    },
                    onIncrement: () =>
                        n.setDelayThreshold(s.delayThreshold + 5),
                  ),
                  _SwitchTile(
                    icon: Icons.refresh_rounded,
                    title: 'Avtomatik yangilash',
                    subtitle: 'Buyurtmalarni avtomatik yangilash',
                    value: s.autoRefresh,
                    onChanged: n.setAutoRefresh,
                  ),
                  const SizedBox(height: 8),
                  _Section('Til'),
                  _DropdownTile(
                    icon: Icons.language_outlined,
                    title: 'Interfeys tili',
                    value: s.language,
                    items: const ['Uzbek', 'Russian', 'English'],
                    labels: const ['O\'zbek', 'Русский', 'English'],
                    onChanged: n.setLanguage,
                  ),
                  const SizedBox(height: 8),
                  _Section('Ilova haqida'),
                  _InfoTile(
                      icon: Icons.info_outline,
                      title: 'Versiya',
                      value: '1.0.0'),
                  _InfoTile(
                      icon: Icons.code_rounded,
                      title: 'Ishlab chiquvchi',
                      value: 'Dastyor Team'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section(this.title);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4, left: 2),
        child: Text(
          title.toUpperCase(),
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: AppTheme.cooking,
              letterSpacing: 1.4),
        ),
      );
}

class _SwitchTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _SwitchTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.value,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return _BaseTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing: Switch(
        value: value,
        activeThumbColor: AppTheme.cooking,
        activeTrackColor: AppTheme.cooking.withValues(alpha: 0.3),
        onChanged: onChanged,
      ),
    );
  }
}

class _CounterTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final int value;
  final VoidCallback onDecrement, onIncrement;
  const _CounterTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.value,
      required this.onDecrement,
      required this.onIncrement});

  @override
  Widget build(BuildContext context) {
    return _BaseTile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _Btn(icon: Icons.remove, onTap: onDecrement),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              '$value',
              style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Colors.white),
            ),
          ),
          _Btn(icon: Icons.add, onTap: onIncrement),
        ],
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _Btn({required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.white70, size: 16),
        ),
      );
}

class _DropdownTile extends StatelessWidget {
  final IconData icon;
  final String title, value;
  final List<String> items, labels;
  final ValueChanged<String> onChanged;
  const _DropdownTile(
      {required this.icon,
      required this.title,
      required this.value,
      required this.items,
      required this.labels,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return _BaseTile(
      icon: icon,
      title: title,
      subtitle: labels[items.indexOf(value)],
      trailing: DropdownButton<String>(
        value: value,
        dropdownColor: AppTheme.cardBackground,
        underline: const SizedBox(),
        style: const TextStyle(color: Colors.white70, fontSize: 13),
        items: List.generate(
          items.length,
          (i) => DropdownMenuItem(value: items[i], child: Text(labels[i])),
        ),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title, value;
  const _InfoTile(
      {required this.icon, required this.title, required this.value});
  @override
  Widget build(BuildContext context) => _BaseTile(
        icon: icon,
        title: title,
        subtitle: value,
        trailing: const SizedBox(),
      );
}

class _BaseTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final Widget trailing;
  const _BaseTile(
      {required this.icon,
      required this.title,
      required this.subtitle,
      required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.cooking.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.cooking, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 11, color: Color(0xFF6B6B8A))),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}
