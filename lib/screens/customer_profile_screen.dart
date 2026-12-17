// screens/customer_profile_screen.dart
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'login_screen.dart';

class CustomerProfileScreen extends StatefulWidget {
  final VoidCallback onChanged;

  const CustomerProfileScreen({
    super.key,
    required this.onChanged,
  });

  @override
  State<CustomerProfileScreen> createState() =>
      _CustomerProfileScreenState();
}

class _CustomerProfileScreenState extends State<CustomerProfileScreen> {
  String userName = 'Pelanggan';
  String userEmail = '';
  String? profileImage;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      userName = prefs.getString('profile_name') ?? 'Pelanggan';
      userEmail = prefs.getString('profile_email') ?? '';
      profileImage = prefs.getString('profile_image');
      isLoading = false;
    });
  }

  Future<void> changePhoto() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.image,
      );

      if (result.isEmpty) return;

      final selectedFile = result.first;
      final selectedPath = selectedFile.path;

      if (selectedPath == null) {
        showMessage('File gambar tidak dapat dibaca.');
        return;
      }

      final directory = await getApplicationSupportDirectory();

      final extension = selectedFile.name.contains('.')
          ? selectedFile.name.split('.').last
          : 'jpg';

      final newPath =
          '${directory.path}/customer_profile_photo.$extension';

      final savedFile = await File(selectedPath).copy(newPath);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image', savedFile.path);

      if (!mounted) return;

      setState(() {
        profileImage = savedFile.path;
      });

      widget.onChanged();

      showMessage('Foto profil berhasil diperbarui.');
    } catch (e) {
      showMessage('Gagal mengubah foto profil: $e');
    }
  }

  Future<void> changeName() async {
    final controller = TextEditingController(text: userName);

    final newName = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ubah Nama'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Nama pelanggan',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, controller.text.trim());
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (newName == null || newName.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('profile_name', newName);

    if (!mounted) return;

    setState(() {
      userName = newName;
    });

    widget.onChanged();

    showMessage('Nama berhasil diperbarui.');
  }

  Future<void> logout() async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Keluar'),
          content: const Text(
            'Apakah kamu yakin ingin keluar dari akun?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );

    if (confirmation != true) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token');
    await prefs.remove('role');
    await prefs.remove('profile_name');
    await prefs.remove('profile_email');

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Widget buildProfilePhoto() {
    final hasPhoto = profileImage != null &&
        profileImage!.isNotEmpty &&
        File(profileImage!).existsSync();

    return CircleAvatar(
      radius: 55,
      backgroundColor: Colors.blue.shade100,
      backgroundImage: hasPhoto
          ? FileImage(File(profileImage!))
          : null,
      child: hasPhoto
          ? null
          : const Icon(
              Icons.person,
              size: 60,
              color: Colors.blue,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 30),
          children: [
            const Text(
              'Profil Saya',
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            Center(
              child: Column(
                children: [
                  buildProfilePhoto(),

                  const SizedBox(height: 15),

                  Text(
                    userName,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    userEmail.isEmpty
                        ? 'Email belum tersedia'
                        : userEmail,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Pelanggan',
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  OutlinedButton.icon(
                    onPressed: changePhoto,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Ubah Foto'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Card(
              elevation: 0,
              color: Colors.white,
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.person_outline,
                      color: Colors.blue,
                    ),
                    title: const Text('Nama Lengkap'),
                    subtitle: Text(userName),
                    trailing: const Icon(Icons.edit),
                    onTap: changeName,
                  ),

                  const Divider(height: 1),

                  ListTile(
                    leading: const Icon(
                      Icons.email_outlined,
                      color: Colors.blue,
                    ),
                    title: const Text('Email'),
                    subtitle: Text(
                      userEmail.isEmpty
                          ? 'Belum tersedia'
                          : userEmail,
                    ),
                  ),

                  const Divider(height: 1),

                  const ListTile(
                    leading: Icon(
                      Icons.verified_user_outlined,
                      color: Colors.blue,
                    ),
                    title: Text('Jenis Akun'),
                    subtitle: Text('Pelanggan'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: logout,
                icon: const Icon(Icons.logout),
                label: const Text(
                  'Keluar dari Akun',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}