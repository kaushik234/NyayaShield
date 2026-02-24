import 'package:cloud_functions/cloud_functions.dart';

class FunctionsService {
  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  Future<Map<String, dynamic>> detectHarassment(String text) async {
    final callable = _functions.httpsCallable('detectHarassment');
    final resp = await callable.call({'text': text});
    return Map<String, dynamic>.from(resp.data);
  }

  Future<List<dynamic>> suggestLaw(String incidentId) async {
    final callable = _functions.httpsCallable('suggestLaw');
    final resp = await callable.call({'incidentId': incidentId});
    return List<dynamic>.from(resp.data['suggestions'] ?? []);
  }

  Future<String?> generateReport(String incidentId) async {
    final callable = _functions.httpsCallable('generateReport');
    final resp = await callable.call({'incidentId': incidentId});
    return resp.data['url'];
  }

  Future<List<dynamic>> getLegalTemplates() async {
    final callable = _functions.httpsCallable('getLegalTemplates');
    final resp = await callable.call();
    return List<dynamic>.from(resp.data);
  }
}
