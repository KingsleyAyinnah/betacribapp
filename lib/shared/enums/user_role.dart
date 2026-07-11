enum UserRole {
  tenant,
  agent,
  landlord,
  admin;

  static UserRole fromString(String role) {
    switch (role.toLowerCase()) {
      case 'tenant':
        return UserRole.tenant;
      case 'agent':
        return UserRole.agent;
      case 'landlord':
        return UserRole.landlord;
      case 'admin':
        return UserRole.admin;
      default:
        return UserRole.tenant;
    }
  }

  String get nameString {
    switch (this) {
      case UserRole.tenant:
        return 'Tenant';
      case UserRole.agent:
        return 'Agent';
      case UserRole.landlord:
        return 'Landlord';
      case UserRole.admin:
        return 'Admin';
    }
  }
}
