import 'package:flutter/material.dart';

void main() => runApp(const MindMapApp());

const purple = Color(0xFF9277E8);
const lavender = Color(0xFFE7DEFF);
const bg = Color(0xFFF4F4F9);
const muted = Color(0xFF777782);

class MindMapApp extends StatelessWidget {
  const MindMapApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Mind Map & Diagram',
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: purple),
    ),
    home: const MainScreen(),
  );
}

// Bottom navigation: Home, Mind Map, Projects, Profile
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}
class _MainScreenState extends State<MainScreen> {
  int selected = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const SimplePage(title: 'Home', icon: Icons.home_outlined, description: 'Welcome to Mind Map & Diagram.'),
      const SimplePage(title: 'Mind Map', icon: Icons.psychology_alt_outlined, description: 'Create and organize your ideas.'),
      const SimplePage(title: 'Projects', icon: Icons.folder_open_outlined, description: 'Your saved projects will appear here.'),
      const ProfileMenuScreen(),
    ];
    return Scaffold(
      body: SafeArea(child: IndexedStack(index: selected, children: pages)),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(32),
            border: Border.all(color: const Color(0xFFE0DFE6)),
          ),
          child: Row(children: [
            navItem(Icons.home_outlined, 'Home', 0),
            navItem(Icons.psychology_alt_outlined, 'Mind Map', 1),
            navItem(Icons.folder_open_outlined, 'Projects', 2),
            navItem(Icons.person_outline, 'Profile', 3),
          ]),
        ),
      ),
    );
  }

  Widget navItem(IconData icon, String label, int index) => Expanded(
    child: InkWell(
      onTap: () => setState(() => selected = index),
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: selected == index ? Colors.black : muted, size: 25),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 11, color: selected == index ? Colors.black : muted)),
        ]),
      ),
    ),
  );
}

// First screen shown in the supplied PDF: profile menu
class ProfileMenuScreen extends StatelessWidget {
  const ProfileMenuScreen({super.key});

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
    children: [
      Row(children: [
        const BrainLogo(),
        const SizedBox(width: 10),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Mind Map & Diagram', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          Text('Turn your ideas into beautiful diagrams', style: TextStyle(fontSize: 11, color: muted)),
          Text('and mind maps. ✦', style: TextStyle(fontSize: 11, color: muted)),
        ])),
        IconButton(onPressed: () => showInfo(context, 'Notifications', 'You are all caught up.'), icon: const Icon(Icons.notifications_none)),
      ]),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFE9DFFF),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(children: [
          const CircleAvatar(radius: 28, backgroundColor: Colors.white, child: Icon(Icons.person, color: purple, size: 36)),
          const SizedBox(width: 12),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Username', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text('email address', style: TextStyle(color: muted, fontSize: 12)),
          ])),
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileDetailsScreen())),
            icon: const Icon(Icons.camera_alt_outlined, color: purple),
          ),
        ]),
      ),
      const SizedBox(height: 18),
      MenuTile(icon: Icons.person_outline, title: 'My Profile', subtitle: 'View and edit your profile details', onTap: () => push(context, const ProfileDetailsScreen())),
      MenuTile(icon: Icons.settings_outlined, title: 'Settings', subtitle: 'App preferences and notifications', onTap: () => push(context, const SettingsScreen())),
      MenuTile(icon: Icons.bug_report_outlined, title: 'Report Bug', subtitle: 'Find an issue? Let us know', onTap: () => push(context, const ReportBugScreen())),
      MenuTile(icon: Icons.info_outline, title: 'About', subtitle: 'App version and more', onTap: () => push(context, const AboutScreen())),
      MenuTile(icon: Icons.logout, title: 'Log Out', subtitle: 'Sign out from your account', onTap: () => showInfo(context, 'Log Out', 'Connect your authentication service here to log out.')),
      const SizedBox(height: 36),
      const DecorativeBottom(),
    ],
  );
}

