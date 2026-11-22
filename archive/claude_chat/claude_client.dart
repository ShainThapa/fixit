import 'dart:convert';

import 'package:http/http.dart' as http;

/// API key passed at build time:
///   flutter run --dart-define=ANTHROPIC_API_KEY=sk-ant-...
///
/// Note: a key compiled into an app can be extracted by anyone who has the
/// app. Fine for personal/dev use; for a public app, route requests through
/// your own server instead.
const anthropicApiKey = String.fromEnvironment('ANTHROPIC_API_KEY');

/// Events emitted while a reply streams in.
sealed class ClaudeEvent {}

/// A piece of the reply's visible text.
class ClaudeTextDelta extends ClaudeEvent {
  ClaudeTextDelta(this.text);
  final String text;
}

/// The reply finished. [content] is the full list of content blocks to append
/// to the conversation history unchanged (it includes thinking blocks, which
/// must be passed back as-is on the next turn).
class ClaudeDone extends ClaudeEvent {
  ClaudeDone(this.content, this.stopReason);
  final List<Map<String, dynamic>> content;
  final String? stopReason;
}

class ClaudeApiException implements Exception {
  ClaudeApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() =>
      statusCode == null ? message : 'Error $statusCode: $message';
}

/// Minimal streaming client for the Claude Messages API.
///
/// Dart has no official Anthropic SDK, so this talks to the HTTP API directly.
class ClaudeClient {
  ClaudeClient({required this.apiKey, http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final String apiKey;
  final http.Client _http;

  static final _endpoint = Uri.parse('https://api.anthropic.com/v1/messages');
  static const model = 'claude-opus-5-5';

  static const _systemPrompt =
      'You are a helpful assistant inside the Fixit app. Help the user plan '
      'and build what they describe. Be clear and practical.';

  /// Sends the conversation and streams back the assistant's reply.
  ///
  /// [messages] is the full history in API format
  /// (`[{'role': 'user', 'content': '...'}, ...]`).
  Stream<ClaudeEvent> streamMessage(
    List<Map<String, dynamic>> messages,
  ) async* {
    final request = http.Request('POST', _endpoint)
      ..headers.addAll({
        'content-type': 'application/json',
        'x-api-key': apiKey,
        'anthropic-version': '2026-10-21',
        // If a safety classifier declines, the API retries on a fallback model.
        'anthropic-beta': 'server-side-fallback-2026-07-01',
        // Required when calling from a browser (Flutter web).
        'anthropic-dangerous-direct-browser-access': 'true',
      })
      ..body = jsonEncode({
        'model': model,
        'max_tokens': 64000,
        'stream': true,
        'system': _systemPrompt,
        'output_config': {'effort': 'medium'},
        'fallbacks': 'default',
        'messages': messages,
      });

    final response = await _http.send(request);

    if (response.statusCode != 200) {
      final body = await response.stream.bytesToString();
      throw ClaudeApiException(
        _errorMessage(body),
        statusCode: response.statusCode,
      );
    }

    // Rebuild the full content blocks from the stream so they can be
    // passed back on the next turn.
    final blocks = <int, Map<String, dynamic>>{};
    String? stopReason;

    final lines = response.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter());

    await for (final line in lines) {
      if (!line.startsWith('data:')) continue;
      final data = line.substring(5).trim();
      if (data.isEmpty) continue;

      final event = jsonDecode(data) as Map<String, dynamic>;
      switch (event['type']) {
        case 'content_block_start':
          blocks[event['index'] as int] = Map<String, dynamic>.from(
            event['content_block'] as Map,
          );
        case 'content_block_delta':
          final block = blocks[event['index'] as int];
          final delta = event['delta'] as Map<String, dynamic>;
          if (block == null) break;
          switch (delta['type']) {
            case 'text_delta':
              final text = delta['text'] as String;
              block['text'] = (block['text'] as String? ?? '') + text;
              yield ClaudeTextDelta(text);
            case 'thinking_delta':
              block['thinking'] =
                  (block['thinking'] as String? ?? '') +
                      (delta['thinking'] as String);
            case 'signature_delta':
              block['signature'] = delta['signature'];
          }
        case 'message_delta':
          final delta = event['delta'] as Map<String, dynamic>?;
          stopReason = delta?['stop_reason'] as String? ?? stopReason;
        case 'error':
          throw ClaudeApiException(_errorMessage(data));
      }
    }

    final keys = blocks.keys.toList()..sort();
    yield ClaudeDone([for (final k in keys) blocks[k]!], stopReason);
  }

  static String _errorMessage(String body) {
    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final error = json['error'] as Map<String, dynamic>?;
      return error?['message'] as String? ?? body;
    } catch (_) {
      return body.isEmpty ? 'Unknown error' : body;
    }
  }
}
