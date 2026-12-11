import 'package:material_ui/material_ui.dart';

import 'ai_service.dart';

String buildPrompt(String question) {
  return 'You are a friendly hotel concierge for a hotel reservation app in '
      'Kota Samarahan, Sarawak. Answer in at most 4 short sentences. '
      'Do not invent prices. Question: $question';
}

class AskPage extends StatefulWidget {
  const AskPage({super.key, required this.service});

  final AiService service;

  @override
  State<AskPage> createState() => _AskPageState();
}

class _AskPageState extends State<AskPage> {
  final _formKey = GlobalKey<FormState>();
  final _question = TextEditingController();

  bool _loading = false;
  bool _waitingToRetry = false;
  String? _answer;
  String? _error;

  @override
  void dispose() {
    _question.dispose();
    super.dispose();
  }

  String? _validate(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Please type a question';
    if (text.length > 300) return 'Keep it under 300 characters';
    return null;
  }

  Future<void> _ask({bool retry = false}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _waitingToRetry = retry;
      _answer = null;
      _error = null;
    });
    try {
      if (retry) {
        await Future<void>.delayed(const Duration(seconds: 1));
        if (!mounted) return;
        setState(() => _waitingToRetry = false);
      }
      final text = await widget.service.ask(buildPrompt(_question.text.trim()));
      if (!mounted) return;
      setState(() => _answer = text);
    } on AiException catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Something went wrong. Try again.');
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _waitingToRetry = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Scaffold(
      appBar: AppBar(title: const Text('Ask the Concierge')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _question,
                minLines: 2,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Your question',
                  hintText: 'What can I do near Kota Samarahan?',
                  prefixIcon: Icon(Icons.chat_bubble_outline),
                ),
                validator: _validate,
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _loading ? null : _ask,
                child: _loading
                    ? const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          SizedBox(width: 8),
                          Text('Asking...'),
                        ],
                      )
                    : const Text('Ask'),
              ),
              if (!_loading && _answer == null && _error == null) ...[
                const SizedBox(height: 16),
                const Text('Ask a question to begin.'),
              ],
              if (_loading) ...[
                const SizedBox(height: 16),
                Text(_waitingToRetry ? 'Retrying shortly...' : 'Thinking...'),
              ],
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: TextStyle(color: errorColor)),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _loading ? null : () => _ask(retry: true),
                    child: const Text('Try again'),
                  ),
                ),
              ],
              if (_answer != null) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: SelectableText(_answer!),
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
