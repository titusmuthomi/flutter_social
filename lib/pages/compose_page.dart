import 'package:flutter/material.dart';

import '../controller.dart';
import '../models.dart';
import '../widgets.dart';

class ComposePage extends StatefulWidget {
  const ComposePage({super.key, required this.controller});

  final SocialController controller;

  @override
  State<ComposePage> createState() => _ComposePageState();
}

class _ComposePageState extends State<ComposePage> {
  final TextEditingController _text = TextEditingController();
  int _imageIndex = -1;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  PostImage? get _image => _imageIndex < 0 ? null : kImagePalette[_imageIndex];

  bool get _canPost {
    final t = _text.text.trim();
    return (t.isNotEmpty || _image != null) && t.length <= kMaxPostLength;
  }

  void _post() {
    if (widget.controller.addPost(_text.text, image: _image)) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final length = _text.text.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('New post'),
        actions: <Widget>[
          TextButton(
            key: const ValueKey('post_button'),
            onPressed: _canPost ? _post : null,
            child: const Text('Post', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            key: const ValueKey('compose_field'),
            controller: _text,
            autofocus: true,
            maxLines: 5,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: "What's happening?",
              border: OutlineInputBorder(),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '$length/$kMaxPostLength',
              style: TextStyle(
                  color: length > kMaxPostLength ? Colors.red : Colors.grey),
            ),
          ),
          const SizedBox(height: 8),
          if (_image != null) ...<Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: PostImageView(image: _image!),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: <Widget>[
              OutlinedButton.icon(
                key: const ValueKey('add_photo'),
                onPressed: () => setState(() =>
                    _imageIndex = (_imageIndex + 1) % kImagePalette.length),
                icon: const Icon(Icons.image),
                label: Text(_image == null ? 'Add photo' : 'Change photo'),
              ),
              const SizedBox(width: 8),
              if (_image != null)
                TextButton(
                  key: const ValueKey('remove_photo'),
                  onPressed: () => setState(() => _imageIndex = -1),
                  child: const Text('Remove'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
