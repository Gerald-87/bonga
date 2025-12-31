import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:csv/csv.dart';
import '../../constants/app_theme.dart';
import '../../services/mock_service.dart';
import '../../services/pdf_service.dart';
import 'add_edit_user_screen.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _roleFilter = 'All Roles';
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _exportToCSV(BuildContext context, List<User> users) async {
    List<List<dynamic>> rows = [];
    rows.add(['Name', 'Email', 'Role']);

    for (var user in users) {
      rows.add([user.name, user.email, user.role]);
    }

    String csv = const ListToCsvConverter().convert(rows);

    await PdfService().exportCSV(csv, 'users_export.csv');
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MockDataService>(
      builder: (context, dataService, child) {
        // Filter Logic
        final filteredUsers = dataService.users.where((user) {
          final matchesSearch =
              user.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              user.email.toLowerCase().contains(_searchQuery.toLowerCase());
          final matchesRole = _roleFilter == 'All Roles'
              ? true
              : user.role == _roleFilter;
          return matchesSearch && matchesRole;
        }).toList();

        final users = dataService.users; // For summary counts (all users)

        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            title: _isSearching
                ? TextField(
                    controller: _searchController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      hintText: 'Search user...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.white70),
                    ),
                    style: const TextStyle(color: Colors.black),
                    onChanged: (value) => setState(() => _searchQuery = value),
                  )
                : const Text('Users'),
            actions: [
              IconButton(
                onPressed: () {
                  setState(() {
                    _isSearching = !_isSearching;
                  });
                },
                icon: Icon(_isSearching ? Icons.close : Icons.search),
              ),
              IconButton(
                onPressed: () => _exportToCSV(context, filteredUsers),
                icon: const Icon(Icons.download_outlined),
                tooltip: 'Export CSV',
              ),
              PopupMenuButton<String>(
                onSelected: (value) => setState(() => _roleFilter = value),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'All Roles',
                    child: Text('All Roles'),
                  ),
                  const PopupMenuItem(value: 'Admin', child: Text('Admin')),
                  const PopupMenuItem(value: 'Manager', child: Text('Manager')),
                  const PopupMenuItem(
                    value: 'Sales Rep',
                    child: Text('Sales Rep'),
                  ),
                ],
                icon: const Icon(Icons.filter_list),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddEditUserScreen()),
              );
            },
            child: const Icon(Icons.person_add),
          ),
          body: Column(
            children: [
              // Summary Cards
              if (!_isSearching)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: FadeInLeft(
                              child: _SummaryCard(
                                title: 'Total Users',
                                value: '${users.length}',
                                icon: Icons.people_outline,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FadeInUp(
                              child: _SummaryCard(
                                title: 'Admins',
                                value:
                                    '${users.where((u) => u.role == "Admin").length}',
                                icon: Icons.admin_panel_settings_outlined,
                                color: Colors.purple,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FadeInLeft(
                              delay: const Duration(milliseconds: 100),
                              child: _SummaryCard(
                                title: 'Managers',
                                value:
                                    '${users.where((u) => u.role == "Manager").length}',
                                icon: Icons.manage_accounts_outlined,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: FadeInRight(
                              delay: const Duration(milliseconds: 100),
                              child: _SummaryCard(
                                title: 'Active',
                                value: '${users.length}', // Mock logic
                                icon: Icons.check_circle_outline,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

              // Filter Indicator
              if (_roleFilter != 'All Roles')
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Chip(
                        label: Text(_roleFilter),
                        onDeleted: () =>
                            setState(() => _roleFilter = 'All Roles'),
                        deleteIcon: const Icon(Icons.close, size: 18),
                        backgroundColor: AppColors.primary.withOpacity(0.1),
                        labelStyle: const TextStyle(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),

              // Users List
              Expanded(
                child: filteredUsers.isEmpty
                    ? Center(
                        child: Text(
                          'No users found',
                          style: AppTextStyles.bodyLarge,
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: filteredUsers.length,
                        itemBuilder: (context, index) {
                          final user = filteredUsers[index];
                          // Map User to Map for AddEditUserScreen compatibility
                          final userMap = {
                            'name': user.name,
                            'email': user.email,
                            'role': user.role,
                          };

                          return FadeInUp(
                            delay: Duration(
                              milliseconds: _isSearching ? 0 : index * 50,
                            ),
                            child: Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: AppColors.primary
                                      .withOpacity(0.1),
                                  child: Text(
                                    user.name[0],
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  user.name,
                                  style: AppTextStyles.bodyLarge,
                                ),
                                subtitle: Text(
                                  user.email,
                                  style: AppTextStyles.bodySmall,
                                ),
                                trailing: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    user.role,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AddEditUserScreen(user: userMap),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.h2.copyWith(fontSize: 20, color: color),
          ),
          const SizedBox(height: 2),
          Text(title, style: AppTextStyles.bodySmall),
        ],
      ),
    );
  }
}
