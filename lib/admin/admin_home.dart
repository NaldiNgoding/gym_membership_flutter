import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../screens/news_management_screen.dart';
import '../screens/profile_screen.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  List<Map<String, dynamic>> memberList = [];

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }


  Future<void> _loadMembers() async {
    final snapshot = await _db.child('users').get();
    if (!snapshot.exists || snapshot.value == null) return;

    final users = Map<String, dynamic>.from(snapshot.value as Map);

    setState(() {
      memberList = users.entries
          .where((e) => e.value['role'] == 'customer')
          .map((e) {
        final user = Map<String, dynamic>.from(e.value);
        final membership = user['activeMembership'];

        return {
          'uid': e.key, // ⬅️ DITAMBAHKAN (WAJIB)
          'name': user['name'] ?? '-',
          'email': user['email'] ?? '-',
          'membershipName':
              membership != null ? membership['name'] : null,
          'isActive': membership != null,
        };
      }).toList();
    });
  }


  void _cancelMembership(String uid) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Batalkan Membership',
          style: TextStyle(color: Colors.red),
        ),
        content: const Text(
          'Apakah Anda yakin ingin membatalkan membership customer ini?',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Batal',
              style: TextStyle(color: Colors.grey),
            ),
          ),
          TextButton(
            onPressed: () async {
              await _db
                  .child('users')
                  .child(uid)
                  .child('activeMembership')
                  .remove();

              Navigator.pop(context);
              _loadMembers(); // refresh UI
            },
            child: const Text(
              'Batalkan',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF131312),
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/background_home.jpg'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.7)),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _header(context),
                  const SizedBox(height: 25),


                  _sectionTitle('Berita Gym'),
                  const SizedBox(height: 10),
                  _newsMenu(context),

                  const SizedBox(height: 25),


                  _sectionTitle('Daftar Member'),
                  const SizedBox(height: 10),
                  Expanded(child: _memberSection()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _header(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: const [
            Icon(Icons.fitness_center, color: Colors.green),
            SizedBox(width: 8),
            Text(
              'Admin FitGym',
              style: TextStyle(
                color: Colors.green,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        IconButton(
          icon: const Icon(
            Icons.person_outline,
            color: Colors.green,
          ),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }


  Widget _newsMenu(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NewsManagementScreen(),
          ),
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        height: 90,
        decoration: BoxDecoration(
          color: Colors.grey[800]?.withOpacity(0.85),
          borderRadius: BorderRadius.circular(14),
        ),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: const [
            Icon(Icons.article, color: Colors.green, size: 32),
            SizedBox(width: 15),
            Text(
              'Manajemen Berita',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Spacer(),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.green,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }


  Widget _memberSection() {
    return ListView.separated(
      itemCount: memberList.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final member = memberList[index];
        final isActive = member['isActive'] == true;

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.grey[800]?.withOpacity(0.8),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member['name'],
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      member['email'],
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isActive
                          ? 'ACTIVE - ${member['membershipName'].toString().toUpperCase()}'
                          : 'NONE',
                      style: TextStyle(
                        color: isActive ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),


              if (isActive)
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.red),
                  onPressed: () =>
                      _cancelMembership(member['uid']),
                ),
            ],
          ),
        );
      },
    );
  }
}
