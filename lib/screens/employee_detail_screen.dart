import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/employee.dart';
import '../providers/auth_provider.dart';
import '../providers/employee_provider.dart';
import 'employee_form_screen.dart';

class EmployeeDetailScreen extends StatelessWidget {
  final Employee employee;

  const EmployeeDetailScreen({super.key, required this.employee});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isAdmin = authProvider.role == 'ROLE_ADMIN';

    return Scaffold(
      appBar: AppBar(
        title: Text(employee.fullName),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (isAdmin) ...[
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EmployeeFormScreen(employee: employee),
                  ),
                );
                // ✅ Check if widget is still mounted before using context
                if (result == true && context.mounted) {
                  Provider.of<EmployeeProvider>(context, listen: false).loadEmployees();
                }
              },
              tooltip: 'Edit',
            ),
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _showDeleteDialog(context),
              tooltip: 'Delete',
            ),
          ],
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('First Name', employee.firstName),
            _buildInfoRow('Last Name', employee.lastName),
            _buildInfoRow('Email', employee.email),
            _buildInfoRow('Phone', employee.phoneNumber),
            _buildInfoRow('Department', employee.department),
            _buildInfoRow('Position', employee.position),
            _buildInfoRow('Salary', '\$${employee.salary.toStringAsFixed(2)}'),
            _buildInfoRow('Hire Date', employee.hireDate.toString().split(' ')[0]),
            if (employee.address != null && employee.address!.isNotEmpty)
              _buildInfoRow('Address', employee.address!),
            _buildInfoRow('Status', employee.isActive ? 'Active' : 'Inactive'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Employee'),
        content: Text('Are you sure you want to delete ${employee.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final provider = Provider.of<EmployeeProvider>(context, listen: false);
              final success = await provider.deleteEmployee(employee.id!);
              // ✅ context.mounted already checked
              if (success && context.mounted) {
                Navigator.pop(context); // return to list
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}