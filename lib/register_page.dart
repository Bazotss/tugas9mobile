import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final emailC = TextEditingController();
  final passC = TextEditingController();
  final confirmC = TextEditingController();

  bool loading = false;

  Future<void> register() async {
    if (_formKey.currentState!.validate()) {
      if (passC.text != confirmC.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Password tidak sama")),
        );
        return;
      }

      setState(() => loading = true);

      try {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailC.text.trim(),
          password: passC.text.trim(),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registrasi berhasil")),
        );

        Navigator.pop(context);
      } on FirebaseAuthException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.message}")),
        );
      } finally {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    emailC.dispose();
    passC.dispose();
    confirmC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registrasi")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: emailC,
                decoration: const InputDecoration(labelText: "Email"),
                validator: (v) {
                  if (v == null || v.isEmpty) return "Email tidak boleh kosong";
                  if (!v.contains("@")) return "Format email salah";
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: passC,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password"),
                validator: (v) {
                  if (v == null || v.isEmpty) return "Password kosong";
                  if (v.length < 6) return "Minimal 6 karakter";
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: confirmC,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Konfirmasi Password"),
              ),
              const SizedBox(height: 25),

              loading
                  ? const CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: register,
                      child: const Text("Daftar"),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
