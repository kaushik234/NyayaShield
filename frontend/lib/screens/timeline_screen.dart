import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/incident.dart';
import '../services/firestore_service.dart';
import '../services/auth_service.dart';
import 'incident_detail_screen.dart';
import 'upload_incident_screen.dart';
import 'legal_templates_screen.dart';
import '../widgets/theme_switch.dart';

class TimelineScreen extends StatelessWidget {
  const TimelineScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Incidents'),
        actions: [
          ThemeSwitch(),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => auth.signOut(),
          )
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(child: Text('NyayaShield')),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('Legal Templates'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const LegalTemplatesScreen()));
              },
            ),
          ],
        ),
      ),
      body: StreamBuilder<List<Incident>>(
        stream: FirestoreService().incidentsForUser(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No incidents logged yet'));
          }
          final incidents = snapshot.data!;
          return ListView.builder(
            itemCount: incidents.length,
            itemBuilder: (context, index) {
              final inc = incidents[index];
              return ListTile(
                title: Text(inc.description),
                subtitle: Text(inc.timestamp.toDate().toString()),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => IncidentDetailScreen(incident: inc),
                  ));
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => const UploadIncidentScreen(),
          ));
        },
      ),
    );
  }
}
