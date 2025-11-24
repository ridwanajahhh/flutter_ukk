import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  TextEditingController? _nameController;
  TextEditingController? _usernameController;
  TextEditingController? _emailController;
  TextEditingController? _contactController;

  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
  final prefs = await SharedPreferences.getInstance();
  final token = prefs.getString('token');

  if (token == null) {
    setState(() {
      _errorMessage = 'User not logged in.';
      _isLoading = false;
    });
    return;
  }

  try {
    final response = await ApiService.fetchProfile(token);

    // Jika API nested: { success:true, user:{...} }
    final data = response['user'] ?? response;

    _nameController =
        TextEditingController(text: data['name'] ?? data['nama'] ?? '');
    _usernameController =
        TextEditingController(text: data['username'] ?? '');
    _emailController =
        TextEditingController(text: data['email'] ?? '');
    _contactController = TextEditingController(
        text: data['contact'] ??
            data['no_hp'] ??
            data['telepon'] ??
            data['no_wa'] ??
            '');

    setState(() {
      _isLoading = false;
    });
  } catch (e) {
    setState(() {
      _errorMessage = 'Failed to load profile: $e';
      _isLoading = false;
    });
  }
}


  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token == null) {
      setState(() {
        _errorMessage = 'User not logged in.';
      });
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
      _successMessage = null;
    });

    final profileData = {
      'name': _nameController!.text,
      'username': _usernameController!.text,
      'email': _emailController!.text,
      'contact': _contactController!.text,
    };

    try {
      await ApiService.updateProfile(token, profileData);
      setState(() {
        _successMessage = 'Profile updated successfully.';
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to update profile.';
      });
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Pengguna'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple, Colors.purpleAccent],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? Center(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  )
                : (_nameController == null ||
                        _usernameController == null ||
                        _emailController == null ||
                        _contactController == null)
                    ? const Center(
                        child: Text(
                          'Tidak ada data profil',
                          style: TextStyle(color: Colors.white, fontSize: 18),
                        ),
                      )
                    : Form(
                        key: _formKey,
                        child: ListView(
                          children: [
                            if (_successMessage != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16.0),
                                child: Text(
                                  _successMessage!,
                                  style: const TextStyle(
                                      color: Colors.greenAccent, fontSize: 16),
                                ),
                              ),
                            TextFormField(
                              controller: _nameController,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                labelText: 'Name',
                                labelStyle: TextStyle(color: Colors.white70),
                                enabledBorder: UnderlineInputBorder(
                                    borderSide:
                                        BorderSide(color: Colors.white54)),
                                focusedBorder: UnderlineInputBorder(
                                    borderSide:
                                        BorderSide(color: Colors.white)),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your name';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _usernameController,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                labelText: 'Username',
                                labelStyle: TextStyle(color: Colors.white70),
                                enabledBorder: UnderlineInputBorder(
                                    borderSide:
                                        BorderSide(color: Colors.white54)),
                                focusedBorder: UnderlineInputBorder(
                                    borderSide:
                                        BorderSide(color: Colors.white)),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your username';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _emailController,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                labelStyle: TextStyle(color: Colors.white70),
                                enabledBorder: UnderlineInputBorder(
                                    borderSide:
                                        BorderSide(color: Colors.white54)),
                                focusedBorder: UnderlineInputBorder(
                                    borderSide:
                                        BorderSide(color: Colors.white)),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your email';
                                }
                                if (!RegExp(r'^[^@]+@[^@]+\.[^@]+')
                                    .hasMatch(value)) {
                                  return 'Please enter a valid email';
                                }
                                return null;
                              },
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _contactController,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                labelText: 'Contact',
                                labelStyle: TextStyle(color: Colors.white70),
                                enabledBorder: UnderlineInputBorder(
                                    borderSide:
                                        BorderSide(color: Colors.white54)),
                                focusedBorder: UnderlineInputBorder(
                                    borderSide:
                                        BorderSide(color: Colors.white)),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter your contact details';
                                }
                                return null;
                              },
                              keyboardType: TextInputType.phone,
                                  ),
                                  const SizedBox(height: 32),
                                  _isSaving
                                      ? const Center(
                                          child: CircularProgressIndicator())
                                      : Column(
                                          children: [
                                            ElevatedButton(
                                              onPressed: _saveProfile,
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.deepPurple,
                                                padding: const EdgeInsets.symmetric(
                                                    vertical: 16),
                                              ),
                                              child: const Text(
                                                'Simpan',
                                                style: TextStyle(fontSize: 18),
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            ElevatedButton.icon(
                                              icon: const Icon(Icons.store),
                                              label: const Text('Kelola Toko'),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.deepPurple,
                                                padding: const EdgeInsets.symmetric(
                                                    vertical: 16, horizontal: 20),
                                              ),
                                              onPressed: () {
                                                Navigator.pushNamed(context, '/toko');
                                              },
                                            ),
                                          ],
                                        ),
                                ],
                              ),
                            ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController?.dispose();
    _usernameController?.dispose();
    _emailController?.dispose();
    _contactController?.dispose();
    super.dispose();
  }
}
