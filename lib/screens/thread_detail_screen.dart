import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/community_comment_model.dart';
import '../models/community_thread_model.dart';
import '../providers/auth_provider.dart';
import '../providers/community_provider.dart';
import '../providers/user_provider.dart';

class ThreadDetailScreen extends StatefulWidget {
  final CommunityThreadModel thread;
  final String communityId;

  const ThreadDetailScreen({
    super.key,
    required this.thread,
    required this.communityId,
  });

  @override
  State<ThreadDetailScreen> createState() => _ThreadDetailScreenState();
}

class _ThreadDetailScreenState extends State<ThreadDetailScreen> {
  final _commentC = TextEditingController();
  List<CommunityCommentModel> _comments = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadComments();
  }

  @override
  void dispose() {
    _commentC.dispose();
    super.dispose();
  }

  Future<void> _loadComments() async {
    final prov = context.read<CommunityProvider>();
    final comments = await prov.getComments(widget.thread.id);
    if (mounted) {
      setState(() {
        _comments = comments;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    final communityProv = context.watch<CommunityProvider>();
    final theme = Theme.of(context);

    final community = communityProv.communities
        .where((c) => c.id == widget.communityId)
        .firstOrNull;
    final isMember = community != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.thread.title,
            maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.thread.title,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(
                                        fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.person,
                                      size: 14,
                                      color: theme
                                          .colorScheme.onSurfaceVariant),
                                  const SizedBox(width: 4),
                                  Text(
                                    userProv.getUserName(
                                            widget.thread.userId) ??
                                        'Unknown',
                                    style: theme.textTheme.labelSmall
                                        ?.copyWith(
                                            color: theme.colorScheme
                                                .onSurfaceVariant),
                                  ),
                                  const SizedBox(width: 12),
                                  Icon(Icons.access_time,
                                      size: 14,
                                      color: theme
                                          .colorScheme.onSurfaceVariant),
                                  const SizedBox(width: 4),
                                  Text(
                                    widget.thread.createdAt,
                                    style: theme.textTheme.labelSmall
                                        ?.copyWith(
                                            color: theme.colorScheme
                                                .onSurfaceVariant),
                                  ),
                                ],
                              ),
                              const Divider(),
                              Text(
                                widget.thread.content,
                                style:
                                    theme.textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Komentar (${_comments.length})',
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      if (_comments.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'Belum ada komentar',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(
                                      color: theme.colorScheme
                                          .onSurfaceVariant),
                            ),
                          ),
                        )
                      else
                        ..._comments.map(
                          (c) => Card(
                            margin:
                                const EdgeInsets.only(bottom: 8),
                            child: Padding(
                              padding:
                                  const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        userProv.getUserName(
                                                c.userId) ??
                                            'Unknown',
                                        style: theme
                                            .textTheme.labelSmall
                                            ?.copyWith(
                                                fontWeight:
                                                    FontWeight.bold,
                                                color: theme
                                                    .colorScheme
                                                    .primary),
                                      ),
                                      const Spacer(),
                                      Text(
                                        c.createdAt,
                                        style: theme
                                            .textTheme
                                            .labelSmall
                                            ?.copyWith(
                                                color: theme
                                                    .colorScheme
                                                    .onSurfaceVariant),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(c.content,
                                      style: theme
                                          .textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (isMember)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 4,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: SafeArea(
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _commentC,
                              decoration: const InputDecoration(
                                hintText: 'Tulis komentar...',
                                border: OutlineInputBorder(),
                                contentPadding:
                                    EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 8),
                              ),
                              textInputAction:
                                  TextInputAction.send,
                              onSubmitted: (_) => _sendComment(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.send),
                            color: theme.colorScheme.primary,
                            onPressed: _sendComment,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Future<void> _sendComment() async {
    final text = _commentC.text.trim();
    if (text.isEmpty) return;

    final auth = context.read<AuthProvider>();
    await context
        .read<CommunityProvider>()
        .addComment(widget.thread.id, auth.userId, text);
    _commentC.clear();
    _loadComments();
  }
}
