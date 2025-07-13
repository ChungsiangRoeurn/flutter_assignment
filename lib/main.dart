// =======================>> Flutter Core
import 'package:flutter/material.dart';

// =======================>> Third-party Packages
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

// =======================>> App Routes
import 'package:calendar/app_routes.dart';

// =======================>> Middleware
import 'package:calendar/middleware/auth_middleware.dart';
import 'package:calendar/middleware/network_middleware.dart';

// =======================>> Providers Components
import 'package:calendar/providers/global/auth_provider.dart';
import 'package:calendar/providers/global/network_provider.dart';
import 'package:calendar/providers/global/setting_provider.dart';
import 'package:calendar/providers/local/home_provider.dart';
import 'package:calendar/providers/local/product_provider.dart';
import 'package:calendar/providers/local/product/create_product_provider.dart';
import 'package:calendar/providers/local/product_type_provider.dart';
import 'package:calendar/providers/local/sale_provider.dart';

// =======================>> Screens - S1 Account
import 'package:calendar/screen/s1-account/login_screen.dart';
import 'package:calendar/screen/s1-account/profile_screen_2.dart';

// =======================>> Screens - S2 Admin - A1 Home
import 'package:calendar/screen/s2-admin/a1-home/home_screen.dart';

// =======================>> Screens - S2 Admin - A2 Product
import 'package:calendar/screen/s2-admin/a2-product/product_screen.dart';
import 'package:calendar/screen/s2-admin/a2-product/product/create_product_screen.dart';
import 'package:calendar/screen/s2-admin/a2-product/product/detail_product.dart';
import 'package:calendar/screen/s2-admin/a2-product/product/update_product_screen.dart';

// =======================>> Screens - S2 Admin - A2 Product Type
import 'package:calendar/screen/s2-admin/a2-product/product_type_screen.dart';
import 'package:calendar/screen/s2-admin/a2-product/product_type/create_product_type_screen.dart';
import 'package:calendar/screen/s2-admin/a2-product/product_type/update_product_type_screen.dart';

// =======================>> Screens - S2 Admin - A3 Sale
import 'package:calendar/screen/s2-admin/a3-sale/sale_screen.dart';

// =======================>> Shared Components
import 'package:calendar/shared/entity/helper/colors.dart';

// =======================>> Services
import 'package:calendar/services/network_service.dart';

// =======================>> Utilities
import 'package:calendar/utils/dio.client.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const flavor = String.fromEnvironment('FLAVOR', defaultValue: 'dev');
  await dotenv.load(fileName: '.env.$flavor');

  // Validate required variables
  final requiredVars = ['APP_NAME', 'API_URL', 'API_KEY'];
  for (var variable in requiredVars) {
    if (!dotenv.env.containsKey(variable)) {
      throw Exception('$variable is not set in .env.$flavor');
    }
  }

  final networkService = NetworkService();
  final networkProvider = NetworkProvider(networkService: networkService);
  await networkProvider.initialize();

  runApp(
    // ChangeNotifierProvider(create: (_) => AuthProvider(), child: const MyApp()),
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => SaleProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => CreateProductProvider()),
        ChangeNotifierProvider(create: (_) => ProductTypeProvider()),
        ChangeNotifierProvider(create: (_) => SettingProvider()),
        ChangeNotifierProvider.value(value: networkProvider),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    DioClient.setupInterceptors(context);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      builder: (context, child) {
        // return NetworkAwareWidget(
        //   showBanner: true,
        //   bannerDuration: const Duration(seconds: 4),
        //   child: child!,
        // );
        return NetworkMiddleware(child: child!);
      },
      theme: ThemeData(
        fontFamily: 'KantumruyPro',
        primaryColor: const Color(0xFF002458),
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF002458),
          secondary: HColors.blue,
          surface: Colors.white,
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(fontSize: 16, color: Colors.black),
          bodyMedium: TextStyle(fontSize: 14, color: Colors.black),
          bodySmall: TextStyle(fontSize: 12, color: Colors.grey),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
          scrolledUnderElevation: 0,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontFamily: 'KantumruyPro',
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: HColors.blue,
          unselectedItemColor: HColors.darkgrey,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          showUnselectedLabels: true,
          elevation: 0,
        ),
      ),
    );
  }
}

