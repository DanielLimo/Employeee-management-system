import '../models/employee.dart';
import 'package:flutter/foundation.dart';
import '../services/employee_service.dart';

class EmployeeProvider extends ChangeNotifier {
  List<Employee> _allEmployees = [];
  List<Employee> _filteredEmployees = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  final EmployeeService _apiService = EmployeeService();

  // Getters
  List<Employee> get employees => _filteredEmployees;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  // Private helper for logging (only in debug mode)
  void _log(String message) {
    if (kDebugMode) {
      debugPrint('🔵 PROVIDER: $message');
    }
  }

  void _logError(String message, [dynamic error]) {
    if (kDebugMode) {
      debugPrint('❌ PROVIDER ERROR: $message');
      if (error != null) {
        debugPrint('   Details: $error');
      }
    }
  }

  // Load all employees
  Future<void> loadEmployees() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _log('Loading all employees...');
      _allEmployees = await _apiService.getEmployees();
      _log('Loaded ${_allEmployees.length} employees');
      _applyFilter();
    } catch (e) {
      _logError('Failed to load employees', e);
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get single employee by ID (fixed – no redundant null check)
  Future<Employee?> getEmployeeById(int id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _log('Fetching employee with ID: $id');
      final employee = await _apiService.getEmployee(id);
      _log('Employee found: ${employee.firstName} ${employee.lastName}');
      return employee;
    } catch (e) {
      _logError('Failed to fetch employee', e);
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Search employees using API
  Future<void> searchEmployees(String query) async {
    _isLoading = true;
    _searchQuery = query;
    _errorMessage = null;
    notifyListeners();

    try {
      _log('Searching employees with query: "$query"');

      if (query.isEmpty) {
        // If query is empty, load all employees
        _allEmployees = await _apiService.getEmployees();
      } else {
        // Use API search endpoint
        _allEmployees = await _apiService.searchEmployees(query);
      }

      _log('Search returned ${_allEmployees.length} employees');
      _applyFilter();
    } catch (e) {
      _logError('Search failed', e);
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Local filter functionality (for client-side filtering)
  void setSearchQuery(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilter();
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredEmployees = List.from(_allEmployees);
    } else {
      _filteredEmployees = _allEmployees.where((emp) {
        return emp.firstName.toLowerCase().contains(_searchQuery) ||
            emp.lastName.toLowerCase().contains(_searchQuery) ||
            emp.email.toLowerCase().contains(_searchQuery) ||
            emp.department.toLowerCase().contains(_searchQuery) ||
            emp.position.toLowerCase().contains(_searchQuery);
      }).toList();
    }
    notifyListeners();
  }

  // Create employee
  Future<bool> createEmployee(Employee employee) async {
    _log('Creating new employee: ${employee.firstName} ${employee.lastName}');

    try {
      final newEmployee = await _apiService.createEmployee(employee);
      _allEmployees.add(newEmployee);
      _applyFilter();
      _log('Employee created successfully with ID: ${newEmployee.id}');
      return true;
    } catch (e) {
      _logError('Failed to create employee', e);
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Update employee
  Future<bool> updateEmployee(int id, Employee employee) async {
    _log('Updating employee ID: $id');

    try {
      final updatedEmployee = await _apiService.updateEmployee(id, employee);
      final index = _allEmployees.indexWhere((e) => e.id == id);

      if (index != -1) {
        _allEmployees[index] = updatedEmployee;
        _applyFilter();
        _log('Employee updated successfully');
      } else {
        _log('Employee with ID $id not found in local list');
      }

      return true;
    } catch (e) {
      _logError('Failed to update employee', e);
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Delete employee - IMPROVED VERSION
  Future<bool> deleteEmployee(int id) async {
    _log('=== DELETE OPERATION START ===');
    _log('Deleting employee ID: $id');
    _log('Current _allEmployees count before delete: ${_allEmployees.length}');
    _log('Current IDs: ${_allEmployees.map((e) => e.id).toList()}');

    try {
      // 1. Call API to delete from backend
      _log('Calling ApiService.deleteEmployee...');
      await _apiService.deleteEmployee(id);
      _log('ApiService.deleteEmployee completed successfully');

      // 2. Remove from local list by creating a new list (more reliable)
      _log('Removing from _allEmployees...');
      final beforeCount = _allEmployees.length;
      _allEmployees = _allEmployees.where((e) => e.id != id).toList();
      final afterCount = _allEmployees.length;

      _log('Employees count: $beforeCount → $afterCount');
      _log('Remaining IDs: ${_allEmployees.map((e) => e.id).toList()}');

      if (beforeCount == afterCount) {
        _log('⚠️ WARNING: No employee was removed! ID $id not found in list');
      } else {
        _log('✅ Employee removed from local list');
      }

      // 3. Re-apply filter and notify
      _log('Applying filter...');
      _applyFilter(); // This already calls notifyListeners()

      _log('✅ PROVIDER: Delete successful');
      _log('=== DELETE OPERATION END ===');

      // 4. Optional: Verify with backend after a short delay
      Future.delayed(const Duration(milliseconds: 500), () async {
        try {
          final backendEmployees = await _apiService.getEmployees();
          if (backendEmployees.length != _allEmployees.length) {
            _log('⚠️ Local/Backend mismatch detected! Refreshing...');
            _allEmployees = backendEmployees;
            _applyFilter();
          } else {
            _log('✅ Local list matches backend');
          }
        } catch (e) {
          _logError('Backend verification failed', e);
        }
      });

      return true;
    } catch (e) {
      _logError('PROVIDER: Delete failed', e);
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Get active employees
  Future<void> loadActiveEmployees() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _log('Loading active employees...');
      _allEmployees = await _apiService.getActiveEmployees();
      _log('Loaded ${_allEmployees.length} active employees');
      _applyFilter();
    } catch (e) {
      _logError('Failed to load active employees', e);
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get employees by department
  Future<void> loadEmployeesByDepartment(String department) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _log('Loading employees from department: $department');
      _allEmployees = await _apiService.getEmployeesByDepartment(department);
      _log('Loaded ${_allEmployees.length} employees from $department');
      _applyFilter();
    } catch (e) {
      _logError('Failed to load employees by department', e);
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Refresh employees (reload from API)
  Future<void> refreshEmployees() async {
    _log('Refreshing employees list...');
    await loadEmployees();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Get employee by ID from local list (without API call)
  Employee? getLocalEmployeeById(int id) {
    try {
      return _allEmployees.firstWhere((e) => e.id == id);
    } catch (e) {
      _log('Employee with ID $id not found in local list');
      return null;
    }
  }

  // Get statistics
  Map<String, dynamic> getStatistics() {
    final total = _allEmployees.length;
    final active = _allEmployees.where((e) => e.isActive).length;
    final departments = _allEmployees.map((e) => e.department).toSet().length;

    // Group by department
    final Map<String, int> byDepartment = {};
    for (var emp in _allEmployees) {
      byDepartment[emp.department] = (byDepartment[emp.department] ?? 0) + 1;
    }

    return {
      'total': total,
      'active': active,
      'inactive': total - active,
      'departments': departments,
      'byDepartment': byDepartment,
    };
  }
}