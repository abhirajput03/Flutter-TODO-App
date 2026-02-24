import 'package:first_flutter_app/models/todo_model.dart';
import 'package:first_flutter_app/screens/change_mpin.dart';
import 'package:first_flutter_app/screens/edit_profile.dart';
import 'package:first_flutter_app/services/firebase_todo_service.dart';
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
  List<TodoModel> todos = [];
  bool unsynced = false;

  bool isLoading = true; 
  bool isSyncing = false;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final userData = UserPrefs.getUser();
    if (userData != null) {
      setState(() => user = userData);

      await FirebaseTodoService.syncFromFirebase(user!.id);

      await loadTodos();
      setState(() => isLoading = false);
    }
  }

  Future<void> loadTodos() async {
    todos = HiveTodoService.getTodos();
    unsynced = HiveTodoService.unsynced;
    setState(() {});
  }

  Future<void> syncTodos() async {
    if (user == null) return;

    setState(() => isSyncing = true);

    await FirebaseTodoService.syncToFirebase(user!.id);
    HiveTodoService.markSynced();
    await loadTodos();

    setState(() => isSyncing = false);
  }

  @override
  Widget build(BuildContext context) {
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
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      child: Icon(Icons.person, size: 32),
                    ),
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
              drawerItem(
                icon: Icons.phone,
                title: "Contact Number",
                subtitle: user?.contactNo ?? "-",
              ),
              drawerItem(
                icon: Icons.person_outline,
                title: "Gender",
                subtitle: user?.gender ?? "-",
              ),
              drawerItem(
                icon: Icons.cake_outlined,
                title: "Date of Birth",
                subtitle: user?.dob ?? "-",
              ),
              drawerItem(
                icon: Icons.location_on_outlined,
                title: "Address",
                subtitle: user?.address ?? "-",
              ),
              const Divider(),
              _drawerSection("Settings"),
              drawerItem(
                icon: Icons.lock_outline,
                title: "Change MPIN",
                onTap: () async {
                  Navigator.pop(context);
                  final updated = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChangeMpin(user: user!),
                    ),
                  );
                  if (updated == true) loadUser();
                },
              ),
              drawerItem(
                icon: Icons.edit_outlined,
                title: "Edit Profile",
                onTap: () async {
                  Navigator.pop(context);
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditProfileScreen(user: user!),
                    ),
                  );
                  if (result == true) loadUser();
                },
              ),
              drawerItem(
                icon: Icons.delete_outline,
                title: "Delete Account",
                onTap: () {
                  print("Delete Account tapped");
                },
              ),
              drawerItem(
                icon: Icons.logout,
                title: "Logout",
                onTap: () async {
                  await HiveTodoService.clearAllTodos();
                  await UserPrefs.logout();
                  if (context.mounted)
                    Navigator.pushReplacementNamed(context, "/login");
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
              if (done == true) await loadTodos();
            },
          ),
          if (unsynced)
            IconButton(
              icon: isSyncing
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.sync),
              onPressed: isSyncing ? null : syncTodos,
            ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : todos.isEmpty
              ? Center(
                  child: Text(
                    "No pending tasks!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 18, color: colors.onSurfaceVariant),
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
                          final updated = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  TodoFormScreen(todo: todo, index: index),
                            ),
                          );
                          if (updated == true) await loadTodos();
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

Widget drawerItem({
  required IconData icon,
  required String title,
  String? subtitle,
  VoidCallback? onTap,
}) {
  return ListTile(
    leading: Icon(icon),
    title: Text(title),
    subtitle: subtitle != null
        ? Text(subtitle, style: const TextStyle(color: Colors.grey))
        : null,
    onTap: onTap,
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