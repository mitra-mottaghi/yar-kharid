import 'package:material_ui/material_ui.dart';
import '../../core/services/api_client.dart';
import '../../core/services/chat_service.dart';
import '../../core/state/navigation.dart';
import '../../core/theme/app_colors.dart';

class _Message {
  final String text;
  final bool isUser;
  final bool isError;
  const _Message(this.text, {required this.isUser, this.isError = false});
}

const _suggestions = ['ارزان‌ترین', 'مقایسه کن', 'بهترین دوربین'];

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scroll = ScrollController();
  final List<_Message> _messages = [
    const _Message('سلام! 👋 چه کمکی می‌تونم بکنم؟', isUser: false),
  ];
  bool _typing = false;

  @override
  void initState() {
    super.initState();
    AppNav.pendingQuestion.addListener(_onPendingQuestion);
  }

  @override
  void dispose() {
    AppNav.pendingQuestion.removeListener(_onPendingQuestion);
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// وقتی از صفحه‌ی محصول سؤالی برای دستیار فرستاده می‌شود.
  void _onPendingQuestion() {
    final question = AppNav.pendingQuestion.value;
    if (question == null) return;
    AppNav.pendingQuestion.value = null;
    _send(question);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  /// تاریخچه‌ای که به سرور می‌فرستیم: بدون خوش‌آمدگویی اول و پیام‌های خطا.
  List<Map<String, String>> _history() {
    final items = _messages.skip(1).where((m) => !m.isError).toList();
    final recent =
        items.length > 20 ? items.sublist(items.length - 20) : items;
    return [
      for (final m in recent)
        {'role': m.isUser ? 'user' : 'assistant', 'content': m.text},
    ];
  }

  Future<void> _send(String text) async {
    final t = text.trim();
    if (t.isEmpty || _typing) return;

    setState(() {
      _messages.add(_Message(t, isUser: true));
      _typing = true;
    });
    _controller.clear();
    _scrollToBottom();

    String reply;
    var failed = false;
    try {
      reply = await ChatService.send(messages: _history());
    } on ApiException catch (e) {
      reply = e.message;
      failed = true;
    } catch (_) {
      reply = 'مشکلی پیش آمد، دوباره تلاش کن';
      failed = true;
    }
    if (!mounted) return;

    setState(() {
      _messages.add(_Message(reply, isUser: false, isError: failed));
      _typing = false;
    });
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_typing ? 1 : 0),
              itemBuilder: (context, i) {
                if (i == _messages.length) {
                  return const _Bubble(
                    text: 'در حال نوشتن...',
                    isUser: false,
                  );
                }
                final m = _messages[i];
                return _Bubble(text: m.text, isUser: m.isUser);
              },
            ),
          ),
          _buildSuggestions(),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: AppColors.darkGreen,
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.gold,
            child: Icon(Icons.smart_toy_rounded, color: AppColors.darkGreen),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'دستیار هوشمند یار خرید',
                style: TextStyle(
                  color: AppColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'آنلاین',
                style: TextStyle(color: AppColors.gold, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSuggestions() {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _suggestions.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          return ActionChip(
            label: Text(_suggestions[i]),
            onPressed: () => _send(_suggestions[i]),
          );
        },
      ),
    );
  }

  Widget _buildInputBar() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              onSubmitted: _send,
              decoration: InputDecoration(
                hintText: 'پیامت رو بنویس...',
                filled: true,
                fillColor: AppColors.field(context),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: AppColors.green,
            child: IconButton(
              icon: const Icon(Icons.send_rounded, color: AppColors.white),
              onPressed: () => _send(_controller.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final String text;
  final bool isUser;
  const _Bubble({required this.text, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        constraints: const BoxConstraints(maxWidth: 280),
        decoration: BoxDecoration(
          color: isUser ? AppColors.darkGreen : AppColors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isUser ? AppColors.white : Colors.black87,
          ),
        ),
      ),
    );
  }
}