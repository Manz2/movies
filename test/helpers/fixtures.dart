import 'dart:convert';
import 'dart:io';

/// Lädt eine JSON-Fixture aus `test/fixtures/` (keine Live-API in Tests).
Map<String, dynamic> loadJsonFixture(String path) =>
    jsonDecode(File('test/fixtures/$path').readAsStringSync())
        as Map<String, dynamic>;
