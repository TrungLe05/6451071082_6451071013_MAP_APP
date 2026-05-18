import 'package:flutter/material.dart';
import '../data/models/product_model.dart';
import '../data/models/brand_model.dart';
import '../data/models/category_model.dart';
import '../data/models/attribute_model.dart';
import '../data/services/product_service.dart';
import '../data/services/brand_service.dart';
import '../data/services/category_service.dart';
import '../data/services/attribute_service.dart';
import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductController extends ChangeNotifier {
  final ProductService productService = ProductService();
  final BrandService brandService = BrandService();
  final CategoryService categoryService = CategoryService();
  final AttributeService attributeService = AttributeService();
  StreamSubscription? _subscription;
  List<BrandModel> brands = [];
  List<CategoryModel> categories = [];
  List<AttributeModel> attributes = [];

  Future<void> loadInitialData() async {
    brands = await brandService.getAllBrands();
    categories = await categoryService.getCategories();
    attributes = await attributeService.getAll().first;
    notifyListeners();
  }

  Future<void> save(ProductModel model, {bool isUpdate = false}) async {
    if (isUpdate) {
      await productService.update(model);
    } else {
      await productService.create(model);
    }
  }

  List<ProductModel> allProducts = [];
  List<ProductModel> filteredProducts = [];
  int currentPage = 0;
  int rowsPerPage = 10;

  void setData(List<ProductModel> data) {
    if (allProducts.length == data.length) return;
    allProducts = data.where((e) => e.isDeleted == false).toList();
    filteredProducts = allProducts;
    print("Debug: " + filteredProducts.length.toString());
    notifyListeners();
  }

  ProductController() {
    _listenProducts();
    loadInitialData();
    addSampleProductsIfEmpty();
  }

  void _listenProducts() {
    print("ProductController: Starting to listen to products stream...");
    _subscription = productService.getAll().listen(
      (data) {
        print(
          "ProductController: Received ${data.length} products from Firestore",
        );
        allProducts = data.where((e) => !e.isDeleted).toList();
        filteredProducts = allProducts;
        print(
          "ProductController: Filtered to ${filteredProducts.length} active products",
        );
        notifyListeners();
      },
      onError: (error) {
        print("ProductController: Error listening to products: $error");
      },
    );
  }

  void search(String keyword) {
    if (keyword.isEmpty) {
      filteredProducts = allProducts;
    } else {
      filteredProducts = allProducts
          .where((e) => e.title.toLowerCase().contains(keyword.toLowerCase()))
          .toList();
    }
    currentPage = 0;
    notifyListeners();
  }

  List<ProductModel> get paginatedData {
    final start = currentPage * rowsPerPage;
    final end = start + rowsPerPage;
    return filteredProducts.sublist(
      start,
      end > filteredProducts.length ? filteredProducts.length : end,
    );
  }

  int get totalPages => filteredProducts.isEmpty
      ? 1
      : (filteredProducts.length / rowsPerPage).ceil();

  void nextPage() {
    if (currentPage < totalPages - 1) {
      currentPage++;
      notifyListeners();
    }
  }

  void previousPage() {
    if (currentPage > 0) {
      currentPage--;
      notifyListeners();
    }
  }

  Future<void> addSampleProductsIfEmpty() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('products')
          .get();
      if (snapshot.docs.isEmpty) {
        print("ProductController: No products found, adding sample data...");
        await _addSampleProducts();
      } else {
        print(
          "ProductController: Found ${snapshot.docs.length} existing products",
        );
      }
    } catch (e) {
      print("ProductController: Error checking products: $e");
    }
  }

  Future<void> _addSampleProducts() async {
    final products = [
      {
        'title': 'iPhone 15 Pro',
        'lowerTitle': 'iphone 15 pro',
        'description': 'Latest iPhone with advanced features',
        'sku': 'IPH15P-128',
        'price': 999.0,
        'salePrice': 899.0,
        'thumbnail': 'https://via.placeholder.com/150',
        'images': ['https://via.placeholder.com/150'],
        'productType': 'physical',
        'stock': 50,
        'isOutOfStock': false,
        'soldQuantity': 10,
        'brandId': 'apple',
        'categoryIds': ['smartphones'],
        'tags': ['apple', 'iphone', 'smartphone'],
        'attributes': [],
        'variations': [],
        'isRecommended': true,
        'isFeatured': true,
        'isActive': true,
        'isDraft': false,
        'isDeleted': false,
        'onSale': true,
        'saleStartDate': Timestamp.now(),
        'saleEndDate': Timestamp.now().toDate().add(const Duration(days: 30)),
        'views': 100,
        'rating': 4.5,
        'ratingCount': 20,
        'reviewsCount': 15,
        'fiveStarCount': 10,
        'fourStarCount': 5,
        'threeStarCount': 0,
        'twoStarCount': 0,
        'oneStarCount': 0,
        'likes': 50,
        'createdBy': 'admin',
        'updatedBy': 'admin',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
      {
        'title': 'Samsung Galaxy S24',
        'lowerTitle': 'samsung galaxy s24',
        'description': 'Powerful Android smartphone',
        'sku': 'SGS24-256',
        'price': 799.0,
        'salePrice': 749.0,
        'thumbnail': 'https://via.placeholder.com/150',
        'images': ['https://via.placeholder.com/150'],
        'productType': 'physical',
        'stock': 30,
        'isOutOfStock': false,
        'soldQuantity': 5,
        'brandId': 'samsung',
        'categoryIds': ['smartphones'],
        'tags': ['samsung', 'galaxy', 'android'],
        'attributes': [],
        'variations': [],
        'isRecommended': false,
        'isFeatured': true,
        'isActive': true,
        'isDraft': false,
        'isDeleted': false,
        'onSale': false,
        'views': 80,
        'rating': 4.2,
        'ratingCount': 15,
        'reviewsCount': 12,
        'fiveStarCount': 6,
        'fourStarCount': 4,
        'threeStarCount': 3,
        'twoStarCount': 2,
        'oneStarCount': 0,
        'likes': 30,
        'createdBy': 'admin',
        'updatedBy': 'admin',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
      },
    ];

    for (final product in products) {
      await FirebaseFirestore.instance.collection('products').add(product);
      print("ProductController: Added sample product: ${product['title']}");
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