// Profile details screen from supplied PDF
class ProfileDetailsScreen extends StatelessWidget {
  const ProfileDetailsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
      const BackTitle(title: 'My Profile'),
      const SizedBox(height: 26),
      Center(child: Stack(clipBehavior: Clip.none, children: [
        Container(width: 142, height: 142, decoration: BoxDecoration(color: lavender, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 4)), child: const Icon(Icons.person, color: Color(0xFF8B5CF6), size: 90)),
        Positioned(right: 0, bottom: 6, child: InkWell(onTap: () => showInfo(context, 'Profile photo', 'Connect an image picker to upload a photo.'), child: const CircleAvatar(radius: 19, backgroundColor: Color(0xFF168DD0), child: Icon(Icons.camera_alt_outlined, color: Colors.white, size: 21)))),
      ])),
      const SizedBox(height: 40),
      ProfileInfoTile(icon: Icons.person_outline, title: 'Full Name', value: 'Muhammad Ali', onTap: () => editValue(context, 'Full Name', 'Muhammad Ali')),
      ProfileInfoTile(icon: Icons.mail_outline, title: 'Email', value: 'muhammadali@gmail.com', onTap: () => editValue(context, 'Email', 'muhammadali@gmail.com')),
      ProfileInfoTile(icon: Icons.library_books_outlined, title: 'Plan', value: 'Free Plan', onTap: () => showInfo(context, 'Plan', 'You are currently using the Free Plan.')),
      const SizedBox(height: 42),
      FilledButton(onPressed: () => push(context, const EditProfileScreen()), style: FilledButton.styleFrom(backgroundColor: purple, minimumSize: const Size.fromHeight(58), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22))), child: const Text('Edit Profile', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold))),
      const SizedBox(height: 35),
      const DecorativeBottom(),
    ])),
  );
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}
class _EditProfileScreenState extends State<EditProfileScreen> {
  final name = TextEditingController(text: 'Muhammad Ali');
  final email = TextEditingController(text: 'muhammadali@gmail.com');
  @override
  void dispose() { name.dispose(); email.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Edit Profile'), backgroundColor: bg),
    body: ListView(padding: const EdgeInsets.all(22), children: [
      const CircleAvatar(radius: 48, backgroundColor: lavender, child: Icon(Icons.person, size: 60, color: purple)),
      const SizedBox(height: 28),
      TextField(controller: name, decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person_outline))),
      const SizedBox(height: 16),
      TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder(), prefixIcon: Icon(Icons.mail_outline))),
      const SizedBox(height: 24),
      FilledButton(onPressed: () => showInfo(context, 'Saved', 'This demo needs a database to save profile changes permanently.'), style: FilledButton.styleFrom(backgroundColor: purple, minimumSize: const Size.fromHeight(52)), child: const Text('Save Changes')),
    ]),
  );
}

// Settings screen from supplied PDF
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  bool gallery = true, notifications = true, camera = false, darkMode = false, autoSave = true;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
      const BackTitle(title: 'Settings', subtitle: 'Manage your app preferences'),
      const SizedBox(height: 26),
      const Text('Permissions', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      SettingSwitch(icon: Icons.photo_outlined, title: 'Allow access to Gallery', subtitle: 'Choose images from your gallery', value: gallery, onChanged: (v) => setState(() => gallery = v)),
      SettingSwitch(icon: Icons.notifications_none, title: 'Allow notifications', subtitle: 'Get updates and reminders', value: notifications, onChanged: (v) => setState(() => notifications = v)),
      SettingSwitch(icon: Icons.camera_alt_outlined, title: 'Camera access', subtitle: 'Take photos for your project', value: camera, onChanged: (v) => setState(() => camera = v)),
      const SizedBox(height: 24),
      const Text('App Preferences', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      SettingSwitch(icon: Icons.dark_mode_outlined, title: 'Dark mode', subtitle: 'Switch between light and dark', value: darkMode, onChanged: (v) => setState(() => darkMode = v)),
      SettingSwitch(icon: Icons.save_outlined, title: 'Auto save', subtitle: 'Save your work automatically', value: autoSave, onChanged: (v) => setState(() => autoSave = v)),
      const SizedBox(height: 30),
      const DecorativeBottom(),
    ])),
  );
}

