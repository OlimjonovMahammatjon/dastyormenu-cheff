import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';

class PinLoginScreen extends ConsumerStatefulWidget {
  const PinLoginScreen({super.key});

  @override
  ConsumerState<PinLoginScreen> createState() => _PinLoginScreenState();
}

class _PinLoginScreenState extends ConsumerState<PinLoginScreen>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  String? _errorMessage;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _onKeyTap(String value) {
    if (_pin.length >= 4) return;
    setState(() {
      _pin += value;
      _errorMessage = null;
    });
    if (_pin.length == 4) _validatePin();
  }

  void _onDelete() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _errorMessage = null;
    });
  }

  void _onClear() {
    setState(() {
      _pin = '';
      _errorMessage = null;
    });
  }

  Future<void> _validatePin() async {
    await Future.delayed(const Duration(milliseconds: 150));
    if (_pin == AppConstants.correctPin) {
      if (mounted) context.go(AppRoutes.dashboard);
    } else {
      _shakeController.forward(from: 0);
      setState(() {
        _errorMessage = 'Noto\'g\'ri PIN. Qayta urinib ko\'ring.';
        _pin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return Scaffold(
      backgroundColor: AppTheme.headerBackground,
      body: isLandscape ? _buildLandscape() : _buildPortrait(),
    );
  }

  // ── PORTRAIT ───────────────────────────────────────────────────────────────
  Widget _buildPortrait() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0D0D17), Color(0xFF1A1A2E)],
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppTheme.cooking.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(
                    color: AppTheme.cooking.withOpacity(0.5), width: 2),
              ),
              child: const Icon(Icons.restaurant, size: 38, color: AppTheme.cooking),
            ),
            const SizedBox(height: 14),
            const Text(
              'Dastyor Kitchen',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Oshxona boshqaruv tizimi',
              style: TextStyle(fontSize: 13, color: Colors.white38),
            ),
            const SizedBox(height: 40),

            // PIN kiriting label
            const Text(
              'PIN kiriting',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 20),

            // PIN dots
            _buildPinDots(),
            const SizedBox(height: 8),
            _buildErrorText(),
            const SizedBox(height: 32),

            // Keypad
            _buildKeypad(),
          ],
        ),
      ),
    );
  }

  // ── LANDSCAPE ──────────────────────────────────────────────────────────────
  Widget _buildLandscape() {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0D0D17), Color(0xFF1A1A2E)],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppTheme.cooking.withOpacity(0.15),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppTheme.cooking.withOpacity(0.4), width: 2),
                  ),
                  child: const Icon(Icons.restaurant,
                      size: 44, color: AppTheme.cooking),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Dastyor Kitchen',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Oshxona boshqaruv tizimi',
                  style: TextStyle(fontSize: 13, color: Colors.white38),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Container(
            color: AppTheme.cardBackground,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'PIN kiriting',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildPinDots(),
                    const SizedBox(height: 8),
                    _buildErrorText(),
                    const SizedBox(height: 24),
                    _buildKeypad(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ── PIN dots ───────────────────────────────────────────────────────────────
  Widget _buildPinDots() {
    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        final t = _shakeAnimation.value;
        final offset = _shakeController.isAnimating
            ? (t < 0.25
                ? t * 40
                : t < 0.5
                    ? (0.5 - t) * 40
                    : t < 0.75
                        ? (t - 0.5) * -40
                        : (1 - t) * -40)
            : 0.0;
        return Transform.translate(
          offset: Offset(offset, 0),
          child: child,
        );
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(4, (i) {
          final filled = i < _pin.length;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 10),
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: filled ? AppTheme.cooking : Colors.transparent,
              border: Border.all(
                color: filled ? AppTheme.cooking : Colors.white30,
                width: 2,
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildErrorText() {
    return AnimatedOpacity(
      opacity: _errorMessage != null ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: Text(
        _errorMessage ?? ' ',
        style: const TextStyle(color: AppTheme.delayed, fontSize: 13),
      ),
    );
  }

  // ── Keypad ─────────────────────────────────────────────────────────────────
  Widget _buildKeypad() {
    const keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['C', '0', '⌫'],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: keys.map((row) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: row.map((key) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _KeypadButton(
                  label: key,
                  onTap: () {
                    if (key == '⌫') {
                      _onDelete();
                    } else if (key == 'C') {
                      _onClear();
                    } else {
                      _onKeyTap(key);
                    }
                  },
                  isAction: key == '⌫' || key == 'C',
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

// ── Keypad button ────────────────────────────────────────────────────────────
class _KeypadButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isAction;

  const _KeypadButton({
    required this.label,
    required this.onTap,
    this.isAction = false,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isAction
          ? Colors.white.withOpacity(0.07)
          : Colors.white.withOpacity(0.12),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: AppTheme.cooking.withOpacity(0.3),
        child: SizedBox(
          width: 76,
          height: 64,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: isAction ? Colors.white54 : Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
