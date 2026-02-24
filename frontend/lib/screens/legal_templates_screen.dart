import 'package:flutter/material.dart';
import '../services/functions_service.dart';

class LegalTemplatesScreen extends StatefulWidget {
  const LegalTemplatesScreen({Key? key}) : super(key: key);

  @override
  _LegalTemplatesScreenState createState() => _LegalTemplatesScreenState();
}

class _LegalTemplatesScreenState extends State<LegalTemplatesScreen> {
  List<dynamic>? _templates;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    try {
      final funcs = FunctionsService();
      final t = await funcs.getLegalTemplates();
      setState(() {
        _templates = t;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Legal Templates')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _templates == null
              ? const Center(child: Text('Failed to load templates'))
              : ListView.builder(
                  itemCount: _templates!.length,
                  itemBuilder: (context, index) {
                    final t = _templates![index];
                    return ListTile(
                      title: Text(t['name'] ?? ''),
                      onTap: () {
                        showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                                  title: Text(t['name'] ?? ''),
                                  content: SingleChildScrollView(child: Text(t['content'] ?? '')),
                                  actions: [
                                    TextButton(
                                        onPressed: () => Navigator.of(context).pop(),
                                        child: const Text('Close'))
                                  ],
                                ));
                      },
                    );
                  },
                ),
    );
  }
}
