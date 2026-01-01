/// Synapse Core Library
///
/// Contains business logic, models, and services for the Synapse AI Memos app.
library synapse_core;

// Models
export 'src/models/ai_memo.dart';
export 'src/models/message.dart';
export 'src/models/ai_source.dart';

// Repositories
export 'src/repositories/memo_repository.dart';

// Services
export 'src/services/watcher_service.dart';
export 'src/services/parser_service.dart';

// Logging (professional logging system)
export 'src/utils/logger/logging.dart';
