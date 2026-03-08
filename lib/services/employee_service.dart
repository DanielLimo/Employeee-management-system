
import 'package:dio/dio.dart';
import '../models/employee.dart';
import 'api_client.dart';

class EmployeeService {
  final Dio _dio = ApiClient.instance;

  // Get all employees
  Future<List<Employee>> getEmployees() async {
    try {
      final response = await _dio.get('/employees');
      return (response.data as List)
          .map((json) => Employee.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }


  Future<Employee> getEmployee(int id) async {
    try {
      final response = await _dio.get('/employees/$id');
      return Employee.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }


  Future<Employee> createEmployee(Employee employee) async {
    try {
      final response = await _dio.post('/employees', data: employee.toJson());
      return Employee.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Update an existing employee
  Future<Employee> updateEmployee(int id, Employee employee) async {
    try {
      final response = await _dio.put('/employees/$id', data: employee.toJson());
      return Employee.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Delete an employee
  Future<void> deleteEmployee(int id) async {
    try {
      await _dio.delete('/employees/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Search employees by name
  Future<List<Employee>> searchEmployees(String query) async {
    try {
      final response = await _dio.get('/employees/search', queryParameters: {'name': query});
      return (response.data as List)
          .map((json) => Employee.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get active employees
  Future<List<Employee>> getActiveEmployees() async {
    try {
      final response = await _dio.get('/employees/active');
      return (response.data as List)
          .map((json) => Employee.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Get employees by department
  Future<List<Employee>> getEmployeesByDepartment(String department) async {
    try {
      final response = await _dio.get('/employees/department/$department');
      return (response.data as List)
          .map((json) => Employee.fromJson(json))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Private error handler
  String _handleError(DioException e) {
    if (e.response != null) {
      // Try to extract backend error message
      return e.response?.data['message'] ?? 'Server error (${e.response?.statusCode})';
    } else {
      // Network or other error
      return 'Network error: ${e.message}';
    }
  }
}