import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Uncle Quiz App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const UserFormScreen(),
    );
  }
}

class UserModel {
  String name;
  String nationalId;
  String email;

  UserModel({
    required this.name,
    required this.nationalId,
    required this.email,
  });
}

// ==========================================
// 1. صفحة المستخدم (إدخال البيانات فقط)
// ==========================================
class UserFormScreen extends StatefulWidget {
  const UserFormScreen({super.key});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nationalIdController = TextEditingController();
  final _emailController = TextEditingController();

  final List<UserModel> _users = [];

  @override
  void dispose() {
    _nameController.dispose();
    _nationalIdController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submitUser() {
    if (!_formKey.currentState!.validate()) return;

    final user = UserModel(
      name: _nameController.text.trim(),
      nationalId: _nationalIdController.text.trim(),
      email: _emailController.text.trim(),
    );

    _users.add(user);

    // طباعة معلومات المستخدم في Debug Console
    debugPrint('========== NEW USER SUBMITTED ==========');
    debugPrint('Name       : ${user.name}');
    debugPrint('National ID: ${user.nationalId}');
    debugPrint('Email      : ${user.email}');
    debugPrint('Total Users: ${_users.length}');
    debugPrint('========================================');

    _nameController.clear();
    _nationalIdController.clear();
    _emailController.clear();
    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Information submitted successfully!'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _openAdminTable() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AdminUsersScreen(users: _users)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Registration'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            tooltip: 'Admin Panel (Users Table)',
            icon: const Icon(Icons.admin_panel_settings),
            onPressed: _openAdminTable,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Enter Your Information',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter your name'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nationalIdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'National ID',
                  prefixIcon: Icon(Icons.badge),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Please enter your national ID'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!value.contains('@')) {
                    return 'Enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submitUser,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Submit', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ==========================================
// 2. صفحة الإدارة (DataTable + Update + Delete)
// ==========================================
class AdminUsersScreen extends StatefulWidget {
  final List<UserModel> users;

  const AdminUsersScreen({super.key, required this.users});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  Future<void> _editUser(int index) async {
    final updatedUser = await showDialog<UserModel>(
      context: context,
      builder: (context) => _EditUserDialog(user: widget.users[index]),
    );

    if (updatedUser != null) {
      setState(() {
        widget.users[index] = updatedUser;
      });

      debugPrint('============= USER UPDATED =============');
      debugPrint('Row #      : ${index + 1}');
      debugPrint('Name       : ${updatedUser.name}');
      debugPrint('National ID: ${updatedUser.nationalId}');
      debugPrint('Email      : ${updatedUser.email}');
      debugPrint('========================================');
    }
  }

  void _confirmDelete(int index) {
    final deletedUser = widget.users[index];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text('Are you sure you want to delete "${deletedUser.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              setState(() {
                widget.users.removeAt(index);
              });

              debugPrint('============= USER DELETED =============');
              debugPrint('Name       : ${deletedUser.name}');
              debugPrint('National ID: ${deletedUser.nationalId}');
              debugPrint('Remaining  : ${widget.users.length}');
              debugPrint('========================================');

              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // زر إضافي لطباعة كامل الجدول دفعة واحدة في Debug Console
  void _printAllUsersToConsole() {
    debugPrint('============ ALL USERS TABLE ===========');
    if (widget.users.isEmpty) {
      debugPrint('Table is empty.');
    } else {
      for (int i = 0; i < widget.users.length; i++) {
        final u = widget.users[i];
        debugPrint('${i + 1} | ${u.name} | ${u.nationalId} | ${u.email}');
      }
    }
    debugPrint('========================================');

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Users table printed to Debug Console'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Users Table (${widget.users.length})'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            tooltip: 'Print Table to Debug Console',
            icon: const Icon(Icons.terminal),
            onPressed: _printAllUsersToConsole,
          ),
        ],
      ),
      body: widget.users.isEmpty
          ? const Center(
              child: Text(
                'No users submitted yet.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: WidgetStateProperty.all(
                    Colors.indigo.shade50,
                  ),
                  border: TableBorder.all(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  columns: const [
                    DataColumn(
                      label: Text(
                        '#',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Full Name',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'National ID',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Email',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Actions',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                  rows: List.generate(widget.users.length, (index) {
                    final user = widget.users[index];
                    return DataRow(
                      cells: [
                        DataCell(Text('${index + 1}')),
                        DataCell(Text(user.name)),
                        DataCell(Text(user.nationalId)),
                        DataCell(Text(user.email)),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Update',
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.orange,
                                ),
                                onPressed: () => _editUser(index),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () => _confirmDelete(index),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
    );
  }
}

// نافذة تعديل بيانات المستخدم
class _EditUserDialog extends StatefulWidget {
  final UserModel user;

  const _EditUserDialog({required this.user});

  @override
  State<_EditUserDialog> createState() => _EditUserDialogState();
}

class _EditUserDialogState extends State<_EditUserDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _nationalIdController;
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _nationalIdController = TextEditingController(text: widget.user.nationalId);
    _emailController = TextEditingController(text: widget.user.email);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nationalIdController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update User'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              TextFormField(
                controller: _nationalIdController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'National ID'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Enter a valid email'
                    : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(
                context,
                UserModel(
                  name: _nameController.text.trim(),
                  nationalId: _nationalIdController.text.trim(),
                  email: _emailController.text.trim(),
                ),
              );
            }
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
