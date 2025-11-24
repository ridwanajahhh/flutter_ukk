import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ukk_flutter_ridwan/services/toko_service.dart';

class TokoSayaScreen extends StatefulWidget {
  const TokoSayaScreen({Key? key}) : super(key: key);

  @override
  _TokoSayaScreenState createState() => _TokoSayaScreenState();
}

class _TokoSayaScreenState extends State<TokoSayaScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _whatsappController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  Widget _logoWidget = Container(
    width: 120,
    height: 120,
    decoration: BoxDecoration(
      color: Colors.grey[300],
      borderRadius: BorderRadius.circular(15),
    ),
    child: const Icon(Icons.store, size: 70, color: Colors.grey),
  );

  @override
  void initState() {
    super.initState();
    _loadStoreData();
  }

  Future<void> _loadStoreData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString('store_name') ?? '';
      _descController.text = prefs.getString('store_desc') ?? '';
      _whatsappController.text = prefs.getString('store_whatsapp') ?? '';
      _addressController.text = prefs.getString('store_address') ?? '';
    });
  }

  void _pickLogo() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur pilih logo belum tersedia')),
    );
  }

  Future<void> _submitForm() async {
  if (_formKey.currentState?.validate() ?? false) {
    
    final res = await TokoService.tambahToko(
      nama: _nameController.text,
      deskripsi: _descController.text,
      whatsapp: _whatsappController.text,
      alamat: _addressController.text,
    );


    if (res["success"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Toko berhasil ditambahkan")),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res["message"] ?? "Gagal menyimpan toko")),
      );
    }
  }
}


  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _whatsappController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Toko'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 5,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // LOGO TOKO
                  GestureDetector(
                    onTap: _pickLogo,
                    child: _logoWidget,
                  ),
                  const SizedBox(height: 20),

                
                  TextFormField(
                    controller: _nameController,
                    decoration: _inputStyle('Nama Toko'),
                    validator: (value) =>
                        value!.isEmpty ? 'Mohon isi nama toko' : null,
                  ),
                  const SizedBox(height: 16),

                  // DESKRIPSI
                  TextFormField(
                    controller: _descController,
                    maxLines: 3,
                    decoration: _inputStyle('Deskripsi Toko'),
                    validator: (value) =>
                        value!.isEmpty ? 'Mohon isi deskripsi toko' : null,
                  ),
                  const SizedBox(height: 16),

                  // WHATSAPP
                  TextFormField(
                    controller: _whatsappController,
                    keyboardType: TextInputType.phone,
                    decoration: _inputStyle('Nomor WhatsApp'),
                    validator: (value) =>
                        value!.isEmpty ? 'Mohon isi nomor WhatsApp' : null,
                  ),
                  const SizedBox(height: 16),

               
                  TextFormField(
                    controller: _addressController,
                    maxLines: 2,
                    decoration: _inputStyle('Alamat Toko'),
                    validator: (value) =>
                        value!.isEmpty ? 'Mohon isi alamat toko' : null,
                  ),

                  const SizedBox(height: 30),

                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _submitForm,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Simpan',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      filled: true,
      fillColor: Colors.grey.shade100,
    );
  }
}
