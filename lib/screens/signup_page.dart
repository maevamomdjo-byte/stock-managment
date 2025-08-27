import 'package:flutter/material.dart';
import 'package:store_and_sales_system/screens/login_page.dart';

class SignupPage extends StatefulWidget {
  @override
  _SignupPageState createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  String selectedRole = 'Client'; // Valeur par défaut

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color.fromARGB(255, 204, 158, 199),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 📸 Image en haut
            Container(
              width: double.infinity,
              height: 250,
              child: Image.asset(
                'assets/images/image.png', // Remplace par ton image
                fit: BoxFit.cover,
              ),
            ),

            SizedBox(height: 24),

            // 📝 Titre
            Text(
              'CREATE YOUR\nACCOUNT',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
                letterSpacing: 1.2,
              ),
            ),

            SizedBox(height: 32),

            // 👤 Username
            _buildTextField(usernameController, Icons.person, 'USERNAME'),
            

            // 🔒 Password
            _buildTextField(passwordController, Icons.lock, 'PASSWORD', obscure: true),

            // 📧 Email
            _buildTextField(emailController, Icons.email, 'EMAIL'),

            // 📱 Phone
            _buildTextField(phoneController, Icons.phone, 'PHONE NUMBER'),

            // 📍 Location
            _buildTextField(locationController, Icons.location_on, 'LOCATION'),

            // 🔽 Dropdown Option
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: DropdownButtonFormField<String>(
                value: selectedRole,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.group),
                  labelText: 'OPTION',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: ['Client', 'Staff'].map((role) {
                  return DropdownMenuItem(
                    value: role,
                    child: Text(role),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedRole = value!;
                  });
                },
              ),
            ),

            SizedBox(height: 24),

            // 🔘 Bouton SIGN UP
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: ElevatedButton(
                onPressed: () {
                  
                  
                  // Logique d'inscription ici
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                  );
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  backgroundColor: Colors.blueAccent,
                ),
                child: Text(
                  'SIGN UP',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),

            SizedBox(height: 12),

            // 🔗 Lien vers sign
            TextButton(
              onPressed: () {
                // Naviguer vers Login
                Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => LoginPage()),
                  );
              },
              child: Text(
                'Already have an account? Login',
                style: TextStyle(color: Colors.blueAccent),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller, IconData icon, String label,
    {bool obscure = false}) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
    child: TextField(
      controller: controller,
      obscureText: obscure,
      style: TextStyle(color: Colors.black), // ← texte utilisateur en noir
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey), // label gris
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  );
}
}