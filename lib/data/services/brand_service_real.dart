import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/brand_model.dart';

class BrandService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Lấy tất cả brands
  Future<List<BrandModel>> getAllBrands() async {
    try {
      final snapshot = await _firestore
          .collection('brands')
          .orderBy('name')
          .get();

      return snapshot.docs.map((doc) => BrandModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw Exception('Lỗi khi tải danh sách thương hiệu: $e');
    }
  }

  /// Lấy brands nổi bật (featured)
  Future<List<BrandModel>> getAllFeaturedBrands() async {
    try {
      final snapshot = await _firestore
          .collection('brands')
          .where('isFeatured', isEqualTo: true)
          .where('isActive', isEqualTo: true)
          .orderBy('name')
          .get();

      return snapshot.docs.map((doc) => BrandModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw Exception('Lỗi khi tải thương hiệu nổi bật: $e');
    }
  }

  /// Lấy brand theo ID
  Future<BrandModel?> getBrandById(String brandId) async {
    try {
      final doc = await _firestore.collection('brands').doc(brandId).get();

      if (!doc.exists) return null;

      return BrandModel.fromSnapshot(doc);
    } catch (e) {
      throw Exception('Lỗi khi tải thông tin thương hiệu: $e');
    }
  }

  /// Lấy brands phổ biến (có nhiều sản phẩm nhất)
  Future<List<BrandModel>> getPopularBrands({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection('brands')
          .where('isActive', isEqualTo: true)
          .orderBy('productsCount', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => BrandModel.fromSnapshot(doc)).toList();
    } catch (e) {
      throw Exception('Lỗi khi tải thương hiệu phổ biến: $e');
    }
  }

  /// Tìm kiếm brands theo tên
  Future<List<BrandModel>> searchBrands(String query) async {
    try {
      final snapshot = await _firestore
          .collection('brands')
          .where('isActive', isEqualTo: true)
          .orderBy('name')
          .get();

      // Filter locally vì Firestore không hỗ trợ LIKE query tốt
      final results = snapshot.docs
          .map((doc) => BrandModel.fromSnapshot(doc))
          .where(
            (brand) => brand.name.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();

      return results;
    } catch (e) {
      throw Exception('Lỗi khi tìm kiếm thương hiệu: $e');
    }
  }
}
