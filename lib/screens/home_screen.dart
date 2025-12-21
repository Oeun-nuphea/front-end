import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../models/products.dart';
import '../widgets/product_card.dart';
import '../providers/cart_provider.dart';
import '../providers/favorite_provider.dart';
import 'detail_screen.dart';
import 'cart_screen.dart';
import 'profile_screen.dart';
import 'favorites_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> products = [];
  bool loading = true;
  int _selectedIndex = 0;
  bool _showOnlyPopular = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  // 1. Unified Data Loading (Products + Favorites)
  Future<void> _loadInitialData() async {
    try {
      // Fetch user favorites from Firebase immediately
      Future.microtask(
        () => Provider.of<FavoriteProvider>(
          context,
          listen: false,
        ).fetchFavorites(),
      );

      // Fetch product catalog from Firestore
      final data = await ApiService().fetchProducts();
      if (mounted) {
        setState(() {
          products = data;
          loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => loading = false);
      debugPrint("Init Error: $e");
    }
  }

  void _onNavTap(int index) {
    if (index == _selectedIndex) return;

    setState(() => _selectedIndex = index);

    // Navigation logic based on index
    switch (index) {
      case 1:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CartScreen()),
        ).then((_) => setState(() => _selectedIndex = 0));
        break;
      case 2:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FavoritesScreen()),
        ).then((_) => setState(() => _selectedIndex = 0));
        break;
      case 3:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()),
        ).then((_) => setState(() => _selectedIndex = 0));
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final favProvider = Provider.of<FavoriteProvider>(context);

    // 2. FILTER THE LIST LOCALLY BASED ON THE BUTTON
    final List<Product> displayedProducts = _showOnlyPopular
        ? products.where((p) => p.isPopular).toList()
        : products;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F5), // Artisanal Light Grey
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF0F172A)),
            )
          : SafeArea(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  // --- 1. APP BAR / HEADER ---
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          const Text(
                            "Scam shop",
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // --- 2. SEARCH BAR ---
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: "Search for furniture...",
                          hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Color(0xFF64748B),
                          ),
                          suffixIcon: const Icon(
                            Icons.tune_rounded,
                            color: Color(0xFF0F172A),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 16,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(20),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // --- 3. NEW: POPULAR FILTER CHIPS ---
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          _buildFilterChip(
                            label: "All Items",
                            isSelected: !_showOnlyPopular,
                            onTap: () =>
                                setState(() => _showOnlyPopular = false),
                          ),
                          const SizedBox(width: 12),
                          _buildFilterChip(
                            label: "Popular",
                            isSelected: _showOnlyPopular,
                            onTap: () =>
                                setState(() => _showOnlyPopular = true),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // --- 3. PRODUCT GRID ---
                  // --- 3. PRODUCT GRID ---
                  displayedProducts
                          .isEmpty // 1. Check the filtered list
                      ? const SliverFillRemaining(
                          child: Center(
                            child: Text("No popular products found."),
                          ),
                        )
                      : SliverPadding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 20,
                          ),
                          sliver: SliverMasonryGrid.count(
                            crossAxisCount: 2,
                            mainAxisSpacing: 24,
                            crossAxisSpacing: 16,
                            itemBuilder: (context, index) {
                              final product =
                                  displayedProducts[index]; // 2. Use filtered list
                              return Padding(
                                padding: EdgeInsets.only(
                                  top: index.isOdd ? 45.0 : 0.0,
                                ),
                                child: ProductCard(
                                  product: product,
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            DetailScreen(product: product),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                            childCount: displayedProducts
                                .length, // 3. Use filtered length
                          ),
                        ),
                ],
              ),
            ),

      // --- 4. BOTTOM NAVIGATION BAR ---
      bottomNavigationBar: _buildBottomNav(cartProvider, favProvider),
    );
  }

  Widget _buildBottomNav(CartProvider cart, FavoriteProvider fav) {
    final String? uid = FirebaseAuth.instance.currentUser?.uid;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.black.withOpacity(0.05), width: 1),
        ),
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onNavTap,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        backgroundColor: Colors.white,
        unselectedItemColor: const Color(0xFF94A3B8),
        selectedItemColor: const Color(0xFF0F172A),
        elevation: 0,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_filled),
            label: 'Home',
          ),

          // --- CART BADGE WITH FIREBASE ---
          BottomNavigationBarItem(
            icon: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('carts')
                  .where('userId', isEqualTo: uid)
                  .snapshots(),
              builder: (context, snapshot) {
                int count = snapshot.hasData ? snapshot.data!.docs.length : 0;
                return _navIconWithBadge(
                  Icons.shopping_bag_outlined,
                  count,
                  const Color(0xFFF4F425),
                );
              },
            ),
            label: 'Cart',
          ),

          // --- FAVORITES BADGE ---
          BottomNavigationBarItem(
            icon: _navIconWithBadge(
              Icons.favorite_outline,
              fav.favorites.length,
              const Color(0xFF0F172A),
            ),
            label: 'Favs',
          ),

          const BottomNavigationBarItem(
            icon: Icon(Icons.person_2_outlined),
            label: 'Profile',
          ),
        ],
      ),
    );
  }

  // Helper to keep the code clean
  Widget _navIconWithBadge(IconData icon, int count, Color badgeColor) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        if (count > 0)
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                '$count',
                style: TextStyle(
                  color: badgeColor == const Color(0xFFF4F425)
                      ? Colors.black
                      : Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0F172A) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? Colors.transparent : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF64748B),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
