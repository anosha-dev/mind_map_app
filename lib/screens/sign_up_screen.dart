import 'package:flutter/material.dart';
import '../utils/helpers.dart';
import 'main_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool hidePassword = true;
  bool submitting = false;

  void submit() {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;

    setState(() => submitting = true);
    appSession.setUser(
      newName: nameController.text.trim(),
      newEmail: emailController.text.trim(),
    );

    Future.delayed(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainScreen()));
    });
  }

  String? requiredField(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 25, 28, 24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconButton(
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back, size: 30),
                ),
                const SizedBox(height: 5),
                const Text('Create Account', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                const Text('Join us and start creating', style: TextStyle(fontSize: 20)),
                const SizedBox(height: 55),
                TextFormField(
                  controller: nameController,
                  validator: (v) => requiredField(v, 'Full Name'),
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.person_outline), hintText: 'Full Name'),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: emailController,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Email is required';
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) return 'Enter a valid email';
                    return null;
                  },
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.email_outlined), hintText: 'Email Address'),
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: passwordController,
                  obscureText: hidePassword,
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Password is required';
                    if (v.length < 6) return 'Password must be at least 6 characters';
                    return null;
                  },
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.lock_outline),
                    hintText: 'Password',
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => hidePassword = !hidePassword),
                      icon: Icon(hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: FilledButton.icon(
                    onPressed: submitting ? null : submit,
                    icon: submitting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.person_add_alt_1),
                    label: Text(submitting ? 'Creating...' : 'Sign Up', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 30),
                Row(
                  children: [
                    const Expanded(child: Divider()),
                    Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Text('or', style: Theme.of(context).textTheme.titleMedium)),
                    const Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 22),
                _socialButton(icon: const Text('G', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)), text: 'Continue with Google'),
                const SizedBox(height: 14),
                _socialButton(icon: const Icon(Icons.apple, size: 28), text: 'Continue with Apple'),
                const SizedBox(height: 24),
                Center(
                  child: TextButton(
                    onPressed: _showLoginDialog,
                    child: const Text('Already have an account? Login', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }


  Future<void> _showLoginDialog() async {
    final email = TextEditingController(text: appSession.email == 'email address' ? '' : appSession.email);
    final password = TextEditingController();
    final key = GlobalKey<FormState>();
    final loggedIn = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Login'),
        content: Form(
          key: key,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Email is required';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) return 'Enter a valid email';
                return null;
              },
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: password,
              obscureText: true,
              validator: (v) => v == null || v.length < 6 ? 'Password must be at least 6 characters' : null,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () { if (key.currentState!.validate()) Navigator.pop(context, true); }, child: const Text('Login')),
        ],
      ),
    );
    final enteredEmail = email.text.trim();
    email.dispose();
    password.dispose();
    if (loggedIn != true || !mounted) return;
    appSession.setUser(
      newName: enteredEmail.split('@').first.isEmpty ? 'User' : enteredEmail.split('@').first,
      newEmail: enteredEmail,
    );
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainScreen()));
  }

  Widget _socialButton({required Widget icon, required String text}) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: OutlinedButton.icon(
        onPressed: () {
          showMessage(context, '$text is not connected to an authentication server in the frontend-only version.');
        },
        icon: icon,
        label: Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
      ),
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
