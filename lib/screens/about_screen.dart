import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About', style: TextStyle(fontWeight: FontWeight.w900))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28), side: const BorderSide(color: Colors.black87, width: 1.3)),
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
              Text('Privacy Policy', style: TextStyle(fontSize: 29, fontWeight: FontWeight.w900)),
              SizedBox(height: 25),
              Text('We value your privacy. This frontend-only app does not send your information to a backend server. Your name, email, project data and selected images are handled locally by the running app session.', style: TextStyle(fontSize: 16, height: 1.45, fontWeight: FontWeight.w600)),
              SizedBox(height: 22),
              Text('No online account service, database, or cloud storage is connected in this version. You can delete projects and clear the current session from the app. A production backend can be added later without changing the frontend interaction flow.', style: TextStyle(fontSize: 16, height: 1.45, fontWeight: FontWeight.w600)),
              SizedBox(height: 25),
              Center(child: Text('Version 1.0.0 • Frontend', style: TextStyle(color: Colors.grey))),
            ]),
          ),
        ),
      ),
    );
  }
}
