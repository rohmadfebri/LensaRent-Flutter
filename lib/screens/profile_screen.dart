// screens/profile_screen.dart
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_data.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback onChanged;

  const ProfileScreen({
    super.key,
    required this.onChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool loading = false;

  // ==============================
  // UBAH FOTO PROFIL
  // ==============================

  Future<void> changePhoto() async {
    try {
      final pickedFile = await FilePicker.pickFile(
        type: FileType.image,
      );

      if (pickedFile == null || pickedFile.path == null) {
        return;
      }

      setState(() {
        loading = true;
      });

      final source = File(pickedFile.path!);

      final directory = await getApplicationSupportDirectory();

      final extension = pickedFile.extension ?? 'jpg';

      final destination = File(
        '${directory.path}/profile_photo.$extension',
      );

      await source.copy(destination.path);

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
        'profile_image',
        destination.path,
      );

      AppData.profileImage = destination.path;

      if (!mounted) return;

      setState(() {
        loading = false;
      });

      widget.onChanged();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto profil berhasil disimpan'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan foto: $e'),
        ),
      );
    }
  }

  // ==============================
  // UBAH NAMA PROFIL
  // ==============================

  Future<void> changeName() async {
    final controller = TextEditingController(
      text: AppData.userName,
    );

    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Ubah Nama Profil'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama pengguna',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              final newName = controller.text.trim();

              if (newName.isEmpty) return;

              AppData.userName = newName;

              final prefs =
                  await SharedPreferences.getInstance();

              await prefs.setString(
                'profile_name',
                newName,
              );

              if (!mounted) return;

              setState(() {});

              widget.onChanged();

              if (dialogContext.mounted) {
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    controller.dispose();
  }

  // ==============================
  // FOTO PROFIL
  // ==============================

  Widget profilePhoto() {
    final path = AppData.profileImage;

    final hasPhoto = path != null &&
        File(path).existsSync();

    return CircleAvatar(
      radius: 55,
      backgroundColor: const Color(0xFFEAF0FF),
      backgroundImage: hasPhoto
          ? FileImage(File(path))
          : null,
      child: hasPhoto
          ? null
          : const Icon(
              Icons.person,
              color: Color(0xFF4169F5),
              size: 60,
            ),
    );
  }

  // ==============================
  // TAMPILAN PROFIL
  // ==============================

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(19),
          ),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  profilePhoto(),

                  Container(
                    decoration: const BoxDecoration(
                      color: Color(0xFF4169F5),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      onPressed: loading ? null : changePhoto,
                      icon: loading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(
                              Icons.camera_alt,
                              color: Colors.white,
                              size: 19,
                            ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              Text(
                AppData.userName,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 5),

              const Text(
                AppData.email,
                style: TextStyle(
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 13),

              OutlinedButton.icon(
                onPressed: loading ? null : changePhoto,
                icon: const Icon(
                  Icons.photo_library_outlined,
                ),
                label: const Text('Ubah Foto Profil'),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          'Informasi Akun',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.person_outline,
                  color: Color(0xFF4169F5),
                ),
                title: const Text('Nama Pengguna'),
                subtitle: Text(AppData.userName),
                trailing: IconButton(
                  onPressed: changeName,
                  icon: const Icon(
                    Icons.edit_outlined,
                  ),
                ),
              ),

              const Divider(
                height: 1,
                indent: 55,
              ),

              const ListTile(
                leading: Icon(
                  Icons.email_outlined,
                  color: Color(0xFF4169F5),
                ),
                title: Text('Email'),
                subtitle: Text(AppData.email),
              ),

              const Divider(
                height: 1,
                indent: 55,
              ),

              const ListTile(
                leading: Icon(
                  Icons.verified_user_outlined,
                  color: Color(0xFF4169F5),
                ),
                title: Text('Hak Akses'),
                subtitle: Text('Administrator'),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE5484D),
              padding: const EdgeInsets.all(14),
            ),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Keluar dari Akun'),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}