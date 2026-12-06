import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/game_state.dart';
import '../models/game_models.dart';
import '../models/auto_sell_log_entry.dart';
import '../constants/game_constants.dart';

/// Service responsible for persisting and loading game state using SQLite
/// v1.4.8: Enhanced with migration system, backup, and performance optimizations
class GamePersistenceService {
    static String _databaseName = 'production_inc_save.db';
  static const String _backupDatabaseName = 'production_inc_backup.db';
  static const int _databaseVersion =
      19; // Progression Overhaul: Milestones, Project Phases, Upgrade Tree, Industry Mastery

  static const String _webSaveKey = 'production_inc_web_save_v1';

  Database? _database;

  // Track what data has changed for incremental saves
  final Set<String> _dirtyTables = <String>{};
  final bool _isDirtyStateEnabled = true;

  /// Initialize database factory for desktop platforms if needed
  /// Optionally specify a unique database name for test isolation
  static void initializeDatabaseFactory({String? testDatabaseName}) {
    if (testDatabaseName != null) {
      _databaseName = testDatabaseName;
    } else {
      _databaseName = 'production_inc_save.db';
    }
    // Only use FFI for desktop platforms (Windows, macOS, Linux) and unit tests.
    // Android and iOS have native SQLite support and use sqflite's native factory by default.
    // Never reassign databaseFactory on mobile, as doing so triggers sqflite factory warnings.
    if (!kIsWeb &&
        (Platform.isWindows ||
            Platform.isMacOS ||
            Platform.isLinux ||
            Platform.environment.containsKey('FLUTTER_TEST'))) {
      try {
        sqfliteFfiInit();
      } catch (e) {
        if (kDebugMode) {
          print('sqfliteFfiInit notice: $e');
        }
      }
      try {
        databaseFactory = databaseFactoryFfi;
        if (kDebugMode) {
          print('Using FFI database factory for desktop/test platform');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Failed to initialize FFI database factory: $e');
        }
      }
    }
  }

