import 'dart:async';
import 'dart:io';

/// Database types supported
enum DatabaseType {
  mysql('MySQL/MariaDB', 3306),
  postgresql('PostgreSQL', 5432);

  const DatabaseType(this.label, this.defaultPort);
  final String label;
  final int defaultPort;
}

/// Database connection profile
class DatabaseProfile {
  const DatabaseProfile({
    required this.id,
    required this.name,
    required this.type,
    required this.host,
    required this.port,
    required this.username,
    this.password,
    this.database,
  });

  final String id;
  final String name;
  final DatabaseType type;
  final String host;
  final int port;
  final String username;
  final String? password;
  final String? database;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'host': host,
        'port': port,
        'username': username,
        'password': password,
        'database': database,
      };

  factory DatabaseProfile.fromJson(Map<String, dynamic> json) {
    return DatabaseProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      type: DatabaseType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => DatabaseType.mysql,
      ),
      host: json['host'] as String,
      port: json['port'] as int,
      username: json['username'] as String,
      password: json['password'] as String?,
      database: json['database'] as String?,
    );
  }

  DatabaseProfile copyWith({
    String? id,
    String? name,
    DatabaseType? type,
    String? host,
    int? port,
    String? username,
    String? password,
    String? database,
  }) {
    return DatabaseProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      host: host ?? this.host,
      port: port ?? this.port,
      username: username ?? this.username,
      password: password ?? this.password,
      database: database ?? this.database,
    );
  }
}

/// Database CLI service (uses mysql/psql CLI tools)
class DatabaseService {
  DatabaseService._();
  static final instance = DatabaseService._();

