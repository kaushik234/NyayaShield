import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../models/incident.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

class UploadIncidentScreen extends StatefulWidget {
  const UploadIncidentScreen({Key? key}) : super(key: key);

  @override
  _UploadIncidentScreenState createState() => _UploadIncidentScreenState();
}

class _UploadIncidentScreenState extends State<UploadIncidentScreen> {
  final _descriptionController = TextEditingController();
  final List<File> _files = [];
  bool _isUploading = false;

  Future<void> _pickFile() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _files.add(File(picked.path)));
    }
  }

  Future<void> _submit() async {
    final auth = context.read<AuthService>();
    final uid = auth.currentUser?.uid;
    if (uid == null) return;

    setState(() => _isUploading = true);
    try {
      final storage = StorageService();
      final firestore = FirestoreService();

      List<String> attachments = [];
      for (final f in _files) {
        final url = await storage.uploadFile(f, uid);
        if (url != null) attachments.add(url);
      }

      final incident = Incident(
        id: '',
        ownerId: uid,
        description: _descriptionController.text,
        timestamp: Timestamp.fromDate(DateTime.now()),
        attachments: attachments,
      );

      await firestore.addIncident(incident);
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Log Incident')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _pickFile,
              child: const Text('Add Photo/Audio/Doc'),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: _files.length,
                itemBuilder: (context, index) => ListTile(
                  title: Text(_files[index].path.split('/').last),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isUploading ? null : _submit,
              child: _isUploading
                  ? const CircularProgressIndicator()
                  : const Text('Submit'),
            )
          ],
        ),
      ),
    );
  }
}