// Report Bug screen from supplied PDF
class ReportBugScreen extends StatefulWidget {
  const ReportBugScreen({super.key});
  @override
  State<ReportBugScreen> createState() => _ReportBugScreenState();
}
class _ReportBugScreenState extends State<ReportBugScreen> {
  final description = TextEditingController();
  String? screenshotName;
  @override
  void dispose() { description.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
      const BackTitle(title: 'Report Bug', subtitle: 'Tell us about the issue you’re facing.\nWe’ll try to fix it as soon as possible.'),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFDAD9E0)), borderRadius: BorderRadius.circular(18)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Describe your issue', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          TextField(controller: description, maxLines: 6, maxLength: 500, decoration: InputDecoration(hintText: 'Please write what happened, steps to reproduce the issue, and any additional information.', filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)))),
          const SizedBox(height: 10),
          const Text('Attach Screenshot (Optional)', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          InkWell(
            onTap: () => showInfo(context, 'Attach screenshot', 'Image picker can be connected here.'),
            child: Container(width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 26), decoration: BoxDecoration(color: const Color(0xFFF8F5FF), border: Border.all(color: const Color(0xFFDAD3EE)), borderRadius: BorderRadius.circular(14)), child: const Column(children: [Icon(Icons.add_a_photo_outlined, color: purple, size: 30), SizedBox(height: 8), Text('Tap to add image'), Text('or choose from gallery', style: TextStyle(color: muted, fontSize: 12))])),
          ),
        ]),
      ),
      const SizedBox(height: 22),
      FilledButton(onPressed: () {
        if (description.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please describe the issue first.')));
        } else {
          showInfo(context, 'Report submitted', 'Your report is shown as submitted in this demo. Connect a backend to send it to your team.');
        }
      }, style: FilledButton.styleFrom(backgroundColor: purple, minimumSize: const Size.fromHeight(54)), child: const Text('Submit')),
      const SizedBox(height: 30),
      const DecorativeBottom(),
    ])),
  );
}

// About screen from supplied PDF
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
      const BackTitle(title: 'About'),
      const SizedBox(height: 22),
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFBDBDC5)), borderRadius: BorderRadius.circular(20)),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Privacy Policy', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          SizedBox(height: 12),
          Text('We value your privacy. This app does not collect, store, or share your personal information without your permission, such as your name, email, or files, and is used only to improve your experience and provide the app features.', textAlign: TextAlign.justify, style: TextStyle(fontSize: 12, height: 1.5)),
          SizedBox(height: 12),
          Text('We do not sell or rent your information. You have full control over your data, and can delete it at any time. By using this app, you agree to this privacy policy.', textAlign: TextAlign.justify, style: TextStyle(fontSize: 12, height: 1.5)),
          Align(alignment: Alignment.bottomRight, child: Icon(Icons.spa_outlined, color: Color(0xFF8C9DE9), size: 34)),
        ]),
      ),
      const SizedBox(height: 34),
      const DecorativeBottom(),
    ])),
  );
}

class SimplePage extends StatelessWidget {
  final String title, description;
  final IconData icon;
  const SimplePage({super.key, required this.title, required this.icon, required this.description});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(mainAxisSize: MainAxisSize.min, children: [
    BrainLogo(size: 70), const SizedBox(height: 20), Icon(icon, size: 44, color: purple), const SizedBox(height: 10),
    Text(title, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8), Text(description, textAlign: TextAlign.center, style: const TextStyle(color: muted)),
  ])));
}

