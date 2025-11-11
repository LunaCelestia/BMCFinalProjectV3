import 'package:flutter/material.dart';

// This is a simple StatelessWidget
class ProductCard extends StatelessWidget {
  // We'll require the data we need to display
  final String productName;
  final double price;
  final String imageUrl;
  final VoidCallback onTap;

  // The constructor takes this data
  const ProductCard({
    super.key,
    required this.productName,
    required this.price,
    required this.imageUrl,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // A Card widget gives us a nice shadow and rounded corners
    return InkWell(
      onTap: onTap, // Call the function we passed in
      child: Card(
        elevation: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // This is for the Image
            Expanded(
              child: Image.network(
                imageUrl, // This loads the image from the URL!
                fit: BoxFit.cover, // This makes the image fill its box

                // Show a loading spinner while the image downloads
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },

                // Show an error icon if the URL is bad
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Icon(Icons.broken_image,
                        size: 40, color: Colors.grey),
                  );
                },
              ),
            ),

            // A container for the text, with padding
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The Product Name
                  Text(
                    productName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 1, // Only one line
                    overflow: TextOverflow.ellipsis, // Show "..." if too long
                  ),
                  const SizedBox(height: 4),

                  // The Price
                  Text(
                    // Format the number to 2 decimal places
                    '₱${price.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

