import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/models/customer_model.dart';

class CustomerController extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<CustomerModel> _allCustomers = [];
  List<CustomerModel> _filteredCustomers = [];
  bool isLoading = false;
  String searchQuery = '';

  // Pagination
  int currentPage = 1;
  final int rowsPerPage = 10;
  Map<String, int> orderCountMap = {};

  List<CustomerModel> get paginatedData {
    final start = (currentPage - 1) * rowsPerPage;
    final end = start + rowsPerPage;
    final list = _filteredCustomers.isEmpty
        ? _allCustomers
        : _filteredCustomers;
    return list.sublist(start, end > list.length ? list.length : end);
  }

  int get totalPages {
    final list = _filteredCustomers.isEmpty
        ? _allCustomers
        : _filteredCustomers;
    return (list.length / rowsPerPage).ceil();
  }

  Future<void> fetchCustomers() async {
    isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore.collection('users').get();
      _allCustomers = snapshot.docs
          .map((doc) => CustomerModel.fromMap({'id': doc.id, ...doc.data()}))
          .toList();

      // Fetch order counts for each customer
      for (var customer in _allCustomers) {
        final orderSnapshot = await _firestore
            .collection('orders')
            .where('userId', isEqualTo: customer.id)
            .get();
        orderCountMap[customer.id] = orderSnapshot.docs.length;
      }

      currentPage = 1;
      isLoading = false;
      notifyListeners();
    } catch (e) {
      isLoading = false;
      notifyListeners();
      print('Error fetching customers: $e');
    }
  }

  void search(String query) {
    searchQuery = query;
    currentPage = 1;

    if (query.isEmpty) {
      _filteredCustomers = [];
    } else {
      _filteredCustomers = _allCustomers.where((customer) {
        final fullName = '${customer.firstName} ${customer.lastName}'
            .toLowerCase();
        final email = customer.email.toLowerCase();
        final phone = customer.phone.toLowerCase();
        final queryLower = query.toLowerCase();

        return fullName.contains(queryLower) ||
            email.contains(queryLower) ||
            phone.contains(queryLower);
      }).toList();
    }

    notifyListeners();
  }

  void changePage(int page) {
    if (page >= 1 && page <= totalPages) {
      currentPage = page;
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> getOrders(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: customerId)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }

  Future<void> delete(String customerId) async {
    try {
      // Delete customer from users collection
      await _firestore.collection('users').doc(customerId).delete();

      // Remove from local list
      _allCustomers.removeWhere((c) => c.id == customerId);
      _filteredCustomers.removeWhere((c) => c.id == customerId);
      orderCountMap.remove(customerId);

      // Adjust current page if needed
      if (currentPage > totalPages && currentPage > 1) {
        currentPage--;
      }

      notifyListeners();
    } catch (e) {
      print('Error deleting customer: $e');
    }
  }
}
