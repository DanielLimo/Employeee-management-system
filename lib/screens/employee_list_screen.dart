import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/employee.dart';
import '../providers/employee_provider.dart';
import '../providers/auth_provider.dart';
import 'employee_form_screen.dart';
import 'employee_detail_screen.dart';

class EmployeeListScreen extends StatefulWidget {
  const EmployeeListScreen({super.key});

  @override
  State<EmployeeListScreen> createState() => _EmployeeListScreenState();
}

class _EmployeeListScreenState extends State<EmployeeListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<EmployeeProvider>(context, listen: false).loadEmployees();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showDeleteDialog(BuildContext context, Employee employee) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete Employee'),
          content: Text('Are you sure you want to delete ${employee.fullName}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final navigator = Navigator.of(dialogContext);
                final scaffoldMessenger = ScaffoldMessenger.of(dialogContext);
                final provider = Provider.of<EmployeeProvider>(dialogContext, listen: false);

                navigator.pop();

                scaffoldMessenger.showSnackBar(
                  const SnackBar(
                    content: Text('Deleting employee...'),
                    duration: Duration(seconds: 10),
                  ),
                );

                final success = await provider.deleteEmployee(employee.id!);

                scaffoldMessenger.hideCurrentSnackBar();

                if (success) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text('Employee deleted successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  await provider.loadEmployees();
                } else {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text(provider.errorMessage ?? 'Failed to delete employee'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  void _navigateToForm({Employee? employee}) async {
    final navigator = Navigator.of(context);
    final result = await navigator.push(
      MaterialPageRoute(builder: (context) => EmployeeFormScreen(employee: employee)),
    );
    if (result == true && mounted) {
      Provider.of<EmployeeProvider>(context, listen: false).loadEmployees();
    }
  }

  void _handleSearch(String query) {
    final provider = Provider.of<EmployeeProvider>(context, listen: false);
    if (query.isEmpty) {
      provider.loadEmployees();
    } else {
      provider.searchEmployees(query);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.role == 'ROLE_ADMIN';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Employee Management'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<EmployeeProvider>(context, listen: false).loadEmployees();
              _searchController.clear();
            },
            tooltip: 'Refresh',
          ),
          // ✅ Green logout button for all users
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.green),
            onPressed: () async {
              await authProvider.logout();
              // AuthWrapper will rebuild and show login screen
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue,
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search employees...',
                hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                prefixIcon: const Icon(Icons.search, color: Colors.white),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white),
                  onPressed: () {
                    _searchController.clear();
                    _handleSearch('');
                    setState(() {});
                  },
                )
                    : null,
                filled: true,
                fillColor: Colors.white.withValues(alpha: 0.2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {});
                if (value.isEmpty) _handleSearch('');
              },
              onSubmitted: _handleSearch,
            ),
          ),

          // Employee List
          Expanded(
            child: Consumer<EmployeeProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && provider.employees.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.errorMessage != null && provider.employees.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 60, color: Colors.red),
                        const SizedBox(height: 16),
                        Text('Error: ${provider.errorMessage}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            provider.loadEmployees();
                            _searchController.clear();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (provider.employees.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text('No employees found',
                            style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                        const SizedBox(height: 8),
                        Text('Tap the + button to add an employee',
                            style: TextStyle(color: Colors.grey[500])),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    await provider.loadEmployees();
                    _searchController.clear();
                  },
                  child: ListView.builder(
                    key: ValueKey('employee_list_${provider.employees.length}'),
                    padding: const EdgeInsets.only(top: 8, bottom: 80),
                    itemCount: provider.employees.length,
                    itemBuilder: (context, index) {
                      final employee = provider.employees[index];
                      if (employee.id == null) return const SizedBox.shrink();

                      return Card(
                        key: ValueKey(employee.id),
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EmployeeDetailScreen(employee: employee),
                              ),
                            );
                          },
                          contentPadding: const EdgeInsets.all(16),
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue,
                            child: Text(
                              employee.firstName.isNotEmpty && employee.lastName.isNotEmpty
                                  ? '${employee.firstName[0].toUpperCase()}${employee.lastName[0].toUpperCase()}'
                                  : '??',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            employee.fullName,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(employee.email.isNotEmpty ? employee.email : 'No email'),
                              const SizedBox(height: 2),
                              Text(
                                '${employee.department.isNotEmpty ? employee.department : 'No department'} • ${employee.position.isNotEmpty ? employee.position : 'No position'}',
                                style: const TextStyle(color: Colors.blue, fontSize: 12),
                              ),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (isAdmin) ...[
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () {
                                    if (kDebugMode) print('🔍 Edit button pressed for employee: ${employee.id}');
                                    _navigateToForm(employee: employee);
                                  },
                                  tooltip: 'Edit',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _showDeleteDialog(context, employee),
                                  tooltip: 'Delete',
                                ),
                              ],
                            ],
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToForm(),
        backgroundColor: Colors.blue,
        tooltip: 'Add Employee',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}