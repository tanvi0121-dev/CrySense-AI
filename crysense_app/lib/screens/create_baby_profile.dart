import 'package:flutter/material.dart';
import '../services/baby_service.dart';
import 'home_screen.dart';

class CreateBabyProfile extends StatefulWidget {
  final bool isEdit;
  final Map<String, dynamic>? baby;

  const CreateBabyProfile({
    Key? key,
    this.isEdit = false,
    this.baby,
  }) : super(key: key);

  @override
  State<CreateBabyProfile> createState() => _CreateBabyProfileState();
}

class _CreateBabyProfileState extends State<CreateBabyProfile> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController dobController = TextEditingController();
  final TextEditingController weightController = TextEditingController();

  String gender = "male";
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    if (widget.isEdit && widget.baby != null) {
      nameController.text = widget.baby!["name"] ?? "";
      dobController.text =
          widget.baby!["dob"]?.toString().substring(0, 10) ?? "";
      weightController.text = widget.baby!["weight"]?.toString() ?? "";
      gender = widget.baby!["gender"] ?? "male";
    }
  }

  Future<void> saveProfile() async {
    if (nameController.text.isEmpty ||
        dobController.text.isEmpty ||
        weightController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      if (widget.isEdit) {
        await BabyService.updateBaby(
          id: widget.baby!["_id"],
          name: nameController.text.trim(),
          dob: dobController.text.trim(),
          gender: gender,
          weight: double.parse(weightController.text.trim()),
        );
      } else {
        await BabyService.createBaby(
          name: nameController.text.trim(),
          dob: dobController.text.trim(),
          gender: gender,
          weight: double.parse(weightController.text.trim()),
        );
      }

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    } catch (e) {}

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF4F6FB),
        iconTheme: const IconThemeData(color: Colors.black),
        title: Text(
          widget.isEdit ? "Edit Baby Profile" : "Create Baby Profile",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            const Text(
              "Add your baby’s details",
              style: TextStyle(
                fontSize: 15,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 30),

            // 🌸 STRUCTURED CARD
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromARGB(255, 218, 217, 217)
                        .withOpacity(0.05),
                    blurRadius: 30,
                  )
                ],
              ),
              child: Column(
                children: [
                  _inputField("Baby Name", nameController),
                  _inputField("Date of Birth (YYYY-MM-DD)", dobController),
                  _inputField(
                    "Weight (kg)",
                    weightController,
                    keyboard: TextInputType.number,
                  ),

                  const SizedBox(height: 25),

                  // 💎 GENDER TOGGLE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _genderChip("male", "Boy"),
                      const SizedBox(width: 20),
                      _genderChip("female", "Girl"),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // 🚀 SAVE BUTTON
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : saveProfile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 255, 255, 255),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  elevation: 6,
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        widget.isEdit ? "Update Profile" : "Save Profile",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _inputField(
    String hint,
    TextEditingController controller, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          filled: true,
          fillColor: const Color(0xFFF7F8FC),
          contentPadding:
              const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _genderChip(String value, String label) {
    final bool selected = gender == value;

    return GestureDetector(
      onTap: () => setState(() => gender = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(30),
          color: selected ? const Color(0xFF6D5BFF) : const Color(0xFFF1F2F8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
