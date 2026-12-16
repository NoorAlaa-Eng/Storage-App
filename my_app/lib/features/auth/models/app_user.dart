enum UserRole { admin, manager, storekeeper, viewer }

extension UserRoleLabel on UserRole {
  String get label => switch (this) {
    UserRole.admin => 'Admin',
    UserRole.manager => 'Manager',
    UserRole.storekeeper => 'Storekeeper',
    UserRole.viewer => 'Viewer',
  };

  bool get canManageUsers => this == UserRole.admin;
  bool get canManageInventory =>
      this == UserRole.admin || this == UserRole.manager;
  bool get canManageLocations => canManageInventory;
  bool get canManageContacts => canManageInventory;
  bool get canRecordMovements => this != UserRole.viewer;
  bool get canManageCounts => this != UserRole.viewer;
  bool get canScanItems => this != UserRole.viewer;
}

class AppUser {
  const AppUser({required this.username, required this.role});

  final String username;
  final UserRole role;

  AppUser copyWith({UserRole? role}) =>
      AppUser(username: username, role: role ?? this.role);
}
