import 'package:flutter_test/flutter_test.dart';
import 'package:attendance/utils/constants.dart';

void main() {
  group('Role Permissions Tests', () {
    test('Admin has all permissions', () {
      for (final permission in Permission.values) {
        expect(
          RolePermissions.hasPermission(
            UserTypes.admin,
            permission,
          ),
          isTrue,
        );
      }
    });

    test('Registrar can manage students', () {
      expect(
        RolePermissions.hasPermission(
          UserTypes.registrar,
          Permission.manageStudents,
        ),
        isTrue,
      );
    });

    test('Registrar cannot manage users', () {
      expect(
        RolePermissions.hasPermission(
          UserTypes.registrar,
          Permission.manageUsers,
        ),
        isFalse,
      );
    });

    test('Instructor can record attendance', () {
      expect(
        RolePermissions.hasPermission(
          UserTypes.instructor,
          Permission.recordAttendance,
        ),
        isTrue,
      );
    });

    test('Supervisor cannot edit attendance', () {
      expect(
        RolePermissions.hasPermission(
          UserTypes.supervisor,
          Permission.editAttendance,
        ),
        isFalse,
      );
    });

    test('Supervisor can view reports', () {
      expect(
        RolePermissions.hasPermission(
          UserTypes.supervisor,
          Permission.viewReports,
        ),
        isTrue,
      );
    });

    test('Unknown role has no permissions', () {
      expect(
        RolePermissions.getPermissions('unknown'),
        isEmpty,
      );
    });

    test('Admin has correct Arabic label', () {
      expect(
        UserTypes.label(UserTypes.admin),
        'مدير النظام',
      );
    });
  });
}