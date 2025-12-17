import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final user = FirebaseAuth.instance.currentUser;
  String? profileUrl;
  File? _imageFile;

  // Controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _sexController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _dobController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final TextEditingController _academicYearController = TextEditingController();
  final TextEditingController _parentNameController = TextEditingController();
  final TextEditingController _parentNumberController = TextEditingController();
  final TextEditingController _parentMailController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    if (user == null) return;

    final doc = await FirebaseFirestore.instance.collection('students').doc(user!.uid).get();

    if (doc.exists && doc.data() != null) {
      final data = doc.data()!;
      setState(() {
        profileUrl = data['profileUrl'];
        _nameController.text = data['name'] ?? '';
        _ageController.text = data['age']?.toString() ?? '';
        _sexController.text = data['sex'] ?? '';
        _phoneController.text = data['phone'] ?? '';
        _emailController.text = data['email'] ?? '';
        _dobController.text = data['dob'] ?? '';
        _cityController.text = data['address']?['city'] ?? '';
        _stateController.text = data['address']?['state'] ?? '';
        _pinController.text = data['address']?['pin'] ?? '';
        _academicYearController.text = data['academicYear'] ?? '';
        _parentNameController.text = data['parentName'] ?? '';
        _parentNumberController.text = data['parentNumber'] ?? '';
        _parentMailController.text = data['parentMail'] ?? '';
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  Future<String?> _uploadImage(File file) async {
    try {
      final storageRef = FirebaseStorage.instance.ref().child("users/${user!.uid}/profilePic.jpg");
      await storageRef.putFile(file);
      return await storageRef.getDownloadURL();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload error: $e")),
      );
      return null;
    }
  }

  Future<void> _saveProfile() async {
    if (user == null) return;

    String? uploadedUrl = profileUrl;

    if (_imageFile != null) {
      uploadedUrl = await _uploadImage(_imageFile!);
    }

    final profileData = {
      "profileUrl": uploadedUrl,
      "name": _nameController.text,
      "age": int.tryParse(_ageController.text),
      "sex": _sexController.text,
      "phone": _phoneController.text,
      "email": _emailController.text,
      "dob": _dobController.text,
      "address": {
        "city": _cityController.text,
        "state": _stateController.text,
        "pin": _pinController.text,
      },
      "academicYear": _academicYearController.text,
      "parentName": _parentNameController.text,
      "parentNumber": _parentNumberController.text,
      "parentMail": _parentMailController.text,
    };

    try {
      await FirebaseFirestore.instance
          .collection('students')
          .doc(user!.uid)
          .set(profileData, SetOptions(merge: true));

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile saved successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving profile: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: _imageFile != null
                    ? FileImage(_imageFile!)
                    : (profileUrl != null ? NetworkImage(profileUrl!) : null)
                        as ImageProvider<Object>?,
                child: _imageFile == null && profileUrl == null
                    ? const Icon(Icons.person, size: 50)
                    : null,
              ),
            ),
            const SizedBox(height: 10),
            const Text("Tap to change profile picture"),
            const SizedBox(height: 20),
            _buildTextField("Name", _nameController),
            _buildTextField("Age", _ageController, inputType: TextInputType.number),
            _buildTextField("Sex", _sexController),
            _buildTextField("Phone", _phoneController, inputType: TextInputType.phone),
            _buildTextField("Email", _emailController, inputType: TextInputType.emailAddress),
            _buildTextField("D.O.B", _dobController),
            const SizedBox(height: 10),
            const Text("Address", style: TextStyle(fontWeight: FontWeight.bold)),
            _buildTextField("City", _cityController),
            _buildTextField("State", _stateController),
            _buildTextField("Pin", _pinController, inputType: TextInputType.number),
            _buildTextField("Academic Year", _academicYearController),
            _buildTextField("Parent Name", _parentNameController),
            _buildTextField("Parent Number", _parentNumberController, inputType: TextInputType.phone),
            _buildTextField("Parent Email", _parentMailController, inputType: TextInputType.emailAddress),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveProfile,
              child: const Text("Save Profile"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {TextInputType inputType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: inputType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
