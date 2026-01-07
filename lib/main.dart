import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import 'core/connectivity/connectivity_service.dart';
import 'core/local/hive_service.dart';
import 'core/network/dio_client.dart';
import 'features/auth/data/auth_repository_impl.dart';
import 'features/auth/presentation/auth_provider.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/recipes/data/recipe_repository_impl.dart';
import 'features/recipes/domain/recipe_entity.dart';
import 'features/recipes/presentation/home_page.dart';
import 'features/recipes/presentation/recipe_provider.dart';
import 'features/wishlist/presentation/wishlist_provider.dart';
import 'features/auth/presentation/intro_page.dart';
import 'shared/themes/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Initialize Hive
  final hiveService = HiveService();
  await hiveService.init(); 
  
  // Register Adapter
  Hive.registerAdapter(RecipeAdapter());

  // Open Boxes
  await hiveService.openBoxes();

  // 2. Initialize Core Services
  final dioClient = DioClient(hiveService);
  final connectivityService = ConnectivityService();

  // 3. Initialize Repositories
  final authRepository = AuthRepositoryImpl(dioClient, hiveService);
  final recipeRepository = RecipeRepositoryImpl(dioClient, hiveService);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepository)),
        ChangeNotifierProvider(create: (_) => RecipeProvider(recipeRepository)),
        ChangeNotifierProvider(create: (_) => WishlistProvider(hiveService)),
        Provider(create: (_) => connectivityService),
        StreamProvider<InternetConnectionStatus>(
          create: (_) => ConnectivityService().onStatusChange,
          initialData: InternetConnectionStatus.connected,
        ),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Recipe App',
      theme: AppTheme.lightTheme,
      // themeMode: ThemeMode.system, // Can toggle
      home: const IntroPage(),
      builder: (context, child) {
         // Offline Banner Overlay
         return Stack(
           children: [
             if (child != null) child,
             Positioned(
               top: 0,
               left: 0,
               right: 0,
               child: Consumer<InternetConnectionStatus>(
                 builder: (_, status, __) {
                   if (status == InternetConnectionStatus.disconnected) {
                     return const Material(
                       color: Colors.red,
                       child: Padding(
                         padding: EdgeInsets.all(4.0),
                         child: Text(
                           'Offline Mode - Showing Cached Data',
                           textAlign: TextAlign.center,
                           style: TextStyle(color: Colors.white, fontSize: 12),
                         ),
                       ),
                     );
                   }
                   return const SizedBox.shrink();
                 },
               ),
             ),
           ],
         );
      },
    );
  }
}
