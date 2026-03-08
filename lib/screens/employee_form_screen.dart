import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/employee.dart';
import '../providers/employee_provider.dart';

class EmployeeFormScreen extends StatefulWidget {
  final Employee? employee;

  const EmployeeFormScreen({super.key, this.employee});

  @override
  State<EmployeeFormScreen> createState() => _EmployeeFormScreenState();
}

class _EmployeeFormScreenState extends State<EmployeeFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _salaryController = TextEditingController();

  String _selectedDepartment = 'Engineering';
  String _selectedPosition = 'Software Engineer';
  DateTime _hireDate = DateTime.now();
  bool _isActive = true;
  bool _isLoading = false;

  final List<String> _departments = [
    'Engineering',
    'Sales',
    'Marketing',
    'HR',
    'Finance',
    'Operations',
  ];

  final List<String> _positions = [
    'Software Engineer',
    'Senior Software Engineer',
    'Sales Manager',
    'Marketing Specialist',
    'HR Manager',
    'Accountant',
    'Project Manager',
  ];

  @override
  void initState() {
    super.initState();
    _initializeFormData();
  }

  void _initializeFormData() {
    if (widget.employee != null) {
      // Debug print to see what data we're getting
      if (kDebugMode) {
        print('🔍 Initializing form with employee data:');
      }
      if (kDebugMode) {
        print('   ID: ${widget.employee!.id}');
      }
      if (kDebugMode) {
        print('   FirstName: ${widget.employee!.firstName}');
      }
      if (kDebugMode) {
        print('   LastName: ${widget.employee!.lastName}');
      }
      if (kDebugMode) {
        print('   Email: ${widget.employee!.email}');
      }
      if (kDebugMode) {
        print('   Phone: ${widget.employee!.phoneNumber}');
      }
      if (kDebugMode) {
        print('   Department: ${widget.employee!.department}');
      }
      if (kDebugMode) {
        print('   Position: ${widget.employee!.position}');
      }
      if (kDebugMode) {
        print('   Salary: ${widget.employee!.salary}');
      }
      if (kDebugMode) {
        print('   HireDate: ${widget.employee!.hireDate}');
      }
      if (kDebugMode) {
        print('   Address: ${widget.employee!.address}');
      }
      if (kDebugMode) {
        print('   IsActive: ${widget.employee!.isActive}');
      }

      // Safe initialization with null checks
      _firstNameController.text = widget.employee!.firstName;
      _lastNameController.text = widget.employee!.lastName;
      _emailController.text = widget.employee!.email;
      _phoneController.text = widget.employee!.phoneNumber;
      _addressController.text = widget.employee!.address ?? '';
      _salaryController.text = widget.employee!.salary.toString();

      // Ensure department is in the list, otherwise set to first available
      if (_departments.contains(widget.employee!.department)) {
        _selectedDepartment = widget.employee!.department;
      } else {
        _selectedDepartment = _departments.first;
        if (kDebugMode) {
          print('⚠️ Department "${widget.employee!.department}" not in list, using "${_departments.first}"');
        }
      }

      // Ensure position is in the list, otherwise set to first available
      if (_positions.contains(widget.employee!.position)) {
        _selectedPosition = widget.employee!.position;
      } else {
        _selectedPosition = _positions.first;
        if (kDebugMode) {
          print('⚠️ Position "${widget.employee!.position}" not in list, using "${_positions.first}"');
        }
      }

      _hireDate = widget.employee!.hireDate;
      _isActive = widget.employee!.isActive;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  String? _validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone is required';
    }
    // More flexible phone validation
    final digitsOnly = value.replaceAll(RegExp(r'\D'), '');
    if (digitsOnly.length < 10 || digitsOnly.length > 15) {
      return 'Phone must be 10-15 digits';
    }
    return null;
  }

  String? _validateSalary(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Salary is required';
    }
    // Remove currency symbols and commas if present
    final cleanedValue = value.replaceAll(RegExp(r'[^\d.]'), '');
    final salary = double.tryParse(cleanedValue);
    if (salary == null || salary <= 0) {
      return 'Enter a valid salary';
    }
    return null;
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _hireDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _hireDate) {
      setState(() {
        _hireDate = picked;
      });
    }
  }

  Future<void> _saveEmployee() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        // Clean and parse salary
        final salaryString = _salaryController.text.trim();
        final cleanedSalary = salaryString.replaceAll(RegExp(r'[^\d.]'), '');
        final salary = double.parse(cleanedSalary);

        // Clean phone number (remove non-digits)
        final phoneString = _phoneController.text.trim();
        final cleanedPhone = phoneString.replaceAll(RegExp(r'\D'), '');

        final employee = Employee(
          id: widget.employee?.id,
          firstName: _firstNameController.text.trim(),
          lastName: _lastNameController.text.trim(),
          email: _emailController.text.trim().toLowerCase(),
          department: _selectedDepartment,
          position: _selectedPosition,
          salary: salary,
          hireDate: _hireDate,
          phoneNumber: cleanedPhone.isEmpty ? '' : cleanedPhone,
          address: _addressController.text.trim().isEmpty
              ? null
              : _addressController.text.trim(),
          isActive: _isActive,
        );

        if (kDebugMode) {
          print('📤 Saving employee: ${employee.toJson()}');
        }

        final provider = Provider.of<EmployeeProvider>(context, listen: false);
        bool success;

        if (widget.employee == null) {
          success = await provider.createEmployee(employee);
        } else {
          if (widget.employee!.id == null) {
            throw Exception('Cannot update employee: ID is null');
          }
          success = await provider.updateEmployee(widget.employee!.id!, employee);
        }

        if (mounted) {
          setState(() {
            _isLoading = false;
          });

          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    widget.employee == null
                        ? ' Employee created successfully'
                        : ' Employee updated successfully'
                ),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
            Navigator.of(context).pop(true);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(provider.errorMessage ?? '❌ Operation failed'),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      } catch (e) {
        if (kDebugMode) {
          print('❌ Error in _saveEmployee: $e');
        }
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Error: ${e.toString()}'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditMode = widget.employee != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditMode ? 'Edit Employee' : 'Add Employee'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // First Name
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'First Name *',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _firstNameController,
                    decoration: InputDecoration(
                      hintText: 'Enter first name',
                      prefixIcon: const Icon(Icons.person),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      isDense: true,
                    ),
                    validator: (value) => _validateRequired(value, 'First name'),
                    textCapitalization: TextCapitalization.words,
                    enabled: !_isLoading,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Last Name
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Last Name *',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _lastNameController,
                    decoration: InputDecoration(
                      hintText: 'Enter last name',
                      prefixIcon: const Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      isDense: true,
                    ),
                    validator: (value) => _validateRequired(value, 'Last name'),
                    textCapitalization: TextCapitalization.words,
                    enabled: !_isLoading,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Email
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Email *',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      hintText: 'Enter email',
                      prefixIcon: const Icon(Icons.email),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      isDense: true,
                    ),
                    validator: _validateEmail,
                    keyboardType: TextInputType.emailAddress,
                    enabled: !_isLoading,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Phone
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Phone *',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      hintText: 'e.g., 123-456-7890',
                      prefixIcon: const Icon(Icons.phone),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      isDense: true,
                    ),
                    validator: _validatePhone,
                    keyboardType: TextInputType.phone,
                    enabled: !_isLoading,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Department Dropdown
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Department *',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedDepartment,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.business),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      isDense: true,
                    ),
                    items: _departments.map((dept) {
                      return DropdownMenuItem(
                        value: dept,
                        child: Text(dept),
                      );
                    }).toList(),
                    onChanged: _isLoading ? null : (value) {
                      setState(() {
                        _selectedDepartment = value!;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12), // less space between related fields

              // Position Dropdown
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Position *',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<String>(
                    initialValue: _selectedPosition,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.work),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      isDense: true,
                    ),
                    items: _positions.map((pos) {
                      return DropdownMenuItem(
                        value: pos,
                        child: Text(pos),
                      );
                    }).toList(),
                    onChanged: _isLoading ? null : (value) {
                      setState(() {
                        _selectedPosition = value!;
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Salary
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Salary *',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _salaryController,
                    decoration: InputDecoration(
                      hintText: 'e.g., 50000.00',
                      prefixIcon: const Icon(Icons.attach_money),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      isDense: true,
                    ),
                    validator: _validateSalary,
                    keyboardType: TextInputType.number,
                    enabled: !_isLoading,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Hire Date
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Hire Date *',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: _isLoading ? null : () => _selectDate(context),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.calendar_today),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 12,
                        ),
                        isDense: true,
                      ),
                      child: Text(
                        DateFormat('MMM dd, yyyy').format(_hireDate),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Address
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Address (Optional)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  TextFormField(
                    controller: _addressController,
                    decoration: InputDecoration(
                      hintText: 'Enter address',
                      prefixIcon: const Icon(Icons.location_on),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 12,
                        horizontal: 12,
                      ),
                      isDense: true,
                    ),
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    enabled: !_isLoading,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Active Status Switch
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                child: SwitchListTile(
                  title: const Text(
                    'Active Status',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(_isActive ? 'Employee is active' : 'Employee is inactive'),
                  value: _isActive,
                  onChanged: _isLoading ? null : (value) {
                    setState(() {
                      _isActive = value;
                    });
                  },
                  secondary: Icon(
                    _isActive ? Icons.check_circle : Icons.cancel,
                    color: _isActive ? Colors.green : Colors.red,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Save Button
              ElevatedButton(
                onPressed: _isLoading ? null : _saveEmployee,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : Text(
                  isEditMode ? 'UPDATE EMPLOYEE' : 'CREATE EMPLOYEE',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Cancel Button
              OutlinedButton(
                onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'CANCEL',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}