class BrainLogo extends StatelessWidget {
  final double size;
  const BrainLogo({super.key, this.size = 48});
  @override
  Widget build(BuildContext context) => Container(width: size, height: size, decoration: BoxDecoration(color: lavender, borderRadius: BorderRadius.circular(15)), child: Icon(Icons.psychology_alt, size: size * .8, color: purple));
}

class BackTitle extends StatelessWidget {
  final String title;
  final String? subtitle;
  const BackTitle({super.key, required this.title, this.subtitle});
  @override
  Widget build(BuildContext context) => Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    IconButton(onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_back, color: Colors.black)),
    const SizedBox(width: 5),
    Expanded(child: Padding(padding: const EdgeInsets.only(top: 9), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
      if (subtitle != null) ...[const SizedBox(height: 4), Text(subtitle!, style: const TextStyle(fontSize: 12, color: muted))],
    ]))),
  ]);
}

class MenuTile extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const MenuTile({super.key, required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 11),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFDAD9E0)), borderRadius: BorderRadius.circular(14)),
    child: ListTile(
      onTap: onTap, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      leading: Container(width: 34, height: 34, decoration: BoxDecoration(color: const Color(0xFFF4ECFF), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: purple, size: 23)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: muted)),
      trailing: const Icon(Icons.chevron_right, size: 24, color: muted),
    ),
  );
}

class ProfileInfoTile extends StatelessWidget {
  final IconData icon;
  final String title, value;
  final VoidCallback onTap;
  const ProfileInfoTile({super.key, required this.icon, required this.title, required this.value, required this.onTap});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFDAD9E0)), borderRadius: BorderRadius.circular(23)),
    child: ListTile(
      onTap: onTap, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      leading: Icon(icon, color: const Color(0xFFAD4BB0), size: 29),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: muted)),
      subtitle: Text(value, style: const TextStyle(color: muted, fontSize: 13)),
      trailing: const CircleAvatar(radius: 15, backgroundColor: Color(0xFFE2E2E2), child: Icon(Icons.chevron_right, color: Colors.black87)),
    ),
  );
}

class SettingSwitch extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  const SettingSwitch({super.key, required this.icon, required this.title, required this.subtitle, required this.value, required this.onChanged});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(color: Colors.white, border: Border.all(color: const Color(0xFFDAD9E0)), borderRadius: BorderRadius.circular(13)),
    child: SwitchListTile(
      value: value, onChanged: onChanged, activeColor: purple,
      secondary: Container(width: 34, height: 34, decoration: BoxDecoration(color: const Color(0xFFF1E9FF), borderRadius: BorderRadius.circular(9)), child: Icon(icon, color: purple, size: 21)),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 10, color: muted)),
      dense: true,
    ),
  );
}

class DecorativeBottom extends StatelessWidget {
  const DecorativeBottom({super.key});
  @override
  Widget build(BuildContext context) => Container(
    height: 72, decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFFF4EFFF), Color(0xFFE1D8FF)]), borderRadius: BorderRadius.circular(20)),
    child: const Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
      Icon(Icons.spa_outlined, size: 32, color: Color(0xFF8C9DE9)),
      Icon(Icons.auto_awesome, size: 23, color: Color(0xFFB08BE8)),
      Icon(Icons.eco_outlined, size: 32, color: Color(0xFF8C9DE9)),
    ]),
  );
}

void push(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));

void showInfo(BuildContext context, String title, String message) {
  showDialog(context: context, builder: (ctx) => AlertDialog(
    title: Text(title), content: Text(message),
    actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
  ));
}

void editValue(BuildContext context, String title, String initialValue) {
  final controller = TextEditingController(text: initialValue);
  showDialog(context: context, builder: (ctx) => AlertDialog(
    title: Text(title),
    content: TextField(controller: controller, decoration: InputDecoration(labelText: title)),
    actions: [
      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
      FilledButton(onPressed: () { Navigator.pop(ctx); showInfo(context, 'Demo only', 'Connect a database to save this change permanently.'); }, child: const Text('Save')),
    ],
  ));
}
