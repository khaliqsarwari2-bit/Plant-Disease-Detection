import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/ai_chat_repository.dart';
import '../domain/chat_message.dart';

class ChatState {
  const ChatState(
      {this.messages = const [], this.isSending = false, this.error});
  final List<ChatMessage> messages;
  final bool isSending;
  final String? error;
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit(this._repository) : super(const ChatState());
  final AiChatRepository _repository;

  Future<void> send(String text) async {
    final prompt = text.trim();
    if (prompt.isEmpty || state.isSending) return;
    final userMessage =
        ChatMessage(role: 'user', content: prompt, createdAt: DateTime.now());
    final previous = state.messages;
    emit(ChatState(messages: [...previous, userMessage], isSending: true));
    try {
      final answer = await _repository.sendMessage(previous, prompt);
      emit(ChatState(messages: [
        ...previous,
        userMessage,
        ChatMessage(
            role: 'assistant', content: answer, createdAt: DateTime.now())
      ]));
    } catch (error) {
      emit(ChatState(
          messages: [...previous, userMessage],
          error: error.toString().replaceFirst('Exception: ', '')));
    }
  }

  void clear() => emit(const ChatState());
}
