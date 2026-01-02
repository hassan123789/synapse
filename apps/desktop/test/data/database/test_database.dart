import 'package:drift/native.dart';
import 'package:synapse_desktop/data/database/database.dart';

export 'package:synapse_desktop/data/database/database.dart';

/// Create an in-memory database for testing
SynapseDatabase createTestDatabase() {
  return SynapseDatabase.forTesting(NativeDatabase.memory());
}
