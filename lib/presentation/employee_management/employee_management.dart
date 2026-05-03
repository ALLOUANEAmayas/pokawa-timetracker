import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/add_employee_modal_widget.dart';
import './widgets/employee_card_widget.dart';
import './widgets/employee_search_bar_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/filter_chips_widget.dart';

class EmployeeManagement extends StatefulWidget {
  const EmployeeManagement({Key? key}) : super(key: key);

  @override
  State<EmployeeManagement> createState() => _EmployeeManagementState();
}

class _EmployeeManagementState extends State<EmployeeManagement>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'Tous';
  String _searchQuery = '';
  bool _isLoading = false;

  final List<String> _filterOptions = [
    'Tous',
    'Actif',
    'En pause',
    'Absent',
  ];

  // Mock employee data
  List<Map<String, dynamic>> _allEmployees = [
    {
      'id': 1,
      'name': 'Marie Dubois',
      'email': 'marie.dubois@pokawa.com',
      'phone': '+33 1 23 45 67 89',
      'role': 'Manager',
      'shift': 'Matin',
      'status': 'Actif',
      'weeklyHours': 38,
      'lastActivity': 'Il y a 2 heures',
      'profilePhoto':
          'https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg?auto=compress&cs=tinysrgb&w=400',
      'joinDate': '2024-01-15T08:00:00.000Z',
    },
    {
      'id': 2,
      'name': 'Pierre Martin',
      'email': 'pierre.martin@pokawa.com',
      'phone': '+33 1 23 45 67 90',
      'role': 'Cuisinier',
      'shift': 'Après-midi',
      'status': 'En pause',
      'weeklyHours': 35,
      'lastActivity': 'Il y a 30 minutes',
      'profilePhoto':
          'https://images.pexels.com/photos/1222271/pexels-photo-1222271.jpeg?auto=compress&cs=tinysrgb&w=400',
      'joinDate': '2024-02-01T09:00:00.000Z',
    },
    {
      'id': 3,
      'name': 'Sophie Laurent',
      'email': 'sophie.laurent@pokawa.com',
      'phone': '+33 1 23 45 67 91',
      'role': 'Serveur',
      'shift': 'Soir',
      'status': 'Actif',
      'weeklyHours': 32,
      'lastActivity': 'Il y a 1 heure',
      'profilePhoto':
          'https://images.pexels.com/photos/1239291/pexels-photo-1239291.jpeg?auto=compress&cs=tinysrgb&w=400',
      'joinDate': '2024-01-20T10:00:00.000Z',
    },
    {
      'id': 4,
      'name': 'Thomas Bernard',
      'email': 'thomas.bernard@pokawa.com',
      'phone': '+33 1 23 45 67 92',
      'role': 'Caissier',
      'shift': 'Matin',
      'status': 'Absent',
      'weeklyHours': 28,
      'lastActivity': 'Hier à 18h30',
      'profilePhoto':
          'https://images.pexels.com/photos/1681010/pexels-photo-1681010.jpeg?auto=compress&cs=tinysrgb&w=400',
      'joinDate': '2024-03-01T08:30:00.000Z',
    },
    {
      'id': 5,
      'name': 'Emma Rousseau',
      'email': 'emma.rousseau@pokawa.com',
      'phone': '+33 1 23 45 67 93',
      'role': 'Serveur',
      'shift': 'Temps partiel',
      'status': 'Actif',
      'weeklyHours': 20,
      'lastActivity': 'Il y a 45 minutes',
      'profilePhoto':
          'https://images.pexels.com/photos/1130626/pexels-photo-1130626.jpeg?auto=compress&cs=tinysrgb&w=400',
      'joinDate': '2024-02-15T14:00:00.000Z',
    },
    {
      'id': 6,
      'name': 'Lucas Moreau',
      'email': 'lucas.moreau@pokawa.com',
      'phone': '+33 1 23 45 67 94',
      'role': 'Livreur',
      'shift': 'Soir',
      'status': 'En pause',
      'weeklyHours': 30,
      'lastActivity': 'Il y a 15 minutes',
      'profilePhoto':
          'https://images.pexels.com/photos/1043471/pexels-photo-1043471.jpeg?auto=compress&cs=tinysrgb&w=400',
      'joinDate': '2024-01-10T16:00:00.000Z',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.index = 1; // Set Employees tab as active
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
    });
  }

  List<Map<String, dynamic>> get _filteredEmployees {
    List<Map<String, dynamic>> filtered = _allEmployees;

    // Apply status filter
    if (_selectedFilter != 'Tous') {
      filtered = filtered.where((employee) {
        return (employee['status'] as String).toLowerCase() ==
            _selectedFilter.toLowerCase();
      }).toList();
    }

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((employee) {
        final name = (employee['name'] as String).toLowerCase();
        final role = (employee['role'] as String).toLowerCase();
        final email = (employee['email'] as String).toLowerCase();

        return name.contains(_searchQuery) ||
            role.contains(_searchQuery) ||
            email.contains(_searchQuery);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildPlaceholderTab('Tableau de bord'),
                  _buildEmployeesTab(),
                  _buildPlaceholderTab('Pointage'),
                  _buildPlaceholderTab('Rapports'),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton:
          _tabController.index == 1 ? _buildFloatingActionButton() : null,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'POKAWA TimeTracker',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onPrimary,
            ),
      ),
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      elevation: 0,
      actions: [
        IconButton(
          onPressed: () {
            // Handle notifications
          },
          icon: Stack(
            children: [
              CustomIconWidget(
                iconName: 'notifications',
                color: Theme.of(context).colorScheme.onPrimary,
                size: 6.w,
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  width: 2.w,
                  height: 2.w,
                  decoration: BoxDecoration(
                    color: AppTheme.getWarningColor(
                        Theme.of(context).brightness == Brightness.light),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            Navigator.pushNamed(context, '/biometric-login-screen');
          },
          icon: CustomIconWidget(
            iconName: 'account_circle',
            color: Theme.of(context).colorScheme.onPrimary,
            size: 6.w,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Theme.of(context).colorScheme.primary,
      child: TabBar(
        controller: _tabController,
        tabs: [
          Tab(
            icon: CustomIconWidget(
              iconName: 'dashboard',
              color: _tabController.index == 0
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context)
                      .colorScheme
                      .onPrimary
                      .withValues(alpha: 0.6),
              size: 5.w,
            ),
            text: 'Tableau',
          ),
          Tab(
            icon: CustomIconWidget(
              iconName: 'group',
              color: _tabController.index == 1
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context)
                      .colorScheme
                      .onPrimary
                      .withValues(alpha: 0.6),
              size: 5.w,
            ),
            text: 'Employés',
          ),
          Tab(
            icon: CustomIconWidget(
              iconName: 'access_time',
              color: _tabController.index == 2
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context)
                      .colorScheme
                      .onPrimary
                      .withValues(alpha: 0.6),
              size: 5.w,
            ),
            text: 'Pointage',
          ),
          Tab(
            icon: CustomIconWidget(
              iconName: 'assessment',
              color: _tabController.index == 3
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context)
                      .colorScheme
                      .onPrimary
                      .withValues(alpha: 0.6),
              size: 5.w,
            ),
            text: 'Rapports',
          ),
        ],
        labelColor: Theme.of(context).colorScheme.onPrimary,
        unselectedLabelColor:
            Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.6),
        indicatorColor: Theme.of(context).colorScheme.onPrimary,
        indicatorWeight: 3,
        labelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
        unselectedLabelStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w400,
            ),
        onTap: (index) {
          setState(() {});
          switch (index) {
            case 0:
              Navigator.pushNamed(context, '/dashboard-overview');
              break;
            case 2:
              Navigator.pushNamed(context, '/employee-clock-in-out');
              break;
            case 3:
              Navigator.pushNamed(context, '/time-reports');
              break;
          }
        },
      ),
    );
  }

  Widget _buildEmployeesTab() {
    return Column(
      children: [
        SizedBox(height: 2.h),
        EmployeeSearchBarWidget(
          controller: _searchController,
          onChanged: (value) {
            // Search is handled by listener
          },
          onFilterTap: _showFilterDialog,
          hintText: 'Rechercher un employé...',
        ),
        SizedBox(height: 1.h),
        FilterChipsWidget(
          selectedFilter: _selectedFilter,
          onFilterChanged: (filter) {
            setState(() {
              _selectedFilter = filter;
            });
          },
          filters: _filterOptions,
        ),
        SizedBox(height: 2.h),
        Expanded(
          child: _isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                )
              : _filteredEmployees.isEmpty
                  ? EmptyStateWidget(
                      onAddEmployee: _showAddEmployeeModal,
                    )
                  : RefreshIndicator(
                      onRefresh: _refreshEmployees,
                      color: Theme.of(context).colorScheme.primary,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        itemCount: _filteredEmployees.length,
                        itemBuilder: (context, index) {
                          final employee = _filteredEmployees[index];
                          return EmployeeCardWidget(
                            employee: employee,
                            onTap: () => _navigateToEmployeeProfile(employee),
                            onEdit: () => _editEmployee(employee),
                            onViewSchedule: () =>
                                _viewEmployeeSchedule(employee),
                            onTimeHistory: () => _viewTimeHistory(employee),
                            onArchive: () => _archiveEmployee(employee),
                            onSendMessage: () => _sendMessage(employee),
                            onExportData: () => _exportEmployeeData(employee),
                            onResetPin: () => _resetEmployeePin(employee),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _buildPlaceholderTab(String tabName) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'construction',
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            size: 20.w,
          ),
          SizedBox(height: 2.h),
          Text(
            '$tabName',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Cette section sera bientôt disponible',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: _showAddEmployeeModal,
      icon: CustomIconWidget(
        iconName: 'add',
        color: Theme.of(context).colorScheme.onPrimary,
        size: 5.w,
      ),
      label: Text(
        'Ajouter',
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onPrimary,
              fontWeight: FontWeight.w600,
            ),
      ),
      backgroundColor: Theme.of(context).colorScheme.primary,
      elevation: 4,
    );
  }

  Future<void> _refreshEmployees() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate network delay
    await Future.delayed(Duration(seconds: 1));

    setState(() {
      _isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Liste des employés mise à jour'),
        backgroundColor: AppTheme.getSuccessColor(
            Theme.of(context).brightness == Brightness.light),
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Filtrer les employés'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _filterOptions.map((filter) {
            return RadioListTile<String>(
              title: Text(filter),
              value: filter,
              groupValue: _selectedFilter,
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _selectedFilter = value;
                  });
                  Navigator.pop(context);
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showAddEmployeeModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddEmployeeModalWidget(
        onAddEmployee: (employee) {
          setState(() {
            _allEmployees.add(employee);
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Employé ${employee['name']} ajouté avec succès'),
              backgroundColor: AppTheme.getSuccessColor(
                  Theme.of(context).brightness == Brightness.light),
            ),
          );
        },
      ),
    );
  }

  void _navigateToEmployeeProfile(Map<String, dynamic> employee) {
    Navigator.pushNamed(context, '/individual-employee-profile',
        arguments: employee);
  }

  void _editEmployee(Map<String, dynamic> employee) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Modification de ${employee['name']}'),
        action: SnackBarAction(
          label: 'OK',
          onPressed: () {},
        ),
      ),
    );
  }

  void _viewEmployeeSchedule(Map<String, dynamic> employee) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Planning de ${employee['name']}'),
        action: SnackBarAction(
          label: 'OK',
          onPressed: () {},
        ),
      ),
    );
  }

  void _viewTimeHistory(Map<String, dynamic> employee) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Historique des heures de ${employee['name']}'),
        action: SnackBarAction(
          label: 'OK',
          onPressed: () {},
        ),
      ),
    );
  }

  void _archiveEmployee(Map<String, dynamic> employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Archiver l\'employé'),
        content:
            Text('Êtes-vous sûr de vouloir archiver ${employee['name']} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _allEmployees.removeWhere((emp) => emp['id'] == employee['id']);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${employee['name']} archivé'),
                  backgroundColor: AppTheme.getWarningColor(
                      Theme.of(context).brightness == Brightness.light),
                ),
              );
            },
            child: Text('Archiver'),
          ),
        ],
      ),
    );
  }

  void _sendMessage(Map<String, dynamic> employee) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Message envoyé à ${employee['name']}'),
        backgroundColor: AppTheme.getSuccessColor(
            Theme.of(context).brightness == Brightness.light),
      ),
    );
  }

  void _exportEmployeeData(Map<String, dynamic> employee) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Données de ${employee['name']} exportées'),
        backgroundColor: AppTheme.getSuccessColor(
            Theme.of(context).brightness == Brightness.light),
      ),
    );
  }

  void _resetEmployeePin(Map<String, dynamic> employee) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Réinitialiser le PIN'),
        content: Text('Réinitialiser le PIN de ${employee['name']} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('PIN de ${employee['name']} réinitialisé'),
                  backgroundColor: AppTheme.getSuccessColor(
                      Theme.of(context).brightness == Brightness.light),
                ),
              );
            },
            child: Text('Réinitialiser'),
          ),
        ],
      ),
    );
  }
}
