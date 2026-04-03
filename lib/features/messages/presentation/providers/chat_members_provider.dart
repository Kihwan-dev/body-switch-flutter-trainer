import "package:flutter_riverpod/flutter_riverpod.dart";

import "chat_members_notifier.dart";
import "chat_members_state.dart";

final chatMembersProvider = NotifierProvider<ChatMembersNotifier, ChatMembersState>(
  ChatMembersNotifier.new,
);
