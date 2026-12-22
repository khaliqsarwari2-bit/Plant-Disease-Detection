import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'chat_cubit.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text;
    if (text.trim().isEmpty) return;
    _controller.clear();
    context.read<ChatCubit>().send(text);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
            _scrollController.position.maxScrollExtent + 120,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('FarmAssist AI'), actions: [
        IconButton(
            tooltip: 'Clear conversation',
            onPressed: () => context.read<ChatCubit>().clear(),
            icon: const Icon(Icons.delete_outline)),
      ]),
      body: Column(children: [
        Expanded(
            child: BlocBuilder<ChatCubit, ChatState>(builder: (context, state) {
          if (state.messages.isEmpty) {
            return Center(
                child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Lottie.asset('lottie/farmer_man.lottie',
                            height: 300, width: 300),
                        // Icon(Icons.agriculture,
                        //     size: 58, color: Color(0xFF12B981)),
                        SizedBox(height: 16),
                        Text('Your agricultural assistant',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text(
                            'Ask about crops, soil, irrigation, pests, planting schedules, or farm management.',
                            textAlign: TextAlign.center),
                      ],
                    )));
          }
          return ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: state.messages.length + (state.isSending ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == state.messages.length) {
                  return const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator()));
                }
                final message = state.messages[index];
                return Align(
                    alignment: message.isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(14),
                      constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * .82),
                      decoration: BoxDecoration(
                          color: message.isUser
                              ? const Color(0xFFDDF5E9)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(16)),
                      child: SelectableText(message.content),
                    ));
              });
        })),
        BlocBuilder<ChatCubit, ChatState>(
            builder: (context, state) => Column(children: [
                  if (state.error != null)
                    Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        child: Text(state.error!,
                            style: const TextStyle(color: Colors.red))),
                  SafeArea(
                      top: false,
                      child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                          child: Row(children: [
                            Expanded(
                                child: TextField(
                                    controller: _controller,
                                    minLines: 1,
                                    maxLines: 5,
                                    onSubmitted: (_) => _send(),
                                    decoration: const InputDecoration(
                                        hintText: 'Ask FarmAssist...',
                                        border: OutlineInputBorder()))),
                            const SizedBox(width: 8),
                            IconButton.filled(
                                onPressed: state.isSending ? null : _send,
                                icon: const Icon(Icons.send)),
                          ]))),
                ])),
      ]),
    );
  }
}
