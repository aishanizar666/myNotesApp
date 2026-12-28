import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/notebook_repository.dart';
import 'data/ai_service.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/courses_screen.dart';
import 'screens/important_dates_screen.dart';
import 'screens/profile_screen.dart';
import 'providers/notebook_provider.dart';
import 'providers/user_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://swjofcdtwqkyuqitpsio.supabase.co',
    publishableKey: 'sb_publishable_ypUf9K5hqYbuNYrkhTpV-w_eSnYsQYN',
  );

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (_) => AiService()),
        ChangeNotifierProvider(
          create: (context) => UserProvider()..watchSession(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  final NotebookRepository? repository;
  const MyApp({super.key, this.repository});

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<UserProvider>().userId;
    const blue = Color(0xFF39587E);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    );
    return ChangeNotifierProvider(
      key: ValueKey(userId),
      create: (_) => NotebookProvider(repository: repository),
      child: MaterialApp(
        title: 'My Courses Notebook',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF405C85),
            primary: blue,
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: blue,
            scrolledUnderElevation: 0,
            titleTextStyle: TextStyle(
              color: blue,
              fontSize: 21,
              fontWeight: FontWeight.w500,
            ),
          ),
          drawerTheme: const DrawerThemeData(backgroundColor: Colors.white),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
            prefixIconColor: blue,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: blue,
            foregroundColor: Colors.white,
            elevation: 2,
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: Color(0xFFD8DFE8)),
            ),
          ),
          listTileTheme: const ListTileThemeData(iconColor: blue),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(64, 46),
              shape: buttonShape,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: blue,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(64, 46),
              shape: buttonShape,
            ),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) =>
              userId == null ? const LoginScreen() : const CoursesScreen(),
          if (userId != null) ...{
            '/courses': (context) => const CoursesScreen(),
            '/important-dates': (context) => const ImportantDatesScreen(),
            '/profile': (context) => const ProfileScreen(),
          } else
            '/register': (context) => const RegisterScreen(),
        },
      ),
    );
  }
}
