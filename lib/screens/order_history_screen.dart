import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:e_commerce/widgets/order_card.dart'; // Import our new card

class OrderHistoryScreen extends StatelessWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the current user
    final User? user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Orders'),
      ),
      // Check if the user is logged in
      body: user == null
          ? const Center(
              child: Text('Please log in to see your orders.'),
            )
          // If logged in, show the StreamBuilder
          : StreamBuilder<QuerySnapshot>(
              // THIS IS THE CRITICAL NEW QUERY
              stream: FirebaseFirestore.instance
                  .collection('orders')
                  // Filter the 'orders' collection
                  .where('userId', isEqualTo: user.uid)
                  // Sort by date, newest first
                  .orderBy('createdAt', descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                // Handle loading state
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // Handle error state
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                // Handle no data (no orders)
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text('You have not placed any orders yet.'),
                  );
                }

                // We have data! Get the list of order documents
                final orderDocs = snapshot.data!.docs;

                // Use ListView.builder to show the list
                return ListView.builder(
                  itemCount: orderDocs.length,
                  itemBuilder: (context, index) {
                    // Get the data for a single order
                    final orderData = orderDocs[index].data() as Map<String, dynamic>;

                    // Return our custom OrderCard widget
                    return OrderCard(orderData: orderData);
                  },
                );
              },
            ),
    );
  }
}

