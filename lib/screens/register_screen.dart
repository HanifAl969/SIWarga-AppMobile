import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameC = TextEditingController();
  final _houseC = TextEditingController();
  final _ktpC = TextEditingController();
  final _kkC = TextEditingController();
  final _passC = TextEditingController();
  final _confirmC = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  String _blok = 'A';
  String? _housePhoto;
  bool _loading = false;

  final _blokList = ['A', 'B', 'C', 'D'];

  @override
  void dispose() {
    _nameC.dispose();
    _houseC.dispose();
    _ktpC.dispose();
    _kkC.dispose();
    _passC.dispose();
    _confirmC.dispose();
    super.dispose();
  }

  Future<void> _pickHousePhoto() async {
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pilih Foto Rumah'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source != null) {
      final picked = await _picker.pickImage(source: source, maxWidth: 1024);
      if (picked != null) {
        setState(() => _housePhoto = picked.path);
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final userProv = context.read<UserProvider>();
      final error = await userProv.register(
        _nameC.text.trim(),
        _houseC.text.trim(),
        _blok,
        _ktpC.text.trim(),
        _kkC.text.trim(),
        _passC.text,
        housePhoto: _housePhoto,
      );
      if (!mounted) return;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error), behavior: SnackBarBehavior.floating),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Akun terdaftar! Tunggu verifikasi RT/RW.'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun Baru')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameC,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Masukkan nama' : null,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _houseC,
                      decoration: const InputDecoration(
                        labelText: 'Nomor Rumah',
                        prefixIcon: Icon(Icons.home),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Masukkan nomor rumah'
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField(
                      initialValue: _blok,
                      items: _blokList
                          .map((b) =>
                              DropdownMenuItem(value: b, child: Text('Blok $b')))
                          .toList(),
                      onChanged: (v) => setState(() => _blok = v!),
                      decoration: const InputDecoration(
                        labelText: 'Blok',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ktpC,
                decoration: const InputDecoration(
                  labelText: 'No. KTP',
                  hintText: '16 digit nomor KTP',
                  prefixIcon: Icon(Icons.badge),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                maxLength: 16,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Masukkan No. KTP';
                  if (v.trim().length < 16) return 'KTP harus 16 digit';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _kkC,
                decoration: const InputDecoration(
                  labelText: 'No. KK',
                  hintText: '16 digit nomor KK',
                  prefixIcon: Icon(Icons.folder),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                maxLength: 16,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Masukkan No. KK';
                  if (v.trim().length < 16) return 'KK harus 16 digit';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Text('Foto Rumah', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              if (_housePhoto != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    File(_housePhoto!),
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => setState(() => _housePhoto = null),
                  icon: const Icon(Icons.delete),
                  label: const Text('Hapus foto'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                ),
              ] else ...[
                OutlinedButton.icon(
                  onPressed: _pickHousePhoto,
                  icon: const Icon(Icons.add_photo_alternate),
                  label: const Text('Upload Foto Rumah'),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _passC,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (v) {
                  if (v == null || v.length < 6) return 'Minimal 6 karakter';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _confirmC,
                decoration: const InputDecoration(
                  labelText: 'Konfirmasi Password',
                  prefixIcon: Icon(Icons.lock_outline),
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
                validator: (v) =>
                    v != _passC.text ? 'Password tidak cocok' : null,
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: _loading ? null : _submit,
                icon: _loading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.person_add),
                label: Text(_loading ? 'Mendaftar...' : 'Daftar'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
