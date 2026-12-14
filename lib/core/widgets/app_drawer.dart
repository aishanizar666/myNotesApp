import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/notebook_provider.dart';
import '../../providers/user_provider.dart';
import '../routes.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  void openPage(BuildContext context, String route) {
    Navigator.pop(context); // close the drawer
    Navigator.pushReplacementNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Consumer<UserProvider>(
            builder: (context, user, child) {
              return UserAccountsDrawerHeader(
                accountName: Text(user.name),
                accountEmail: Text(user.email),
                currentAccountPicture: const CircleAvatar(child: Icon(Icons.person)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.book),
            title: const Text('My Courses'),
            onTap: () => openPage(context, AppRoutes.courses),
          ),
          ListTile(
            leading: const Icon(Icons.event),
            title: const Text('Important Dates'),
            onTap: () => openPage(context, AppRoutes.importantDates),
          ),
          ListTile(
            leading: const Icon(Icons.person),
            title: const Text('Profile'),
            onTap: () => openPage(context, AppRoutes.profile),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Logout'),
            onTap: () => logout(context),
          ),
        ],
      ),
    );
  }
}

void logout(BuildContext context) {
  context.read<UserProvider>().logout();
  context.read<NotebookProvider>().clear();
  Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
}
