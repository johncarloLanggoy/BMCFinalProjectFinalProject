import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:ecommerce_app/screens/admin_panel_screen.dart';
import 'package:ecommerce_app/widgets/product_card.dart';
import 'package:ecommerce_app/screens/product_detail_screen.dart';
import 'package:ecommerce_app/providers/cart_provider.dart';
import 'package:ecommerce_app/screens/cart_screen.dart';
import 'package:ecommerce_app/screens/order_history_screen.dart';
import 'package:ecommerce_app/screens/profile_screen.dart';
import 'package:ecommerce_app/screens/chat_screen.dart';
import 'package:ecommerce_app/widgets/notification_icon.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _userRole = 'user';
  final User? _currentUser = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearchExpanded = false;

  @override
  void initState() {
    super.initState();
    _fetchUserRole();
  }

  Future<void> _fetchUserRole() async {
    if (_currentUser == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_currentUser!.uid)
          .get();

      if (doc.exists && doc.data() != null) {
        setState(() {
          _userRole = doc.data()!['role'];
        });
      }
    } catch (e) {
      print("Error fetching user role: $e");
    }
  }

  void _clearSearch() {
    _searchQuery = '';
    _searchController.clear();
    _isSearchExpanded = false;
    setState(() {});
  }

  void _toggleSearch() {
    _isSearchExpanded = !_isSearchExpanded;
    if (!_isSearchExpanded) {
      _searchQuery = '';
      _searchController.clear();
    }
    setState(() {});
  }

  void _updateSearchQuery(String value) {
    _searchQuery = value.toLowerCase();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _userRole == 'user' && !_isSearchExpanded
          ? _buildChatFAB()
          : null,
    );
  }

  // Build app bar separately to minimize rebuilds
  AppBar _buildAppBar() {
    return AppBar(
      leading: _isSearchExpanded
          ? IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: _toggleSearch,
        tooltip: 'Back',
      )
          : IconButton(
        icon: const Icon(Icons.search),
        onPressed: _toggleSearch,
        tooltip: 'Search',
      ),
      title: _isSearchExpanded
          ? TextField(
        controller: _searchController,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Search products...',
          border: InputBorder.none,
          hintStyle: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
          ),
        ),
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
        ),
        onChanged: _updateSearchQuery,
      )
          : Image.asset(
        'assets/images/app_logo.png',
        height: 40,
      ),
      actions: _isSearchExpanded
          ? [
        if (_searchQuery.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearSearch,
            tooltip: 'Clear search',
          ),
      ]
          : _buildRegularActions(),
    );
  }

  // Build body with separate state management
  Widget _buildBody() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('products')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text('No products found. Add some in the Admin Panel!'),
          );
        }

        final products = snapshot.data!.docs;

        return _buildProductGrid(products);
      },
    );
  }

  // Build product grid with search filtering
  Widget _buildProductGrid(List<QueryDocumentSnapshot> products) {
    // Filter products based on search query
    final filteredProducts = _searchQuery.isEmpty
        ? products
        : products.where((doc) {
      final productData = doc.data() as Map<String, dynamic>;
      final name = productData['name']?.toString().toLowerCase() ?? '';
      final description = productData['description']?.toString().toLowerCase() ?? '';
      return name.contains(_searchQuery) || description.contains(_searchQuery);
    }).toList();

    if (filteredProducts.isEmpty && _searchQuery.isNotEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'No products found',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              'Try different search terms',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _clearSearch,
              child: const Text('Clear Search'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Search info bar (only shown when searching)
        if (_searchQuery.isNotEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            child: Text(
              'Found ${filteredProducts.length} product${filteredProducts.length == 1 ? '' : 's'} for "$_searchQuery"',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

        // Products grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(10.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 3 / 4,
            ),
            itemCount: filteredProducts.length,
            itemBuilder: (context, index) {
              final productDoc = filteredProducts[index];
              final productData = productDoc.data() as Map<String, dynamic>;

              return ProductCard(
                productName: productData['name'],
                price: productData['price'],
                imageUrl: productData['imageUrl'],
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ProductDetailScreen(
                        productData: productData,
                        productId: productDoc.id,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // Build chat FAB
  Widget _buildChatFAB() {
    return StreamBuilder<DocumentSnapshot>(
      stream: _firestore.collection('chats').doc(_currentUser!.uid).snapshots(),
      builder: (context, snapshot) {
        int unreadCount = 0;
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data();
          if (data != null) {
            unreadCount = (data as Map<String, dynamic>)['unreadByUserCount'] ?? 0;
          }
        }

        return Badge(
          label: Text('$unreadCount'),
          isLabelVisible: unreadCount > 0,
          child: FloatingActionButton.extended(
            icon: const Icon(Icons.support_agent),
            label: const Text('Contact Admin'),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => ChatScreen(
                    chatRoomId: _currentUser!.uid,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // Build regular app bar actions (when not searching)
  List<Widget> _buildRegularActions() {
    return [
      // Cart icon with badge
      Consumer<CartProvider>(
        builder: (context, cart, child) {
          return Badge(
            label: Text(cart.itemCount.toString()),
            isLabelVisible: cart.itemCount > 0,
            child: IconButton(
              icon: const Icon(Icons.shopping_cart),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const CartScreen(),
                  ),
                );
              },
            ),
          );
        },
      ),

      // Notification icon
      const NotificationIcon(),

      // Order history icon
      IconButton(
        icon: const Icon(Icons.receipt_long),
        tooltip: 'My Orders',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const OrderHistoryScreen(),
            ),
          );
        },
      ),

      // Admin panel icon (only for admins)
      if (_userRole == 'admin')
        IconButton(
          icon: const Icon(Icons.admin_panel_settings),
          tooltip: 'Admin Panel',
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const AdminPanelScreen(),
              ),
            );
          },
        ),

      // Profile icon
      IconButton(
        icon: const Icon(Icons.person_outline),
        tooltip: 'Profile',
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const ProfileScreen(),
            ),
          );
        },
      ),
    ];
  }
}