  /// Get singleton database instance
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  /// Initialize the SQLite database with game tables and migration support
  Future<Database> _initDatabase() async {
    try {
      if (!kIsWeb &&
          (Platform.isWindows ||
              Platform.isMacOS ||
              Platform.isLinux ||
              Platform.environment.containsKey('FLUTTER_TEST'))) {
        try {
          sqfliteFfiInit();
        } catch (_) {}
        try {
          databaseFactory = databaseFactoryFfi;
        } catch (_) {}
      }
      final dbPath = await getDatabasesPath();
      final path = '$dbPath/$_databaseName';

      return await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _createTables,
        onUpgrade: _migrateTables,
        onOpen: _verifyDatabaseIntegrity,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Database initialization error: $e');
      }
      // Attempt recovery by creating backup and retry
      return await _recoverDatabase();
    }
  }

  /// Handle database migrations between versions
  Future<void> _migrateTables(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    try {
      if (kDebugMode) {
        print('Migrating database from version $oldVersion to $newVersion');
      }

      // Create backup before migration
      await _createDatabaseBackup(db);

      // Perform version-specific migrations
      for (int version = oldVersion + 1; version <= newVersion; version++) {
        await _migrateToVersion(db, version);
      }

      if (kDebugMode) {
        print('Database migration completed successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Database migration failed: $e');
      }
      rethrow;
    }
  }

  /// Perform migration to specific version
  Future<void> _migrateToVersion(Database db, int version) async {
    switch (version) {
      case 2:
        // v1.4.8 migrations - add integrity tracking columns
        await _migrateToVersion2(db);
        break;
      case 3:
        // v1.4.10 migrations - queue system and build preferences
        await _migrateToVersion3(db);
        break;
      case 4:
        // v1.4.11 migrations - buy/sell quantity preferences
        await _migrateToVersion4(db);
        break;
      case 5:
        // v1.4.18 migrations - product unlock system
        await _migrateToVersion5(db);
        break;
      case 6:
        // v1.5.0 Phase 2 migrations - auto-build system
        await _migrateToVersion6(db);
        break;
      case 7:
        // v1.5.0 Phase 1 migrations - factory tier progression system
        await _migrateToVersion7(db);
        break;
      case 8:
        // v1.5.0 Phase 2 migrations - B2B corporate contracts & fleet system
        await _migrateToVersion8(db);
        break;
      case 9:
        // Phase 4 migrations - R&D Lab & Technology Tree
        await _migrateToVersion9(db);
        break;
      case 10:
        // Phase 5 migrations - Prestige & Initial Public Offering (IPO)
        await _migrateToVersion10(db);
        break;
      case 11:
        // Phase 9A migrations - B2B Contract Overhaul
        await _migrateToVersion11(db);
        break;
      case 12:
        // Phase 9B migrations - Auto-Sell Dispatchers
        await _migrateToVersion12(db);
        break;
      case 13:
        // Phase 12 migrations - Complete automation persistence (Intake level, Auto-ship flags, Auto-build throughput)
        await _migrateToVersion13(db);
        break;
      case 14:
        // Phase A migrations - Persistent Redeem Codes System
        await _migrateToVersion14(db);
        break;
      case 15:
        // Phase 12 migrations - Sales Hub Selling Automation (Whitelist and modes)
        await _migrateToVersion15(db);
        break;
      case 16:
        // Phase 14 migrations - Sales Hub Auto-Sell Reserve & Activity Log
        await _migrateToVersion16(db);
        break;
      case 17:
        // Auto-Build Queue Priority & Product Pinning
        await _migrateToVersion17(db);
        break;
      case 18:
        // Persistent Lifetime Cumulative Shipped Counts
        await _migrateToVersion18(db);
        break;
      case 19:
        // Non-destructive Progression Overhaul
        await _migrateToVersion19(db);
        break;
      default:
        if (kDebugMode) {
          print('No migration defined for version $version');
        }
    }
  }

  /// Migration to version 2 (v1.4.8)
  Future<void> _migrateToVersion2(Database db) async {
    // Add checksum column for data integrity
    try {
      await db.execute('''
        ALTER TABLE game_state ADD COLUMN 
        data_checksum TEXT DEFAULT NULL
      ''');
    } catch (e) {
      if (kDebugMode) {
        print('Migration warning (checksum): $e');
      }
    }

    // Add last backup timestamp
    try {
      await db.execute('''
        ALTER TABLE game_state ADD COLUMN 
        last_backup INTEGER DEFAULT 0
      ''');
    } catch (e) {
      if (kDebugMode) {
        print('Migration warning (backup): $e');
      }
    }
  }

  /// Migration to version 3 (v1.4.10)
  Future<void> _migrateToVersion3(Database db) async {
    try {
      // Add is_queued column to active_productions table
      await db.execute('''
        ALTER TABLE active_productions ADD COLUMN 
        is_queued INTEGER DEFAULT 0
      ''');
      if (kDebugMode) {
        print('Added is_queued column to active_productions');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Migration warning (is_queued): $e');
      }
    }

    try {
      // Create build_quantity_preferences table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS build_quantity_preferences (
          product_id TEXT PRIMARY KEY,
          quantity INTEGER NOT NULL DEFAULT 1
        )
      ''');
      if (kDebugMode) {
        print('Created build_quantity_preferences table');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Migration warning (build_quantity_preferences): $e');
      }
    }
  }

  /// Migration to version 4 (v1.4.11)
  Future<void> _migrateToVersion4(Database db) async {
    try {
      // Create buy_quantity_preferences table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS buy_quantity_preferences (
          material_id TEXT PRIMARY KEY,
          quantity INTEGER NOT NULL DEFAULT 1
        )
      ''');
      if (kDebugMode) {
        print('Created buy_quantity_preferences table');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Migration warning (buy_quantity_preferences): $e');
      }
    }

    try {
      // Create sell_quantity_preferences table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS sell_quantity_preferences (
          product_id TEXT PRIMARY KEY,
          quantity INTEGER NOT NULL DEFAULT 1
        )
      ''');
      if (kDebugMode) {
        print('Created sell_quantity_preferences table');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Migration warning (sell_quantity_preferences): $e');
      }
    }
  }

  /// Migration to version 5 (v1.4.18)
  Future<void> _migrateToVersion5(Database db) async {
    try {
      // Create unlocked_products table
      await db.execute('''
        CREATE TABLE IF NOT EXISTS unlocked_products (
          product_id TEXT PRIMARY KEY,
          unlocked_time INTEGER NOT NULL
        )
      ''');
      if (kDebugMode) {
        print('Created unlocked_products table');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Migration warning (unlocked_products): $e');
      }
    }
  }

  /// Migration to version 6 (v1.5.0 Phase 2)
  Future<void> _migrateToVersion6(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 6 (auto-buy system)');
    }

    // Check if columns already exist by querying table info
    final tableInfo = await db.rawQuery('PRAGMA table_info(game_state)');
    final existingColumns = tableInfo.map((row) => row['name'] as String).toSet();
    
    if (kDebugMode) {
      print('Existing game_state columns: ${existingColumns.join(", ")}');
    }

    // Add auto-buy fields to game_state table if they don't exist
    if (!existingColumns.contains('auto_buy_machines_owned')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_buy_machines_owned INTEGER DEFAULT 0
        ''');
        if (kDebugMode) {
          print('Added column: auto_buy_machines_owned');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Migration warning (auto_buy_machines_owned): $e');
        }
      }
    }

    if (!existingColumns.contains('auto_buy_enabled')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_buy_enabled INTEGER DEFAULT 0
        ''');
        if (kDebugMode) {
          print('Added column: auto_buy_enabled');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Migration warning (auto_buy_enabled): $e');
        }
      }
    }

    if (!existingColumns.contains('auto_buy_last_tick')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_buy_last_tick INTEGER
        ''');
        if (kDebugMode) {
          print('Added column: auto_buy_last_tick');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Migration warning (auto_buy_last_tick): $e');
        }
      }
    }

    if (!existingColumns.contains('auto_buy_resource_capacity')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_buy_resource_capacity INTEGER DEFAULT 10
        ''');
        if (kDebugMode) {
          print('Added column: auto_buy_resource_capacity');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Migration warning (auto_buy_resource_capacity): $e');
        }
      }
    }

    try {
      // Create auto_build_machines table (tier-based machine ownership)
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_build_machines (
          tier TEXT PRIMARY KEY,
          machine_count INTEGER NOT NULL DEFAULT 0
        )
      ''');
      if (kDebugMode) {
        print('Created auto_build_machines table');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Migration warning (auto_build_machines): $e');
      }
    }

    try {
      // Create auto_build_enabled table (tier-based enabled status)
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_build_enabled (
          tier TEXT PRIMARY KEY,
          enabled INTEGER NOT NULL DEFAULT 0
        )
      ''');
      if (kDebugMode) {
        print('Created auto_build_enabled table');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Migration warning (auto_build_enabled): $e');
      }
    }

    try {
      // Create auto_build_last_tick table (tier-based last tick times)
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_build_last_tick (
          tier TEXT PRIMARY KEY,
          last_tick INTEGER
        )
      ''');
      if (kDebugMode) {
        print('Created auto_build_last_tick table');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Migration warning (auto_build_last_tick): $e');
      }
    }

    try {
      // Create auto_build_capacity table (tier-based product capacity)
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_build_capacity (
          tier TEXT PRIMARY KEY,
          capacity INTEGER NOT NULL DEFAULT 10
        )
      ''');
      if (kDebugMode) {
        print('Created auto_build_capacity table');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Migration warning (auto_build_capacity): $e');
      }
    }
  }

  /// Migration to version 7 (v1.5.0 Phase 1: Factory Tiers)
  Future<void> _migrateToVersion7(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 7 (factory tier system)');
    }

    final tableInfo = await db.rawQuery('PRAGMA table_info(game_state)');
    final existingColumns = tableInfo.map((row) => row['name'] as String).toSet();

    if (!existingColumns.contains('factory_tier')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          factory_tier INTEGER NOT NULL DEFAULT 1
        ''');
        if (kDebugMode) {
          print('Added column: factory_tier');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Migration warning (factory_tier): $e');
        }
      }
    }
  }

  /// Migration to version 8 (v1.5.0 Phase 2: B2B Corporate Contracts & Logistics Fleet)
  Future<void> _migrateToVersion8(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 8 (B2B corporate contracts & fleet system)');
    }

    final tableInfo = await db.rawQuery('PRAGMA table_info(game_state)');
    final existingColumns = tableInfo.map((row) => row['name'] as String).toSet();

    if (!existingColumns.contains('fleet_tier')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          fleet_tier INTEGER NOT NULL DEFAULT 1
        ''');
        if (kDebugMode) {
          print('Added column: fleet_tier');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Migration warning (fleet_tier): $e');
        }
      }
    }

    // Corporate contracts table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS corporate_contracts (
        id TEXT PRIMARY KEY,
        client_id TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        target_product_id TEXT NOT NULL,
        required_quantity INTEGER NOT NULL,
        delivered_quantity INTEGER NOT NULL DEFAULT 0,
        cash_reward REAL NOT NULL,
        rep_reward INTEGER NOT NULL,
        expires_at INTEGER NOT NULL,
        status TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    // Corporate client reputation table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS client_reputation (
        client_id TEXT PRIMARY KEY,
        reputation INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  /// Migration to version 9 (Phase 4: R&D Lab & Technology Tree)
  Future<void> _migrateToVersion9(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 9 (R&D Lab & Technology Tree)');
    }

    final tableInfo = await db.rawQuery('PRAGMA table_info(game_state)');
    final existingColumns = tableInfo.map((row) => row['name'] as String).toSet();

    if (!existingColumns.contains('research_points')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          research_points INTEGER NOT NULL DEFAULT 0
        ''');
        if (kDebugMode) {
          print('Added column: research_points');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Migration warning (research_points): $e');
        }
      }
    }

    if (!existingColumns.contains('overclock_active')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          overclock_active INTEGER NOT NULL DEFAULT 0
        ''');
        if (kDebugMode) {
          print('Added column: overclock_active');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Migration warning (overclock_active): $e');
        }
      }
    }

    if (!existingColumns.contains('maintenance_wear')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          maintenance_wear REAL NOT NULL DEFAULT 1.0
        ''');
        if (kDebugMode) {
          print('Added column: maintenance_wear');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Migration warning (maintenance_wear): $e');
        }
      }
    }

    // Researched technologies table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS researched_technologies (
        tech_id TEXT PRIMARY KEY,
        level INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  /// Migration to version 10 (Phase 5: Prestige / IPO System)
  Future<void> _migrateToVersion10(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 10 (Prestige / IPO System)');
    }

    final tableInfo = await db.rawQuery('PRAGMA table_info(game_state)');
    final existingColumns = tableInfo.map((row) => row['name'] as String).toSet();

    final columnsToAdd = {
      'prestige_count': 'INTEGER NOT NULL DEFAULT 0',
      'golden_shares': 'INTEGER NOT NULL DEFAULT 0',
      'lifetime_golden_shares': 'INTEGER NOT NULL DEFAULT 0',
      'lifetime_revenue': 'REAL NOT NULL DEFAULT 0.0',
      'lifetime_units_shipped': 'INTEGER NOT NULL DEFAULT 0',
    };

    for (final entry in columnsToAdd.entries) {
      if (!existingColumns.contains(entry.key)) {
        try {
          await db.execute('''
            ALTER TABLE game_state ADD COLUMN 
            ${entry.key} ${entry.value}
          ''');
          if (kDebugMode) {
            print('Added column: ${entry.key}');
          }
        } catch (e) {
          if (kDebugMode) {
            print('Migration warning (${entry.key}): $e');
          }
        }
      }
    }

    // Prestige Perks table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS prestige_perks (
        perk_id TEXT PRIMARY KEY,
        unlocked_at INTEGER NOT NULL
      )
    ''');
  }

  /// Migration to version 11 (Phase 9A: B2B Contract Overhaul)
  Future<void> _migrateToVersion11(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 11 (B2B Contract Overhaul)');
    }

    // Add contract_type column to corporate_contracts
    try {
      await db.execute(
        'ALTER TABLE corporate_contracts ADD COLUMN contract_type TEXT NOT NULL DEFAULT "retail"',
      );
      if (kDebugMode) print('Added column: contract_type');
    } catch (e) {
      if (kDebugMode) print('Migration warning (contract_type): $e');
    }

    // Add required_products column (JSON-encoded Map<String, int>)
    try {
      await db.execute(
        'ALTER TABLE corporate_contracts ADD COLUMN required_products TEXT',
      );
      if (kDebugMode) print('Added column: required_products');
    } catch (e) {
      if (kDebugMode) print('Migration warning (required_products): $e');
    }

    // Add shipping_order_id column
    try {
      await db.execute(
        'ALTER TABLE corporate_contracts ADD COLUMN shipping_order_id TEXT',
      );
      if (kDebugMode) print('Added column: shipping_order_id');
    } catch (e) {
      if (kDebugMode) print('Migration warning (shipping_order_id): $e');
    }

    // Migrate existing contract data: convert target_product_id/required_quantity to required_products JSON
    try {
      final contracts = await db.query('corporate_contracts');
      for (final row in contracts) {
        if (row['required_products'] == null) {
          final productId = row['target_product_id'] as String;
          final quantity = row['required_quantity'] as int;
          final productsJson = jsonEncode({productId: quantity});
          await db.update(
            'corporate_contracts',
            {'required_products': productsJson},
            where: 'id = ?',
            whereArgs: [row['id']],
          );
        }
      }
      if (kDebugMode) print('Migrated existing contracts to required_products format');
    } catch (e) {
      if (kDebugMode) print('Migration warning (contract data migration): $e');
    }

    // Add auto-ship toggle columns to game_state
    final tableInfo = await db.rawQuery('PRAGMA table_info(game_state)');
    final existingColumns = tableInfo.map((row) => row['name'] as String).toSet();

    if (!existingColumns.contains('auto_ship_retail')) {
      try {
        await db.execute(
          'ALTER TABLE game_state ADD COLUMN auto_ship_retail INTEGER NOT NULL DEFAULT 0',
        );
        if (kDebugMode) print('Added column: auto_ship_retail');
      } catch (e) {
        if (kDebugMode) print('Migration warning (auto_ship_retail): $e');
      }
    }

    if (!existingColumns.contains('auto_ship_manufacturing')) {
      try {
        await db.execute(
          'ALTER TABLE game_state ADD COLUMN auto_ship_manufacturing INTEGER NOT NULL DEFAULT 0',
        );
        if (kDebugMode) print('Added column: auto_ship_manufacturing');
      } catch (e) {
        if (kDebugMode) print('Migration warning (auto_ship_manufacturing): $e');
      }
    }

    // Add contract_id column to active_shipping_orders
    try {
      await db.execute(
        'ALTER TABLE active_shipping_orders ADD COLUMN contract_id TEXT',
      );
      if (kDebugMode) print('Added column: contract_id to active_shipping_orders');
    } catch (e) {
      if (kDebugMode) print('Migration warning (shipping contract_id): $e');
    }

    if (kDebugMode) {
      print('Migration to version 11 completed');
    }
  }

  /// Migration to version 12 (Phase 9B: Auto-Sell Dispatchers)
  Future<void> _migrateToVersion12(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 12 (Auto-Sell Dispatchers)');
    }

    final tableInfo = await db.rawQuery('PRAGMA table_info(game_state)');
    final existingColumns =
        tableInfo.map((row) => row['name'] as String).toSet();

    if (!existingColumns.contains('auto_sell_machines_owned')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_sell_machines_owned INTEGER NOT NULL DEFAULT 0
        ''');
        if (kDebugMode) print('Added column: auto_sell_machines_owned');
      } catch (e) {
        if (kDebugMode) print('Migration warning (auto_sell_machines_owned): $e');
      }
    }

    if (!existingColumns.contains('auto_sell_enabled')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_sell_enabled INTEGER NOT NULL DEFAULT 0
        ''');
        if (kDebugMode) print('Added column: auto_sell_enabled');
      } catch (e) {
        if (kDebugMode) print('Migration warning (auto_sell_enabled): $e');
      }
    }

    if (!existingColumns.contains('auto_sell_throughput_level')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_sell_throughput_level INTEGER NOT NULL DEFAULT 1
        ''');
        if (kDebugMode) print('Added column: auto_sell_throughput_level');
      } catch (e) {
        if (kDebugMode) print('Migration warning (auto_sell_throughput_level): $e');
      }
    }

    if (kDebugMode) {
      print('Migration to version 12 completed');
    }
  }

  /// Migration to version 13 (Phase 12: Complete automation persistence)
  Future<void> _migrateToVersion13(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 13 (Automation Persistence Completeness)');
    }

    final tableInfo = await db.rawQuery('PRAGMA table_info(game_state)');
    final existingColumns = tableInfo.map((row) => row['name'] as String).toSet();

    if (!existingColumns.contains('auto_buy_intake_level')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_buy_intake_level INTEGER NOT NULL DEFAULT 1
        ''');
        if (kDebugMode) print('Added column: auto_buy_intake_level');
      } catch (e) {
        if (kDebugMode) print('Migration warning (auto_buy_intake_level): $e');
      }
    }

    if (!existingColumns.contains('auto_ship_retail')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_ship_retail INTEGER NOT NULL DEFAULT 0
        ''');
        if (kDebugMode) print('Added column: auto_ship_retail');
      } catch (e) {
        if (kDebugMode) print('Migration warning (auto_ship_retail): $e');
      }
    }

    if (!existingColumns.contains('auto_ship_manufacturing')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_ship_manufacturing INTEGER NOT NULL DEFAULT 0
        ''');
        if (kDebugMode) print('Added column: auto_ship_manufacturing');
      } catch (e) {
        if (kDebugMode) print('Migration warning (auto_ship_manufacturing): $e');
      }
    }

    try {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_build_throughput (
          tier TEXT PRIMARY KEY,
          level INTEGER NOT NULL DEFAULT 1
        )
      ''');
      if (kDebugMode) print('Created auto_build_throughput table');
    } catch (e) {
      if (kDebugMode) print('Migration warning (auto_build_throughput): $e');
    }

    if (kDebugMode) {
      print('Migration to version 13 completed');
    }
  }

  /// Migration to version 14 (Phase A: Persistent Redeem Codes)
  Future<void> _migrateToVersion14(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 14 (Redeem Codes System)');
    }
    try {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS redeemed_codes (
          code TEXT PRIMARY KEY,
          redeemed_at INTEGER NOT NULL
        )
      ''');
      if (kDebugMode) print('Created redeemed_codes table');
    } catch (e) {
      if (kDebugMode) print('Migration warning (redeemed_codes): $e');
    }

    if (kDebugMode) {
      print('Migration to version 14 completed');
    }
  }

  /// Migration to version 15 (Phase 12: Sales Hub Selling Automation Setup)
  Future<void> _migrateToVersion15(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 15 (Selling Automation Setup)');
    }
    try {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_sell_whitelist (
          product_id TEXT PRIMARY KEY
        )
      ''');
      if (kDebugMode) print('Created auto_sell_whitelist table');
    } catch (e) {
      if (kDebugMode) print('Migration warning (auto_sell_whitelist): $e');
    }

    final tableInfo = await db.rawQuery('PRAGMA table_info(game_state)');
    final existingColumns =
        tableInfo.map((row) => row['name'] as String).toSet();

    if (!existingColumns.contains('auto_sell_batch_dispatch')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_sell_batch_dispatch INTEGER NOT NULL DEFAULT 1
        ''');
        if (kDebugMode) print('Added column: auto_sell_batch_dispatch');
      } catch (e) {
        if (kDebugMode) print('Migration warning (auto_sell_batch_dispatch): $e');
      }
    }

    if (!existingColumns.contains('auto_sell_fulfill_contracts')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_sell_fulfill_contracts INTEGER NOT NULL DEFAULT 1
        ''');
        if (kDebugMode) print('Added column: auto_sell_fulfill_contracts');
      } catch (e) {
        if (kDebugMode) print('Migration warning (auto_sell_fulfill_contracts): $e');
      }
    }

    if (kDebugMode) {
      print('Migration to version 15 completed');
    }
  }

  /// Migration to version 16 (Phase 14: Sales Hub Auto-Sell Reserve & Activity Log)
  Future<void> _migrateToVersion16(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 16 (Auto-Sell Reserve & Activity Log)');
    }

    final tableInfo = await db.rawQuery('PRAGMA table_info(game_state)');
    final existingColumns =
        tableInfo.map((row) => row['name'] as String).toSet();

    if (!existingColumns.contains('auto_sell_min_reserve')) {
      try {
        await db.execute('''
          ALTER TABLE game_state ADD COLUMN 
          auto_sell_min_reserve INTEGER NOT NULL DEFAULT 0
        ''');
        if (kDebugMode) print('Added column: auto_sell_min_reserve');
      } catch (e) {
        if (kDebugMode) print('Migration warning (auto_sell_min_reserve): $e');
      }
    }

    try {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_sell_log (
          id TEXT PRIMARY KEY,
          timestamp INTEGER NOT NULL,
          action_type TEXT NOT NULL,
          title TEXT NOT NULL,
          items TEXT NOT NULL,
          total_revenue REAL NOT NULL,
          client_or_batch_name TEXT
        )
      ''');
      if (kDebugMode) print('Created auto_sell_log table');
    } catch (e) {
      if (kDebugMode) print('Migration warning (auto_sell_log): $e');
    }

    try {
      await db.execute('ALTER TABLE corporate_contracts ADD COLUMN completed_at INTEGER');
      if (kDebugMode) print('Added column: completed_at to corporate_contracts');
    } catch (e) {
      if (kDebugMode) print('Migration warning (corporate_contracts completed_at): $e');
    }

    if (kDebugMode) {
      print('Migration to version 16 completed');
    }
  }

  /// Migration to version 17 (Auto-Build Queue Priority & Product Pinning)
  Future<void> _migrateToVersion17(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 17 (Auto-Build Queue Priority)');
    }
    try {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_build_priority (
          tier TEXT NOT NULL,
          product_id TEXT NOT NULL,
          priority_order INTEGER NOT NULL,
          PRIMARY KEY (tier, product_id)
        )
      ''');
      if (kDebugMode) print('Created auto_build_priority table');
    } catch (e) {
      if (kDebugMode) print('Migration warning (auto_build_priority): $e');
    }

    if (kDebugMode) {
      print('Migration to version 17 completed');
    }
  }

  /// Migration to version 18 (Persistent Lifetime Cumulative Shipped Counts)
  Future<void> _migrateToVersion18(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 18 (Lifetime Shipped Products)');
    }
    try {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS lifetime_shipped_products (
          product_id TEXT PRIMARY KEY,
          quantity INTEGER NOT NULL
        )
      ''');
      if (kDebugMode) print('Created lifetime_shipped_products table');

      // Populate from shipping_history_items if table exists and has rows
      await db.execute('''
        INSERT OR REPLACE INTO lifetime_shipped_products (product_id, quantity)
        SELECT product_id, SUM(quantity)
        FROM shipping_history_items
        GROUP BY product_id
      ''');
      if (kDebugMode) {
        print('Populated lifetime_shipped_products from shipping_history_items');
      }
    } catch (e) {
      if (kDebugMode) print('Migration warning (lifetime_shipped_products): $e');
    }

    if (kDebugMode) {
      print('Migration to version 18 completed');
    }
  }

  /// Migration to version 19 (Non-destructive Progression Overhaul)
  Future<void> _migrateToVersion19(Database db) async {
    if (kDebugMode) {
      print('Starting migration to version 19 (Milestones, Upgrade Tree, Industry Mastery)');
    }
    try {
      final tableInfo = await db.rawQuery('PRAGMA table_info(game_state)');
      final existingColumns = tableInfo.map((c) => c['name'] as String).toSet();

      final newColumns = <String, String>{
        'milestone_points': 'INTEGER NOT NULL DEFAULT 0',
        'total_milestone_points_earned': 'INTEGER NOT NULL DEFAULT 0',
        'highest_phase_completed': 'INTEGER NOT NULL DEFAULT 0',
      };

      for (final entry in newColumns.entries) {
        if (!existingColumns.contains(entry.key)) {
          await db.execute(
            'ALTER TABLE game_state ADD COLUMN ${entry.key} ${entry.value}',
          );
        }
      }

      await db.execute('''
        CREATE TABLE IF NOT EXISTS completed_milestones (
          milestone_id TEXT PRIMARY KEY
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS upgrade_levels (
          upgrade_id TEXT PRIMARY KEY,
          level INTEGER NOT NULL DEFAULT 0
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS industry_mastery (
          branch TEXT PRIMARY KEY,
          xp INTEGER NOT NULL DEFAULT 0,
          claimed_mp_level INTEGER NOT NULL DEFAULT 0
        )
      ''');
    } catch (e) {
      if (kDebugMode) print('Migration warning (v19): $e');
    }

    if (kDebugMode) {
      print('Migration to version 19 completed');
    }
  }

  /// Create backup of existing database before major operations
  Future<void> _createDatabaseBackup([Database? db]) async {
    try {
      final activeDb = db ?? _database;
      if (activeDb != null && activeDb.isOpen) {
        try {
          await activeDb.rawQuery('PRAGMA wal_checkpoint(FULL)');
        } catch (e) {
          if (kDebugMode) {
            print('WAL checkpoint warning during backup: $e');
          }
        }
      }

      final dbPath = await getDatabasesPath();
      final sourcePath = '$dbPath/$_databaseName';
      final backupPath = '$dbPath/$_backupDatabaseName';

      // Copy current database to backup
      final sourceFile = File(sourcePath);
      if (await sourceFile.exists()) {
        await sourceFile.copy(backupPath);
        if (kDebugMode) {
          print('Database backup created successfully');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Database backup failed: $e');
      }
    }
  }

  /// Recover database from backup or recreate
  Future<Database> _recoverDatabase() async {
    try {
      final dbPath = await getDatabasesPath();
      final backupPath = '$dbPath/$_backupDatabaseName';
      final mainPath = '$dbPath/$_databaseName';

      // Try to restore from backup
      final backupFile = File(backupPath);
      if (await backupFile.exists()) {
        await backupFile.copy(mainPath);
        if (kDebugMode) {
          print('Database restored from backup');
        }
        return await openDatabase(mainPath, version: _databaseVersion);
      }

      // If no backup, create fresh database
      if (kDebugMode) {
        print('Creating fresh database after recovery attempt');
      }
      return await openDatabase(
        mainPath,
        version: _databaseVersion,
        onCreate: _createTables,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Database recovery failed: $e');
      }
      rethrow;
    }
  }

  /// Verify database integrity on open and self-heal missing schema elements
  Future<void> _verifyDatabaseIntegrity(Database db) async {
    try {
      // Quick integrity check
      final result = await db.rawQuery('PRAGMA integrity_check');
      if (result.isNotEmpty && result.first.values.first != 'ok') {
        if (kDebugMode) {
          print('Database integrity check failed');
        }
      }

      // Configure WAL mode and NORMAL synchronous for crash safety and rapid transactions
      try {
        await db.execute('PRAGMA journal_mode = WAL;');
        await db.execute('PRAGMA synchronous = NORMAL;');
      } catch (e) {
        if (kDebugMode) {
          print('Notice setting WAL journal mode: $e');
        }
      }

      // Verify essential tables exist
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table'",
      );
      const requiredTables = [
        'game_state',
        'materials',
        'products',
        'active_productions',
        'active_shipping_orders',
        'shipping_order_items',
        'shipping_history',
        'shipping_history_items',
        'build_quantity_preferences', // V1.4.10
        'buy_quantity_preferences', // V1.4.11
        'sell_quantity_preferences', // V1.4.11
      ];

      final existingTables = tables.map((t) => t['name'] as String).toSet();
      for (final table in requiredTables) {
        if (!existingTables.contains(table)) {
          throw Exception('Missing required table: $table');
        }
      }

      // Ensure optional / tiered feature tables exist safely
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_build_machines (
          tier TEXT PRIMARY KEY,
          machine_count INTEGER NOT NULL DEFAULT 0
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_build_enabled (
          tier TEXT PRIMARY KEY,
          enabled INTEGER NOT NULL DEFAULT 0
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_build_last_tick (
          tier TEXT PRIMARY KEY,
          last_tick INTEGER
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_build_capacity (
          tier TEXT PRIMARY KEY,
          capacity INTEGER NOT NULL DEFAULT 10
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_build_throughput (
          tier TEXT PRIMARY KEY,
          level INTEGER NOT NULL DEFAULT 1
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_build_priority (
          tier TEXT NOT NULL,
          product_id TEXT NOT NULL,
          priority_order INTEGER NOT NULL,
          PRIMARY KEY (tier, product_id)
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS corporate_contracts (
          id TEXT PRIMARY KEY,
          client_id TEXT NOT NULL,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          contract_type TEXT NOT NULL DEFAULT 'retail',
          target_product_id TEXT,
          required_quantity INTEGER,
          delivered_quantity INTEGER DEFAULT 0,
          required_products TEXT,
          cash_reward REAL NOT NULL,
          rep_reward INTEGER NOT NULL,
          expires_at INTEGER NOT NULL,
          status TEXT NOT NULL,
          created_at INTEGER NOT NULL,
          shipping_order_id TEXT,
          completed_at INTEGER
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS client_reputation (
          client_id TEXT PRIMARY KEY,
          reputation INTEGER NOT NULL DEFAULT 0
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS researched_technologies (
          tech_id TEXT PRIMARY KEY,
          level INTEGER NOT NULL DEFAULT 0
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS prestige_perks (
          perk_id TEXT PRIMARY KEY,
          unlocked_at INTEGER NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS redeemed_codes (
          code TEXT PRIMARY KEY,
          redeemed_at INTEGER NOT NULL
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_sell_whitelist (
          product_id TEXT PRIMARY KEY
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS auto_sell_log (
          id TEXT PRIMARY KEY,
          timestamp INTEGER NOT NULL,
          action_type TEXT NOT NULL,
          title TEXT NOT NULL,
          items TEXT NOT NULL,
          total_revenue REAL NOT NULL,
          client_or_batch_name TEXT
        )
      ''');
      await db.execute('''
        CREATE TABLE IF NOT EXISTS lifetime_shipped_products (
          product_id TEXT PRIMARY KEY,
          quantity INTEGER NOT NULL
        )
      ''');

      // Verify and self-heal corporate_contracts columns (specifically completed_at)
      final contractCols = (await db.rawQuery('PRAGMA table_info(corporate_contracts)'))
          .map((row) => row['name'] as String)
          .toSet();
      if (!contractCols.contains('completed_at')) {
        try {
          await db.execute('ALTER TABLE corporate_contracts ADD COLUMN completed_at INTEGER');
          if (kDebugMode) print('Auto-migrated: added completed_at to corporate_contracts');
        } catch (e) {
          if (kDebugMode) print('Notice adding completed_at: $e');
        }
      }
      if (!contractCols.contains('contract_type')) {
        try {
          await db.execute('ALTER TABLE corporate_contracts ADD COLUMN contract_type TEXT NOT NULL DEFAULT "retail"');
        } catch (_) {}
      }
      if (!contractCols.contains('required_products')) {
        try {
          await db.execute('ALTER TABLE corporate_contracts ADD COLUMN required_products TEXT');
        } catch (_) {}
      }
      if (!contractCols.contains('shipping_order_id')) {
        try {
          await db.execute('ALTER TABLE corporate_contracts ADD COLUMN shipping_order_id TEXT');
        } catch (_) {}
      }

      // Verify and self-heal active_productions columns
      final prodCols = (await db.rawQuery('PRAGMA table_info(active_productions)'))
          .map((row) => row['name'] as String)
          .toSet();
      if (!prodCols.contains('is_queued')) {
        try {
          await db.execute('ALTER TABLE active_productions ADD COLUMN is_queued INTEGER DEFAULT 0');
        } catch (_) {}
      }

      // Verify and self-heal active_shipping_orders columns
      final shipCols = (await db.rawQuery('PRAGMA table_info(active_shipping_orders)'))
          .map((row) => row['name'] as String)
          .toSet();
      if (!shipCols.contains('contract_id')) {
        try {
          await db.execute('ALTER TABLE active_shipping_orders ADD COLUMN contract_id TEXT');
        } catch (_) {}
      }

      // Verify game_state has all required columns across versions
      final tableInfo = await db.rawQuery('PRAGMA table_info(game_state)');
      final existingColumns = tableInfo.map((row) => row['name'] as String).toSet();

      final requiredGameStateColumns = {
        'auto_buy_machines_owned': 'INTEGER DEFAULT 0',
        'auto_buy_enabled': 'INTEGER DEFAULT 0',
        'auto_buy_last_tick': 'INTEGER',
        'auto_buy_resource_capacity': 'INTEGER DEFAULT 10',
        'auto_buy_intake_level': 'INTEGER NOT NULL DEFAULT 1',
        'auto_ship_retail': 'INTEGER NOT NULL DEFAULT 0',
        'auto_ship_manufacturing': 'INTEGER NOT NULL DEFAULT 0',
        'auto_sell_machines_owned': 'INTEGER NOT NULL DEFAULT 0',
        'auto_sell_enabled': 'INTEGER NOT NULL DEFAULT 0',
        'auto_sell_throughput_level': 'INTEGER NOT NULL DEFAULT 1',
        'auto_sell_batch_dispatch': 'INTEGER NOT NULL DEFAULT 1',
        'auto_sell_fulfill_contracts': 'INTEGER NOT NULL DEFAULT 1',
        'auto_sell_min_reserve': 'INTEGER NOT NULL DEFAULT 0',
        'factory_tier': 'INTEGER NOT NULL DEFAULT 1',
        'fleet_tier': 'INTEGER NOT NULL DEFAULT 1',
        'milestone_points': 'INTEGER NOT NULL DEFAULT 0',
        'total_milestone_points_earned': 'INTEGER NOT NULL DEFAULT 0',
        'highest_phase_completed': 'INTEGER NOT NULL DEFAULT 0',
        'research_points': 'INTEGER NOT NULL DEFAULT 0',
        'overclock_active': 'INTEGER NOT NULL DEFAULT 0',
        'maintenance_wear': 'REAL NOT NULL DEFAULT 1.0',
        'prestige_count': 'INTEGER NOT NULL DEFAULT 0',
        'golden_shares': 'INTEGER NOT NULL DEFAULT 0',
        'lifetime_golden_shares': 'INTEGER NOT NULL DEFAULT 0',
        'lifetime_revenue': 'REAL NOT NULL DEFAULT 0.0',
        'lifetime_units_shipped': 'INTEGER NOT NULL DEFAULT 0',
      };

      for (final entry in requiredGameStateColumns.entries) {
        if (!existingColumns.contains(entry.key)) {
          try {
            await db.execute('ALTER TABLE game_state ADD COLUMN ${entry.key} ${entry.value}');
            if (kDebugMode) {
              print('Auto-migrated: added column ${entry.key} to game_state');
            }
          } catch (e) {
            if (kDebugMode) {
              print('Warning adding column ${entry.key}: $e');
            }
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Database verification failed: $e');
      }
      rethrow;
    }
  }

  /// Create all necessary tables for game state persistence
  Future<void> _createTables(Database db, int version) async {
    // Game state table - stores core game data with integrity tracking
    await db.execute('''
      CREATE TABLE game_state (
        id INTEGER PRIMARY KEY,
        money REAL NOT NULL,
        last_saved INTEGER NOT NULL,
        data_checksum TEXT DEFAULT NULL,
        last_backup INTEGER DEFAULT 0,
        auto_buy_machines_owned INTEGER DEFAULT 0,
        auto_buy_enabled INTEGER DEFAULT 0,
        auto_buy_last_tick INTEGER,
        auto_buy_resource_capacity INTEGER DEFAULT 10,
        auto_buy_intake_level INTEGER NOT NULL DEFAULT 1,
        auto_ship_retail INTEGER NOT NULL DEFAULT 0,
        auto_ship_manufacturing INTEGER NOT NULL DEFAULT 0,
        auto_sell_machines_owned INTEGER NOT NULL DEFAULT 0,
        auto_sell_enabled INTEGER NOT NULL DEFAULT 0,
        auto_sell_throughput_level INTEGER NOT NULL DEFAULT 1,
        auto_sell_batch_dispatch INTEGER NOT NULL DEFAULT 1,
        auto_sell_fulfill_contracts INTEGER NOT NULL DEFAULT 1,
        auto_sell_min_reserve INTEGER NOT NULL DEFAULT 0,
        factory_tier INTEGER NOT NULL DEFAULT 1,
        fleet_tier INTEGER NOT NULL DEFAULT 1,
        milestone_points INTEGER NOT NULL DEFAULT 0,
        total_milestone_points_earned INTEGER NOT NULL DEFAULT 0,
        highest_phase_completed INTEGER NOT NULL DEFAULT 0,
        research_points INTEGER NOT NULL DEFAULT 0,
        overclock_active INTEGER NOT NULL DEFAULT 0,
        maintenance_wear REAL NOT NULL DEFAULT 1.0,
        prestige_count INTEGER NOT NULL DEFAULT 0,
        golden_shares INTEGER NOT NULL DEFAULT 0,
        lifetime_golden_shares INTEGER NOT NULL DEFAULT 0,
        lifetime_revenue REAL NOT NULL DEFAULT 0.0,
        lifetime_units_shipped INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Materials inventory table
    await db.execute('''
      CREATE TABLE materials (
        material_id TEXT PRIMARY KEY,
        quantity INTEGER NOT NULL
      )
    ''');

    // Products inventory table
    await db.execute('''
      CREATE TABLE products (
        product_id TEXT PRIMARY KEY,
        quantity INTEGER NOT NULL
      )
    ''');

    // Active production tasks table
    await db.execute('''
      CREATE TABLE active_productions (
        id TEXT PRIMARY KEY,
        product_id TEXT NOT NULL,
        start_time INTEGER NOT NULL,
        duration_seconds REAL NOT NULL,
        quantity INTEGER NOT NULL,
        is_queued INTEGER DEFAULT 0
      )
    ''');

    // Active shipping orders table
    await db.execute('''
      CREATE TABLE active_shipping_orders (
        id TEXT PRIMARY KEY,
        start_time INTEGER NOT NULL,
        total_shipping_time REAL NOT NULL,
        total_revenue REAL NOT NULL,
        contract_id TEXT
      )
    ''');

    // Shipping order items table (for multi-item orders)
    await db.execute('''
      CREATE TABLE shipping_order_items (
        order_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (order_id) REFERENCES active_shipping_orders (id)
      )
    ''');

    // Shipping history table
    await db.execute('''
      CREATE TABLE shipping_history (
        id TEXT PRIMARY KEY,
        completed_time INTEGER NOT NULL,
        total_revenue REAL NOT NULL
      )
    ''');

    // Shipping history items table
    await db.execute('''
      CREATE TABLE shipping_history_items (
        history_id TEXT NOT NULL,
        product_id TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        FOREIGN KEY (history_id) REFERENCES shipping_history (id)
      )
    ''');

    // Build quantity preferences table (V1.4.10)
    await db.execute('''
      CREATE TABLE build_quantity_preferences (
        product_id TEXT PRIMARY KEY,
        quantity INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Buy quantity preferences table (V1.4.11)
    await db.execute('''
      CREATE TABLE buy_quantity_preferences (
        material_id TEXT PRIMARY KEY,
        quantity INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Sell quantity preferences table (V1.4.11)
    await db.execute('''
      CREATE TABLE sell_quantity_preferences (
        product_id TEXT PRIMARY KEY,
        quantity INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Unlocked products table (V1.4.18)
    await db.execute('''
      CREATE TABLE unlocked_products (
        product_id TEXT PRIMARY KEY,
        unlocked_time INTEGER NOT NULL
      )
    ''');

    // Auto-build machines table (V1.5.0 Phase 2)
    await db.execute('''
      CREATE TABLE auto_build_machines (
        tier TEXT PRIMARY KEY,
        machine_count INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Auto-build enabled table (V1.5.0 Phase 2)
    await db.execute('''
      CREATE TABLE auto_build_enabled (
        tier TEXT PRIMARY KEY,
        enabled INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Auto-build last tick table (V1.5.0 Phase 2)
    await db.execute('''
      CREATE TABLE auto_build_last_tick (
        tier TEXT PRIMARY KEY,
        last_tick INTEGER
      )
    ''');

    // Auto-build capacity table (V1.5.0 Phase 2)
    await db.execute('''
      CREATE TABLE auto_build_capacity (
        tier TEXT PRIMARY KEY,
        capacity INTEGER NOT NULL DEFAULT 10
      )
    ''');

    // Auto-build throughput table (Phase 8/12)
    await db.execute('''
      CREATE TABLE auto_build_throughput (
        tier TEXT PRIMARY KEY,
        level INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Auto-build priority table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS auto_build_priority (
        tier TEXT NOT NULL,
        product_id TEXT NOT NULL,
        priority_order INTEGER NOT NULL,
        PRIMARY KEY (tier, product_id)
      )
    ''');

    // Corporate contracts table (Phase 2)
    await db.execute('''
      CREATE TABLE corporate_contracts (
        id TEXT PRIMARY KEY,
        client_id TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        contract_type TEXT NOT NULL DEFAULT 'retail',
        target_product_id TEXT,
        required_quantity INTEGER,
        delivered_quantity INTEGER DEFAULT 0,
        required_products TEXT,
        cash_reward REAL NOT NULL,
        rep_reward INTEGER NOT NULL,
        expires_at INTEGER NOT NULL,
        status TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        shipping_order_id TEXT,
        completed_at INTEGER
      )
    ''');

    // Corporate client reputation table (Phase 2)
    await db.execute('''
      CREATE TABLE client_reputation (
        client_id TEXT PRIMARY KEY,
        reputation INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Researched technologies table (Legacy - kept for v18 migration compatibility)
    await db.execute('''
      CREATE TABLE researched_technologies (
        tech_id TEXT PRIMARY KEY,
        level INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Progression Overhaul tables (v19)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS completed_milestones (
        milestone_id TEXT PRIMARY KEY
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS upgrade_levels (
        upgrade_id TEXT PRIMARY KEY,
        level INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS industry_mastery (
        branch TEXT PRIMARY KEY,
        xp INTEGER NOT NULL DEFAULT 0,
        claimed_mp_level INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Prestige perks table (Phase 5)
    await db.execute('''
      CREATE TABLE prestige_perks (
        perk_id TEXT PRIMARY KEY,
        unlocked_at INTEGER NOT NULL
      )
    ''');

    // Redeemed codes table (Phase A: Redeem Codes System)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS redeemed_codes (
        code TEXT PRIMARY KEY,
        redeemed_at INTEGER NOT NULL
      )
    ''');

    // Auto-sell whitelist table (Phase 12: Sales Hub Selling Automation)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS auto_sell_whitelist (
        product_id TEXT PRIMARY KEY
      )
    ''');

    // Auto-sell activity log table (Phase 14: Sales Hub Auto-Sell Reserve & Activity Log)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS auto_sell_log (
        id TEXT PRIMARY KEY,
        timestamp INTEGER NOT NULL,
        action_type TEXT NOT NULL,
        title TEXT NOT NULL,
        items TEXT NOT NULL,
        total_revenue REAL NOT NULL,
        client_or_batch_name TEXT
      )
    ''');

    // Lifetime shipped products table (Version 18)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS lifetime_shipped_products (
        product_id TEXT PRIMARY KEY,
        quantity INTEGER NOT NULL
      )
    ''');

    // Insert initial game state record
    await db.insert('game_state', {
      'id': 1,
      'money': 100.0, // Starting money
      'last_saved': DateTime.now().millisecondsSinceEpoch,
      'factory_tier': 1,
      'fleet_tier': 1,
      'auto_sell_machines_owned': 0,
      'auto_sell_enabled': 0,
      'auto_sell_throughput_level': 1,
      'auto_sell_batch_dispatch': 1,
      'auto_sell_fulfill_contracts': 1,
      'auto_sell_min_reserve': 0,
      'research_points': 0,
      'overclock_active': 0,
      'maintenance_wear': 1.0,
      'prestige_count': 0,
      'golden_shares': 0,
      'lifetime_golden_shares': 0,
      'lifetime_revenue': 0.0,
      'lifetime_units_shipped': 0,
    });
  }

  /// Save complete game state to database (or SharedPreferences on Web)
  Future<void> saveGameState(GameState state) async {
    if (kIsWeb) {
      await _saveWebState(state);
      return;
    }
    final db = await database;

    await db.transaction((txn) async {
      await _saveCoreGameState(txn, state);
      await _saveMaterials(txn, state);
      await _saveProducts(txn, state);
      await _saveActiveProductions(txn, state);
      await _saveQuantityPreferences(txn, state);
      await _saveUnlockedProducts(txn, state);
      await _saveAutoBuildData(txn, state);
      await _saveShippingData(txn, state);
      await _saveContracts(txn, state);
      await _saveReputation(txn, state);
      await _saveCompletedMilestones(txn, state);
      await _saveUpgradeLevels(txn, state);
      await _saveIndustryMastery(txn, state);
      await _savePrestigePerks(txn, state);
      await _saveRedeemedCodes(txn, state);
      await _saveAutoSellWhitelist(txn, state);
      await _saveAutoSellLog(txn, state);
      await _saveLifetimeShippedProducts(txn, state);
    });
  }

  /// Build complete game_state column map to ensure all state fields are consistently persisted
  Map<String, dynamic> _buildGameStateMap(GameState state) {
    return {
      'money': state.money,
      'last_saved': DateTime.now().millisecondsSinceEpoch,
      'auto_buy_machines_owned': state.autoBuyMachinesOwned,
      'auto_buy_enabled': state.autoBuyEnabled ? 1 : 0,
      'auto_buy_last_tick': state.lastAutoBuyTick?.millisecondsSinceEpoch,
      'auto_buy_resource_capacity': state.autoBuyResourceCapacity,
      'auto_buy_intake_level': state.autoBuyIntakeLevel,
      'auto_ship_retail': state.autoShipRetail ? 1 : 0,
      'auto_ship_manufacturing': state.autoShipManufacturing ? 1 : 0,
      'auto_sell_machines_owned': state.autoSellMachinesOwned,
      'auto_sell_enabled': state.autoSellEnabled ? 1 : 0,
      'auto_sell_throughput_level': state.autoSellThroughputLevel,
      'auto_sell_batch_dispatch': state.autoSellBatchDispatch ? 1 : 0,
      'auto_sell_fulfill_contracts': state.autoSellFulfillContracts ? 1 : 0,
      'auto_sell_min_reserve': state.autoSellMinReserve,
      'factory_tier': state.factoryTier,
      'fleet_tier': state.fleetTier,
      'milestone_points': state.milestonePoints,
      'total_milestone_points_earned': state.totalMilestonePointsEarned,
      'highest_phase_completed': state.highestPhaseCompleted,
      'prestige_count': state.prestigeCount,
      'golden_shares': state.goldenShares,
      'lifetime_golden_shares': state.lifetimeGoldenShares,
      'lifetime_revenue': state.lifetimeRevenue,
      'lifetime_units_shipped': state.lifetimeUnitsShipped,
    };
  }

  /// Save core game state (money, last saved time, auto-buy state, fleet tier, research, prestige)
  Future<void> _saveCoreGameState(DatabaseExecutor txn, GameState state) async {
    await txn.update(
      'game_state',
      _buildGameStateMap(state),
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  /// Save materials inventory
  Future<void> _saveMaterials(DatabaseExecutor txn, GameState state) async {
    await txn.delete('materials');
    for (final entry in state.materials.entries) {
      if (entry.value > 0) {
        await txn.insert('materials', {
          'material_id': entry.key,
          'quantity': entry.value,
        });
      }
    }
  }

  /// Save products inventory
  Future<void> _saveProducts(DatabaseExecutor txn, GameState state) async {
    await txn.delete('products');
    for (final entry in state.products.entries) {
      if (entry.value > 0) {
        await txn.insert('products', {
          'product_id': entry.key,
          'quantity': entry.value,
        });
      }
    }
  }

  /// Save active production tasks
  Future<void> _saveActiveProductions(
    DatabaseExecutor txn,
    GameState state,
  ) async {
    await txn.delete('active_productions');
    for (final task in state.activeProductions) {
      await txn.insert('active_productions', {
        'id': task.id,
        'product_id': task.productId,
        'start_time': task.startTime.millisecondsSinceEpoch,
        'duration_seconds': task.durationSeconds,
        'quantity': task.quantity,
        'is_queued': task.isQueued ? 1 : 0,
      });
    }
  }

  /// Save all quantity preferences (build, buy, sell)
  Future<void> _saveQuantityPreferences(
    DatabaseExecutor txn,
    GameState state,
  ) async {
    // Save build quantity preferences
    await txn.delete('build_quantity_preferences');
    for (final entry in state.buildQuantityPreferences.entries) {
      await txn.insert('build_quantity_preferences', {
        'product_id': entry.key,
        'quantity': entry.value,
      });
    }

    // Save buy quantity preferences (V1.4.11)
    await txn.delete('buy_quantity_preferences');
    for (final entry in state.buyQuantityPreferences.entries) {
      await txn.insert('buy_quantity_preferences', {
        'material_id': entry.key,
        'quantity': entry.value,
      });
    }

    // Save sell quantity preferences (V1.4.11)
    await txn.delete('sell_quantity_preferences');
    for (final entry in state.sellQuantityPreferences.entries) {
      await txn.insert('sell_quantity_preferences', {
        'product_id': entry.key,
        'quantity': entry.value,
      });
    }
  }

  /// Save unlocked products (V1.4.18)
  Future<void> _saveUnlockedProducts(
    DatabaseExecutor txn,
    GameState state,
  ) async {
    await txn.delete('unlocked_products');
    for (final productId in state.unlockedProducts) {
      await txn.insert('unlocked_products', {
        'product_id': productId,
        'unlocked_time': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  /// Save lifetime shipped products (Version 18)
  Future<void> _saveLifetimeShippedProducts(
    DatabaseExecutor txn,
    GameState state,
  ) async {
    await txn.delete('lifetime_shipped_products');
    for (final entry in state.lifetimeShippedProducts.entries) {
      if (entry.value > 0) {
        await txn.insert('lifetime_shipped_products', {
          'product_id': entry.key,
          'quantity': entry.value,
        });
      }
    }
  }

  /// Save auto-build data (v1.5.0 Phase 2)
  Future<void> _saveAutoBuildData(DatabaseExecutor txn, GameState state) async {
    // Save machine counts
    await txn.delete('auto_build_machines');
    for (final entry in state.autoBuildMachinesOwned.entries) {
      if (entry.value > 0) {
        await txn.insert('auto_build_machines', {
          'tier': entry.key,
          'machine_count': entry.value,
        });
      }
    }

    // Save enabled status
    await txn.delete('auto_build_enabled');
    for (final entry in state.autoBuildEnabled.entries) {
      await txn.insert('auto_build_enabled', {
        'tier': entry.key,
        'enabled': entry.value ? 1 : 0,
      });
    }

    // Save last tick times
    await txn.delete('auto_build_last_tick');
    for (final entry in state.lastAutoBuildTick.entries) {
      if (entry.value != null) {
        await txn.insert('auto_build_last_tick', {
          'tier': entry.key,
          'last_tick': entry.value!.millisecondsSinceEpoch,
        });
      }
    }

    // Save capacity settings
    await txn.delete('auto_build_capacity');
    for (final entry in state.autoBuildProductCapacity.entries) {
      await txn.insert('auto_build_capacity', {
        'tier': entry.key,
        'capacity': entry.value,
      });
    }

    // Save throughput settings (Phase 8/12)
    await txn.delete('auto_build_throughput');
    for (final entry in state.autoBuildThroughputLevel.entries) {
      await txn.insert('auto_build_throughput', {
        'tier': entry.key,
        'level': entry.value,
      });
    }

    // Save priority queue order
    await txn.delete('auto_build_priority');
    for (final entry in state.autoBuildPriorityOrder.entries) {
      final tier = entry.key;
      for (int i = 0; i < entry.value.length; i++) {
        await txn.insert('auto_build_priority', {
          'tier': tier,
          'product_id': entry.value[i],
          'priority_order': i,
        });
      }
    }
  }

  /// Save shipping data (active orders and history)
  Future<void> _saveShippingData(DatabaseExecutor txn, GameState state) async {
    await _saveActiveShippingOrders(txn, state);
    await _saveShippingHistory(txn, state);
  }

  /// Save active shipping orders
  Future<void> _saveActiveShippingOrders(
    DatabaseExecutor txn,
    GameState state,
  ) async {
    await txn.delete('shipping_order_items');
    await txn.delete('active_shipping_orders');

    for (final order in state.activeShippingOrders) {
      await txn.insert('active_shipping_orders', {
        'id': order.id,
        'start_time': order.startTime.millisecondsSinceEpoch,
        'total_shipping_time': order.totalShippingTime,
        'total_revenue': order.totalRevenue,
        'contract_id': order.contractId,
      });

      // Save order items
      for (final item in order.items) {
        await txn.insert('shipping_order_items', {
          'order_id': order.id,
          'product_id': item.productId,
          'quantity': item.quantity,
        });
      }
    }
  }

  /// Save shipping history (limited to last 100 entries for performance)
  Future<void> _saveShippingHistory(
    DatabaseExecutor txn,
    GameState state,
  ) async {
    await txn.delete('shipping_history_items');
    await txn.delete('shipping_history');

    final maxEntries = LimitsConstants.maxShippingHistoryEntries;
    final recentHistory =
        state.shippingHistory.length > maxEntries
            ? state.shippingHistory.sublist(
              state.shippingHistory.length - maxEntries,
            )
            : state.shippingHistory;

    for (final history in recentHistory) {
      await txn.insert('shipping_history', {
        'id': history.id,
        'completed_time': history.completedTime.millisecondsSinceEpoch,
        'total_revenue': history.totalRevenue,
      });

      // Save history items
      for (final item in history.items) {
        await txn.insert('shipping_history_items', {
          'history_id': history.id,
          'product_id': item.productId,
          'quantity': item.quantity,
        });
      }
    }
  }

  /// Save GameState to browser localStorage via SharedPreferences
  Future<void> _saveWebState(GameState state) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = <String, dynamic>{
        ...state.toJson(),
        'corporateContracts':
            state.corporateContracts.map((c) => c.toMap()).toList(),
        'activeProductions': state.activeProductions
            .map((t) => {
                  'id': t.id,
                  'productId': t.productId,
                  'startTime': t.startTime.millisecondsSinceEpoch,
                  'durationSeconds': t.durationSeconds,
                  'quantity': t.quantity,
                  'isQueued': t.isQueued,
                })
            .toList(),
        'activeShippingOrders': state.activeShippingOrders
            .map((o) => {
                  'id': o.id,
                  'items': o.items
                      .map((i) => {'productId': i.productId, 'quantity': i.quantity})
                      .toList(),
                  'startTime': o.startTime.millisecondsSinceEpoch,
                  'totalShippingTime': o.totalShippingTime,
                  'totalRevenue': o.totalRevenue,
                  'contractId': o.contractId,
                })
            .toList(),
        'shippingHistory': state.shippingHistory
            .map((h) => {
                  'id': h.id,
                  'items': h.items
                      .map((i) => {'productId': i.productId, 'quantity': i.quantity})
                      .toList(),
                  'completedTime': h.completedTime.millisecondsSinceEpoch,
                  'totalRevenue': h.totalRevenue,
                })
            .toList(),
      };
      final ok = await prefs.setString(_webSaveKey, jsonEncode(payload));
      if (!ok) {
        throw StateError('SharedPreferences.setString returned false for $_webSaveKey');
      }
      _dirtyTables.clear();
    } catch (e) {
      if (kDebugMode) {
        print('Web save error: $e');
      }
      rethrow;
    }
  }

  @visibleForTesting
  Future<void> saveWebStateForTest(GameState state) => _saveWebState(state);

  @visibleForTesting
  Future<GameState> loadWebStateForTest() => _loadWebState();

  /// Load GameState from browser localStorage via SharedPreferences
  Future<GameState> _loadWebState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_webSaveKey);
      if (raw == null || raw.isEmpty) {
        return const GameState(
          autoBuildMachinesOwned: {},
          autoBuildEnabled: {},
          lastAutoBuildTick: {},
          autoBuildProductCapacity: {},
        );
      }
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final loaded = GameState.fromJson(map);
      final rawContracts = map['corporateContracts'] as List<dynamic>?;
      final contracts = rawContracts
              ?.map((e) => CorporateContract.fromMap(e as Map<String, dynamic>))
              .toList() ??
          const <CorporateContract>[];

      final rawProductions = map['activeProductions'] as List<dynamic>?;
      final productions = rawProductions?.map((e) {
            final m = e as Map<String, dynamic>;
            return ProductionTask(
              id: m['id'] as String,
              productId: m['productId'] as String,
              startTime:
                  DateTime.fromMillisecondsSinceEpoch(m['startTime'] as int),
              durationSeconds: (m['durationSeconds'] as num).toDouble(),
              quantity: (m['quantity'] as num).toInt(),
              isQueued: (m['isQueued'] as bool?) ?? false,
            );
          }).toList() ??
          const <ProductionTask>[];

      List<ShippingItem> parseItems(List<dynamic>? rawList) {
        if (rawList == null) return const [];
        return rawList.map((e) {
          final item = e as Map<String, dynamic>;
          return ShippingItem(
            productId: item['productId'] as String,
            quantity: (item['quantity'] as num).toInt(),
          );
        }).toList();
      }

      final rawShipping = map['activeShippingOrders'] as List<dynamic>?;
      final shippingOrders = rawShipping?.map((e) {
            final m = e as Map<String, dynamic>;
            return ShippingOrder(
              id: m['id'] as String,
              items: parseItems(m['items'] as List<dynamic>?),
              startTime:
                  DateTime.fromMillisecondsSinceEpoch(m['startTime'] as int),
              totalShippingTime: (m['totalShippingTime'] as num).toDouble(),
              totalRevenue: (m['totalRevenue'] as num).toDouble(),
              contractId: m['contractId'] as String?,
            );
          }).toList() ??
          const <ShippingOrder>[];

      final rawHistory = map['shippingHistory'] as List<dynamic>?;
      final history = rawHistory?.map((e) {
            final m = e as Map<String, dynamic>;
            return ShippingHistory(
              id: m['id'] as String,
              items: parseItems(m['items'] as List<dynamic>?),
              completedTime: DateTime.fromMillisecondsSinceEpoch(
                  m['completedTime'] as int),
              totalRevenue: (m['totalRevenue'] as num).toDouble(),
            );
          }).toList() ??
          const <ShippingHistory>[];

      return loaded.copyWith(
        corporateContracts: contracts,
        activeProductions: productions,
        activeShippingOrders: shippingOrders,
        shippingHistory: history,
      );
    } catch (e) {
      if (kDebugMode) {
        print('Web load error: $e');
      }
      return const GameState(
        autoBuildMachinesOwned: {},
        autoBuildEnabled: {},
        lastAutoBuildTick: {},
        autoBuildProductCapacity: {},
      );
    }
  }

  /// Load complete game state from database (or SharedPreferences on Web)
  Future<GameState> loadGameState() async {
    if (kIsWeb) {
      return _loadWebState();
    }
    final db = await database;

    // Load core game state first
    final gameStateResult = await db.query(
      'game_state',
      where: 'id = ?',
      whereArgs: [1],
    );
    if (gameStateResult.isEmpty) {
      // Return default state if no save exists
      return const GameState(
        autoBuildMachinesOwned: {},
        autoBuildEnabled: {},
        lastAutoBuildTick: {},
        autoBuildProductCapacity: {},
      );
    }

    final money = (gameStateResult.first['money'] as num?)?.toDouble() ?? 100.0;
    
    // Load auto-buy state from game_state table
    final row = gameStateResult.first;
    final autoBuyMachinesOwned = (row['auto_buy_machines_owned'] as int?) ?? 0;
    final autoBuyEnabled = ((row['auto_buy_enabled'] as int?) ?? 0) == 1;
    final autoBuyLastTickMs = row['auto_buy_last_tick'] as int?;
    final autoBuyLastTick = autoBuyLastTickMs != null 
        ? DateTime.fromMillisecondsSinceEpoch(autoBuyLastTickMs) 
        : null;
    final autoBuyResourceCapacity = (row['auto_buy_resource_capacity'] as int?) ?? 10;
    final autoBuyIntakeLevel = (row['auto_buy_intake_level'] as int?) ?? 1;
    final autoShipRetail = ((row['auto_ship_retail'] as int?) ?? 0) == 1;
    final autoShipManufacturing = ((row['auto_ship_manufacturing'] as int?) ?? 0) == 1;
    final autoSellMachinesOwned = (row['auto_sell_machines_owned'] as int?) ?? 0;
    final autoSellEnabled = ((row['auto_sell_enabled'] as int?) ?? 0) == 1;
    final autoSellThroughputLevel = (row['auto_sell_throughput_level'] as int?) ?? 1;
    final autoSellBatchDispatch = ((row['auto_sell_batch_dispatch'] as int?) ?? 1) == 1;
    final autoSellFulfillContracts = ((row['auto_sell_fulfill_contracts'] as int?) ?? 1) == 1;
    final autoSellMinReserve = (row['auto_sell_min_reserve'] as int?) ?? 0;
    final factoryTier = (row['factory_tier'] as int?) ?? 1;
    final fleetTier = (row['fleet_tier'] as int?) ?? 1;
    final milestonePoints = (row['milestone_points'] as int?) ?? 0;
    final totalMilestonePointsEarned = (row['total_milestone_points_earned'] as int?) ?? 0;
    final highestPhaseCompleted = (row['highest_phase_completed'] as int?) ?? 0;
    final prestigeCount = (row['prestige_count'] as int?) ?? 0;
    final goldenShares = (row['golden_shares'] as int?) ?? 0;
    final lifetimeGoldenShares = (row['lifetime_golden_shares'] as int?) ?? 0;
    final lifetimeRevenue = (row['lifetime_revenue'] as num?)?.toDouble() ?? 0.0;
    final lifetimeUnitsShipped = (row['lifetime_units_shipped'] as int?) ?? 0;

    // Load all game components in parallel where possible
    final materials = await _loadMaterials(db);
    final products = await _loadProducts(db);
    final activeProductions = await _loadActiveProductions(db);
    final quantityPreferences = await _loadQuantityPreferences(db);
    final unlockedProducts = await _loadUnlockedProducts(db);
    final activeShippingOrders = await _loadActiveShippingOrders(db);
    final shippingHistory = await _loadShippingHistory(db);
    final autoBuildData = await _loadAutoBuildData(db);
    final corporateContracts = await _loadContracts(db);
    final clientReputation = await _loadReputation(db);
    final completedMilestones = await _loadCompletedMilestones(db);
    final upgradeLevels = await _loadUpgradeLevels(db);
    final masteryData = await _loadIndustryMastery(db);
    final unlockedPrestigePerks = await _loadPrestigePerks(db);
    final redeemedCodes = await _loadRedeemedCodes(db);
    final autoSellWhitelistedProductIds = await _loadAutoSellWhitelist(db);
    final autoSellRecentLog = await _loadAutoSellLog(db);
    final lifetimeShippedProducts = await _loadLifetimeShippedProducts(db);

    return GameState(
      money: money,
      materials: materials,
      products: products,
      activeProductions: activeProductions,
      activeShippingOrders: activeShippingOrders,
      shippingHistory: shippingHistory,
      buildQuantityPreferences: quantityPreferences.build,
      buyQuantityPreferences: quantityPreferences.buy,
      sellQuantityPreferences: quantityPreferences.sell,
      unlockedProducts: unlockedProducts,
      autoBuyMachinesOwned: autoBuyMachinesOwned,
      autoBuyEnabled: autoBuyEnabled,
      lastAutoBuyTick: autoBuyLastTick,
      autoBuyResourceCapacity: autoBuyResourceCapacity,
      autoBuyIntakeLevel: autoBuyIntakeLevel,
      autoBuildMachinesOwned: autoBuildData.machines,
      autoBuildEnabled: autoBuildData.enabled,
      lastAutoBuildTick: autoBuildData.lastTick,
      autoBuildProductCapacity: autoBuildData.capacity,
      autoBuildThroughputLevel: autoBuildData.throughput,
      autoBuildPriorityOrder: autoBuildData.priorityOrder,
      autoShipRetail: autoShipRetail,
      autoShipManufacturing: autoShipManufacturing,
      autoSellMachinesOwned: autoSellMachinesOwned,
      autoSellEnabled: autoSellEnabled,
      autoSellThroughputLevel: autoSellThroughputLevel,
      autoSellWhitelistedProductIds: autoSellWhitelistedProductIds,
      autoSellBatchDispatch: autoSellBatchDispatch,
      autoSellFulfillContracts: autoSellFulfillContracts,
      autoSellMinReserve: autoSellMinReserve,
      autoSellRecentLog: autoSellRecentLog,
      factoryTier: factoryTier,
      fleetTier: fleetTier,
      corporateContracts: corporateContracts,
      clientReputation: clientReputation,
      milestonePoints: milestonePoints,
      totalMilestonePointsEarned: totalMilestonePointsEarned,
      completedMilestones: completedMilestones,
      highestPhaseCompleted: highestPhaseCompleted,
      upgradeLevels: upgradeLevels,
      industryMasteryXp: masteryData.xp,
      claimedMasteryMpLevels: masteryData.claimedMpLevels,
      prestigeCount: prestigeCount,
      goldenShares: goldenShares,
      lifetimeGoldenShares: lifetimeGoldenShares,
      lifetimeRevenue: lifetimeRevenue,
      lifetimeUnitsShipped: lifetimeUnitsShipped,
      unlockedPrestigePerks: unlockedPrestigePerks,
      redeemedCodes: redeemedCodes,
      lifetimeShippedProducts: lifetimeShippedProducts,
    );
  }

  /// Load lifetime shipped products from database
  Future<Map<String, int>> _loadLifetimeShippedProducts(Database db) async {
    try {
      final result = await db.query('lifetime_shipped_products');
      final lifetime = <String, int>{};
      for (final row in result) {
        lifetime[row['product_id'] as String] = row['quantity'] as int;
      }
      return lifetime;
    } catch (e) {
      if (kDebugMode) {
        print('Warning loading lifetime shipped products: $e');
      }
      return <String, int>{};
    }
  }

  /// Load materials inventory from database
  Future<Map<String, int>> _loadMaterials(Database db) async {
    final materialsResult = await db.query('materials');
    final materials = <String, int>{};
    for (final row in materialsResult) {
      materials[row['material_id'] as String] = row['quantity'] as int;
    }
    return materials;
  }

  /// Load products inventory from database
  Future<Map<String, int>> _loadProducts(Database db) async {
    final productsResult = await db.query('products');
    final products = <String, int>{};
    for (final row in productsResult) {
      products[row['product_id'] as String] = row['quantity'] as int;
    }
    return products;
  }

  /// Load active production tasks from database
  Future<List<ProductionTask>> _loadActiveProductions(Database db) async {
    final productionsResult = await db.query('active_productions');
    final activeProductions = <ProductionTask>[];
    for (final row in productionsResult) {
      activeProductions.add(
        ProductionTask(
          id: row['id'] as String,
          productId: row['product_id'] as String,
          startTime: DateTime.fromMillisecondsSinceEpoch(
            row['start_time'] as int,
          ),
          durationSeconds:
              (row['duration_seconds'] as num?)?.toDouble() ?? 0.0,
          quantity: row['quantity'] as int,
          isQueued: (row['is_queued'] as int?) == 1,
        ),
      );
    }
    return activeProductions;
  }

  /// Load all quantity preferences from database
  Future<
    ({Map<String, int> build, Map<String, int> buy, Map<String, int> sell})
  >
  _loadQuantityPreferences(Database db) async {
    // Load build quantity preferences
    final preferencesResult = await db.query('build_quantity_preferences');
    final buildQuantityPreferences = <String, int>{};
    for (final row in preferencesResult) {
      buildQuantityPreferences[row['product_id'] as String] =
          row['quantity'] as int;
    }

    // Load buy quantity preferences (V1.4.11)
    final buyPreferencesResult = await db.query('buy_quantity_preferences');
    final buyQuantityPreferences = <String, int>{};
    for (final row in buyPreferencesResult) {
      buyQuantityPreferences[row['material_id'] as String] =
          row['quantity'] as int;
    }

    // Load sell quantity preferences (V1.4.11)
    final sellPreferencesResult = await db.query('sell_quantity_preferences');
    final sellQuantityPreferences = <String, int>{};
    for (final row in sellPreferencesResult) {
      sellQuantityPreferences[row['product_id'] as String] =
          row['quantity'] as int;
    }

    return (
      build: buildQuantityPreferences,
      buy: buyQuantityPreferences,
      sell: sellQuantityPreferences,
    );
  }

  /// Load unlocked products set from database (V1.4.18)
  Future<Set<String>> _loadUnlockedProducts(Database db) async {
    final unlockedProductsResult = await db.query('unlocked_products');
    final unlockedProducts = <String>{};
    for (final row in unlockedProductsResult) {
      unlockedProducts.add(row['product_id'] as String);
    }
    return unlockedProducts;
  }

  /// Load auto-build data from database (v1.5.0 Phase 2)
  Future<({
    Map<String, int> machines,
    Map<String, bool> enabled,
    Map<String, DateTime?> lastTick,
    Map<String, int> capacity,
    Map<String, int> throughput,
    Map<String, List<String>> priorityOrder,
  })> _loadAutoBuildData(Database db) async {
    final machines = <String, int>{};
    final enabled = <String, bool>{};
    final lastTick = <String, DateTime?>{};
    final capacity = <String, int>{};

    // Load machine counts
    final machinesResult = await db.query('auto_build_machines');
    for (final row in machinesResult) {
      machines[row['tier'] as String] = row['machine_count'] as int;
    }

    // Load enabled status
    final enabledResult = await db.query('auto_build_enabled');
    for (final row in enabledResult) {
      enabled[row['tier'] as String] = (row['enabled'] as int) == 1;
    }

    // Load last tick times
    final lastTickResult = await db.query('auto_build_last_tick');
    for (final row in lastTickResult) {
      final tickTime = row['last_tick'] as int?;
      lastTick[row['tier'] as String] = tickTime != null
          ? DateTime.fromMillisecondsSinceEpoch(tickTime)
          : null;
    }

    // Load capacity settings
    final capacityResult = await db.query('auto_build_capacity');
    for (final row in capacityResult) {
      capacity[row['tier'] as String] = row['capacity'] as int;
    }

    // Load throughput settings (Phase 8/12)
    final throughput = <String, int>{};
    try {
      final throughputResult = await db.query('auto_build_throughput');
      for (final row in throughputResult) {
        throughput[row['tier'] as String] = row['level'] as int;
      }
    } catch (_) {}

    // Load priority queue order
    final priorityOrder = <String, List<String>>{};
    try {
      final priorityResult = await db.query(
        'auto_build_priority',
        orderBy: 'priority_order ASC',
      );
      for (final row in priorityResult) {
        final tier = row['tier'] as String;
        final productId = row['product_id'] as String;
        priorityOrder.putIfAbsent(tier, () => []).add(productId);
      }
    } catch (_) {}

    return (
      machines: machines,
      enabled: enabled,
      lastTick: lastTick,
      capacity: capacity,
      throughput: throughput,
      priorityOrder: priorityOrder,
    );
  }

  /// Load active shipping orders from database
  Future<List<ShippingOrder>> _loadActiveShippingOrders(Database db) async {
    final shippingOrdersResult = await db.query('active_shipping_orders');
    final activeShippingOrders = <ShippingOrder>[];

    for (final orderRow in shippingOrdersResult) {
      final orderId = orderRow['id'] as String;

      // Load items for this order
      final itemsResult = await db.query(
        'shipping_order_items',
        where: 'order_id = ?',
        whereArgs: [orderId],
      );

      final items = <ShippingItem>[];
      for (final itemRow in itemsResult) {
        items.add(
          ShippingItem(
            productId: itemRow['product_id'] as String,
            quantity: itemRow['quantity'] as int,
          ),
        );
      }

      activeShippingOrders.add(
        ShippingOrder(
          id: orderId,
          items: items,
          startTime: DateTime.fromMillisecondsSinceEpoch(
            orderRow['start_time'] as int,
          ),
          totalShippingTime:
              (orderRow['total_shipping_time'] as num?)?.toDouble() ?? 0.0,
          totalRevenue:
              (orderRow['total_revenue'] as num?)?.toDouble() ?? 0.0,
          contractId: orderRow['contract_id'] as String?,
        ),
      );
    }

    return activeShippingOrders;
  }

  /// Load shipping history from database
  Future<List<ShippingHistory>> _loadShippingHistory(Database db) async {
    final shippingHistoryResult = await db.query('shipping_history');
    final shippingHistory = <ShippingHistory>[];

    for (final historyRow in shippingHistoryResult) {
      final historyId = historyRow['id'] as String;

      // Load items for this history entry
      final itemsResult = await db.query(
        'shipping_history_items',
        where: 'history_id = ?',
        whereArgs: [historyId],
      );

      final items = <ShippingItem>[];
      for (final itemRow in itemsResult) {
        items.add(
          ShippingItem(
            productId: itemRow['product_id'] as String,
            quantity: itemRow['quantity'] as int,
          ),
        );
      }

      shippingHistory.add(
        ShippingHistory(
          id: historyId,
          items: items,
          completedTime: DateTime.fromMillisecondsSinceEpoch(
            historyRow['completed_time'] as int,
          ),
          totalRevenue:
              (historyRow['total_revenue'] as num?)?.toDouble() ?? 0.0,
        ),
      );
    }

    return shippingHistory;
  }

  /// Save corporate contracts
  Future<void> _saveContracts(DatabaseExecutor txn, GameState state) async {
    await txn.delete('corporate_contracts');
    for (final contract in state.corporateContracts) {
      final map = contract.toMap();
      try {
        await txn.insert('corporate_contracts', map);
      } catch (e) {
        // Defensive fallback: if the database schema is missing completed_at or another column,
        // retry without completed_at to prevent transaction rollback
        if (map.containsKey('completed_at')) {
          final fallbackMap = Map<String, dynamic>.from(map)..remove('completed_at');
          await txn.insert('corporate_contracts', fallbackMap);
        } else {
          rethrow;
        }
      }
    }
  }

  /// Save client reputation
  Future<void> _saveReputation(DatabaseExecutor txn, GameState state) async {
    await txn.delete('client_reputation');
    for (final entry in state.clientReputation.entries) {
      await txn.insert('client_reputation', {
        'client_id': entry.key,
        'reputation': entry.value,
      });
    }
  }

  /// Load corporate contracts from database
  Future<List<CorporateContract>> _loadContracts(Database db) async {
    final result = await db.query('corporate_contracts');
    return result.map((row) => CorporateContract.fromMap(row)).toList();
  }

  /// Load client reputation from database
  Future<Map<String, int>> _loadReputation(Database db) async {
    final result = await db.query('client_reputation');
    final map = <String, int>{};
    for (final row in result) {
      map[row['client_id'] as String] = (row['reputation'] as int?) ?? 0;
    }
    return map;
  }

  /// Save completed HUB milestones (v19)
  Future<void> _saveCompletedMilestones(DatabaseExecutor txn, GameState state) async {
    await txn.delete('completed_milestones');
    for (final id in state.completedMilestones) {
      await txn.insert('completed_milestones', {'milestone_id': id});
    }
  }

  /// Load completed HUB milestones (v19)
  Future<Set<String>> _loadCompletedMilestones(Database db) async {
    try {
      final result = await db.query('completed_milestones');
      return result.map((r) => r['milestone_id'] as String).toSet();
    } catch (_) {
      return {};
    }
  }

  /// Save Milestone Upgrade Tree levels (v19)
  Future<void> _saveUpgradeLevels(DatabaseExecutor txn, GameState state) async {
    await txn.delete('upgrade_levels');
    for (final entry in state.upgradeLevels.entries) {
      if (entry.value > 0) {
        await txn.insert('upgrade_levels', {
          'upgrade_id': entry.key,
          'level': entry.value,
        });
      }
    }
  }

  /// Load Milestone Upgrade Tree levels (v19)
  Future<Map<String, int>> _loadUpgradeLevels(Database db) async {
    try {
      final result = await db.query('upgrade_levels');
      return {
        for (final row in result)
          row['upgrade_id'] as String: (row['level'] as int?) ?? 0,
      };
    } catch (_) {
      return {};
    }
  }

  /// Save Industry Mastery XP & claimed MP milestones (v19)
  Future<void> _saveIndustryMastery(DatabaseExecutor txn, GameState state) async {
    await txn.delete('industry_mastery');
    final branches = <String>{
      ...state.industryMasteryXp.keys,
      ...state.claimedMasteryMpLevels.keys,
    };
    for (final branch in branches) {
      await txn.insert('industry_mastery', {
        'branch': branch,
        'xp': state.industryMasteryXp[branch] ?? 0,
        'claimed_mp_level': state.claimedMasteryMpLevels[branch] ?? 0,
      });
    }
  }

  /// Load Industry Mastery XP & claimed MP milestones (v19)
  Future<({Map<String, int> xp, Map<String, int> claimedMpLevels})>
      _loadIndustryMastery(Database db) async {
    try {
      final result = await db.query('industry_mastery');
      final xp = <String, int>{};
      final claimed = <String, int>{};
      for (final row in result) {
        final branch = row['branch'] as String;
        xp[branch] = (row['xp'] as int?) ?? 0;
        claimed[branch] = (row['claimed_mp_level'] as int?) ?? 0;
      }
      return (xp: xp, claimedMpLevels: claimed);
    } catch (_) {
      return (xp: <String, int>{}, claimedMpLevels: <String, int>{});
    }
  }

  /// Save prestige perks (Phase 5)
  Future<void> _savePrestigePerks(DatabaseExecutor txn, GameState state) async {
    try {
      await txn.delete('prestige_perks');
      final now = DateTime.now().millisecondsSinceEpoch;
      for (final perkId in state.unlockedPrestigePerks) {
        await txn.insert('prestige_perks', {
          'perk_id': perkId,
          'unlocked_at': now,
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving prestige perks: $e');
      }
    }
  }

  /// Load prestige perks from database (Phase 5)
  Future<Set<String>> _loadPrestigePerks(Database db) async {
    try {
      final result = await db.query('prestige_perks');
      final set = <String>{};
      for (final row in result) {
        set.add(row['perk_id'] as String);
      }
      return set;
    } catch (_) {
      return {};
    }
  }

  /// Save redeemed codes to database (Phase A)
  Future<void> _saveRedeemedCodes(DatabaseExecutor txn, GameState state) async {
    try {
      await txn.delete('redeemed_codes');
      final now = DateTime.now().millisecondsSinceEpoch;
      for (final code in state.redeemedCodes) {
        await txn.insert('redeemed_codes', {
          'code': code,
          'redeemed_at': now,
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving redeemed codes: $e');
      }
    }
  }

  /// Load redeemed codes from database (Phase A)
  Future<Set<String>> _loadRedeemedCodes(Database db) async {
    try {
      final result = await db.query('redeemed_codes');
      final set = <String>{};
      for (final row in result) {
        set.add((row['code'] as String).trim().toUpperCase());
      }
      return set;
    } catch (_) {
      return {};
    }
  }

  /// Save auto-sell whitelist table (Phase 12)
  Future<void> _saveAutoSellWhitelist(
    DatabaseExecutor txn,
    GameState state,
  ) async {
    try {
      await txn.delete('auto_sell_whitelist');
      for (final productId in state.autoSellWhitelistedProductIds) {
        await txn.insert('auto_sell_whitelist', {
          'product_id': productId,
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving auto-sell whitelist: $e');
      }
    }
  }

  /// Load auto-sell whitelist from database (Phase 12)
  Future<Set<String>> _loadAutoSellWhitelist(Database db) async {
    try {
      final result = await db.query('auto_sell_whitelist');
      final set = <String>{};
      for (final row in result) {
        set.add(row['product_id'] as String);
      }
      return set;
    } catch (_) {
      return {};
    }
  }

  /// Save recent auto-sell activity log to database (Phase 14)
  Future<void> _saveAutoSellLog(
    DatabaseExecutor txn,
    GameState state,
  ) async {
    try {
      await txn.delete('auto_sell_log');
      for (final entry in state.autoSellRecentLog.take(50)) {
        await txn.insert('auto_sell_log', {
          'id': entry.id,
          'timestamp': entry.timestamp.millisecondsSinceEpoch,
          'action_type': entry.actionType.name,
          'title': entry.title,
          'items': jsonEncode(entry.items),
          'total_revenue': entry.totalRevenue,
          'client_or_batch_name': entry.clientOrBatchName,
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error saving auto-sell log: $e');
      }
    }
  }

  /// Load recent auto-sell activity log from database (up to 50 entries)
  Future<List<AutoSellLogEntry>> _loadAutoSellLog(Database db) async {
    try {
      final rows = await db.query(
        'auto_sell_log',
        orderBy: 'timestamp DESC',
        limit: 50,
      );
      return rows.map((r) => AutoSellLogEntry.fromJson(r)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Check if a save file exists
  Future<bool> hasSaveData() async {
    final db = await database;
    final result = await db.query(
      'game_state',
      where: 'id = ?',
      whereArgs: [1],
    );
    return result.isNotEmpty;
  }

  /// Get the last save timestamp
  Future<DateTime?> getLastSaveTime() async {
    final db = await database;
    final result = await db.query(
      'game_state',
      where: 'id = ?',
      whereArgs: [1],
    );
    if (result.isEmpty) return null;

    final timestamp = result.first['last_saved'] as int;
    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  /// Reset/clear all game data (new game)
  Future<void> resetGameData() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_webSaveKey);
      _dirtyTables.clear();
      return;
    }
    final db = await database;

    await db.transaction((txn) async {
      // Clear all tables
      await txn.delete('materials');
      await txn.delete('products');
      await txn.delete('active_productions');
      await txn.delete('shipping_order_items');
      await txn.delete('active_shipping_orders');
      await txn.delete('shipping_history_items');
      await txn.delete('shipping_history');
      await txn.delete('corporate_contracts');
      await txn.delete('client_reputation');
      await txn.delete('researched_technologies');
      await txn.delete('completed_milestones');
      await txn.delete('upgrade_levels');
      await txn.delete('industry_mastery');
      await txn.delete('prestige_perks');
      await txn.delete('redeemed_codes');
      await txn.delete('auto_sell_whitelist');
      await txn.delete('auto_sell_log');
      await txn.delete('unlocked_products');
      await txn.delete('lifetime_shipped_products');

      // Reset game state to defaults
      await txn.update(
        'game_state',
        {
          'money': 100.0, // Starting money
          'last_saved': DateTime.now().millisecondsSinceEpoch,
          'auto_sell_min_reserve': 0,
          'factory_tier': 1,
          'fleet_tier': 1,
          'research_points': 0,
          'overclock_active': 0,
          'maintenance_wear': 1.0,
          'prestige_count': 0,
          'golden_shares': 0,
          'lifetime_golden_shares': 0,
          'lifetime_revenue': 0.0,
          'lifetime_units_shipped': 0,
        },
        where: 'id = ?',
        whereArgs: [1],
      );
    });
  }

  /// Reset run data for prestige (IPO) while preserving lifetime stats and unlocked perks
  Future<void> resetRunDataForPrestige(GameState state) async {
    if (kIsWeb) {
      await _saveWebState(state);
      return;
    }
    final db = await database;

    await db.transaction((txn) async {
      // Clear run-specific inventories and operations
      await txn.delete('materials');
      await txn.delete('products');
      await txn.delete('active_productions');
      await txn.delete('shipping_order_items');
      await txn.delete('active_shipping_orders');
      await txn.delete('shipping_history_items');
      await txn.delete('shipping_history');
      await txn.delete('auto_build_machines');
      await txn.delete('auto_build_throughput');
      await txn.delete('researched_technologies');
      await txn.delete('completed_milestones');
      await txn.delete('upgrade_levels');

      // Update core game state with reset run values and updated persistent prestige data
      await txn.update(
        'game_state',
        {
          'money': state.money,
          'last_saved': DateTime.now().millisecondsSinceEpoch,
          'auto_buy_machines_owned': 0,
          'auto_buy_enabled': 0,
          'auto_buy_last_tick': null,
          'auto_buy_resource_capacity': 10,
          'auto_buy_intake_level': 1,
          'auto_ship_retail': 0,
          'auto_ship_manufacturing': 0,
          'factory_tier': 1,
          'fleet_tier': 1,
          'milestone_points': state.milestonePoints,
          'total_milestone_points_earned': state.totalMilestonePointsEarned,
          'highest_phase_completed': state.highestPhaseCompleted,
          'prestige_count': state.prestigeCount,
          'golden_shares': state.goldenShares,
          'lifetime_golden_shares': state.lifetimeGoldenShares,
          'lifetime_revenue': state.lifetimeRevenue,
          'lifetime_units_shipped': state.lifetimeUnitsShipped,
        },
        where: 'id = ?',
        whereArgs: [1],
      );

      // Re-save prestige perks to ensure persisted
      await _savePrestigePerks(txn, state);
    });
  }

  /// Close database connection
  Future<void> dispose() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  /// Mark a data type as dirty for incremental saves
  void markDirty(String dataType) {
    if (_isDirtyStateEnabled) {
      _dirtyTables.add(dataType);
    }
  }

  /// Enhanced save with incremental optimization
  Future<void> saveGameStateOptimized(
    GameState state, {
    bool forceFullSave = false,
  }) async {
    if (kIsWeb) {
      await _saveWebState(state);
      return;
    }
    try {
      final db = await database;

      // Create backup before major operations
      if (forceFullSave) {
        await _createDatabaseBackup(db);
      }

      final tablesToSave = Set<String>.from(_dirtyTables);

      if (_isDirtyStateEnabled && !forceFullSave && tablesToSave.isNotEmpty) {
        await _saveIncrementalChanges(db, state, tablesToSave);
      } else {
        await _saveFullGameState(db, state);
      }

      // Clear dirty state after successful save
      _dirtyTables.removeAll(tablesToSave);
    } catch (e) {
      if (kDebugMode) {
        print('Error saving game state: $e');
      }
      // Fallback to original save method
      await saveGameState(state);
    }
  }

  /// Save only changed data for performance optimization
  Future<void> _saveIncrementalChanges(
    Database db,
    GameState state, [
    Set<String>? dirtySnapshot,
  ]) async {
    final dirty = dirtySnapshot ?? _dirtyTables;
    await db.transaction((txn) async {
      // Always update core game state
      await txn.update(
        'game_state',
        _buildGameStateMap(state),
        where: 'id = ?',
        whereArgs: [1],
      );

      // Save only dirty tables
      if (dirty.contains('materials')) {
        await _saveMaterialsOptimized(txn, state.materials);
      }

      if (dirty.contains('products')) {
        await _saveProductsOptimized(txn, state.products);
      }

      if (dirty.contains('productions')) {
        await _saveProductionsOptimized(txn, state.activeProductions);
      }

      if (dirty.contains('shipping')) {
        await _saveShippingOptimized(
          txn,
          state.activeShippingOrders,
          state.shippingHistory,
        );
      }

      if (dirty.contains('preferences')) {
        await _saveAllQuantityPreferencesOptimized(
          txn,
          state.buildQuantityPreferences,
          state.buyQuantityPreferences,
          state.sellQuantityPreferences,
        );
      }

      // Save automation data (auto-buy and auto-build machines) - v1.5.0
      if (dirty.contains('automation')) {
        await _saveAutomationDataOptimized(txn, state);
      }

      if (dirty.contains('contracts')) {
        await _saveContracts(txn, state);
      }

      if (dirty.contains('reputation')) {
        await _saveReputation(txn, state);
      }

      if (dirty.contains('completed_milestones')) {
        await _saveCompletedMilestones(txn, state);
      }

      if (dirty.contains('upgrade_levels')) {
        await _saveUpgradeLevels(txn, state);
      }

      if (dirty.contains('industry_mastery')) {
        await _saveIndustryMastery(txn, state);
      }

      if (dirty.contains('prestige')) {
        await _savePrestigePerks(txn, state);
      }

      if (dirty.contains('redeemed_codes')) {
        await _saveRedeemedCodes(txn, state);
      }

      if (dirty.contains('auto_sell_whitelist')) {
        await _saveAutoSellWhitelist(txn, state);
      }

      if (dirty.contains('auto_sell_log')) {
        await _saveAutoSellLog(txn, state);
      }

      if (dirty.contains('unlocked_products')) {
        await _saveUnlockedProducts(txn, state);
      }

      if (dirty.contains('lifetime_shipped')) {
        await _saveLifetimeShippedProducts(txn, state);
      }
    });

    if (kDebugMode) {
      print(
        'Incremental save completed for tables: ${dirty.join(", ")}',
      );
    }
  }

  /// Full save method (enhanced original)
  Future<void> _saveFullGameState(Database db, GameState state) async {
    await db.transaction((txn) async {
      // Update core game state
      await txn.update(
        'game_state',
        _buildGameStateMap(state),
        where: 'id = ?',
        whereArgs: [1],
      );

      await _saveMaterialsOptimized(txn, state.materials);
      await _saveProductsOptimized(txn, state.products);
      await _saveProductionsOptimized(txn, state.activeProductions);
      await _saveShippingOptimized(
        txn,
        state.activeShippingOrders,
        state.shippingHistory,
      );
      await _saveAllQuantityPreferencesOptimized(
        txn,
        state.buildQuantityPreferences,
        state.buyQuantityPreferences,
        state.sellQuantityPreferences,
      );
      await _saveAutomationDataOptimized(txn, state); // v1.5.0 - Save automation data
      await _saveContracts(txn, state);
      await _saveReputation(txn, state);
      await _saveCompletedMilestones(txn, state);
      await _saveUpgradeLevels(txn, state);
      await _saveIndustryMastery(txn, state);
      await _savePrestigePerks(txn, state);
      await _saveRedeemedCodes(txn, state);
      await _saveAutoSellWhitelist(txn, state);
      await _saveAutoSellLog(txn, state);
      await _saveUnlockedProducts(txn, state);
      await _saveLifetimeShippedProducts(txn, state);
    });
  }

  /// Optimized materials save
  Future<void> _saveMaterialsOptimized(
    Transaction txn,
    Map<String, int> materials,
  ) async {
    await txn.delete('materials');
    for (final entry in materials.entries) {
      if (entry.value > 0) {
        await txn.insert('materials', {
          'material_id': entry.key,
          'quantity': entry.value,
        });
      }
    }
  }

  /// Optimized products save
  Future<void> _saveProductsOptimized(
    Transaction txn,
    Map<String, int> products,
  ) async {
    await txn.delete('products');
    for (final entry in products.entries) {
      if (entry.value > 0) {
        await txn.insert('products', {
          'product_id': entry.key,
          'quantity': entry.value,
        });
      }
    }
  }

  /// Optimized productions save
  Future<void> _saveProductionsOptimized(
    Transaction txn,
    List<ProductionTask> productions,
  ) async {
    await txn.delete('active_productions');
    for (final task in productions) {
      await txn.insert('active_productions', {
        'id': task.id,
        'product_id': task.productId,
        'start_time': task.startTime.millisecondsSinceEpoch,
        'duration_seconds': task.durationSeconds,
        'quantity': task.quantity,
        'is_queued': task.isQueued ? 1 : 0,
      });
    }
  }

  /// Optimized shipping data save
  Future<void> _saveShippingOptimized(
    Transaction txn,
    List<ShippingOrder> orders,
    List<ShippingHistory> history,
  ) async {
    // Clear and save active shipping orders
    await txn.delete('shipping_order_items');
    await txn.delete('active_shipping_orders');
    for (final order in orders) {
      await txn.insert('active_shipping_orders', {
        'id': order.id,
        'start_time': order.startTime.millisecondsSinceEpoch,
        'total_shipping_time': order.totalShippingTime,
        'total_revenue': order.totalRevenue,
        'contract_id': order.contractId,
      });

      // Save order items
      for (final item in order.items) {
        await txn.insert('shipping_order_items', {
          'order_id': order.id,
          'product_id': item.productId,
          'quantity': item.quantity,
        });
      }
    }

    // Clear and save shipping history (keep only last 100 entries for performance)
    await txn.delete('shipping_history_items');
    await txn.delete('shipping_history');
    final recentHistory =
        history.length > 100 ? history.sublist(history.length - 100) : history;

    for (final historyEntry in recentHistory) {
      await txn.insert('shipping_history', {
        'id': historyEntry.id,
        'completed_time': historyEntry.completedTime.millisecondsSinceEpoch,
        'total_revenue': historyEntry.totalRevenue,
      });

      // Save history items
      for (final item in historyEntry.items) {
        await txn.insert('shipping_history_items', {
          'history_id': historyEntry.id,
          'product_id': item.productId,
          'quantity': item.quantity,
        });
      }
    }
  }

  /// Optimized quantity preferences save (V1.4.11)
  Future<void> _saveAllQuantityPreferencesOptimized(
    Transaction txn,
    Map<String, int> buildQuantityPreferences,
    Map<String, int> buyQuantityPreferences,
    Map<String, int> sellQuantityPreferences,
  ) async {
    // Save build quantity preferences
    await txn.delete('build_quantity_preferences');
    for (final entry in buildQuantityPreferences.entries) {
      await txn.insert('build_quantity_preferences', {
        'product_id': entry.key,
        'quantity': entry.value,
      });
    }

    // Save buy quantity preferences
    await txn.delete('buy_quantity_preferences');
    for (final entry in buyQuantityPreferences.entries) {
      await txn.insert('buy_quantity_preferences', {
        'material_id': entry.key,
        'quantity': entry.value,
      });
    }

    // Save sell quantity preferences
    await txn.delete('sell_quantity_preferences');
    for (final entry in sellQuantityPreferences.entries) {
      await txn.insert('sell_quantity_preferences', {
        'product_id': entry.key,
        'quantity': entry.value,
      });
    }
  }

  /// Optimized automation data save (v1.5.0) - Auto-buy and Auto-build
  Future<void> _saveAutomationDataOptimized(
    Transaction txn,
    GameState state,
  ) async {
    // Update automation data in core game state
    await txn.update(
      'game_state',
      _buildGameStateMap(state),
      where: 'id = ?',
      whereArgs: [1],
    );

    // Save auto-build machine counts
    await txn.delete('auto_build_machines');
    for (final entry in state.autoBuildMachinesOwned.entries) {
      if (entry.value > 0) {
        await txn.insert('auto_build_machines', {
          'tier': entry.key,
          'machine_count': entry.value,
        });
      }
    }

    // Save auto-build enabled status
    await txn.delete('auto_build_enabled');
    for (final entry in state.autoBuildEnabled.entries) {
      await txn.insert('auto_build_enabled', {
        'tier': entry.key,
        'enabled': entry.value ? 1 : 0,
      });
    }

    // Save auto-build last tick times
    await txn.delete('auto_build_last_tick');
    for (final entry in state.lastAutoBuildTick.entries) {
      if (entry.value != null) {
        await txn.insert('auto_build_last_tick', {
          'tier': entry.key,
          'last_tick': entry.value!.millisecondsSinceEpoch,
        });
      }
    }

    // Save auto-build capacity settings
    await txn.delete('auto_build_capacity');
    for (final entry in state.autoBuildProductCapacity.entries) {
      await txn.insert('auto_build_capacity', {
        'tier': entry.key,
        'capacity': entry.value,
      });
    }

    // Save auto-build throughput settings (Phase 8/12)
    await txn.delete('auto_build_throughput');
    for (final entry in state.autoBuildThroughputLevel.entries) {
      await txn.insert('auto_build_throughput', {
        'tier': entry.key,
        'level': entry.value,
      });
    }

    // Save auto-build priority queue settings
    await txn.delete('auto_build_priority');
    for (final entry in state.autoBuildPriorityOrder.entries) {
      final tier = entry.key;
      for (int i = 0; i < entry.value.length; i++) {
        await txn.insert('auto_build_priority', {
          'tier': tier,
          'product_id': entry.value[i],
          'priority_order': i,
        });
      }
    }
  }

  /// Manually verify and fix database schema (for debugging)
  /// Call this if you encounter "no such column" errors
  Future<void> verifyAndFixSchema() async {
    if (kIsWeb) return;
    try {
      final db = await database;
      if (kDebugMode) {
        print('=== Starting manual schema verification and repair ===');
      }
      await _verifyDatabaseIntegrity(db);
      if (kDebugMode) {
        print('=== Schema verification and repair complete ===');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Schema verification error: $e');
      }
      rethrow;
    }
  }

  /// Force a complete database reset (WARNING: Deletes all data!)
  /// Use only for development or when database is corrupted beyond repair
  Future<void> resetDatabase() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_webSaveKey);
      _dirtyTables.clear();
      return;
    }
    try {
      if (kDebugMode) {
        print('=== RESETTING DATABASE (ALL DATA WILL BE LOST) ===');
      }
      
      // Close current database
      if (_database != null) {
        await _database!.close();
        _database = null;
      }
      
      // Delete database file
      final dbPath = await getDatabasesPath();
      final path = '$dbPath/$_databaseName';
      await deleteDatabase(path);
      
      if (kDebugMode) {
        print('Database deleted, will be recreated on next access');
      }
      
      // Reinitialize
      _database = await _initDatabase();
      
      if (kDebugMode) {
        print('Database reset complete');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Database reset error: $e');
      }
      rethrow;
    }
  }
}
