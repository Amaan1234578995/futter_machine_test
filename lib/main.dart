
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Products App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  List products = [];
  List filteredProducts = [];

  bool isLoading = true;
  bool hasError = false;

  final TextEditingController searchController =
      TextEditingController();

  // Fetch products from API
  Future<void> fetchProducts() async {

    setState(() {
      isLoading = true;
      hasError = false;
    });

    try {
      final response = await http.get(
        Uri.parse('https://fakestoreapi.com/products'),
      );

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        setState(() {
          products = data;
          filteredProducts = data;
          isLoading = false;
        });

      } else {
        throw Exception('Failed to load products');
      }

    } catch (e) {

      setState(() {
        hasError = true;
        isLoading = false;
      });

    }
  }

  // Search products
  void searchProducts(String value) {

    setState(() {

      filteredProducts = products.where((product) {
        return product['title']
            .toString()
            .toLowerCase()
            .contains(value.toLowerCase());
      }).toList();

    });
  }

  @override
  void initState() {
    super.initState();

    fetchProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text(
          'Products',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue,
        centerTitle: true,
      ),

      body: Column(
        children: [

          // Search Bar
          Padding(
            padding: const EdgeInsets.all(16),

            child: TextField(
              controller: searchController,
              onChanged: searchProducts,

              decoration: InputDecoration(
                hintText: 'Search products...',
                prefixIcon: const Icon(Icons.search),

                filled: true,
                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Loading Indicator
          if (isLoading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )

          // Error Message and Retry Button
          else if (hasError)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    const Text(
                      'Something went wrong!',
                      style: TextStyle(fontSize: 16),
                    ),

                    const SizedBox(height: 15),

                    ElevatedButton(
                      onPressed: fetchProducts,
                      child: const Text('Retry'),
                    ),

                  ],
                ),
              ),
            )

          // Products List
          else if (filteredProducts.isEmpty)
            const Expanded(
              child: Center(
                child: Text('No products found'),
              ),
            )

          else
            Expanded(
              child: ListView.builder(

                itemCount: filteredProducts.length,

                itemBuilder: (context, index) {

                  final product = filteredProducts[index];

                  return Card(

                    margin: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),

                    elevation: 3,

                    child: Padding(
                      padding: const EdgeInsets.all(12),

                      child: Row(
                        children: [

                          // Product Image
                          Image.network(
                            product['image'],
                            height: 90,
                            width: 90,
                            fit: BoxFit.contain,

                            errorBuilder: (context, error, stackTrace) {
                              return const SizedBox(
                                height: 90,
                                width: 90,
                                child: Icon(Icons.image_not_supported),
                              );
                            },
                          ),

                          const SizedBox(width: 15),

                          // Product Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,

                              children: [

                                Text(
                                  product['title'],
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,

                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 10),

                                Text(
                                  '\$ ${product['price']}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                              ],
                            ),
                          ),

                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

        ],
      ),
    );
  }
}
