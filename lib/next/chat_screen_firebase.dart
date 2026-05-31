import 'dart:io' show File;
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ChatScreenFirebase extends StatefulWidget {
  final String chatId;
  final String name;
  final String imageUrl;
  final String currentAlias; // 'user1' | 'user2' | 'user3'

  const ChatScreenFirebase({
    super.key,
    required this.chatId,
    required this.name,
    required this.imageUrl,
    required this.currentAlias,
  });

  @override
  State<ChatScreenFirebase> createState() => _ChatScreenFirebaseState();
}

class _ChatScreenFirebaseState extends State<ChatScreenFirebase> {
  final TextEditingController _controller = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  CollectionReference<Map<String, dynamic>> get _msgCol => FirebaseFirestore
      .instance
      .collection('chats')
      .doc(widget.chatId)
      .collection('messages');

  Stream<QuerySnapshot<Map<String, dynamic>>> _msgStream() {
    return _msgCol.orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> _sendText() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();

    await _msgCol.add({
      'text': text,
      'from': widget.currentAlias,
      'createdAt': FieldValue.serverTimestamp(),
    });

    await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).set(
      {
        'lastMessage': text,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<void> _sendImage() async {
    try {
      final XFile? picked =
          await _picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
      if (picked == null) return;

      final String path =
          'chat_uploads/${widget.chatId}/${DateTime.now().millisecondsSinceEpoch}_${picked.name}';

      String downloadUrl;
      if (kIsWeb) {
        final Uint8List bytes = await picked.readAsBytes();
        final task =
            await FirebaseStorage.instance.ref(path).putData(bytes, SettableMetadata(contentType: 'image/jpeg'));
        downloadUrl = await task.ref.getDownloadURL();
      } else {
        final task =
            await FirebaseStorage.instance.ref(path).putFile(File(picked.path));
        downloadUrl = await task.ref.getDownloadURL();
      }

      await _msgCol.add({
        'imageUrl': downloadUrl,
        'from': widget.currentAlias,
        'createdAt': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance.collection('chats').doc(widget.chatId).set(
        {
          'lastMessage': 'sent a photo',
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image upload failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: widget.imageUrl.isEmpty
                  ? null
                  : CachedNetworkImageProvider(widget.imageUrl),
              child: widget.imageUrl.isEmpty ? const Icon(Icons.person) : null,
            ),
            const SizedBox(width: 12),
            Text(widget.name),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _msgStream(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snap.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Center(child: Text('Say hi 👋'));
                }
                return ListView.separated(
                  reverse: true,
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final data = docs[i].data();
                    final from = (data['from'] ?? '') as String;
                    final isMe = from == widget.currentAlias;
                    final msg = (data['text'] ?? '') as String;
                    final imageUrl = (data['imageUrl'] ?? '') as String;

                    final bubble = imageUrl.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CachedNetworkImage(
                              imageUrl: imageUrl,
                              width: 220,
                              fit: BoxFit.cover,
                              placeholder: (context, url) =>
                                  const SizedBox(height: 120, width: 120, child: Center(child: CircularProgressIndicator())),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.broken_image, size: 48),
                            ),
                          )
                        : Text(
                            msg,
                            style: const TextStyle(fontSize: 16),
                          );

                    return Align(
                      alignment: isMe
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints:
                            const BoxConstraints(minWidth: 48, maxWidth: 280),
                        padding: EdgeInsets.all(imageUrl.isNotEmpty ? 6 : 10),
                        decoration: BoxDecoration(
                          color: isMe
                              ? Colors.deepPurple.shade200
                              : Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: bubble,
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Pick image',
                    icon: const Icon(Icons.image_outlined),
                    onPressed: _sendImage,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _sendText(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.send_rounded),
                    onPressed: _sendText,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
