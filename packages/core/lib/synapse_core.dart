/// Synapse Core Library
///
/// Contains business logic, models, and services for the Synapse AI Memos app.
library;

// Localization (i18n)
export 'l10n/strings.g.dart';
// Models
export 'src/models/ai_memo.dart';
export 'src/models/ai_source.dart';
export 'src/models/flashback_card.dart';
export 'src/models/flashback_data.dart';
export 'src/models/memory_embedding.dart';
export 'src/models/memory_fact.dart';
export 'src/models/memory_link.dart';
export 'src/models/message.dart';
export 'src/models/summarization_result.dart';
// Repositories
export 'src/repositories/flashback_card_repository.dart';
export 'src/repositories/memo_repository.dart';
export 'src/repositories/memory_embedding_repository.dart';
export 'src/repositories/memory_entity_repository.dart';
export 'src/repositories/memory_fact_repository.dart';
export 'src/repositories/memory_link_repository.dart';
// Services
export 'src/services/chatgpt_parser.dart';
export 'src/services/claude_parser.dart';
export 'src/services/daily_flashback_service.dart';
export 'src/services/flashback_service.dart';
export 'src/services/gemini_summarization_service.dart';
export 'src/services/import_types.dart';
// Memory Services (AI Memory Agent)
export 'src/services/memory/gemini_memory_embedding_service.dart';
export 'src/services/memory/gemini_memory_extraction_service.dart';
export 'src/services/memory/memory_agent_service.dart';
export 'src/services/memory/memory_embedding_service.dart';
export 'src/services/memory/memory_extraction_service.dart';
export 'src/services/parser_service.dart';
export 'src/services/prompt_compression_service.dart';
export 'src/services/summarization_service.dart';
export 'src/services/watcher_service.dart';
// Logging (professional logging system)
export 'src/utils/logger/logging.dart';
// Utils
export 'src/utils/memo_filter.dart';
export 'src/utils/memo_sort.dart';
