import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/membership_status_screen.dart';
import 'package:flutter_application_1/screens/profile_screen.dart';
import 'package:flutter_application_1/screens/news_detail_screen.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/membership_model.dart';
import '../providers/cart_provider.dart';

class CustomerHome extends StatefulWidget {
  const CustomerHome({super.key});

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  List<Map<String, dynamic>> newsList = [];

  @override
  void initState() {
    super.initState();
    _loadNews();
  }


  Future<void> _loadNews() async {
    final snapshot = await _db.child('news').get();
    if (!snapshot.exists || snapshot.value == null) return;

    final data = Map<String, dynamic>.from(snapshot.value as Map);

    setState(() {
      newsList = data.entries.map((e) {
        return {
          'title': e.value['title'],
          'subtitle': e.value['subtitle'],
          'content': e.value['content'],
        };
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('User tidak ditemukan')),
      );
    }

    final membershipRef = FirebaseDatabase.instance
        .ref()
        .child('users')
        .child(uid)
        .child('activeMembership');

    return StreamBuilder<DatabaseEvent>(
      stream: membershipRef.onValue,
      builder: (context, snapshot) {
        bool isMembershipActive = false;

        if (snapshot.hasData &&
            snapshot.data!.snapshot.value != null) {
          final data = Map<String, dynamic>.from(
            snapshot.data!.snapshot.value as Map,
          );

          final endDate = data['endDate'];
          if (endDate is int) {
            final end =
                DateTime.fromMillisecondsSinceEpoch(endDate);
            isMembershipActive = end.isAfter(DateTime.now());
          }
        }

        return _buildHome(context, isMembershipActive);
      },
    );
  }


  Widget _buildHome(BuildContext context, bool isMembershipActive) {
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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _welcomeText(),
                        const SizedBox(height: 20),


                        _membershipAction(context, isMembershipActive),
                        const SizedBox(height: 25),


                        _sectionTitle('Berita Gym'),
                        const SizedBox(height: 12),
                        _newsSection(context),
                      ],
                    ),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: const [
              Icon(Icons.fitness_center, color: Colors.green),
              SizedBox(width: 8),
              Text(
                'FitGym',
                style: TextStyle(
                  color: Colors.green,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Consumer<CartProvider>(
                builder: (_, cart, __) {
                  return Stack(
                    alignment: Alignment.topRight,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.shopping_cart_outlined,
                          color: Colors.green,
                        ),
                        onPressed: () {
                          Navigator.pushNamed(context, '/cart');
                        },
                      ),
                      if (cart.cartItems.isNotEmpty)
                        CircleAvatar(
                          radius: 9,
                          backgroundColor: Colors.red,
                          child: Text(
                            '${cart.cartItems.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ),
                    ],
                  );
                },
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
          ),
        ],
      ),
    );
  }


  Widget _welcomeText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Welcome Back!',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          'Manage your membership & stay updated',
          style: TextStyle(color: Colors.grey[400]),
        ),
      ],
    );
  }


  Widget _membershipAction(
      BuildContext context, bool isMembershipActive) {
    return Row(
      children: [
        _actionCard(
          icon: Icons.card_membership,
          title: 'Beli Membership',
          disabled: isMembershipActive,
          onTap: isMembershipActive
              ? () => _showAlreadyMemberDialog(context)
              : () => _showMembershipList(context),
        ),
        const SizedBox(width: 15),
        _actionCard(
          icon: Icons.verified_user,
          title: 'Status Membership',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    const MembershipStatusScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _actionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool disabled = false,
  }) {
    return Expanded(
      child: InkWell(
        onTap: disabled ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 110,
          decoration: BoxDecoration(
            color: disabled
                ? Colors.grey[700]
                : Colors.grey[800]?.withOpacity(0.7),
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color:
                    disabled ? Colors.grey : Colors.green,
                size: 32,
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: TextStyle(
                  color: disabled
                      ? Colors.grey
                      : Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }


  void _showAlreadyMemberDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Membership Aktif',
          style: TextStyle(color: Colors.green),
        ),
        content: const Text(
          'Anda masih memiliki membership aktif.\n'
          'Silakan tunggu hingga masa aktif berakhir.',
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'OK',
              style: TextStyle(color: Colors.green),
            ),
          ),
        ],
      ),
    );
  }


  void _showMembershipList(BuildContext context) {
    final memberships = <Membership>[
      Membership(
        id: '1',
        name: 'Silver',
        description: '- 30 Hari\n- Basic Facility',
        price: 200000,
        imageUrl: 'assets/images/silver.png',
      ),
      Membership(
        id: '2',
        name: 'Gold',
        description: '- 90 Hari\n- Locker\n- Free Towel',
        price: 500000,
        imageUrl: 'assets/images/gold.png',
      ),
      Membership(
        id: '3',
        name: 'Platinum',
        description: '- 120 Hari\n- All Facility\n- Meal Plan',
        price: 1000000,
        imageUrl: 'assets/images/platinum.png',
      ),
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: ListView.separated(
            itemCount: memberships.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: 15),
            itemBuilder: (context, index) {
              final item = memberships[index];
              return _membershipCard(context, item);
            },
          ),
        );
      },
    );
  }

  Widget _membershipCard(
      BuildContext context, Membership item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[800]?.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Image.asset(item.imageUrl, width: 80),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'IDR ${item.price.toStringAsFixed(0)}',
                  style:
                      const TextStyle(color: Colors.green),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () {
                      context
                          .read<CartProvider>()
                          .addToCart(item);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    child: const Text('Pilih'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _newsSection(BuildContext context) {
    if (newsList.isEmpty) {
      return const Text(
        'Belum ada berita',
        style: TextStyle(color: Colors.grey),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: newsList.length,
      separatorBuilder: (_, __) =>
          const SizedBox(height: 15),
      itemBuilder: (context, index) {
        final news = newsList[index];

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => NewsDetailScreen(
                  title: news['title'],
                  subtitle: news['subtitle'],
                  content: news['content'],
                ),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.grey[800]?.withOpacity(0.85),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  news['title'],
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  news['subtitle'],
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Lihat Selengkapnya >>>',
                    style: const TextStyle(
                      color: Colors.green,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      decoration:
                          TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
