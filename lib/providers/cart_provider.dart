import 'dart:async'; // For StreamSubscription
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// A simple class to hold the data for an item in the cart
class CartItem {
  final String id; // The unique product ID
  final String name;
  final double price;
  int quantity; // Quantity can change, so it's not final

  CartItem({
    required this.id,
    required this.name,
    required this.price,
    this.quantity = 1, // Default to 1 when added
  });

  // A method to convert our CartItem object into a Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }

  // A factory constructor to create a CartItem from a Map
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      id: json['id'],
      name: json['name'],
      price: json['price'],
      quantity: json['quantity'],
    );
  }
}

// The CartProvider class "mixes in" ChangeNotifier
class CartProvider with ChangeNotifier {
  // This is the private list of items.
  // No one outside this class can access it directly.
  List<CartItem> _items = [];

  // New properties for auth and database
  String? _userId; // Will hold the current user's ID
  StreamSubscription? _authSubscription; // To listen to auth changes

  // Get Firebase instances
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // A public "getter" to let widgets *read* the list of items
  List<CartItem> get items => _items;

  // A public "getter" to calculate the total number of items
  int get itemCount {
    int total = 0;
    for (var item in _items) {
      total += item.quantity;
    }
    return total;
  }

  // A public "getter" to calculate the total price
  double get totalPrice {
    double total = 0.0;
    for (var item in _items) {
      total += (item.price * item.quantity);
    }
    return total;
  }

  // Constructor (no heavy work here to avoid splash deadlocks)
  CartProvider() {
    print('CartProvider created.');
  }

  // Initialize auth listener (call from main before runApp)
  void initializeAuthListener() {
    print('CartProvider auth listener initialized');
    _authSubscription = _auth.authStateChanges().listen((User? user) {
      if (user == null) {
        // User is logged out
        print('User logged out, clearing cart.');
        _userId = null;
        _items = [];
      } else {
        // User is logged in
        print('User logged in: ${user.uid}. Fetching cart...');
        _userId = user.uid;
        _fetchCart();
      }
      notifyListeners();
    });
  }

  // Fetches the cart from Firestore
  Future<void> _fetchCart() async {
    if (_userId == null) return; // Not logged in, nothing to fetch

    try {
      // Get the user's specific cart document
      final doc = await _firestore.collection('userCarts').doc(_userId).get();

      if (doc.exists && doc.data()!['cartItems'] != null) {
        // Get the list of items from the document
        final List<dynamic> cartData = doc.data()!['cartItems'];

        // Convert that list of Maps into our List<CartItem>
        _items = cartData.map((item) => CartItem.fromJson(item)).toList();
        print('Cart fetched successfully: ${_items.length} items');
      } else {
        // The user has no saved cart, start with an empty one
        _items = [];
      }
    } catch (e) {
      print('Error fetching cart: $e');
      _items = []; // On error, default to an empty cart
    }

    notifyListeners(); // Update the UI
  }

  // Saves the current local cart to Firestore
  Future<void> _saveCart() async {
    if (_userId == null) return; // Not logged in, nowhere to save

    try {
      // Convert our List<CartItem> into a List<Map>
      final List<Map<String, dynamic>> cartData =
          _items.map((item) => item.toJson()).toList();

      // Find the user's document and set the 'cartItems' field
      await _firestore.collection('userCarts').doc(_userId).set({
        'cartItems': cartData,
      });

      print('Cart saved to Firestore');
    } catch (e) {
      print('Error saving cart: $e');
    }
  }

  // The main logic: "Add Item to Cart"
  void addItem(String id, String name, double price) {
    // Check if the item is already in the cart
    var index = _items.indexWhere((item) => item.id == id);

    if (index != -1) {
      // If YES: just increase the quantity
      _items[index].quantity++;
    } else {
      // If NO: add it to the list as a new item
      _items.add(CartItem(id: id, name: name, price: price));
    }

    _saveCart(); // Save to Firestore
    notifyListeners(); // CRITICAL: This tells all "listening" widgets to rebuild!
  }

  // The "Remove Item from Cart" logic
  void removeItem(String id) {
    _items.removeWhere((item) => item.id == id);

    _saveCart(); // Save to Firestore
    notifyListeners(); // Tell widgets to rebuild
  }

  // Creates an order in the 'orders' collection
  Future<void> placeOrder() async {
    // Check if we have a user and items
    if (_userId == null || _items.isEmpty) {
      // Don't place an order if cart is empty or user is logged out
      throw Exception('Cart is empty or user is not logged in.');
    }

    try {
      // Convert our List<CartItem> to a List<Map> using toJson()
      final List<Map<String, dynamic>> cartData =
          _items.map((item) => item.toJson()).toList();

      // Get total price and item count from our getters
      final double total = totalPrice;
      final int count = itemCount;

      // Create a new document in the 'orders' collection
      await _firestore.collection('orders').add({
        'userId': _userId,
        'items': cartData, // Our list of item maps
        'totalPrice': total,
        'itemCount': count,
        'status': 'Pending', // IMPORTANT: For admin verification
        'createdAt': FieldValue.serverTimestamp(), // For sorting
      });
    } catch (e) {
      print('Error placing order: $e');
      // Re-throw the error so the UI can catch it
      throw e;
    }
  }

  // Clears the cart locally AND in Firestore
  Future<void> clearCart() async {
    // Clear the local list
    _items = [];

    // If logged in, clear the Firestore cart as well
    if (_userId != null) {
      try {
        // Set the 'cartItems' field in their cart doc to an empty list
        await _firestore.collection('userCarts').doc(_userId).set({
          'cartItems': [],
        });
        print('Firestore cart cleared.');
      } catch (e) {
        print('Error clearing Firestore cart: $e');
      }
    }

    // Notify all listeners (this will clear the UI)
    notifyListeners();
  }

  // Dispose method to cancel stream listener
  @override
  void dispose() {
    _authSubscription?.cancel(); // Cancel the auth listener
    super.dispose();
  }
}
