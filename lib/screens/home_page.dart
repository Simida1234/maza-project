import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'profile_tab.dart';

class _StyleItem {
  final String title;
  final String price;
  final double rating;
  final int reviews;
  final IconData icon;
  final Color badgeColor;

  const _StyleItem({
    required this.title,
    required this.price,
    required this.rating,
    required this.reviews,
    required this.icon,
    required this.badgeColor,
  });
}

class HomePage extends StatefulWidget {
  final User user;

  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _navIndex = 0;
  final Set<int> _favorites = {0};
  final _searchController = TextEditingController();
  String _query = '';

  static const _promoYellow = Color(0xFFFFD200);
  static const _darkBtn = Color(0xFF141414);

  final List<_StyleItem> _items = const [
    _StyleItem(
      title: 'Dries Van Noten',
      price: '\$580',
      rating: 4.8,
      reviews: 235,
      icon: Icons.directions_run_rounded,
      badgeColor: Color(0xFFE0F2FE),
    ),
    _StyleItem(
      title: 'Wales Bonner',
      price: '\$280',
      rating: 4.5,
      reviews: 163,
      icon: Icons.snowshoeing_rounded,
      badgeColor: Color(0xFFFEF3C7),
    ),
    _StyleItem(
      title: 'Button Blazer',
      price: '\$580',
      rating: 4.9,
      reviews: 235,
      icon: Icons.checkroom_rounded,
      badgeColor: Color(0xFFF3F4F6),
    ),
    _StyleItem(
      title: 'Still Kelly',
      price: '\$280',
      rating: 4.7,
      reviews: 163,
      icon: Icons.shopping_bag_rounded,
      badgeColor: Color(0xFFFEE2E2),
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_StyleItem> get _filteredItems {
    if (_query.trim().isEmpty) return _items;
    return _items
        .where((e) => e.title.toLowerCase().contains(_query.toLowerCase()))
        .toList();
  }

  Widget _buildHomeTab() {
    final displayName =
        (widget.user.displayName != null && widget.user.displayName!.isNotEmpty)
            ? widget.user.displayName!
            : (widget.user.email ?? 'User');

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      children: [
        // Top Header: Brand + Notification + Avatar
        Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'SSENSE',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                Text(
                  'Hi, $displayName',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ],
            ),
            const Spacer(),
            Stack(
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {},
                ),
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: _promoYellow,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            const CircleAvatar(
              radius: 17,
              backgroundColor: Color(0xFFE5E7EB),
              child: Icon(Icons.person, color: Color(0xFF374151), size: 20),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Search Bar
        Container(
          padding: const EdgeInsets.only(left: 14, right: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F5F5),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: Colors.grey, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) => setState(() => _query = val),
                  decoration: const InputDecoration(
                    hintText: 'Search',
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: _promoYellow,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.search, size: 18, color: _darkBtn),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Promo Banner ("UP To 25% OFF")
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _promoYellow,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'UP To\n25% OFF',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        height: 1.1,
                        color: _darkBtn,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'ENDS SOON',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ElevatedButton(
                      onPressed: () => setState(() => _navIndex = 1),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _darkBtn,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Shop Now',
                            style: TextStyle(fontSize: 12),
                          ),
                          SizedBox(width: 6),
                          Icon(Icons.arrow_forward, size: 14),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.local_offer_rounded,
                    size: 56,
                    color: _darkBtn,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Section Title
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recommended Styles',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            TextButton(
              onPressed: () => setState(() => _navIndex = 1),
              child: Text(
                'See All >',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // 2-Column Product Grid
        GridView.builder(
          itemCount: _filteredItems.length,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            childAspectRatio: 0.82,
          ),
          itemBuilder: (context, index) {
            final item = _filteredItems[index];
            final isFav = _favorites.contains(index);

            return Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF0F0F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: item.badgeColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Icon(
                              item.icon,
                              size: 46,
                              color: _darkBtn,
                            ),
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (isFav) {
                                    _favorites.remove(index);
                                  } else {
                                    _favorites.add(index);
                                  }
                                });
                              },
                              child: Icon(
                                isFav
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 20,
                                color: isFav ? Colors.red : Colors.grey.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 13, color: Colors.amber),
                      const SizedBox(width: 3),
                      Text(
                        '${item.rating} (${item.reviews})',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        item.price,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: index == 0 ? _promoYellow : const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.shopping_cart_outlined,
                          size: 16,
                          color: _darkBtn,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeTab(),
      const Center(child: Text('Shop Screen')),
      Center(child: Text('Wishlist (${_favorites.length})')),
      const Center(child: Text('Cart Screen')),
      ProfileTab(user: widget.user),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(child: pages[_navIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _navIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: _darkBtn,
        unselectedItemColor: Colors.grey,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        onTap: (idx) => setState(() => _navIndex = idx),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.storefront_outlined), activeIcon: Icon(Icons.storefront), label: 'Shop'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), activeIcon: Icon(Icons.favorite), label: 'Wishlist'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), activeIcon: Icon(Icons.shopping_cart), label: 'Cart'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}