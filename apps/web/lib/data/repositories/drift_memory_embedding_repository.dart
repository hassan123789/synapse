import 'package:synapse_core/synapse_core.dart';

import '../database/database.dart';

/// Implementation of MemoryEmbeddingRepository using Drift/WASM for web
class DriftMemoryEmbeddingRepository implements MemoryEmbeddingRepository {
  final SynapseWebDatabase _db;
  final Logger _logger = Logger.db('DriftMemoryEmbeddingRepository');

  DriftMemoryEmbeddingRepository(this._db) {
    _logger.debug('Repository initialized');
  }

  // ===== 基本CRUD操作 =====

  @override
  Future<List<MemoryEmbedding>> getAll() async {
    return _logger.measureAsync('getAll', () => _db.getAllMemoryEmbeddings());
  }

  @override
  Future<MemoryEmbedding?> getById(String id) async {
    return _logger.measureAsync(
      'getById($id)',
      () => _db.getMemoryEmbeddingById(id),
    );
  }

  @override
  Future<MemoryEmbedding?> getByMemoryId(String memoryId) async {
    return _logger.measureAsync(
      'getByMemoryId($memoryId)',
      () => _db.getMemoryEmbeddingByMemoryId(memoryId),
    );
  }

  @override
  Future<void> save(MemoryEmbedding embedding) async {
    _logger.debug(
      'Saving embedding',
      data: {
        'id': embedding.id,
        'memoryId': embedding.memoryId,
        'dimensions': embedding.dimensions,
      },
    );
    return _logger.measureAsync(
      'save',
      () => _db.saveMemoryEmbedding(embedding),
    );
  }

  @override
  Future<void> saveAll(List<MemoryEmbedding> embeddings) async {
    _logger.info('Bulk saving embeddings', data: {'count': embeddings.length});
    return _logger.measureAsync(
      'saveAll(${embeddings.length})',
      () => _db.saveAllMemoryEmbeddings(embeddings),
    );
  }

  @override
  Future<void> delete(String id) async {
    _logger.info('Deleting embedding', data: {'id': id});
    return _logger.measureAsync('delete', () => _db.deleteMemoryEmbedding(id));
  }

  @override
  Future<void> deleteByMemoryId(String memoryId) async {
    _logger.info(
      'Deleting embedding by memoryId',
      data: {'memoryId': memoryId},
    );
    return _logger.measureAsync(
      'deleteByMemoryId',
      () => _db.deleteMemoryEmbeddingByMemoryId(memoryId),
    );
  }

  // ===== セマンティック検索 =====

  @override
  Future<List<MemorySearchResult>> searchSimilar(
    List<double> queryVector, {
    int limit = 10,
    double similarityThreshold = 0.7,
  }) async {
    _logger.debug(
      'Searching similar embeddings',
      data: {
        'vectorDim': queryVector.length,
        'limit': limit,
        'threshold': similarityThreshold,
      },
    );

    return _logger.measureAsync('searchSimilar', () async {
      // Get all embeddings and compute similarity locally
      // For production, consider using SQLite vector extension or external vector DB
      final allEmbeddings = await _db.getAllMemoryEmbeddings();
      final results = <MemorySearchResult>[];

      for (final embedding in allEmbeddings) {
        final similarity = _cosineSimilarity(queryVector, embedding.vector);
        if (similarity >= similarityThreshold) {
          results.add(
            MemorySearchResult(
              memoryId: embedding.memoryId,
              similarityScore: similarity,
              matchedText: embedding.sourceText,
            ),
          );
        }
      }

      // Sort by similarity descending
      results.sort((a, b) => b.similarityScore.compareTo(a.similarityScore));

      return results.take(limit).toList();
    });
  }

  @override
  Future<List<MemorySearchResult>> searchSimilarInMemories(
    List<double> queryVector,
    List<String> memoryIds, {
    int limit = 10,
    double similarityThreshold = 0.7,
  }) async {
    _logger.debug(
      'Searching similar in specific memories',
      data: {
        'vectorDim': queryVector.length,
        'memoryCount': memoryIds.length,
        'limit': limit,
      },
    );

    return _logger.measureAsync('searchSimilarInMemories', () async {
      final allEmbeddings = await _db.getAllMemoryEmbeddings();
      final filteredEmbeddings = allEmbeddings
          .where((e) => memoryIds.contains(e.memoryId))
          .toList();

      final results = <MemorySearchResult>[];

      for (final embedding in filteredEmbeddings) {
        final similarity = _cosineSimilarity(queryVector, embedding.vector);
        if (similarity >= similarityThreshold) {
          results.add(
            MemorySearchResult(
              memoryId: embedding.memoryId,
              similarityScore: similarity,
              matchedText: embedding.sourceText,
            ),
          );
        }
      }

      results.sort((a, b) => b.similarityScore.compareTo(a.similarityScore));

      return results.take(limit).toList();
    });
  }

  // ===== バッチ操作 =====

  @override
  Future<List<String>> getMissingMemoryIds(List<String> memoryIds) async {
    return _logger.measureAsync(
      'getMissingMemoryIds(${memoryIds.length})',
      () => _db.getMissingEmbeddingMemoryIds(memoryIds),
    );
  }

  @override
  Future<int> getCount() async {
    return _logger.measureAsync(
      'getCount',
      () => _db.getMemoryEmbeddingCount(),
    );
  }

  // ===== メンテナンス =====

  @override
  Future<int> deleteOrphaned() async {
    _logger.info('Deleting orphaned embeddings');
    // Get all memo IDs first, then delete embeddings not in that set
    // This is a simplified implementation - production should use JOIN
    return 0; // TODO: Implement when needed
  }

  // ===== ヘルパー =====

  /// Compute cosine similarity between two vectors
  double _cosineSimilarity(List<double> a, List<double> b) {
    if (a.length != b.length) {
      _logger.warning(
        'Vector dimension mismatch',
        data: {'aLength': a.length, 'bLength': b.length},
      );
      return 0;
    }

    var dotProduct = 0.0;
    var normA = 0.0;
    var normB = 0.0;

    for (var i = 0; i < a.length; i++) {
      dotProduct += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }

    if (normA == 0 || normB == 0) return 0;

    return dotProduct / (_sqrt(normA) * _sqrt(normB));
  }

  /// Square root function for cosine similarity calculation
  double _sqrt(double x) {
    if (x <= 0) return 0;
    var guess = x / 2;
    for (var i = 0; i < 20; i++) {
      guess = (guess + x / guess) / 2;
    }
    return guess;
  }
}
