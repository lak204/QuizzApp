import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _name;
  String? _email;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Giả sử bạn lấy dữ liệu người dùng hiện tại từ Provider hoặc Service
    // Gán _name, _email nếu cần
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                initialValue: _name,
                decoration: const InputDecoration(labelText: 'Name'),
                onChanged: (val) => _name = val,
                validator: (val) => val == null || val.isEmpty ? 'Please enter a name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                initialValue: _email,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                onChanged: (val) => _email = val,
                validator: (val) => val == null || val.isEmpty ? 'Please enter an email' : null,
              ),
              // Optional: Field chọn avatar...
              const SizedBox(height: 24),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _handleSave,
                  child: _saving ? const CircularProgressIndicator() : const Text('Save'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _saving = true; _error = null; });
    try {
      // TODO: Update profile API/service tại đây
      await Future.delayed(const Duration(seconds: 1)); // Mô phỏng API
      if (mounted) {
        Navigator.pop(context); // Trả kết quả về cho ProfileTab (route pop)
      }
    } catch (e) {
      setState(() { _error = 'Failed to update profile'; });
    } finally { setState(() { _saving = false; }); }
  }
}
