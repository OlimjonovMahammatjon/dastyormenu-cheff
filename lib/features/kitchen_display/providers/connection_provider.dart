import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Mock online/offline toggle — starts as online.
final isOnlineProvider = StateProvider<bool>((ref) => true);
