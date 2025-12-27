import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/database_migration_service.dart';

class DatabaseManagerWidget extends StatefulWidget {
  const DatabaseManagerWidget({super.key});

  @override
  State<DatabaseManagerWidget> createState() => _DatabaseManagerWidgetState();
}

class _DatabaseManagerWidgetState extends State<DatabaseManagerWidget> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedDatabase = 'PostgreSQL';
  String? _selectedTable;
  final List<String> _tables = ['users', 'posts', 'comments', 'categories', 'tags'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DatabaseMigrationService>(
      builder: (context, service, child) {
        return Container(
          color: Colors.grey[100],
          child: Column(
            children: [
              _buildHeader(service),
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildStructureTab(),
                    _buildSQLTab(),
                    _buildBrowseTab(),
                    _buildImportExportTab(),
                    _buildMigrationsTab(service),
                    _buildSettingsTab(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(DatabaseMigrationService service) {
    return Container(
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.teal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.storage, color: Colors.teal, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Database Manager',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.circle, color: Colors.green, size: 12),
                    const SizedBox(width: 8),
                    Text(
                      'Connected to $_selectedDatabase',
                      style: const TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _buildDatabaseSelector(),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add_circle),
            label: const Text('New Database'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatabaseSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButton<String>(
        value: _selectedDatabase,
        underline: const SizedBox(),
        items: ['PostgreSQL', 'MySQL', 'MongoDB', 'SQLite']
            .map((db) => DropdownMenuItem(value: db, child: Text(db)))
            .toList(),
        onChanged: (value) => setState(() => _selectedDatabase = value!),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelColor: Colors.teal,
        unselectedLabelColor: Colors.grey,
        indicatorColor: Colors.teal,
        tabs: const [
          Tab(icon: Icon(Icons.account_tree), text: 'Structure'),
          Tab(icon: Icon(Icons.code), text: 'SQL'),
          Tab(icon: Icon(Icons.table_chart), text: 'Browse'),
          Tab(icon: Icon(Icons.import_export), text: 'Import/Export'),
          Tab(icon: Icon(Icons.sync_alt), text: 'Migrations'),
          Tab(icon: Icon(Icons.settings), text: 'Settings'),
        ],
      ),
    );
  }

  Widget _buildStructureTab() {
    return Row(
      children: [
        _buildTablesList(),
        Expanded(child: _buildTableStructure()),
      ],
    );
  }

  Widget _buildTablesList() {
    return Container(
      width: 250,
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                const Text(
                  'Tables',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add, size: 20),
                  onPressed: () => _showCreateTableDialog(),
                  tooltip: 'Create Table',
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _tables.length,
              itemBuilder: (context, index) {
                final table = _tables[index];
                final isSelected = _selectedTable == table;
                return ListTile(
                  selected: isSelected,
                  selectedTileColor: Colors.teal.withOpacity(0.1),
                  leading: Icon(
                    Icons.table_chart,
                    color: isSelected ? Colors.teal : Colors.grey,
                  ),
                  title: Text(table),
                  subtitle: Text('${(index + 1) * 150} rows'),
                  trailing: PopupMenuButton(
                    icon: const Icon(Icons.more_vert, size: 18),
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'browse', child: Text('Browse')),
                      const PopupMenuItem(value: 'structure', child: Text('Structure')),
                      const PopupMenuItem(value: 'empty', child: Text('Empty')),
                      const PopupMenuItem(value: 'drop', child: Text('Drop')),
                    ],
                  ),
                  onTap: () => setState(() => _selectedTable = table),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableStructure() {
    if (_selectedTable == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.table_chart, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('Select a table to view structure'),
          ],
        ),
      );
    }

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Table: $_selectedTable',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add),
                label: const Text('Add Column'),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.edit),
                label: const Text('Edit Structure'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Column', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Type', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Null', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Key', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Default', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Extra', style: TextStyle(fontWeight: FontWeight.bold))),
                  DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
                rows: [
                  _buildColumnRow('id', 'INTEGER', false, 'PRI', 'AUTO_INCREMENT', 'PRIMARY KEY'),
                  _buildColumnRow('username', 'VARCHAR(255)', false, '', 'NULL', 'UNIQUE'),
                  _buildColumnRow('email', 'VARCHAR(255)', false, 'UNI', 'NULL', 'UNIQUE'),
                  _buildColumnRow('password_hash', 'VARCHAR(255)', false, '', 'NULL', ''),
                  _buildColumnRow('created_at', 'TIMESTAMP', true, '', 'CURRENT_TIMESTAMP', ''),
                  _buildColumnRow('updated_at', 'TIMESTAMP', true, '', 'CURRENT_TIMESTAMP', 'ON UPDATE'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  DataRow _buildColumnRow(String name, String type, bool nullable, String key, String defaultVal, String extra) {
    return DataRow(
      cells: [
        DataCell(Text(name, style: const TextStyle(fontWeight: FontWeight.w500))),
        DataCell(Text(type)),
        DataCell(Icon(nullable ? Icons.check : Icons.close, size: 18, color: nullable ? Colors.green : Colors.red)),
        DataCell(Text(key, style: TextStyle(color: key.isEmpty ? Colors.grey : Colors.orange, fontWeight: FontWeight.w600))),
        DataCell(Text(defaultVal)),
        DataCell(Text(extra, style: const TextStyle(color: Colors.blue, fontSize: 12))),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: () {}),
              IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.red), onPressed: () {}),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSQLTab() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('SQL Query Editor', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Expanded(
            flex: 2,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: TextField(
                maxLines: null,
                expando: true,
                style: const TextStyle(color: Colors.white, fontFamily: 'monospace'),
                decoration: const InputDecoration(
                  hintText: 'SELECT * FROM users WHERE id = 1;',
                  hintStyle: TextStyle(color: Colors.grey),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.play_arrow),
                label: const Text('Execute'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.clear),
                label: const Text('Clear'),
              ),
              const Spacer(),
              const Text('Execution time: 0.003s', style: TextStyle(color: Colors.grey)),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 16),
          const Text('Results', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Expanded(
            flex: 3,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: const Center(
                child: Text('Execute a query to see results', style: TextStyle(color: Colors.grey)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrowseTab() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Browse: ${_selectedTable ?? "Select a table"}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.filter_list),
                label: const Text('Filter'),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add),
                label: const Text('Insert Row'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              hintText: 'Search...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              filled: true,
              fillColor: Colors.white,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SingleChildScrollView(
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Username')),
                      DataColumn(label: Text('Email')),
                      DataColumn(label: Text('Created At')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: List.generate(
                      10,
                      (index) => DataRow(
                        cells: [
                          DataCell(Text('${index + 1}')),
                          DataCell(Text('user${index + 1}')),
                          DataCell(Text('user${index + 1}@example.com')),
                          DataCell(Text('2024-12-${(index + 1).toString().padLeft(2, '0')}')),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(icon: const Icon(Icons.edit, size: 18), onPressed: () {}),
                                IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.red), onPressed: () {}),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Showing 1-10 of 150 rows'),
              const Spacer(),
              IconButton(icon: const Icon(Icons.chevron_left), onPressed: () {}),
              const Text('Page 1 of 15'),
              IconButton(icon: const Icon(Icons.chevron_right), onPressed: () {}),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImportExportTab() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Expanded(
            child: _buildImportCard(),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: _buildExportCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildImportCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.upload, color: Colors.blue, size: 32),
              ),
              const SizedBox(width: 16),
              const Text('Import Data', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Select file format:', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: ['SQL', 'CSV', 'JSON', 'XML'].map((format) {
              return ChoiceChip(
                label: Text(format),
                selected: format == 'SQL',
                onSelected: (selected) {},
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Container(
            height: 150,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!, style: BorderStyle.solid, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_upload, size: 48, color: Colors.grey),
                  const SizedBox(height: 8),
                  const Text('Drag & drop file here'),
                  const SizedBox(height: 8),
                  TextButton(onPressed: () {}, child: const Text('or browse')),
                ],
              ),
            ),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.upload),
              label: const Text('Import'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.download, color: Colors.green, size: 32),
              ),
              const SizedBox(width: 16),
              const Text('Export Data', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Select tables:', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          ..._tables.map((table) => CheckboxListTile(
                title: Text(table),
                value: true,
                onChanged: (value) {},
                dense: true,
              )),
          const SizedBox(height: 16),
          const Text('Export format:', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: ['SQL', 'CSV', 'JSON', 'XML'].map((format) {
              return ChoiceChip(
                label: Text(format),
                selected: format == 'SQL',
                onSelected: (selected) {},
              );
            }).toList(),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.download),
              label: const Text('Export'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMigrationsTab(DatabaseMigrationService service) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Database Migrations', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showCreateMigrationDialog(service),
                icon: const Icon(Icons.add),
                label: const Text('New Migration'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: service.migrations.isEmpty
                ? const Center(child: Text('No migrations yet'))
                : ListView.builder(
                    itemCount: service.migrations.length,
                    itemBuilder: (context, index) {
                      final migration = service.migrations[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ExpansionTile(
                          leading: const Icon(Icons.sync_alt, color: Colors.teal),
                          title: Text(migration.name),
                          subtitle: Text('${migration.sourceDb.name} → ${migration.targetDb.name}'),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(migration.description),
                                  const SizedBox(height: 16),
                                  Row(
                                    children: [
                                      ElevatedButton.icon(
                                        onPressed: () => service.executeMigration(migration),
                                        icon: const Icon(Icons.play_arrow),
                                        label: const Text('Execute'),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                      ),
                                      const SizedBox(width: 8),
                                      OutlinedButton.icon(
                                        onPressed: () => service.rollbackMigration(migration),
                                        icon: const Icon(Icons.undo),
                                        label: const Text('Rollback'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: ListView(
        children: [
          const Text('Database Settings', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _buildSettingsTile('Host', 'localhost', Icons.dns),
          _buildSettingsTile('Port', '5432', Icons.settings_ethernet),
          _buildSettingsTile('Username', 'admin', Icons.person),
          _buildSettingsTile('Password', '••••••••', Icons.lock),
          _buildSettingsTile('Database', 'pmstack_db', Icons.storage),
          const SizedBox(height: 24),
          const Text('Performance', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Enable query cache'),
            value: true,
            onChanged: (value) {},
          ),
          SwitchListTile(
            title: const Text('Auto-optimize tables'),
            value: false,
            onChanged: (value) {},
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsTile(String label, String value, IconData icon) {
    return ListTile(
      leading: Icon(icon, color: Colors.teal),
      title: Text(label),
      subtitle: Text(value),
      trailing: const Icon(Icons.edit),
      onTap: () {},
    );
  }

  void _showCreateTableDialog() {
    // Implementation for create table dialog
  }

  void _showCreateMigrationDialog(DatabaseMigrationService service) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Create Migration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Migration Name'),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              service.createMigration(
                name: 'sample_migration',
                description: 'Sample migration',
                sourceDb: DatabaseType.postgresql,
                targetDb: DatabaseType.mysql,
                type: MigrationType.both,
              );
              Navigator.pop(context);
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
