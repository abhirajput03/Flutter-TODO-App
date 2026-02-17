import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/hive_todo_service.dart';
import '../services/user_prefs.dart';
import '../models/user_model.dart';
import '../widgets/custom_app_bar.dart';
import 'todo_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UserModel? user;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  void loadUser() {
    final jsonData = UserPrefs.getUserJson();
    if (jsonData != null) {
      user = UserModel.fromMap(jsonDecode(jsonData));
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final todos = HiveTodoService.getTodos();
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      drawer: SafeArea(
        child: Drawer(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topRight: Radius.circular(24),
              bottomRight: Radius.circular(24),
            ),
          ),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFF8049E4),
                  borderRadius: BorderRadius.only(topRight: Radius.circular(24)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(radius: 28, child: Icon(Icons.person, size: 32)),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${user?.firstName ?? ''} ${user?.lastName ?? ''}"
                              .trim(),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          user?.email ?? "",
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
        
              const SizedBox(height: 10),
        
              _drawerSection("Personal Info"),
              _drawerItem(Icons.phone, "Contact Number", user?.contactNo ?? "-"),
              _drawerItem(Icons.person_outline, "Gender", user?.gender ?? "-"),
              _drawerItem(Icons.cake_outlined, "Date of Birth", user?.dob ?? "-"),
              _drawerItem(
                Icons.location_on_outlined,
                "Address",
                user?.address ?? "-",
              ),
        
              const Divider(),
        
              _drawerSection("Settings"),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text("Logout"),
                onTap: () async {
                  await UserPrefs.logout();
                  if (context.mounted) {
                    Navigator.pushReplacementNamed(context, "/login");
                  }
                },
              ),
            ],
          ),
        ),
      ),

      appBar: buildMyAppBar(
        title: "My TODOS",
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final done = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TodoFormScreen()),
              );
              if (done == true) setState(() {});
            },
          ),
        ],
      ),

      body: todos.isEmpty
          ? Center(
              child: Text(
                "No pending tasks!",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: colors.onSurfaceVariant),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: todos.length,
              itemBuilder: (context, index) {
                final todo = todos[index];

                return Card(
                  child: ListTile(
                    onTap: () async {
                      final done = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              TodoFormScreen(todo: todo, index: index),
                        ),
                      );
                      if (done == true) setState(() {});
                    },
                    title: Text(
                      todo.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

Widget _drawerItem(IconData icon, String title, String value) {
  return ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(value, style: const TextStyle(color: Colors.grey)),
  );
}

Widget _drawerSection(String title) {
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        color: Colors.grey,
      ),
    ),
  );
}
