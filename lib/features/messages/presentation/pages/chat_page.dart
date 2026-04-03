import "package:body_switch_flutter_trainer/features/messages/presentation/providers/chat_thread_notifier.dart";
import "package:body_switch_flutter_trainer/features/messages/presentation/providers/chat_thread_state.dart";
import "package:flutter/material.dart";
import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:intl/intl.dart";

import "../../../../core/theme/app_colors.dart";
import "../../../../core/utils/app_toast.dart";
import "../../../auth/presentation/providers/auth_session_provider.dart";
import "../../../auth/presentation/providers/auth_session_state.dart";
import "../../domain/entities/chat_entity.dart";
import "../providers/chat_thread_provider.dart";

class ChatPage extends ConsumerStatefulWidget {
  final int memberUserId;
  final String memberName;

  const ChatPage({
    super.key,
    required this.memberUserId,
    required this.memberName,
  });

  @override
  ConsumerState<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends ConsumerState<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _didInitialScroll = false;

  String _msgKey(ChatMessageEntity m) {
    return "${m.chatMessageId ?? ""}|${m.senderId ?? ""}|${m.recipientId ?? ""}|${m.sentDateTime}|${m.content}";
  }

  void _scrollToBottom({bool animated = false, bool settleTwice = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      final target = _scrollController.position.maxScrollExtent;

      if (animated) {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
        );
      } else {
        _scrollController.jumpTo(target);
      }

      if (!settleTwice) return;

      // 2프레임 보정: 첫 점프 이후 레이아웃 변화로 extent가 늘어나는 케이스 대응
      WidgetsBinding.instance.addPostFrameCallback((__) {
        if (!_scrollController.hasClients) return;
        final target2 = _scrollController.position.maxScrollExtent;
        _scrollController.jumpTo(target2);
      });
    });
  }

  String _formatClockKorean(String raw) {
    if (raw.trim().isEmpty) return "";
    try {
      final normalized = raw.replaceAll("T", " ").split(".").first;
      final parts = normalized.split(" ");
      final timePart = (parts.length > 1) ? parts.last : "00:00";
      final hhmm = timePart.split(":").take(2).toList();
      final hh = int.tryParse(hhmm[0]) ?? 0;
      final mm = (hhmm.length > 1) ? hhmm[1] : "00";

      if (hh == 0) return "오전 12:$mm";
      if (hh < 10) return "오전 0$hh:$mm";
      if (hh < 12) return "오전 $hh:$mm";
      if (hh == 12 && mm != "00") return "오후 12:$mm";
      if (hh == 12) return "오전 12:$mm";

      final pm = hh - 12;
      if (pm < 10) return "오후 0$pm:$mm";
      return "오후 $pm:$mm";
    } catch (_) {
      return raw;
    }
  }

  String _formatDateChip(String raw) {
    if (raw.trim().isEmpty) return "";
    try {
      final normalized = raw.replaceAll("T", " ").split(".").first;
      final datePart = normalized.split(" ").first;
      final dt = DateTime.tryParse("$datePart 00:00") ?? DateTime.now();
      final week = DateFormat("E", "ko_KR").format(dt);
      return "${datePart.replaceAll("-", ".")} $week";
    } catch (_) {
      return raw;
    }
  }

  String _extractDatePart(String raw) {
    final v = raw.trim();
    if (v.isEmpty) return "";

    final normalized = v.replaceAll("T", " ").split(".").first;
    final parts = normalized.split(" ");
    return parts.isNotEmpty ? parts.first : "";
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onRefresh(ChatThreadNotifier notifier) async {
    if (!_scrollController.hasClients) {
      await notifier.fetchMore();
      return;
    }

    final beforeMax = _scrollController.position.maxScrollExtent;
    final beforeOffset = _scrollController.offset;

    await notifier.fetchMore();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final afterMax = _scrollController.position.maxScrollExtent;
      final diff = afterMax - beforeMax;
      final target = beforeOffset + diff;
      if (target >= 0 && target <= _scrollController.position.maxScrollExtent) {
        _scrollController.jumpTo(target);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ChatThreadState>(
      chatThreadProvider(widget.memberUserId),
      (prev, next) {
        if (next.errorMessage != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            showAppToast(context, next.errorMessage!);
          });
        }

        final prevLoading = prev?.isLoading ?? true;
        if (prevLoading && !next.isLoading) {
          _didInitialScroll = true;
          _scrollToBottom(settleTwice: true);
          return;
        }

        final prevMsgs = prev?.messages ?? const <ChatMessageEntity>[];
        final nextMsgs = next.messages;

        if (nextMsgs.length <= prevMsgs.length) return;

        if (prevMsgs.isEmpty && nextMsgs.isNotEmpty) {
          _didInitialScroll = true;
          _scrollToBottom(settleTwice: true);
          return;
        }

        final prevFirst = _msgKey(prevMsgs.first);
        final nextFirst = _msgKey(nextMsgs.first);

        final isPrepended = (prevFirst != nextFirst);
        if (!isPrepended) {
          _scrollToBottom(animated: true);
        }
      },
    );

    final state = ref.watch(chatThreadProvider(widget.memberUserId));

    if (!_didInitialScroll && !state.isLoading && state.messages.isNotEmpty) {
      _didInitialScroll = true;
      _scrollToBottom(settleTwice: true);
    }

    final notifier = ref.read(chatThreadProvider(widget.memberUserId).notifier);

    final authState = ref.watch(authSessionProvider);
    final myUserId = (authState is AuthAuthenticated) ? authState.session.userId : null;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: Text(
          widget.memberName,
          style: const TextStyle(
            color: AppColors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.black),
      ),
      body: Column(
        children: [
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: () => _onRefresh(notifier),
                    child: ListView.builder(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                      itemCount: state.messages.length,
                      itemBuilder: (context, index) {
                        final m = state.messages[index];
                        final prev = (index > 0) ? state.messages[index - 1] : null;

                        final currentDate = _extractDatePart(m.sentDateTime);
                        final prevDate = (prev == null) ? "" : _extractDatePart(prev.sentDateTime);

                        final showDateChip = (prev == null) || (currentDate != prevDate);
                        final senderId = m.senderId;
                        final isMine = (myUserId != null && senderId != null) ? (senderId == myUserId) : false;

                        return Column(
                          children: [
                            if (showDateChip && currentDate.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: AppColors.colorE8),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    _formatDateChip(currentDate),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.color94,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            _ChatBubble(
                              isMine: isMine,
                              memberName: widget.memberName,
                              message: m,
                              clockText: _formatClockKorean(m.sentDateTime),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
          ),
          _buildInput(context, notifier),
        ],
      ),
    );
  }

  Widget _buildInput(BuildContext context, ChatThreadNotifier notifier) {
    final canSend = _messageController.text.trim().isNotEmpty;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        decoration: const BoxDecoration(
          color: AppColors.white,
          border: Border(top: BorderSide(color: AppColors.colorF1)),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "메세지를 입력하세요",
                  filled: true,
                  fillColor: AppColors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: canSend
                  ? () async {
                      final text = _messageController.text;
                      _messageController.clear();
                      setState(() {});
                      await notifier.send(text);
                    }
                  : null,
              child: SvgPicture.asset(
                "assets/icons/ic_send_message.svg",
                width: 30,
                height: 30,
                colorFilter: ColorFilter.mode(
                  canSend ? AppColors.primary : AppColors.grey100,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  final bool isMine;
  final String memberName;
  final ChatMessageEntity message;
  final String clockText;

  const _ChatBubble({
    required this.isMine,
    required this.memberName,
    required this.message,
    required this.clockText,
  });

  @override
  Widget build(BuildContext context) {
    if (isMine) {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 240),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SelectableText(
                    message.content,
                    style: const TextStyle(
                      color: AppColors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                clockText,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.color94,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipOval(
              child: SizedBox(
                width: 40,
                height: 40,
                child: (message.senderProfileImage != null && message.senderProfileImage!.isNotEmpty)
                    ? Image.network(
                        message.senderProfileImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) {
                          return Image.asset(
                            "assets/images/ic_profile_def.png",
                            fit: BoxFit.cover,
                          );
                        },
                      )
                    : Image.asset(
                        "assets/images/ic_profile_def.png",
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    memberName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.black,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    constraints: const BoxConstraints(maxWidth: 240),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      border: Border.all(color: AppColors.colorE8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SelectableText(
                      message.content,
                      style: const TextStyle(
                        color: AppColors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 48),
          child: Text(
            clockText,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.color94,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
