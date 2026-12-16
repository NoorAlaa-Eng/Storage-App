import 'package:flutter/material.dart';

import '../storage/data/activity_log_repository.dart';
import 'data/user_role_repository.dart';
import 'models/app_user.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({
    super.key,
    required this.repository,
    required this.currentUsername,
    required this.onRoleChanged,
  });

  final UserRoleRepository repository;
  final String currentUsername;
  final Future<void> Function(String username, UserRole role) onRoleChanged;

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  late Future<List<AppUser>> _users;
  String? _error;

  @override
  void initState() {
    super.initState();
    _users = widget.repository.getUsers();
  }

  Future<void> _reload() async {
    final users = widget.repository.getUsers();
    setState(() {
      _users = users;
      _error = null;
    });
    await users;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User roles'),
        actions: [
          IconButton(
            key: const Key('add-local-user'),
            tooltip: 'Add local user',
            onPressed: _addUser,
            icon: const Icon(Icons.person_add_alt_1),
          ),
        ],
      ),
      body: FutureBuilder<List<AppUser>>(
        future: _users,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _error ?? 'Could not load users: ${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final users = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Local demo users all sign in with password 123. '
                    'This role setup is for local testing, not production security.',
                  ),
                ),
              ),
              for (final user in users)
                Card(
                  child: ListTile(
                    leading: CircleAvatar(child: Icon(_iconFor(user.role))),
                    title: Text(user.username),
                    subtitle: Text(
                      user.username.toLowerCase() ==
                              widget.currentUsername.toLowerCase()
                          ? '${user.role.label} · You'
                          : user.role.label,
                    ),
                    trailing: DropdownButton<UserRole>(
                      key: Key('user-role-${user.username.toLowerCase()}'),
                      value: user.role,
                      onChanged:
                          user.username.toLowerCase() ==
                              widget.currentUsername.toLowerCase()
                          ? null
                          : (role) {
                              if (role != null) {
                                _changeRole(user.username, role);
                              }
                            },
                      items: [
                        for (final role in UserRole.values)
                          DropdownMenuItem(
                            value: role,
                            child: Text(role.label),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _addUser() async {
    final values = await showDialog<({String username, UserRole role})>(
      context: context,
      builder: (context) => const _AddLocalUserDialog(),
    );
    if (values == null || !mounted) return;
    await _changeRole(values.username, values.role);
  }

  Future<void> _changeRole(String username, UserRole role) async {
    try {
      await widget.onRoleChanged(username, role);
      if (!mounted) return;
      await _reload();
      if (mounted) _showMessage(context, 'Saved $username as ${role.label}.');
    } on UserRolePersistenceException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on ActivityLogPersistenceException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on ArgumentError catch (error) {
      if (mounted) {
        setState(() => _error = error.message?.toString() ?? 'Invalid user.');
      }
    }
  }

  IconData _iconFor(UserRole role) => switch (role) {
    UserRole.admin => Icons.admin_panel_settings_outlined,
    UserRole.manager => Icons.manage_accounts_outlined,
    UserRole.storekeeper => Icons.inventory_outlined,
    UserRole.viewer => Icons.visibility_outlined,
  };
}

class _AddLocalUserDialog extends StatefulWidget {
  const _AddLocalUserDialog();

  @override
  State<_AddLocalUserDialog> createState() => _AddLocalUserDialogState();
}

class _AddLocalUserDialogState extends State<_AddLocalUserDialog> {
  final _usernameController = TextEditingController();
  UserRole _role = UserRole.storekeeper;
  String? _error;

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add local user'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('new-local-username'),
            controller: _usernameController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Username',
              errorText: _error,
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<UserRole>(
            key: const Key('new-local-user-role'),
            initialValue: _role,
            decoration: const InputDecoration(labelText: 'Role'),
            items: [
              for (final role in UserRole.values)
                DropdownMenuItem(value: role, child: Text(role.label)),
            ],
            onChanged: (role) {
              if (role != null) setState(() => _role = role);
            },
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save-local-user'),
          onPressed: () {
            final username = _usernameController.text.trim();
            if (username.isEmpty) {
              setState(() => _error = 'Username is required.');
              return;
            }
            Navigator.pop(context, (username: username, role: _role));
          },
          child: const Text('Save user'),
        ),
      ],
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
