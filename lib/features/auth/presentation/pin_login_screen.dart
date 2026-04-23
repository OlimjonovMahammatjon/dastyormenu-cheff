import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_theme.dart';

class PinLoginScreen extends StatefulWidget {
  const PinLoginScreen({super.key});

  @override
  State<PinLoginScreen> createState() => _PinLoginScreenState();
}

class _PinLoginScreenState extends State<PinLoginScreen> {
  String _pin = '';
  String? _error;

  void _onKeyTap(String key) {
    print('Key tapped: $key, current PIN: $_pin'); // DEBUG
    
    if (key == 'C') {
      setState(() {
        _pin = '';
        _error = null;
      });
      return;
    }

    if (key == '⌫') {
      if (_pin.isNotEmpty) {
        setState(() {
          _pin = _pin.substring(0, _pin.length - 1);
          _error = null;
        });
      }
      return;
    }

    if (_pin.length >= 4) return;

    final newPin = _pin + key;
    setState(() {
      _pin = newPin;
      _error = null;
    });

    if (newPin.length == 4) {
      print('PIN complete: $newPin'); // DEBUG
      _checkPin(newPin);
    }
  }

  void _checkPin(String pin) {
    print('Checking PIN: $pin against ${AppConstants.correctPin}'); // DEBUG
    
    if (pin == AppConstants.correctPin) {
      print('PIN correct! Navigating...'); // DEBUG
      context.go(AppRoutes.dashboard);
      print('Navigation called'); // DEBUG
    } else {
      print('PIN incorrect'); // DEBUG
      setState(() {
        _error = 'Noto\'g\'ri PIN';
        _pin = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    
    return Scaffold(
      backgroundColor: AppTheme.headerBackground,
      body: SafeArea(
        child: isLandscape ? _buildLandscape() : _buildPortrait(),
      ),
    );
  }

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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.cooking.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.cooking.withValues(alpha: 0.5), width: 2),
            ),
            child: const Icon(Icons.restaurant, size: 38, color: AppTheme.cooking),
          ),
          const SizedBox(height: 14),
          const Text('Dastyor Kitchen',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)),
          const SizedBox(height: 4),
          const Text('Oshxona boshqaruv tizimi',
              style: TextStyle(fontSize: 13, color: Colors.white38)),
          const SizedBox(height: 40),
          const Text('PIN kiriting',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white70)),
          const SizedBox(height: 20),
          _buildDots(),
          const SizedBox(height: 8),
          SizedBox(
            height: 20,
            child: _error != null
                ? Text(_error!, style: const TextStyle(color: AppTheme.delayed, fontSize: 13))
                : const SizedBox(),
          ),
          const SizedBox(height: 32),
          _buildKeypad(),
        ],
      ),
    );
  }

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
                    color: AppTheme.cooking.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppTheme.cooking.withValues(alpha: 0.4), width: 2),
                  ),
                  child: const Icon(Icons.restaurant, size: 44, color: AppTheme.cooking),
                ),
                const SizedBox(height: 20),
                const Text('Dastyor Kitchen',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 8),
                const Text('Oshxona boshqaruv tizimi',
                    style: TextStyle(fontSize: 13, color: Colors.white38)),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Container(
            color: AppTheme.cardBackground,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('PIN kiriting',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white70)),
                  const SizedBox(height: 20),
                  _buildDots(),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 20,
                    child: _error != null
                        ? Text(_error!, style: const TextStyle(color: AppTheme.delayed, fontSize: 13))
                        : const SizedBox(),
                  ),
                  const SizedBox(height: 24),
                  _buildKeypad(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (i) {
        final filled = i < _pin.length;
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? AppTheme.cooking : Colors.transparent,
            border: Border.all(color: filled ? AppTheme.cooking : Colors.white30, width: 2),
          ),
        );
      }),
    );
  }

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
                child: _KeyButton(label: key, onTap: () => _onKeyTap(key)),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

class _KeyButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _KeyButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isAction = label == '⌫' || label == 'C';
    return Material(
      color: isAction
          ? Colors.white.withValues(alpha: 0.07)
          : Colors.white.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: AppTheme.cooking.withValues(alpha: 0.3),
        child: SizedBox(
          width: 76,
          height: 64,
          child: Center(
            child: Text(label,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: isAction ? Colors.white54 : Colors.white)),
          ),
        ),
      ),
    );
  }
}
