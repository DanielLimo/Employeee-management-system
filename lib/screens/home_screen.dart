import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'employee_list_screen.dart';
import 'add_edit_employee_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key}); // ✅ super parameter syntax

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final isAdmin = authProvider.role == 'ROLE_ADMIN';

        if (kDebugMode) {
          print('🏠 HomeScreen building, isAdmin: $isAdmin');
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Employee Management'),
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            actions: [
              IconButton(
                icon: const Icon(Icons.logout, color: Colors.green),
                onPressed: () async {
                  await authProvider.logout();
                },
                tooltip: 'Logout',
              ),
            ],
          ),
          body: Column(
            children: [
              if (isAdmin)
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddEditEmployeeScreen(),
                      ),
                    );
                  },
                  child: const Text('Add Employee'),
                ),
              Expanded(
                child: const EmployeeListScreen(),
              ),
            ],
          ),
        );
      },
    );
  }
}