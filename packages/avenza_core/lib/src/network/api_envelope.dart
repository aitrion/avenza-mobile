import 'package:flutter/foundation.dart';

/// A decoded JSON object.
typedef JsonMap = Map<String, Object?>;

/// Decodes a model from a JSON object. Must throw [FormatException] when
/// required fields are missing or have the wrong type, and must ignore
/// unknown fields (the API is additive within v1).
typedef JsonDecoder<T> = T Function(JsonMap json);

/// Offset pagination metadata: `meta` in list responses.
@immutable
class PageMeta {
  /// Creates page metadata.
  const new({
    required this.page,
    required this.pageSize,
    required this.totalItems,
    required this.totalPages,
  });

  /// Decodes `meta`. Throws [FormatException] when it is invalid.
  factory fromJson(JsonMap json) {
    if (json case {
      'page': final int page,
      'pageSize': final int pageSize,
      'totalItems': final int totalItems,
      'totalPages': final int totalPages,
    }) {
      return PageMeta(
        page: page,
        pageSize: pageSize,
        totalItems: totalItems,
        totalPages: totalPages,
      );
    }
    throw const FormatException('Invalid page meta.');
  }

  /// 1-based page number.
  final int page;

  /// Items per page.
  final int pageSize;

  /// Total items across all pages.
  final int totalItems;

  /// Total number of pages.
  final int totalPages;

  /// Whether a later page exists.
  bool get hasNextPage => page < totalPages;
}

/// One page of a list response: `{"data": [...], "meta": {...}}`.
@immutable
class Paged<T> {
  /// Creates a page.
  const new({required this.items, required this.meta});

  /// Items on this page.
  final List<T> items;

  /// Pagination metadata.
  final PageMeta meta;
}

/// Decodes the `data` object of a success envelope `{"data": {...}}`.
///
/// Throws [FormatException] when [body] is not a success envelope.
T decodeDataEnvelope<T>(Object? body, JsonDecoder<T> decode) {
  if (body case {'data': final JsonMap data}) return decode(data);
  throw const FormatException('Expected {"data": {...}}.');
}

/// Decodes a list envelope `{"data": [...], "meta": {...}}`.
///
/// Throws [FormatException] when [body] is not a list envelope or an item is
/// not a JSON object.
Paged<T> decodePagedEnvelope<T>(Object? body, JsonDecoder<T> decode) {
  if (body case {
    'data': final List<Object?> data,
    'meta': final JsonMap meta,
  }) {
    final items = [
      for (final item in data)
        if (item is JsonMap)
          decode(item)
        else
          throw const FormatException('List item is not an object.'),
    ];
    return Paged(items: items, meta: PageMeta.fromJson(meta));
  }
  throw const FormatException('Expected {"data": [...], "meta": {...}}.');
}
