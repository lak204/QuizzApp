import 'package:flutter/material.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _newPass;
  String? _error;
  bool _changing = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Change Password')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Current Password'),
                obscureText: true,
                validator: (val) => val == null || val.isEmpty ? 'Enter current password' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'New Password'),
                obscureText: true,
                onChanged: (val) => _newPass = val,
                validator: (val) => val == null || val.length < 6 ? 'Password >= 6 ký tự' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Confirm New Password'),
                obscureText: true,
                validator: (val) => val != _newPass ? 'Mật khẩu nhập lại không khớp' : null,
              ),
              const SizedBox(height: 24),
              if (_error != null)
                Text(_error!, style: const TextStyle(color: Colors.red)),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _changing ? null : _handleChange,
                  child: _changing ? const CircularProgressIndicator() : const Text('Change Password'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleChange() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _changing = true; _error = null; });
    try {
      // TODO: Gọi API thay đổi password thật sự
      await Future.delayed(const Duration(seconds: 1)); // Demo
      if(mounted) Navigator.pop(context);
    } catch (e) {
      setState(() { _error = 'Failed to change password'; });
    } finally { setState(() { _changing = false; }); }
  }
}
