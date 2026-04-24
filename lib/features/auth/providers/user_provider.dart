import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/token_storage_service.dart';

// User data model
class UserData {
  final int? id;
  final String? username;
  final String? firstName;
  final String? lastName;
  final String? fullName;
  final String? role;
  
  UserData({
    this.id,
    this.username,
    this.firstName,
    this.lastName,
    this.fullName,
    this.role,
  });
  
  String get displayName {
    if (fullName != null && fullName!.isNotEmpty) {
      return fullName!;
    }
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    if (firstName != null) {
      return firstName!;
    }
    return username ?? 'Foydalanuvchi';
  }
  
  String get displayRole {
    return role ?? 'Oshpaz';
  }
}

// Current user provider
final currentUserProvider = FutureProvider<UserData>((ref) async {
  final tokenStorage = TokenStorageService();
  
  final userId = await tokenStorage.getUserId();
  final username = await tokenStorage.getUsername();
  final firstName = await tokenStorage.getFirstName();
  final lastName = await tokenStorage.getLastName();
  final fullName = await tokenStorage.getFullName();
  final role = await tokenStorage.getRole();
  
  return UserData(
    id: userId,
    username: username,
    firstName: firstName,
    lastName: lastName,
    fullName: fullName,
    role: role,
  );
});
