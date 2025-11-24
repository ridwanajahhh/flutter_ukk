import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'toko_saya_screen.dart';

class TokoScreen extends StatefulWidget {
  const TokoScreen({Key? key}) : super(key: key);

  @override
  _TokoScreenState createState() => _TokoScreenState();
}

class _TokoScreenState extends State<TokoScreen> {
  String? _storeName;
  String? _storeDesc;
  String? _storeWhatsapp;
  String? _storeAddress;

  @override
  void initState() {
    super.initState();
    _loadStore();
  }

  Future<void> _loadStore() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _storeName = prefs.getString('store_name');
      _storeDesc = prefs.getString('store_desc');
      _storeWhatsapp = prefs.getString('store_whatsapp');
      _storeAddress = prefs.getString('store_address');
    });
  }

  void _navigateToAddEditStore() async {
    // Navigate and reload store data after returning
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TokoSayaScreen()),
    );
    _loadStore();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Toko'),
      ),
      body: _storeName == null || _storeName!.isEmpty
          ? Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add),
                label: const Text('Tambah Toko'),
                onPressed: _navigateToAddEditStore,
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _storeName ?? '',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _storeDesc ?? '',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text('WhatsApp: ${_storeWhatsapp ?? '-'}'),
                  const SizedBox(height: 8),
                  Text('Alamat: ${_storeAddress ?? '-'}'),
                  const Spacer(),
                  Center(
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.edit),
                      label: const Text('Edit Toko'),
                      onPressed: _navigateToAddEditStore,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
