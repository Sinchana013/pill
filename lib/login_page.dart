import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class FaceLoginPage extends StatefulWidget {
  @override
  _FaceLoginPageState createState() => _FaceLoginPageState();
}

class _FaceLoginPageState extends State<FaceLoginPage> {
  final TextEditingController _nameController = TextEditingController();
  File? _image;
  bool _loading = false;

  final String registerUrl = "https://YOUR_NGROK_URL.ngrok-free.app/register_face"; // Flask endpoint

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);
    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
    }
  }

  Future<void> _registerFace() async {
    if (_image == null || _nameController.text.isEmpty) return;

    setState(() => _loading = true);

    var request = http.MultipartRequest('POST', Uri.parse(registerUrl));
    request.fields['user_id'] = _nameController.text.trim();
    request.files.add(await http.MultipartFile.fromPath('image', _image!.path));
    var response = await request.send();

    if (response.statusCode == 200) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', _nameController.text.trim());
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to register face.")),
      );
    }

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Face Login")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: _loading
              ? CircularProgressIndicator()
              : Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _nameController,
                decoration: InputDecoration(labelText: "Enter Name"),
              ),
              SizedBox(height: 20),
              _image == null
                  ? Text("No Image Selected")
                  : Image.file(_image!, height: 150),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _pickImage,
                child: Text("Capture Face"),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _registerFace,
                child: Text("Register & Continue"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
