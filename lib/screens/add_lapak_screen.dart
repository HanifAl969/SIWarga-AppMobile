import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/lapak_model.dart';
import '../providers/auth_provider.dart';
import '../providers/lapak_provider.dart';

class AddLapakScreen extends StatefulWidget {
  final LapakModel? lapak;

  const AddLapakScreen({super.key, this.lapak});

  @override
  State<AddLapakScreen> createState() => _AddLapakScreenState();
}

class _AddLapakScreenState extends State<AddLapakScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessC = TextEditingController();
  final _ownerC = TextEditingController();
  final _descC = TextEditingController();
  final _phoneC = TextEditingController();
  final _openHoursC = TextEditingController();
  final _addressC = TextEditingController();
  final _picker = ImagePicker();
  List<String> _imagePaths = [];
  String _category = 'Kuliner';
  bool _loading = false;

  final _categories = [
    'Kuliner',
    'Fashion',
    'Jasa',
    'Elektronik',
    'Pertanian',
    'Lainnya',
  ];

  bool get _isEditing => widget.lapak != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final l = widget.lapak!;
      _businessC.text = l.businessName;
      _ownerC.text = l.ownerName;
      _descC.text = l.description;
      _phoneC.text = l.phone;
      _openHoursC.text = l.openHours;
      _addressC.text = l.address;
      _category = l.category;
      _imagePaths = List.from(l.imagePaths);
    }
  }

  @override
  void dispose() {
    _businessC.dispose();
    _ownerC.dispose();
    _descC.dispose();
    _phoneC.dispose();
    _openHoursC.dispose();
    _addressC.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Pilih sumber foto'),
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
        setState(() => _imagePaths.add(picked.path));
      }
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      if (_isEditing) {
        final updated = LapakModel(
          id: widget.lapak!.id,
          userId: widget.lapak!.userId,
          userName: widget.lapak!.userName,
          businessName: _businessC.text.trim(),
          ownerName: _ownerC.text.trim(),
          description: _descC.text.trim(),
          phone: _phoneC.text.trim(),
          category: _category,
          openHours: _openHoursC.text.trim(),
          address: _addressC.text.trim(),
          imagePaths: _imagePaths,
          createdAt: widget.lapak!.createdAt,
        );
        await context.read<LapakProvider>().updateLapak(updated);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lapak berhasil diperbarui'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true);
      } else {
        final auth = context.read<AuthProvider>();
        await context.read<LapakProvider>().addLapak(
              LapakModel(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                userId: auth.userId,
                userName: auth.userName,
                businessName: _businessC.text.trim(),
                ownerName: _ownerC.text.trim(),
                description: _descC.text.trim(),
                phone: _phoneC.text.trim(),
                category: _category,
                openHours: _openHoursC.text.trim(),
                address: _addressC.text.trim(),
                imagePaths: _imagePaths,
                createdAt:
                    DateFormat('d MMMM yyyy').format(DateTime.now()),
              ),
            );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Lapak berhasil ditambahkan'),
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
      appBar: AppBar(
          title: Text(_isEditing ? 'Edit Lapak' : 'Buka Lapak')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _businessC,
                decoration: const InputDecoration(
                  labelText: 'Nama Usaha',
                  prefixIcon: Icon(Icons.store),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Masukkan nama usaha'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _ownerC,
                decoration: const InputDecoration(
                  labelText: 'Nama Pemilik',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Masukkan nama pemilik'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descC,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Masukkan deskripsi'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneC,
                decoration: const InputDecoration(
                  labelText: 'Nomor Telepon',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Masukkan nomor telepon'
                    : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField(
                initialValue: _category,
                items: _categories
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _category = v!),
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _openHoursC,
                decoration: const InputDecoration(
                  labelText: 'Jam Buka',
                  hintText: 'Contoh: 08:00 - 21:00',
                  prefixIcon: Icon(Icons.access_time),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Masukkan jam buka'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressC,
                decoration: const InputDecoration(
                  labelText: 'Alamat',
                  hintText: 'Contoh: Rumah No. 12',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Masukkan alamat'
                    : null,
              ),
              const SizedBox(height: 20),
              Text('Foto Usaha', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              if (_imagePaths.isNotEmpty) ...[
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _imagePaths.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      return Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              File(_imagePaths[index]),
                              width: 100,
                              height: 100,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 4,
                            right: 4,
                            child: GestureDetector(
                              onTap: () => setState(
                                  () => _imagePaths.removeAt(index)),
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.black54,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(4),
                                child: const Icon(
                                  Icons.close,
                                  size: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
              ],
              OutlinedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.add_photo_alternate),
                label: const Text('Tambah Foto'),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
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
                      : const Icon(Icons.save),
                  label: Text(_loading
                      ? 'Menyimpan...'
                      : (_isEditing ? 'Perbarui' : 'Simpan')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
