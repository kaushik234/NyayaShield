import 'package:flutter/material.dart';

import '../models/incident.dart';
import '../services/functions_service.dart';

class IncidentDetailScreen extends StatelessWidget {
  final Incident incident;

  const IncidentDetailScreen({Key? key, required this.incident}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Incident Detail')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: IncidentDetailBody(incident: incident),
      ),
    );
  }
}

class IncidentDetailBody extends StatefulWidget {
  final Incident incident;
  const IncidentDetailBody({Key? key, required this.incident}) : super(key: key);

  @override
  _IncidentDetailBodyState createState() => _IncidentDetailBodyState();
}

class _IncidentDetailBodyState extends State<IncidentDetailBody> {
  String? _harassmentType;
  double? _harassmentScore;
  List<dynamic>? _lawSuggestions;
  bool _loadingAnalysis = false;

  Future<void> _runAnalysis() async {
    setState(() => _loadingAnalysis = true);
    try {
      final funcs = FunctionsService();
      final classification = await funcs.detectHarassment(widget.incident.description);
      final laws = await funcs.suggestLaw(widget.incident.id);
      setState(() {
        _harassmentType = classification['type'];
        _harassmentScore = classification['score']?.toDouble();
        _lawSuggestions = laws;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _loadingAnalysis = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        Text(widget.incident.description, style: Theme.of(context).textTheme.headline6),
        const SizedBox(height: 8),
        Text('Logged at: ${widget.incident.timestamp.toDate()}'),
        const SizedBox(height: 16),
        const Text('Attachments:'),
        ...widget.incident.attachments.map((path) => ListTile(title: Text(path))).toList(),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: _loadingAnalysis ? null : _runAnalysis,
          child: _loadingAnalysis ? const CircularProgressIndicator() : const Text('Analyze for Harassment / Law'),
        ),
        if (_harassmentType != null) ...[
          const SizedBox(height: 12),
          Text('Harassment: $_harassmentType (score ${_harassmentScore?.toStringAsFixed(2)})'),
        ],
        if (_lawSuggestions != null) ...[
          const SizedBox(height: 12),
          const Text('Suggested laws:'),
          ..._lawSuggestions!.map((l) => Text('- $l')),
        ],
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _generatePdf,
          child: const Text('Generate PDF Report'),
        ),
        if (_pdfUrl != null) ...[
          const SizedBox(height: 8),
          SelectableText('Report URL: $_pdfUrl'),
        ],
      ],
    );
  }

  String? _pdfUrl;

  Future<void> _generatePdf() async {
    try {
      final funcs = FunctionsService();
      final url = await funcs.generateReport(widget.incident.id);
      setState(() {
        _pdfUrl = url;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }
}
