import 'package:e_commerce/providers/cart_provider.dart';
import 'package:e_commerce/screens/order_success_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  // Add our loading state variable
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    // Get the cart. This time, we *want* to listen (default)
    // so this screen rebuilds when we remove an item.
    final cart = Provider.of<CartProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
      ),
      body: Column(
        children: [
          // The list of items
          Expanded(
            // If cart is empty, show a message
            child: cart.items.isEmpty
                ? const Center(child: Text('Your cart is empty.'))
                : ListView.builder(
                    itemCount: cart.items.length,
                    itemBuilder: (context, index) {
                      final cartItem = cart.items[index];
                      // A ListTile to show item details
                      return ListTile(
                        leading: CircleAvatar(
                          // Show a mini-image (or first letter)
                          child: Text(cartItem.name[0].toUpperCase()),
                        ),
                        title: Text(cartItem.name),
                        subtitle: Text('Qty: ${cartItem.quantity}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Total for this item
                            Text(
                              '₱${(cartItem.price * cartItem.quantity).toStringAsFixed(2)}',
                            ),
                            // Remove button
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                // Call the removeItem function
                                cart.removeItem(cartItem.id);
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),

          // The Total Price Summary
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total:',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '₱${cart.totalPrice.toStringAsFixed(2)}',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),

          // Place Order Button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50), // Wide button
              ),

              // Disable button if loading OR if cart is empty
              onPressed: (_isLoading || cart.items.isEmpty)
                  ? null
                  : () async {
                      // Start the loading spinner
                      setState(() {
                        _isLoading = true;
                      });

                      try {
                        // Get provider (listen: false is for functions)
                        final cartProvider =
                            Provider.of<CartProvider>(context, listen: false);

                        // Call our new methods
                        await cartProvider.placeOrder();
                        await cartProvider.clearCart();

                        // Navigate to success screen
                        if (mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                                builder: (context) => const OrderSuccessScreen()),
                            (route) => false,
                          );
                        }
                      } catch (e) {
                        // Show error if placeOrder() fails
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to place order: $e')),
                          );
                        }
                      } finally {
                        // ALWAYS stop the spinner
                        if (mounted) {
                          setState(() {
                            _isLoading = false;
                          });
                        }
                      }
                    },

              // Show spinner or text based on loading state
              child: _isLoading
                  ? const CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    )
                  : const Text('Place Order'),
            ),
          ),
        ],
      ),
    );
  }
}
