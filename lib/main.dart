import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/notebook_repository.dart';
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
    return ChangeNotifierProvider(
      key: ValueKey(userId),
      create: (_) => NotebookProvider(repository: repository),
      child: MaterialApp(
        title: 'My Courses Notebook',
        debugShowCheckedModeBanner: false,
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
