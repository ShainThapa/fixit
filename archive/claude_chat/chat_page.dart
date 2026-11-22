
import 'package:flutter/material.dart';

import '../services/claude_client.dart';

class _ChatMessage {
  _ChatMessage({required this.fromUser, this.text = ''});
  final bool fromUser;
  String text;

  /// Extra status shown under a reply (errors, refusals, cut-offs).
  String? note;
}

/// A page where you type a prompt and Claude replies, streaming live.
class ChatPage extends StatefulWidget {
  const ChatPage({super.key, this.client});

  /// Injected for tests; defaults to a real client using [anthropicApiKey].
  final ClaudeClient? client;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late final ClaudeClient _client =
      widget.client ?? ClaudeClient(apiKey: anthropicApiKey);

  final _input = TextEditingController();
  final _scroll = ScrollController();

  /// Conversation in API format, sent on every request.
  final List<Map<String, dynamic>> _history = [];

  /// What's shown on screen.
  final List<_ChatMessage> _messages = [];

  bool _sending = false;
  StreamSubscription<ClaudeEvent>? _subscription;

  static const _examples = [
    'Plan a to-do app with reminders',
    'Design a landing page for my bakery',
    'Build a habit tracker with streaks',
  ];

  bool get _hasKey => widget.client != null || anthropicApiKey.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _input.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? preset]) {
    final prompt = (preset ?? _input.text).trim();
    if (prompt.isEmpty || _sending || !_hasKey) return;

    final userMessage = _ChatMessage(fromUser: true, text: prompt);
    final reply = _ChatMessage(fromUser: false);
    final userTurn = {'role': 'user', 'content': prompt};

    setState(() {
      _input.clear();
      _sending = true;
      _messages.addAll([userMessage, reply]);
    });
    _scrollToBottom();

    _subscription = _client.streamMessage([..._history, userTurn]).listen(
      (event) {
        switch (event) {
          case ClaudeTextDelta(:final text):
            setState(() => reply.text += text);
            _scrollToBottom();
          case ClaudeDone(:final content, :final stopReason):
            // Only commit to history once the turn succeeded.
            _history
              ..add(userTurn)
              ..add({'role': 'assistant', 'content': content});
            setState(() {
              reply.note = switch (stopReason) {
                'refusal' => 'Claude declined to answer this request.',
                'max_tokens' => 'Reply was cut off (length limit reached).',
                _ => null,
              };
            });
        }
      },
      onError: (Object error) {
        if (!mounted) return;
        setState(() {
          // Drop the failed turn and put the prompt back so it can be retried.
          _messages.removeRange(_messages.length - 2, _messages.length);
          _input.text = prompt;
          _sending = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      },
      onDone: () {
        if (mounted) setState(() => _sending = false);
      },
      cancelOnError: true,
    );
  }

  void _newChat() {
    _subscription?.cancel();
    setState(() {
      _history.clear();
      _messages.clear();
      _sending = false;
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fixit'),
        actions: [
          if (_messages.isNotEmpty)
            IconButton(
              tooltip: 'New chat',
              icon: const Icon(Icons.add_comment_outlined),
              onPressed: _newChat,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            if (!_hasKey) const _MissingKeyBanner(),
            Expanded(
              child: _messages.isEmpty
                  ? _EmptyState(examples: _examples, onPick: _send)
                  : ListView.builder(
                      controller: _scroll,
                      padding: const EdgeInsets.all(16),
                      itemCount: _messages.length,
                      itemBuilder: (context, i) => _Bubble(
                        message: _messages[i],
                        loading: _sending &&
                            i == _messages.length - 1 &&
                            _messages[i].text.isEmpty,
                      ),
                    ),
            ),
            _Composer(
              controller: _input,
              enabled: _hasKey,
              canSend: _hasKey && !_sending && _input.text.trim().isNotEmpty,
              onSend: _send,
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.examples, required this.onPick});
  final List<String> examples;
  final void Function(String) onPick;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_awesome, size: 48, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'What do you want to build?',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Type a prompt below and Claude will help you build it.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final e in examples)
                  ActionChip(label: Text(e), onPressed: () => onPick(e)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message, required this.loading});
  final _ChatMessage message;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final fromUser = message.fromUser;

    return Align(
      alignment: fromUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: fromUser
                ? colors.primaryContainer
                : colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SelectableText(message.text),
                    if (message.note != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        message.note!,
                        style: TextStyle(
                          color: colors.error,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.enabled,
    required this.canSend,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool enabled;
  final bool canSend;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              minLines: 1,
              maxLines: 6,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              decoration: InputDecoration(
                hintText: 'Give Claude a prompt...',
                filled: true,
                fillColor: colors.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: 'Send',
            onPressed: canSend ? onSend : null,
            icon: const Icon(Icons.arrow_upward),
          ),
        ],
      ),
    );
  }
}

class _MissingKeyBanner extends StatelessWidget {
  const _MissingKeyBanner();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      color: colors.errorContainer,
      padding: const EdgeInsets.all(12),
      child: Text(
        'No API key set. Run the app with:\n'
        'flutter run --dart-define=ANTHROPIC_API_KEY=your-key',
        style: TextStyle(color: colors.onErrorContainer),
      ),
    );
  }
}
