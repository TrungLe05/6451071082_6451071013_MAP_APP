import 'package:_6451071082_6451071013_map_web/controllers/auth_controller.dart';
import 'package:_6451071082_6451071013_map_web/views/attributes/attribute_page.dart';
import 'package:_6451071082_6451071013_map_web/views/auth/login_page.dart';
import 'package:_6451071082_6451071013_map_web/views/brands/brands_page.dart';
import 'package:_6451071082_6451071013_map_web/views/categories/category_page.dart';
import 'package:_6451071082_6451071013_map_web/views/coupons/coupons_page.dart';
import 'package:_6451071082_6451071013_map_web/views/customers/customers_page.dart';
import 'package:_6451071082_6451071013_map_web/views/dashboard/dashboard_page.dart';
import 'package:_6451071082_6451071013_map_web/views/layout/admin_layout.dart';
import 'package:_6451071082_6451071013_map_web/views/orders/orders_page.dart';
import 'package:_6451071082_6451071013_map_web/views/product_review/all_review_screen.dart';
import 'package:_6451071082_6451071013_map_web/views/products/product_list_page.dart';
import 'package:flutter/material.dart';

class AppRouterDelegate extends RouterDelegate<String>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<String> {
  final GlobalKey<NavigatorState> navigatorKey;
  final AuthController authController;
  String _currentPath = "/login";
  AppRouterDelegate(this.authController)
    : navigatorKey = GlobalKey<NavigatorState>() {
    authController.addListener(notifyListeners);
  }
  @override
  String? get currentConfiguration => _currentPath;
  @override
  Widget build(BuildContext context) {
    if (!authController.isLoggedIn) {
      return Navigator(
        key: navigatorKey,
        pages: const [MaterialPage(child: LoginPage())],
        onPopPage: (route, result) => route.didPop(result),
      );
    }
    Widget page;
    switch (_currentPath) {
      case "/products":
        page = const ProductListPage();
        break;
      case "/attributes":
        page = const AttributesPage();
        break;
      case "/coupons":
        page = const CouponsPage();
        break;
      case "/brands":
        page = const BrandsPage();
        break;
      case "/orders":
        page = const OrderPage();
        break;
      case "/categories":
        page = const CategoriesPage();
        break;
      case "/customers":
        page = const CustomersPage();
        break;
      case "/reviews":
        page = const AllReviewScreen();
        break;
      case "/dashboard":
        page = const MyDashboard();
        break;
      default:
        page = const Center(child: Text("Dashboard Page"));
    }
    return Navigator(
      key: navigatorKey,
      pages: [
        MaterialPage(
          child: AdminLayout(
            currentRoute: _currentPath, // truyền route hiện tại
            onNavigate: (path) {
              _currentPath = path;
              notifyListeners();
            },
            child: page,
          ),
        ),
      ],
      onPopPage: (route, result) => route.didPop(result),
    );
  }

  @override
  Future<void> setNewRoutePath(String configuration) async {
    _currentPath = configuration;
  }
}

class AppRouteParser extends RouteInformationParser<String> {
  @override
  Future<String> parseRouteInformation(
    RouteInformation routeInformation,
  ) async {
    return routeInformation.location ?? "/login";
  }

  @override
  RouteInformation restoreRouteInformation(String configuration) {
    return RouteInformation(location: configuration);
  }
}