  /// Test if MySQL CLI is available
  Future<bool> isMySqlAvailable() async {
    try {
      final result = await Process.run('mysql', ['--version']);
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// Test if PostgreSQL CLI is available
  Future<bool> isPsqlAvailable() async {
    try {
      final result = await Process.run('psql', ['--version']);
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }

  /// Test connection to a database
  Future<DatabaseResult> testConnection(DatabaseProfile profile) async {
    try {
      if (profile.type == DatabaseType.mysql) {
        return await _testMySqlConnection(profile);
      } else {
        return await _testPsqlConnection(profile);
      }
    } catch (e) {
      return DatabaseResult(success: false, error: e.toString());
    }
  }

  Future<DatabaseResult> _testMySqlConnection(DatabaseProfile profile) async {
    final args = [
      '-h', profile.host,
      '-P', '${profile.port}',
      '-u', profile.username,
      if (profile.password != null && profile.password!.isNotEmpty) '-p${profile.password}',
      '-e', 'SELECT 1',
    ];

    if (profile.database != null && profile.database!.isNotEmpty) {
      args.add(profile.database!);
    }

    final result = await Process.run('mysql', args);
    return DatabaseResult(
      success: result.exitCode == 0,
      output: result.stdout as String,
      error: result.exitCode != 0 ? result.stderr as String : null,
    );
  }

  Future<DatabaseResult> _testPsqlConnection(DatabaseProfile profile) async {
    final connStr = _buildPsqlConnectionString(profile);
    final result = await Process.run(
      'psql',
      [connStr, '-c', 'SELECT 1'],
      environment: {
        if (profile.password != null) 'PGPASSWORD': profile.password!,
      },
    );
    return DatabaseResult(
      success: result.exitCode == 0,
      output: result.stdout as String,
      error: result.exitCode != 0 ? result.stderr as String : null,
    );
  }

  String _buildPsqlConnectionString(DatabaseProfile profile) {
    final parts = <String>[];
    parts.add('host=${profile.host}');
    parts.add('port=${profile.port}');
    parts.add('user=${profile.username}');
    if (profile.database != null && profile.database!.isNotEmpty) {
      parts.add('dbname=${profile.database}');
    }
    return 'postgresql://${profile.username}@${profile.host}:${profile.port}/${profile.database ?? ""}';
  }

  /// Get list of databases
  Future<List<String>> getDatabases(DatabaseProfile profile) async {
    try {
      if (profile.type == DatabaseType.mysql) {
        return await _getMySqlDatabases(profile);
      } else {
        return await _getPsqlDatabases(profile);
      }
    } catch (_) {
      return [];
    }
  }

  Future<List<String>> _getMySqlDatabases(DatabaseProfile profile) async {
    final args = [
      '-h', profile.host,
      '-P', '${profile.port}',
      '-u', profile.username,
      if (profile.password != null && profile.password!.isNotEmpty) '-p${profile.password}',
      '-N', '-e', 'SHOW DATABASES',
    ];

    final result = await Process.run('mysql', args);
    if (result.exitCode == 0) {
      return (result.stdout as String)
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .toList();
    }
    return [];
  }

  Future<List<String>> _getPsqlDatabases(DatabaseProfile profile) async {
    final result = await Process.run(
      'psql',
      [
        '-h', profile.host,
        '-p', '${profile.port}',
        '-U', profile.username,
        '-t', '-c', 'SELECT datname FROM pg_database WHERE datistemplate = false',
      ],
      environment: {
        if (profile.password != null) 'PGPASSWORD': profile.password!,
      },
    );

    if (result.exitCode == 0) {
      return (result.stdout as String)
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();
    }
    return [];
  }

  /// Get list of tables in a database
  Future<List<String>> getTables(DatabaseProfile profile) async {
    if (profile.database == null || profile.database!.isEmpty) {
      return [];
    }

    try {
      if (profile.type == DatabaseType.mysql) {
        return await _getMySqlTables(profile);
      } else {
        return await _getPsqlTables(profile);
      }
    } catch (_) {
      return [];
    }
  }

  Future<List<String>> _getMySqlTables(DatabaseProfile profile) async {
    final args = [
      '-h', profile.host,
      '-P', '${profile.port}',
      '-u', profile.username,
      if (profile.password != null && profile.password!.isNotEmpty) '-p${profile.password}',
      '-N', '-e', 'SHOW TABLES',
      profile.database!,
    ];

    final result = await Process.run('mysql', args);
    if (result.exitCode == 0) {
      return (result.stdout as String)
          .split('\n')
          .where((line) => line.trim().isNotEmpty)
          .toList();
    }
    return [];
  }

  Future<List<String>> _getPsqlTables(DatabaseProfile profile) async {
    final result = await Process.run(
      'psql',
      [
        '-h', profile.host,
        '-p', '${profile.port}',
        '-U', profile.username,
        '-d', profile.database!,
        '-t', '-c', "SELECT tablename FROM pg_tables WHERE schemaname = 'public'",
      ],
      environment: {
        if (profile.password != null) 'PGPASSWORD': profile.password!,
      },
    );

    if (result.exitCode == 0) {
      return (result.stdout as String)
          .split('\n')
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();
    }
    return [];
  }

  /// Execute a query
  Future<QueryResult> executeQuery(DatabaseProfile profile, String query) async {
    try {
      if (profile.type == DatabaseType.mysql) {
        return await _executeMySqlQuery(profile, query);
      } else {
        return await _executePsqlQuery(profile, query);
      }
    } catch (e) {
      return QueryResult(
        success: false,
        error: e.toString(),
        columns: [],
        rows: [],
      );
    }
  }

  Future<QueryResult> _executeMySqlQuery(DatabaseProfile profile, String query) async {
    final args = [
      '-h', profile.host,
      '-P', '${profile.port}',
      '-u', profile.username,
      if (profile.password != null && profile.password!.isNotEmpty) '-p${profile.password}',
      '-e', query,
    ];

    if (profile.database != null && profile.database!.isNotEmpty) {
      args.add(profile.database!);
    }

    final result = await Process.run('mysql', args);

    if (result.exitCode != 0) {
      return QueryResult(
        success: false,
        error: result.stderr as String,
        columns: [],
        rows: [],
      );
    }

    return _parseTabularOutput(result.stdout as String);
  }

  Future<QueryResult> _executePsqlQuery(DatabaseProfile profile, String query) async {
    final args = [
      '-h', profile.host,
      '-p', '${profile.port}',
      '-U', profile.username,
      '-c', query,
    ];

    if (profile.database != null && profile.database!.isNotEmpty) {
      args.addAll(['-d', profile.database!]);
    }

    final result = await Process.run(
      'psql',
      args,
      environment: {
        if (profile.password != null) 'PGPASSWORD': profile.password!,
      },
    );

    if (result.exitCode != 0) {
      return QueryResult(
        success: false,
        error: result.stderr as String,
        columns: [],
        rows: [],
      );
    }

    return _parseTabularOutput(result.stdout as String);
  }

  QueryResult _parseTabularOutput(String output) {
    final lines = output.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (lines.isEmpty) {
      return QueryResult(success: true, columns: [], rows: [], rowCount: 0);
    }

    // First line contains headers
    final columns = lines.first.split('\t').map((c) => c.trim()).toList();
    final rows = <List<String>>[];

    for (var i = 1; i < lines.length; i++) {
      final row = lines[i].split('\t').map((c) => c.trim()).toList();
      if (row.length == columns.length) {
        rows.add(row);
      }
    }

    return QueryResult(
      success: true,
      columns: columns,
      rows: rows,
      rowCount: rows.length,
    );
  }

  /// Get table structure
  Future<List<TableColumn>> getTableStructure(DatabaseProfile profile, String tableName) async {
    if (profile.database == null || profile.database!.isEmpty) {
      return [];
    }

    try {
      if (profile.type == DatabaseType.mysql) {
        return await _getMySqlTableStructure(profile, tableName);
      } else {
        return await _getPsqlTableStructure(profile, tableName);
      }
    } catch (_) {
      return [];
    }
  }

  Future<List<TableColumn>> _getMySqlTableStructure(DatabaseProfile profile, String tableName) async {
    final result = await executeQuery(profile, 'DESCRIBE `$tableName`');
    if (!result.success) return [];

    return result.rows.map((row) {
      return TableColumn(
        name: row.isNotEmpty ? row[0] : '',
        type: row.length > 1 ? row[1] : '',
        nullable: row.length > 2 ? row[2] == 'YES' : true,
        key: row.length > 3 ? row[3] : '',
        defaultValue: row.length > 4 ? row[4] : null,
      );
    }).toList();
  }

  Future<List<TableColumn>> _getPsqlTableStructure(DatabaseProfile profile, String tableName) async {
    final query = '''
      SELECT column_name, data_type, is_nullable, column_default
      FROM information_schema.columns
      WHERE table_name = '$tableName' AND table_schema = 'public'
      ORDER BY ordinal_position
    ''';

    final result = await executeQuery(profile, query);
    if (!result.success) return [];

    return result.rows.map((row) {
      return TableColumn(
        name: row.isNotEmpty ? row[0] : '',
        type: row.length > 1 ? row[1] : '',
        nullable: row.length > 2 ? row[2] == 'YES' : true,
        defaultValue: row.length > 3 ? row[3] : null,
      );
    }).toList();
  }
}

/// Query execution result
class QueryResult {
  const QueryResult({
    required this.success,
    required this.columns,
    required this.rows,
    this.error,
    this.rowCount,
    this.executionTime,
  });

  final bool success;
  final List<String> columns;
  final List<List<String>> rows;
  final String? error;
  final int? rowCount;
  final Duration? executionTime;
}

/// Table column metadata
class TableColumn {
  const TableColumn({
    required this.name,
    required this.type,
    this.nullable = true,
    this.key,
    this.defaultValue,
  });

  final String name;
  final String type;
  final bool nullable;
  final String? key;
  final String? defaultValue;

  bool get isPrimaryKey => key == 'PRI';
}

/// Database operation result
class DatabaseResult {
  const DatabaseResult({
    required this.success,
    this.output,
    this.error,
  });

  final bool success;
  final String? output;
  final String? error;
}
