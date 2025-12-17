import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ScreenC extends StatefulWidget {
  const ScreenC({super.key});

  @override
  State<ScreenC> createState() => _ScreenCState();
}

class _ScreenCState extends State<ScreenC> {
  final TextEditingController _phraseController = TextEditingController();
  final TextEditingController _hashtagsController = TextEditingController();
  final FocusNode _phraseFocusNode = FocusNode();
  final FocusNode _hashtagsFocusNode = FocusNode();
  final Set<String> _manualHashtags = {};

  static Color _getHashtagColor(String hashtag) {
    final hash = hashtag.hashCode;
    final hue = (hash % 360).abs().toDouble();
    final saturation = 0.7 + (hash % 20) / 100.0;
    final lightness = 0.5 + (hash % 20) / 100.0;
    return HSLColor.fromAHSL(1.0, hue, saturation, lightness).toColor();
  }

  @override
  void initState() {
    super.initState();
    _phraseController.addListener(_extractAndUpdateHashtags);
    _hashtagsController.addListener(_onHashtagsManualInput);
  }

  @override
  void dispose() {
    _phraseController.removeListener(_extractAndUpdateHashtags);
    _hashtagsController.removeListener(_onHashtagsManualInput);
    _phraseController.dispose();
    _hashtagsController.dispose();
    _phraseFocusNode.dispose();
    _hashtagsFocusNode.dispose();
    super.dispose();
  }

  void _onHashtagsManualInput() {
    if (_hashtagsFocusNode.hasFocus) {
      final manualTags = _hashtagsController.text
          .split(' ')
          .where((tag) => tag.isNotEmpty && tag.startsWith('#'))
          .toSet();
      _manualHashtags.clear();
      _manualHashtags.addAll(manualTags);
    }
  }

  void _extractAndUpdateHashtags() {
    if (_hashtagsFocusNode.hasFocus) return;
    final phraseText = _phraseController.text;
    final extractedHashtags = _extractHashtags(phraseText);
    final allHashtags = {...extractedHashtags, ..._manualHashtags};
    if (allHashtags.isNotEmpty) {
      _hashtagsController.text = allHashtags.join(' ');
    } else {
      _hashtagsController.text = '';
    }
  }

  Set<String> _extractHashtags(String text) {
    final hashtagRegex = RegExp(r'#([a-zA-Z0-9_]+)', caseSensitive: false);
    final matches = hashtagRegex.allMatches(text);
    return matches.map((match) => match.group(0)!).toSet();
  }

  List<TextSpan> _buildHighlightedPhrase() {
    final text = _phraseController.text;
    if (text.isEmpty) {
      return [const TextSpan(text: '')];
    }

    final regex = RegExp(r'(#([a-zA-Z0-9_]+))');
    final matches = regex.allMatches(text);

    if (matches.isEmpty) {
      return [TextSpan(text: text)];
    }

    final spans = <TextSpan>[];
    int currentIndex = 0;

    for (final match in matches) {
      if (match.start > currentIndex) {
        spans.add(TextSpan(
          text: text.substring(currentIndex, match.start),
          style: const TextStyle(color: Colors.black),
        ));
      }

      final hashtag = match.group(0)!;
      spans.add(TextSpan(
        text: hashtag,
        style: const TextStyle(
          color: Colors.blue,
          fontWeight: FontWeight.bold,
        ),
      ));

      currentIndex = match.end;
    }

    if (currentIndex < text.length) {
      spans.add(TextSpan(
        text: text.substring(currentIndex),
        style: const TextStyle(color: Colors.black),
      ));
    }

    return spans;
  }

  void _onSubmit() {
    final phrase = _phraseController.text.trim();
    final hashtags = _hashtagsController.text.trim();

    if (phrase.isEmpty) {
      _showSnackBar('Please enter a phrase');
      return;
    }

    final data = {
      'phrase': phrase,
      'hashtags': hashtags,
    };

    context.go('/screen-b', extra: data);
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hashtagList = _hashtagsController.text
        .split(' ')
        .where((tag) => tag.isNotEmpty && tag.startsWith('#'))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Screen C'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primaryContainer.withOpacity(0.1),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Phrase',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 12),

              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Stack(
                    children: [
                      TextField(
                        controller: _phraseController,
                        focusNode: _phraseFocusNode,
                        maxLines: 4,
                        minLines: 3,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          height: 1.5,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Type your phrase here... Hashtags will be highlighted.',
                          hintStyle: TextStyle(
                            color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.6),
                          ),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),

                      if (_phraseController.text.isNotEmpty && !_phraseFocusNode.hasFocus)
                        IgnorePointer(
                          child: RichText(
                            text: TextSpan(
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                height: 1.5,
                                color: Colors.transparent, // Make base text transparent
                              ),
                              children: _buildHighlightedPhrase(),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              Text(
                'Hashtags',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _hashtagsController,
                focusNode: _hashtagsFocusNode,
                decoration: InputDecoration(
                  hintText: 'Hashtags will auto-populate from phrase. You can also add more here...',
                  hintStyle: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant.withOpacity(0.6),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: Theme.of(context).colorScheme.secondary,
                      width: 2,
                    ),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).colorScheme.surface,
                ),
                onChanged: (_) => setState(() {}),
              ),

              if (hashtagList.isNotEmpty) ...[
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: hashtagList.asMap().entries.map((entry) {
                    final index = entry.key;
                    final hashtag = entry.value;
                    final color = _getHashtagColor(hashtag);

                    return Chip(
                      label: Text(
                        hashtag,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      backgroundColor: color,
                      elevation: 2,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    );
                  }).toList(),
                ),
              ],

              const Spacer(),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _onSubmit,
                  icon: const Icon(Icons.send, size: 24),
                  label: const Text(
                    'Submit',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}