// Fixed Router Configuration
final GoRouter _router = GoRouter(
  initialLocation: AppRoutes.home,
  navigatorKey: GlobalKey<NavigatorState>(),
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        // Wrap the MainLayout with AuthMiddleware
        return AuthMiddleware(child: MainLayout(child: navigationShell));
      },
      branches: [
        StatefulShellBranch(
          navigatorKey: GlobalKey<NavigatorState>(),
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: GlobalKey<NavigatorState>(),
          routes: [
            GoRoute(
              path: AppRoutes.sale,
              builder: (context, state) => const SaleScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: GlobalKey<NavigatorState>(),
          routes: [
            GoRoute(
              path: AppRoutes.product,
              builder: (context, state) => const ProductScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: GlobalKey<NavigatorState>(),
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) => const ProfileScreen2(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.login,
      builder:
          (context, state) =>
              AuthMiddleware(child: const AuthLayout(child: LoginScreen())),
    ),
    GoRoute(
      path: AppRoutes.createProduct,
      builder: (context, state) => CreateProductsScreen(),
    ),
    GoRoute(
      path: AppRoutes.productType,
      builder: (context, state) => ProductTypeScreen(),
    ),
    GoRoute(
      path: AppRoutes.createProductType,
      builder: (context, state) => CreateProductTypeScreen(),
    ),
    GoRoute(
      path: '${AppRoutes.productDetail}/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        return DetailProduct(id: id!);
      },
    ),
    GoRoute(
      path: '${AppRoutes.updateProduct}/:id',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        return UpdateProductScreen(id: id!);
      },
    ),
    GoRoute(
      path: '${AppRoutes.updateProductType}/:id/:image/:name',
      builder: (context, state) {
        final id = state.pathParameters['id'];
        final image = state.pathParameters['image'];
        final name = state.pathParameters['name'];
        return UpdateProductTypeScreen(id: id!, image: image!, name: name!);
      },
    ),
    // Removed duplicate product route
  ],
  errorBuilder:
      (context, state) => Scaffold(
        body: Center(
          child: Text(
            'Error: ${state.error}',
            style: const TextStyle(fontSize: 18, color: Colors.red),
          ),
        ),
      ),
);

/// Main Layout with Enhanced Bottom Navigation Bar
class MainLayout extends StatefulWidget {
  final Widget child;
  const MainLayout({required this.child, super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          // boxShadow: [
          //   BoxShadow(
          //     color: Colors.black12,
          //     blurRadius: 10,
          //     offset: Offset(0, -2),
          //   ),
          // ],
          // borderRadius: BorderRadius.vertical(top: Radius.circular(16.0)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            // Skip the middle add button (index 2)
            if (index == 2) {
              _showAddRequestBottomSheet(context);
              return;
            }

            setState(() => _currentIndex = index);

            switch (index) {
              case 0:
                context.go(AppRoutes.home);
                break;
              case 1:
                context.go(AppRoutes.sale);
                break;
              case 3:
                context.go(AppRoutes.product);
                break;
              case 4:
                context.go(AppRoutes.profile);
                break;
            }
          },
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.home, 0),
              activeIcon: _buildNavIcon(Icons.home, 0, active: true),
              label: 'ទំព័រដើម',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.production_quantity_limits, 1),
              activeIcon: _buildNavIcon(
                Icons.production_quantity_limits,
                1,
                active: true,
              ),
              label: 'ការលក់',
            ),
            BottomNavigationBarItem(
              icon: GestureDetector(
                onTap: () {
                  _showAddRequestBottomSheet(context);
                },
                child: Container(
                  padding: const EdgeInsets.all(6.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(50),
                    color: HColors.blue,
                  ),
                  child: const Icon(
                    Icons.add,
                    size: 28.0,
                    color: HColors.yellow,
                  ),
                ),
              ),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.category_rounded, 3),
              activeIcon: _buildNavIcon(
                Icons.category_rounded,
                3,
                active: true,
              ),
              label: 'ផលិតផល',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(Icons.person, 4),
              activeIcon: _buildNavIcon(Icons.person, 4, active: true),
              label: 'គណនី',
            ),
          ],
        ),
      ),
    );
  }

  void _showAddRequestBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(5.0)),
      ),
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // const SizedBox(height: 16.0),
              _buildBottomSheetOption(
                icon: Icons.category_rounded,
                label: 'ផលិតផល',
                onTap: () {
                  context.push(AppRoutes.createProduct);
                  // Add your navigation logic here
                },
              ),
              // const SizedBox(height: 12.0),
              _buildBottomSheetOption(
                icon: Icons.category_rounded,
                label: 'ប្រភេទផលិតផល',
                onTap: () {
                  context.push(AppRoutes.createProductType);
                  // Add your navigation logic here
                },
              ),
              // const SizedBox(height: 16.0),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomSheetOption({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(5),
          // decoration: BoxDecoration(
          //   // color: Colors.white,
          //   borderRadius: BorderRadius.circular(2.0),
          // ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8.0),
                // decoration: BoxDecoration(
                //   // color: Colors.grey[200],
                //   // shape: BoxShape.circle,
                // ),
                child: Icon(icon, size: 24.0, color: HColors.darkgrey),
              ),
              const SizedBox(width: 12.0),
              Text(
                label,
                style: TextStyle(
                  fontSize: 16.0,
                  fontWeight: FontWeight.w500,
                  // color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavIcon(IconData icon, int index, {bool active = false}) {
    return Container(
      padding: const EdgeInsets.all(6.0),
      child: Icon(
        icon,
        size: 28.0,
        color:
            active && _currentIndex == index
                ? Theme.of(context).colorScheme.secondary
                : HColors.darkgrey,
      ),
    );
  }
}

/// Auth Layout with Professional Design
class AuthLayout extends StatelessWidget {
  final Widget child;
  const AuthLayout({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.grey[100]!, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Expanded(child: child),
                Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: Text(
                    '© ${DateTime.now().year} ${dotenv.env['APP_NAME']}',
                    style: TextStyle(fontSize: 12.0, color: Colors.grey[600]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
