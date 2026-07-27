import 'package:flutter/material.dart';
import '../services/baby_service.dart';
import 'create_baby_profile.dart';

class BabyListScreen extends StatefulWidget {
  const BabyListScreen({Key? key}) : super(key: key);

  @override
  State<BabyListScreen> createState() => _BabyListScreenState();
}

class _BabyListScreenState extends State<BabyListScreen> {
  List<dynamic> babyList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBabies();
  }

  Future<void> _loadBabies() async {
    try {
      final babies = await BabyService.getBabies();
      setState(() {
        babyList = babies;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _deleteBaby(String babyId) async {
    await BabyService.deleteBaby(babyId);
    _loadBabies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF6F7FB),
        iconTheme: const IconThemeData(color: Colors.black),
        title: const Text(
          "Baby Profiles",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : babyList.isEmpty
              ? const Center(
                  child: Text(
                    "No baby profiles yet",
                    style: TextStyle(fontSize: 15),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: babyList.length,
                  itemBuilder: (context, index) {
                    final baby = babyList[index];
                    return _babyCard(baby);
                  },
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF6D5BFF),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const CreateBabyProfile(),
            ),
          );

          if (result == true) {
            _loadBabies();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _babyCard(Map<String, dynamic> baby) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 25,
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Color(0xFF6D5BFF),
                  Color(0xFF5146D8),
                ],
              ),
            ),
            child: const Icon(Icons.child_care, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  baby['name'] ?? "Unnamed",
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  baby['dob'] ?? "-",
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () => _deleteBaby(baby['_id']),
          ),
        ],
      ),
    );
  }
}
