import 'package:postgres/postgres.dart';

class Database {
  static Database? _instance;
  
  static Database get instance {
    if (_instance == null) throw StateError('Database not initialized. Call Database.init() first.');
    return _instance!;
  }

  static void init(Endpoint endpoint) {
    _instance = Database._(endpoint);
  }

  final Endpoint _endpoint;
  Connection? _conn;

  Database._(this._endpoint);

  Future<Result> execute(Object query, {Object? parameters}) async {
    try {
      final conn = await _getConnection();
      return await conn.execute(query, parameters: parameters);
    } catch (e) {
      _conn = null;
      final conn = await _getConnection();
      return await conn.execute(query, parameters: parameters);
    }
  }

  Future<void> begin() async {
    await execute('BEGIN');
  }

  Future<void> rollback() async {
    await execute('ROLLBACK');
    await close();
  }

  Future<void> close() async {
    await _conn?.close();
    _conn = null;
  }

  Future<Connection> _getConnection() async {
    if (_conn == null || !_conn!.isOpen) {
      _conn = await Connection.open(
        _endpoint,
        settings: const ConnectionSettings(sslMode: SslMode.disable),
      );
    }
    return _conn!;
  }
}