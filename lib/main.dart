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
      title: 'Users Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const UserFormScreen(),
    );
  }
}

// 1. كلاس يمثل بيانات المستخدم الواحد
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
  final _scrollController = ScrollController();

  // 2. القائمة اللي رح ينعرض منها الـ Grid
  final List<UserModel> _users = [];

  // إذا كانت null يعني بنضيف جديد، وإذا فيها رقم يعني بنعدّل المستخدم اللي بهاض الـ index
  int? _editingIndex;

  @override
  void dispose() {
    _nameController.dispose();
    _nationalIdController.dispose();
    _emailController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // إضافة مستخدم جديد أو حفظ التعديل
  void _saveUser() {
    if (!_formKey.currentState!.validate()) return;

    final user = UserModel(
      name: _nameController.text.trim(),
      nationalId: _nationalIdController.text.trim(),
      email: _emailController.text.trim(),
    );

    final isUpdating = _editingIndex != null;

    setState(() {
      if (isUpdating) {
        _users[_editingIndex!] = user;
        _editingIndex = null;
      } else {
        _users.add(user);
      }
    });

    _clearForm();
    FocusScope.of(context).unfocus(); // تسكير الكيبورد

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isUpdating ? 'User updated successfully' : 'User added successfully',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // تحميل بيانات مستخدم في الفورم لتعديله
  void _startEdit(int index) {
    final user = _users[index];
    _nameController.text = user.name;
    _nationalIdController.text = user.nationalId;
    _emailController.text = user.email;

    setState(() {
      _editingIndex = index;
    });

    // نرجع لأعلى الصفحة عشان المستخدم يشوف الفورم جاهز للتعديل
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  // إلغاء وضع التعديل وتنظيف الحقول
  void _clearForm() {
    _nameController.clear();
    _nationalIdController.clear();
    _emailController.clear();
    setState(() {
      _editingIndex = null;
    });
  }

  // حذف مستخدم مع رسالة تأكيد
  void _confirmDelete(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete User'),
        content: Text(
          'Are you sure you want to delete "${_users[index].name}"?',
        ),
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
                if (_editingIndex == index) {
                  _editingIndex = null;
                  _nameController.clear();
                  _nationalIdController.clear();
                  _emailController.clear();
                } else if (_editingIndex != null && index < _editingIndex!) {
                  _editingIndex = _editingIndex! - 1;
                }
                _users.removeAt(index);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('User deleted'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editingIndex != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Users Management'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- قسم إدخال وتعديل البيانات ---
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        isEditing ? 'Update User' : 'Add New User',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter the name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nationalIdController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'National ID',
                          prefixIcon: Icon(Icons.badge),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter the national ID';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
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
                            return 'Please enter the email';
                          }
                          if (!value.contains('@')) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: _saveUser,
                              icon: Icon(isEditing ? Icons.save : Icons.add),
                              label: Text(
                                isEditing ? 'Update User' : 'Add User',
                                style: const TextStyle(fontSize: 16),
                              ),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                backgroundColor: isEditing
                                    ? Colors.orange
                                    : Colors.indigo,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ),
                          if (isEditing) ...[
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: _clearForm,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                  horizontal: 16,
                                ),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // --- عنوان قسم العرض ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Users Grid',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Chip(label: Text('Total: ${_users.length}')),
              ],
            ),
            const SizedBox(height: 10),

            // --- قسم الـ Grid ---
            if (_users.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'No users added yet. Fill the form above to add one.',
                    style: TextStyle(color: Colors.grey, fontSize: 15),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _users.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // عدد الأعمدة بالشبكة
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 190, // ارتفاع ثابت للبطاقة لمنع الـ Overflow
                ),
                itemBuilder: (context, index) {
                  final user = _users[index];
                  final isSelectedForEdit = _editingIndex == index;

                  return Card(
                    elevation: isSelectedForEdit ? 4 : 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: isSelectedForEdit
                          ? const BorderSide(color: Colors.orange, width: 2)
                          : BorderSide.none,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const CircleAvatar(
                                radius: 14,
                                child: Icon(Icons.person, size: 16),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  user.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'ID: ${user.nationalId}',
                            style: const TextStyle(fontSize: 13),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            user.email,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[700],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const Spacer(),
                          const Divider(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                tooltip: 'Update',
                                icon: const Icon(
                                  Icons.edit,
                                  color: Colors.orange,
                                ),
                                visualDensity: VisualDensity.compact,
                                onPressed: () => _startEdit(index),
                              ),
                              IconButton(
                                tooltip: 'Delete',
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                visualDensity: VisualDensity.compact,
                                onPressed: () => _confirmDelete(index),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
