import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../theme/colors.dart';
import '../../../services/storage/config_storage_service.dart';
import '../services/database_service.dart';

/// Database management screen
class DatabaseScreen extends ConsumerStatefulWidget {
  const DatabaseScreen({super.key});

  @override
  ConsumerState<DatabaseScreen> createState() => _DatabaseScreenState();
}

class _DatabaseScreenState extends ConsumerState<DatabaseScreen> {
  final DatabaseService _db = DatabaseService.instance;

  List<DatabaseProfile> _profiles = [];
  DatabaseProfile? _selectedProfile;
  List<String> _databases = [];
  List<String> _tables = [];
  String? _selectedTable;
  List<TableColumn> _columns = [];

  bool _isLoading = false;
  bool _isConnected = false;
  String? _error;

  final TextEditingController _queryController = TextEditingController();
  QueryResult? _queryResult;
  bool _isExecuting = false;

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    final storage = ConfigStorageService();
    final saved = await storage.getSetting('databaseProfiles', <dynamic>[]);
    if (saved is List && saved.isNotEmpty) {
      setState(() {
        _profiles = saved
            .whereType<Map<String, dynamic>>()
            .map((json) => DatabaseProfile.fromJson(json))
            .toList();
      });
    } else {
      // Default profiles for first run
      setState(() {
        _profiles = [
          DatabaseProfile(
            id: '1',
            name: 'Local MySQL',
            type: DatabaseType.mysql,
            host: 'localhost',
            port: 3306,
            username: 'root',
          ),
          DatabaseProfile(
            id: '2',
            name: 'Local PostgreSQL',
            type: DatabaseType.postgresql,
            host: 'localhost',
            port: 5432,
            username: 'postgres',
          ),
        ];
      });
      await _saveProfiles();
    }
  }

  Future<void> _saveProfiles() async {
    final storage = ConfigStorageService();
    final jsonList = _profiles.map((p) => p.toJson()).toList();
    await storage.setSetting('databaseProfiles', jsonList);
  }

  Future<void> _connect(DatabaseProfile profile) async {
    setState(() {
      _isLoading = true;
      _error = null;
      _selectedProfile = profile;
    });

    final result = await _db.testConnection(profile);

    if (result.success) {
      final databases = await _db.getDatabases(profile);
      setState(() {
        _isConnected = true;
        _databases = databases;
        _tables = [];
        _selectedTable = null;
        _columns = [];
        _isLoading = false;
      });
    } else {
      setState(() {
        _isConnected = false;
        _error = result.error ?? 'Connection failed';
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDatabase(String database) async {
    if (_selectedProfile == null) return;

    setState(() => _isLoading = true);

    final profile = _selectedProfile!.copyWith(database: database);
    _selectedProfile = profile;

    final tables = await _db.getTables(profile);

    setState(() {
      _tables = tables;
      _selectedTable = null;
      _columns = [];
      _isLoading = false;
    });
  }

  Future<void> _selectTable(String table) async {
    if (_selectedProfile == null) return;

    setState(() {
      _isLoading = true;
      _selectedTable = table;
    });

    final columns = await _db.getTableStructure(_selectedProfile!, table);

    setState(() {
      _columns = columns;
      _isLoading = false;
    });

    // Auto-populate query
    _queryController.text = 'SELECT * FROM $table LIMIT 100';
  }

  Future<void> _executeQuery() async {
    if (_selectedProfile == null) return;

    final query = _queryController.text.trim();
    if (query.isEmpty) return;

    setState(() {
      _isExecuting = true;
      _queryResult = null;
    });

    final startTime = DateTime.now();
    final result = await _db.executeQuery(_selectedProfile!, query);
    final duration = DateTime.now().difference(startTime);

    setState(() {
      _queryResult = QueryResult(
        success: result.success,
        columns: result.columns,
        rows: result.rows,
        error: result.error,
        rowCount: result.rowCount,
        executionTime: duration,
      );
      _isExecuting = false;
    });
  }

  void _disconnect() {
    setState(() {
      _isConnected = false;
      _selectedProfile = null;
      _databases = [];
      _tables = [];
      _selectedTable = null;
      _columns = [];
      _queryResult = null;
    });
  }

  void _showAddProfileDialog() {
    showDialog(
      context: context,
      builder: (context) => _AddProfileDialog(
        onSave: (profile) async {
          setState(() {
            _profiles.add(profile);
          });
          await _saveProfiles();
        },
      ),
    );
  }

  Future<void> _deleteProfile(int index) async {
    setState(() {
      _profiles.removeAt(index);
    });
    await _saveProfiles();
  }

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.backgroundThemed(context),
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: _isConnected
                ? _buildConnectedView(context)
                : _buildProfilesView(context),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        border: Border(
          bottom: BorderSide(
              color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.storage_rounded, color: AppColors.accentPurple, size: 20),
          const SizedBox(width: 8),
          Text(
            'Database',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryThemed(context),
            ),
          ),
          if (_selectedProfile != null) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _isConnected ? AppColors.successBg : AppColors.errorBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _isConnected ? AppColors.success : AppColors.error,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _selectedProfile!.name,
                    style: TextStyle(
                      fontSize: 11,
                      color: _isConnected ? AppColors.success : AppColors.error,
                    ),
                  ),
                ],
              ),
            ),
          ],
          const Spacer(),
          if (_isConnected)
            OutlinedButton.icon(
              onPressed: _disconnect,
              icon: const Icon(Icons.logout, size: 16),
              label: const Text('Disconnect'),
            ),
        ],
      ),
    );
  }

  Widget _buildProfilesView(BuildContext context) {
    return Row(
      children: [
        // Profiles list
        SizedBox(
          width: 300,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceThemed(context),
                  border: Border(
                    bottom: BorderSide(
                        color: AppColors.borderThemed(context)
                            .withValues(alpha: 0.3)),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      'Connections',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondaryThemed(context),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _showAddProfileDialog,
                      icon: const Icon(Icons.add, size: 18),
                      tooltip: 'Add connection',
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: _profiles.length,
                  itemBuilder: (context, index) {
                    final profile = _profiles[index];
                    return _ProfileCard(
                      profile: profile,
                      isLoading:
                          _isLoading && _selectedProfile?.id == profile.id,
                      onConnect: () => _connect(profile),
                      onDelete: () => _deleteProfile(index),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        Container(
          width: 1,
          color: AppColors.borderThemed(context).withValues(alpha: 0.3),
        ),
        // Info/Error panel
        Expanded(
          child: Center(
            child: _error != null
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline,
                          size: 64, color: AppColors.error),
                      const SizedBox(height: 16),
                      Text(
                        'Connection Failed',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimaryThemed(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          _error!,
                          style: TextStyle(
                              fontSize: 14,
                              color: AppColors.textMutedThemed(context)),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.storage_outlined,
                          size: 64, color: AppColors.textMutedThemed(context)),
                      const SizedBox(height: 16),
                      Text(
                        'Select a connection',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondaryThemed(context),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Choose a database connection to get started',
                        style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textMutedThemed(context)),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildConnectedView(BuildContext context) {
    return Row(
      children: [
        // Sidebar - Databases & Tables
        SizedBox(
          width: 250,
          child: Column(
            children: [
              // Databases
              _buildSidebarSection(
                context: context,
                title: 'Databases',
                items: _databases,
                selectedItem: _selectedProfile?.database,
                onItemSelected: _selectDatabase,
                icon: Icons.folder_outlined,
              ),
              // Tables
              if (_selectedProfile?.database != null)
                _buildSidebarSection(
                  context: context,
                  title: 'Tables',
                  items: _tables,
                  selectedItem: _selectedTable,
                  onItemSelected: _selectTable,
                  icon: Icons.table_chart_outlined,
                ),
            ],
          ),
        ),
        Container(
          width: 1,
          color: AppColors.borderThemed(context).withValues(alpha: 0.3),
        ),
        // Main content - Query & Results
        Expanded(
          child: Column(
            children: [
              // Query editor
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceThemed(context),
                  border: Border(
                    bottom: BorderSide(
                        color: AppColors.borderThemed(context)
                            .withValues(alpha: 0.3)),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_databases.isNotEmpty) ...[
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedProfile?.database,
                              decoration: const InputDecoration(
                                labelText: 'Database',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              items: _databases
                                  .map(
                                    (db) => DropdownMenuItem<String>(
                                      value: db,
                                      child: Text(
                                        db,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: _isLoading
                                  ? null
                                  : (db) {
                                      if (db == null) return;
                                      _selectDatabase(db);
                                    },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _selectedTable,
                              decoration: const InputDecoration(
                                labelText: 'Table',
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                              items: _tables
                                  .map(
                                    (t) => DropdownMenuItem<String>(
                                      value: t,
                                      child: Text(
                                        t,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (_isLoading || _tables.isEmpty)
                                  ? null
                                  : (table) {
                                      if (table == null) return;
                                      _selectTable(table);
                                    },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextField(
                      controller: _queryController,
                      decoration: InputDecoration(
                        hintText: 'Enter SQL query...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      style: const TextStyle(
                        fontFamily: 'JetBrains Mono',
                        fontSize: 13,
                      ),
                      maxLines: 4,
                      minLines: 2,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        FilledButton.icon(
                          onPressed: _isExecuting ? null : _executeQuery,
                          icon: _isExecuting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.play_arrow, size: 18),
                          label: Text(_isExecuting ? 'Running...' : 'Execute'),
                        ),
                        const Spacer(),
                        if (_queryResult != null &&
                            _queryResult!.executionTime != null)
                          Text(
                            '${_queryResult!.executionTime!.inMilliseconds}ms',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMutedThemed(context),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Results
              Expanded(
                child: _queryResult == null
                    ? _buildTableStructure(context)
                    : _queryResult!.success
                        ? _buildQueryResults(context)
                        : _buildQueryError(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSidebarSection({
    required BuildContext context,
    required String title,
    required List<String> items,
    required String? selectedItem,
    required ValueChanged<String> onItemSelected,
    required IconData icon,
  }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceThemed(context),
              border: Border(
                bottom: BorderSide(
                    color:
                        AppColors.borderThemed(context).withValues(alpha: 0.3)),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 14, color: AppColors.textMutedThemed(context)),
                const SizedBox(width: 8),
                Text(
                  '$title (${items.length})',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondaryThemed(context),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: items.length,
              itemBuilder: (ctx, index) {
                final item = items[index];
                final isSelected = item == selectedItem;

                return InkWell(
                  onTap: () => onItemSelected(item),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    color: isSelected
                        ? AppColors.accentPurple.withValues(alpha: 0.1)
                        : null,
                    child: Row(
                      children: [
                        Icon(
                          icon,
                          size: 14,
                          color: isSelected
                              ? AppColors.accentPurple
                              : AppColors.textMutedThemed(context),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item,
                            style: TextStyle(
                              fontSize: 13,
                              color: isSelected
                                  ? AppColors.accentPurple
                                  : AppColors.textPrimaryThemed(context),
                              fontWeight: isSelected
                                  ? FontWeight.w500
                                  : FontWeight.normal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableStructure(BuildContext context) {
    if (_columns.isEmpty) {
      return Center(
        child: Text(
          'Select a table to view structure',
          style: TextStyle(color: AppColors.textMutedThemed(context)),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Table Structure: $_selectedTable',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimaryThemed(context),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              border: Border.all(
                  color:
                      AppColors.borderThemed(context).withValues(alpha: 0.3)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(2),
                1: FlexColumnWidth(2),
                2: FlexColumnWidth(1),
                3: FlexColumnWidth(1),
              },
              border: TableBorder(
                horizontalInside: BorderSide(
                    color:
                        AppColors.borderThemed(context).withValues(alpha: 0.2)),
              ),
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceThemed(context),
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(8)),
                  ),
                  children: [
                    _buildTableHeader(context, 'Column'),
                    _buildTableHeader(context, 'Type'),
                    _buildTableHeader(context, 'Nullable'),
                    _buildTableHeader(context, 'Key'),
                  ],
                ),
                ..._columns.map((col) => TableRow(
                      children: [
                        _buildTableCell(context, col.name,
                            isBold: col.isPrimaryKey),
                        _buildTableCell(context, col.type),
                        _buildTableCell(context, col.nullable ? 'YES' : 'NO'),
                        _buildTableCell(context, col.key ?? ''),
                      ],
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableHeader(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondaryThemed(context),
        ),
      ),
    );
  }

  Widget _buildTableCell(BuildContext context, String text,
      {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isBold ? FontWeight.w600 : FontWeight.normal,
          color: AppColors.textPrimaryThemed(context),
          fontFamily: 'JetBrains Mono',
        ),
      ),
    );
  }

  Widget _buildQueryResults(BuildContext context) {
    final result = _queryResult!;

    if (result.columns.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 48, color: AppColors.success),
            const SizedBox(height: 16),
            Text(
              'Query executed successfully',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textPrimaryThemed(context),
              ),
            ),
            if (result.rowCount != null)
              Text(
                '${result.rowCount} rows affected',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.textMutedThemed(context),
                ),
              ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            '${result.rows.length} rows returned',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textMutedThemed(context),
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              child: DataTable(
                headingRowColor:
                    WidgetStateProperty.all(AppColors.surfaceThemed(context)),
                columns: result.columns
                    .map((col) => DataColumn(
                          label: Text(
                            col,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimaryThemed(context),
                            ),
                          ),
                        ))
                    .toList(),
                rows: result.rows
                    .map((row) => DataRow(
                          cells: row
                              .map((cell) => DataCell(
                                    Text(
                                      cell,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'JetBrains Mono',
                                        color: AppColors.textPrimaryThemed(
                                            context),
                                      ),
                                    ),
                                  ))
                              .toList(),
                        ))
                    .toList(),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQueryError(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: AppColors.error),
          const SizedBox(height: 16),
          Text(
            'Query Error',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimaryThemed(context),
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _queryResult!.error ?? 'Unknown error',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.error,
                fontFamily: 'JetBrains Mono',
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

/// Profile card widget
class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.isLoading,
    required this.onConnect,
    required this.onDelete,
  });

  final DatabaseProfile profile;
  final bool isLoading;
  final VoidCallback onConnect;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceThemed(context),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: AppColors.borderThemed(context).withValues(alpha: 0.3)),
      ),
      child: InkWell(
        onTap: isLoading ? null : onConnect,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: profile.type == DatabaseType.mysql
                      ? AppColors.accentBlue.withValues(alpha: 0.2)
                      : AppColors.accentPurple.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.storage_rounded,
                  size: 20,
                  color: profile.type == DatabaseType.mysql
                      ? AppColors.accentBlue
                      : AppColors.accentPurple,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimaryThemed(context),
                      ),
                    ),
                    Text(
                      '${profile.host}:${profile.port}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMutedThemed(context),
                      ),
                    ),
                  ],
                ),
              ),
              if (isLoading)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  color: AppColors.textMutedThemed(context),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Add profile dialog
class _AddProfileDialog extends StatefulWidget {
  const _AddProfileDialog({required this.onSave});

  final ValueChanged<DatabaseProfile> onSave;

  @override
  State<_AddProfileDialog> createState() => _AddProfileDialogState();
}

class _AddProfileDialogState extends State<_AddProfileDialog> {
  final _formKey = GlobalKey<FormState>();
  DatabaseType _type = DatabaseType.mysql;
  final _nameController = TextEditingController();
  final _hostController = TextEditingController(text: 'localhost');
  final _portController = TextEditingController(text: '3306');
  final _usernameController = TextEditingController(text: 'root');
  final _passwordController = TextEditingController();
  final _databaseController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _hostController.dispose();
    _portController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _databaseController.dispose();
    super.dispose();
  }

  void _updatePort() {
    _portController.text = '${_type.defaultPort}';
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final profile = DatabaseProfile(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text,
        type: _type,
        host: _hostController.text,
        port: int.parse(_portController.text),
        username: _usernameController.text,
        password:
            _passwordController.text.isEmpty ? null : _passwordController.text,
        database:
            _databaseController.text.isEmpty ? null : _databaseController.text,
      );
      widget.onSave(profile);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Connection'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<DatabaseType>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Database Type'),
                items: DatabaseType.values
                    .map(
                        (t) => DropdownMenuItem(value: t, child: Text(t.label)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _type = value);
                    _updatePort();
                  }
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Connection Name'),
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _hostController,
                      decoration: const InputDecoration(labelText: 'Host'),
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _portController,
                      decoration: const InputDecoration(labelText: 'Port'),
                      keyboardType: TextInputType.number,
                      validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(labelText: 'Username'),
                validator: (v) => v?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _databaseController,
                decoration:
                    const InputDecoration(labelText: 'Database (optional)'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
