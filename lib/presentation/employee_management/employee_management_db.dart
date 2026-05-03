import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/employee_service.dart';
import '../../models/employee_model.dart';
import './widgets/employee_card_widget.dart';
import './widgets/employee_search_bar_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/filter_chips_widget.dart';

class EmployeeManagementDB extends StatefulWidget {
  const EmployeeManagementDB({Key? key}) : super(key: key);

  @override
  State<EmployeeManagementDB> createState() => _EmployeeManagementDBState();
}

class _EmployeeManagementDBState extends State<EmployeeManagementDB> {
  final EmployeeService _employeeService = EmployeeService();
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'Tous';
  String _searchQuery = '';
  bool _isLoading = false;
  List<EmployeeModel> _employees = [];
  List<EmployeeModel> _filteredEmployees = [];

  final List<String> _filterOptions = [
    'Tous',
    'Actifs',
    'Inactifs',
  ];

  @override
  void initState() {
    super.initState();
    _loadEmployees();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEmployees() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final employees = await _employeeService.getAllEmployees();
      setState(() {
        _employees = employees;
        _applyFilters();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de chargement: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
      _applyFilters();
    });
  }

  void _applyFilters() {
    _filteredEmployees = _employees.where((employee) {
      final matchesSearch = _searchQuery.isEmpty ||
          employee.fullName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          employee.employeeId.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (employee.email?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);

      final matchesFilter = _selectedFilter == 'Tous' ||
          (_selectedFilter == 'Actifs' && employee.employmentStatus == 'active') ||
          (_selectedFilter == 'Inactifs' && employee.employmentStatus == 'inactive');

      return matchesSearch && matchesFilter;
    }).toList();
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
      _applyFilters();
    });
  }

  Future<void> _showAddEmployeeDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _AddEmployeeDialog(),
    );

    if (result != null) {
      try {
        await _employeeService.createEmployee(result);
        _loadEmployees();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Employé ajouté avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      appBar: AppBar(
        title: Text('Gestion des employés'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadEmployees,
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: 2.h),

          // Search Bar
          EmployeeSearchBarWidget(
            controller: _searchController,
            onChanged: (value) => _onSearchChanged(),
          ),

          SizedBox(height: 2.h),

          // Filter Chips
          FilterChipsWidget(
            filters: _filterOptions,
            selectedFilter: _selectedFilter,
            onFilterChanged: _onFilterChanged,
          ),

          SizedBox(height: 2.h),

          // Employee Count
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_filteredEmployees.length} employé(s)',
                  style: AppTheme.lightTheme.textTheme.titleSmall,
                ),
                TextButton.icon(
                  onPressed: _showAddEmployeeDialog,
                  icon: Icon(Icons.add),
                  label: Text('Ajouter'),
                ),
              ],
            ),
          ),

          SizedBox(height: 1.h),

          // Employee List
          Expanded(
            child: _isLoading
                ? Center(child: CircularProgressIndicator())
                : _filteredEmployees.isEmpty
                    ? EmptyStateWidget(
                        onAddEmployee: _showAddEmployeeDialog,
                      )
                    : RefreshIndicator(
                        onRefresh: _loadEmployees,
                        child: ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          itemCount: _filteredEmployees.length,
                          itemBuilder: (context, index) {
                            final employee = _filteredEmployees[index];
                            return EmployeeCardWidget(
                              employee: {
                                'id': employee.id,
                                'name': employee.fullName,
                                'email': employee.email ?? '',
                                'phone': employee.phone ?? '',
                                'role': employee.position ?? employee.role,
                                'status': employee.employmentStatus == 'active'
                                    ? 'Actif'
                                    : 'Inactif',
                                'profilePhoto': employee.photoUrl,
                                'employeeId': employee.employeeId,
                              },
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.individualEmployeeProfile,
                                  arguments: employee,
                                );
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}

class _AddEmployeeDialog extends StatefulWidget {
  @override
  State<_AddEmployeeDialog> createState() => _AddEmployeeDialogState();
}

class _AddEmployeeDialogState extends State<_AddEmployeeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _employeeIdController = TextEditingController();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _pinController = TextEditingController();

  String _selectedRole = 'employee';
  String _selectedPosition = 'Serveur';

  final List<String> _roles = ['employee', 'manager', 'admin'];
  final List<String> _positions = [
    'Serveur',
    'Cuisinier',
    'Caissier',
    'Manager',
    'Chef',
  ];

  @override
  void dispose() {
    _employeeIdController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Nouvel employé'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _employeeIdController,
                decoration: InputDecoration(
                  labelText: 'ID Employé *',
                  hintText: 'Ex: EMP001',
                ),
                textCapitalization: TextCapitalization.characters,
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Requis' : null,
              ),
              SizedBox(height: 2.h),
              TextFormField(
                controller: _firstNameController,
                decoration: InputDecoration(labelText: 'Prénom *'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Requis' : null,
              ),
              SizedBox(height: 2.h),
              TextFormField(
                controller: _lastNameController,
                decoration: InputDecoration(labelText: 'Nom *'),
                validator: (value) =>
                    value?.isEmpty ?? true ? 'Requis' : null,
              ),
              SizedBox(height: 2.h),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
              ),
              SizedBox(height: 2.h),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(labelText: 'Téléphone'),
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 2.h),
              DropdownButtonFormField<String>(
                value: _selectedRole,
                decoration: InputDecoration(labelText: 'Rôle *'),
                items: _roles.map((role) {
                  return DropdownMenuItem(value: role, child: Text(role));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRole = value!;
                  });
                },
              ),
              SizedBox(height: 2.h),
              DropdownButtonFormField<String>(
                value: _selectedPosition,
                decoration: InputDecoration(labelText: 'Poste'),
                items: _positions.map((position) {
                  return DropdownMenuItem(
                      value: position, child: Text(position));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedPosition = value!;
                  });
                },
              ),
              SizedBox(height: 2.h),
              TextFormField(
                controller: _pinController,
                decoration: InputDecoration(
                  labelText: 'Code PIN *',
                  hintText: '4-6 chiffres',
                ),
                keyboardType: TextInputType.number,
                maxLength: 6,
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Requis';
                  if (value.length < 4) return 'Min 4 chiffres';
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Annuler'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final data = {
                'employee_id': _employeeIdController.text.toUpperCase(),
                'first_name': _firstNameController.text,
                'last_name': _lastNameController.text,
                'email': _emailController.text.isEmpty
                    ? null
                    : _emailController.text,
                'phone': _phoneController.text.isEmpty
                    ? null
                    : _phoneController.text,
                'role': _selectedRole,
                'position': _selectedPosition,
                'pin_code': _pinController.text,
                'employment_status': 'active',
                'hire_date': DateTime.now().toIso8601String(),
              };
              Navigator.pop(context, data);
            }
          },
          child: Text('Ajouter'),
        ),
      ],
    );
  }
}
