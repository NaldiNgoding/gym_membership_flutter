import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class MembershipStatusScreen extends StatelessWidget {
  const MembershipStatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return _error('User tidak ditemukan');
    }

    final ref = FirebaseDatabase.instance
        .ref()
        .child('users')
        .child(uid)
        .child('activeMembership');

    return Scaffold(
      backgroundColor: const Color(0xFF131312),
      body: Stack(
        children: [
          _background(),
          SafeArea(
            child: Column(
              children: [
                _header(context),
                Expanded(
                  child: FutureBuilder<DataSnapshot>(
                    future: ref.get(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState ==
                          ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: Colors.green,
                          ),
                        );
                      }

                      if (!snapshot.hasData ||
                          snapshot.data!.value == null) {
                        return _noMembership();
                      }

                      final data = Map<String, dynamic>.from(
                        snapshot.data!.value as Map,
                      );

                      return _membershipCard(data);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _background() {
    return Stack(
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
      ],
    );
  }


  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.green),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          const Text(
            'Membership Status',
            style: TextStyle(
              color: Colors.green,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }


  Widget _noMembership() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.block, color: Colors.grey, size: 60),
          SizedBox(height: 12),
          Text(
            'Belum ada membership aktif',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }


  Widget _membershipCard(Map<String, dynamic> data) {
    final startMillis = data['startDate'];
    final endMillis = data['endDate'];

    final start = startMillis != null
        ? DateTime.fromMillisecondsSinceEpoch(startMillis)
        : null;

    final end = endMillis != null
        ? DateTime.fromMillisecondsSinceEpoch(endMillis)
        : null;

    final remaining =
        end != null ? end.difference(DateTime.now()).inDays : 0;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[800]?.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row('Paket', data['name']?.toString()),
            _row('Status', 'Active'),
            _row('Mulai', start != null ? _formatDate(start) : '-'),
            _row('Berakhir', end != null ? _formatDate(end) : '-'),
            const Divider(color: Colors.grey),
            Text(
              end == null
                  ? 'Tanggal berakhir tidak tersedia'
                  : remaining > 0
                      ? 'Sisa $remaining hari'
                      : 'Membership telah berakhir',
              style: TextStyle(
                color: remaining > 0 ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _row(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(
            value ?? '-',
            style: TextStyle(
              color: value == 'Active' ? Colors.green : Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }


  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }


  Widget _error(String msg) {
    return Scaffold(
      body: Center(
        child: Text(msg),
      ),
    );
  }
}
