import 'package:flutter_test/flutter_test.dart';

import 'package:attendance/models/user.dart';
import 'package:attendance/utils/constants.dart';

void main() {
  const user = User(
    id: 1,
    username: 'admin1',
    passwordHash: 'test_hash_only',
    fullName: 'مدير النظام',
    email: 'admin@example.com',
    userType: UserTypes.admin,
    isActive: true,
    createdAt: '2026-12-08 10:00:00',
  );

  group('User Model Tests', () {
    test('User constructor works correctly', () {
      expect(user.id, 1);
      expect(user.username, 'admin1');
      expect(user.fullName, 'مدير النظام');
      expect(user.isActive, isTrue);
    });

    test('fromMap converts database row correctly', () {
      final result = User.fromMap({
        'id': 2,
        'username': 'teacher1',
        'password_hash': 'test_hash',
        'full_name': 'Test Instructor',
        'email': null,
        'user_type': 'instructor',
        'is_active': 1,
        'created_at': '2026-12-08 10:00:00',
      });

      expect(result.id, 2);
      expect(result.username, 'teacher1');
      expect(result.isInstructor, isTrue);
      expect(result.isActive, isTrue);
      expect(result.email, isNull);
    });

    test('toMap converts user correctly', () {
      final map = user.toMap();

      expect(map['id'], 1);
      expect(map['username'], 'admin1');
      expect(map['password_hash'], 'test_hash_only');
      expect(map['full_name'], 'مدير النظام');
      expect(map['user_type'], UserTypes.admin);
      expect(map['is_active'], 1);
    });

    test('Map round trip preserves user data', () {
      final restored = User.fromMap(user.toMap());

      expect(restored.toMap(), equals(user.toMap()));
    });

    test('New user omits generated database fields', () {
      const newUser = User(
        username: 'newuser',
        passwordHash: 'test_hash',
        fullName: 'New User',
        userType: UserTypes.registrar,
      );

      final map = newUser.toMap();

      expect(map.containsKey('id'), isFalse);
      expect(map.containsKey('created_at'), isFalse);
      expect(map['is_active'], 1);
    });

    test('copyWith updates selected attributes', () {
      final updated = user.copyWith(fullName: 'New Name', isActive: false);

      expect(updated.fullName, 'New Name');
      expect(updated.isActive, isFalse);
      expect(updated.username, user.username);
      expect(updated.id, user.id);

      expect(user.fullName, 'مدير النظام');
      expect(user.isActive, isTrue);
    });

    test('copyWith can remove an email address', () {
      final updated = user.copyWith(clearEmail: true);

      expect(updated.email, isNull);
      expect(user.email, 'admin@example.com');
    });

    test('Role getters work correctly', () {
      expect(user.isAdmin, isTrue);
      expect(user.isRegistrar, isFalse);
      expect(user.isInstructor, isFalse);
      expect(user.isSupervisor, isFalse);
    });

    test('Arabic role label is correct', () {
      expect(user.roleLabel, 'مدير النظام');
    });

    test('Active admin can manage users', () {
      expect(user.hasPermission(Permission.manageUsers), isTrue);
    });

    test('Inactive user has no permissions', () {
      final inactiveUser = user.copyWith(isActive: false);

      for (final permission in Permission.values) {
        expect(inactiveUser.hasPermission(permission), isFalse);
      }
    });

    test('toString does not expose password hash', () {
      expect(user.toString(), isNot(contains(user.passwordHash)));
    });
  });
}
