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

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Product> products = [];
  bool loading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    ApiService().fetchProducts().then((value) {
      setState(() {
        products = value;
        loading = false;
      });
    });
  }

  void _onNavTap(int index) {
    setState(() {
      _selectedIndex = index;
    });

    if (index == 1) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen()));
    } else if (index == 2) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoritesScreen()));
    } else if (index == 3) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final favProvider = Provider.of<FavoriteProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F5), // Light background from HTML
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: CustomScrollView(
                slivers: [
                  // 1. DISCOVER HEADER SECTION
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Icon(Icons.menu, size: 28),
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: Colors.grey[200],
                                backgroundImage: const NetworkImage("https://i.pravatar.cc/150"),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            "Discover",
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -1,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 2. SEARCH BAR
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: "Search furniture, audio, etc...",
                          prefixIcon: const Icon(Icons.search, size: 20),
                          suffixIcon: const Icon(Icons.tune, size: 20),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ),

                  // 3. ASYMMETRICAL STAGGERED GRID
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                    sliver: SliverMasonryGrid.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 24,
                      crossAxisSpacing: 16,
                      itemBuilder: (context, index) {
                        // ACHIEVING THE OFFSET:
                        // Left Column (even) = 0 padding
                        // Right Column (odd) = 45px top padding to push it down
                        return Padding(
                          padding: EdgeInsets.only(top: index.isOdd ? 45.0 : 0.0),
                          child: ProductCard(
                            product: products[index],
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailScreen(product: products[index]),
                                ),
                              );
                            },
                          ),
                        );
                      },
                      childCount: products.length,
                    ),
                  ),
                  
                  const SliverToBoxAdapter(child: SizedBox(height: 100)),
                ],
              ),
            ),
      
      // KEPT EXACTLY AS PER YOUR ORIGINAL CODE
      bottomNavigationBar: Container(
        // Adding a slight border top for that "real-world" polished feel
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: Colors.black.withOpacity(0.05), width: 1)),
        ),
        child: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex,
          onTap: _onNavTap,
          showSelectedLabels: false,   // Modern clean look
          showUnselectedLabels: false, // Modern clean look
          backgroundColor: Colors.white,
          unselectedItemColor: const Color(0xFF94A3B8), // Slate 400
          selectedItemColor: const Color(0xFF0F172A),   // Slate 900 (Consistency)
          elevation: 0,
          items: [
            // Home
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 0 ? Icons.home_filled : Icons.home_outlined),
              label: 'Home',
            ),
            
            // Cart
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(_selectedIndex == 1 ? Icons.shopping_bag : Icons.shopping_bag_outlined),
                  if (cartProvider.cartItems.isNotEmpty)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFFF4F425), // Neon Yellow Consistency
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${cartProvider.cartItems.length}',
                          style: const TextStyle(
                            color: Colors.black, // High contrast on yellow
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              label: 'Cart',
            ),

            // Favorites
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(_selectedIndex == 2 ? Icons.favorite : Icons.favorite_border),
                  if (favProvider.favorites.isNotEmpty)
                    Positioned(
                      right: -4,
                      top: -4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFF0F172A), // Dark dot for favorites
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${favProvider.favorites.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              label: 'Favorites',
            ),

            // Profile
            BottomNavigationBarItem(
              icon: Icon(_selectedIndex == 3 ? Icons.person_2 : Icons.person_2_outlined),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}