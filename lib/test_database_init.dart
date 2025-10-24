import 'dart:io';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Test database initialization for desktop platforms
class DatabaseInitTest {
  static Future<void> testDatabaseInitialization() async {
    print('🔧 Testing database initialization...');
    
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      print('🖥️ Desktop platform detected: ${Platform.operatingSystem}');
      
      try {
        // Initialize FFI for desktop platforms
        sqfliteFfiInit();
        databaseFactory = databaseFactoryFfi;
        
        print('✅ Database factory initialized for desktop platform');
        
        // Test database creation
        final db = await openDatabase(
          ':memory:', // Use in-memory database for testing
          version: 1,
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE test (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL
              )
            ''');
          },
        );
        
        print('✅ Database created successfully');
        
        // Test insert
        await db.insert('test', {'name': 'Test Record'});
        print('✅ Data inserted successfully');
        
        // Test query
        final results = await db.query('test');
        print('✅ Data queried successfully: ${results.length} records');
        
        await db.close();
        print('✅ Database closed successfully');
        
        print('🎉 Database initialization test PASSED!');
        
      } catch (e) {
        print('❌ Database test failed: $e');
        rethrow;
      }
    } else {
      print('📱 Mobile platform detected: ${Platform.operatingSystem}');
      print('✅ Using default sqflite factory for mobile platform');
    }
  }
}
