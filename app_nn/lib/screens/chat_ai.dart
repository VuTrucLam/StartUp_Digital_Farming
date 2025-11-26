import 'package:flutter/material.dart';
import '../service/api_service.dart';

class ChatAIPage extends StatefulWidget {
  const ChatAIPage({super.key});

  @override
  State<ChatAIPage> createState() => _ChatAIPageState();
}

class _ChatAIPageState extends State<ChatAIPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ApiService api = ApiService();
  bool _isLoading = false;

  final List<Map<String, String>> messages = [
    {
      "sender": "ai",
      "text":
          "Xin chào! Tôi là trợ lý AI chuyên tư vấn cà phê. Bạn cần hỗ trợ gì hôm nay?"
    },
  ];

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      messages.add({"sender": "user", "text": text});
      _isLoading = true;
    });

    _controller.clear();
    _scrollToBottom();

    try {
      final answer = await api.askAI(text);
      setState(() {
        messages.add({"sender": "ai", "text": answer});
      });
    } catch (e) {
      setState(() {
        messages.add({"sender": "ai", "text": "❌ Lỗi khi gọi API: $e"});
      });
    }

    setState(() => _isLoading = false);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget buildMessage(String sender, String text) {
    bool isAI = sender == "ai";
    return Align(
      alignment: isAI ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isAI ? Colors.white : const Color(0xFFE0F7E9), // xanh nhạt
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isAI ? Colors.grey[300]! : const Color(0xFF16B73C),
          ),
        ),
        child: Text(text, style: const TextStyle(fontSize: 14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF16B73C);

    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            // HEADER MÀU XANH LÁ
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(color: green),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.support_agent, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Trợ Lý AI Cà Phê",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                      Row(
                        children: [
                          const Text(
                            "Chuyên gia tư vấn 24/7",
                            style: TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(50),
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),

            // NỘI DUNG CHAT
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(12),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return buildMessage(
                    messages[index]["sender"]!,
                    messages[index]["text"]!,
                  );
                },
              ),
            ),

            // THANH NHẬP + GỢI Ý
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey[300]!)),
              ),
              child: Column(
                children: [
                  // THANH NHẬP TIN NHẮN
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          onSubmitted: (_) =>
                              _isLoading ? null : sendMessage(_controller.text),
                          decoration: const InputDecoration(
                            hintText: "Hỏi về chăm sóc cà phê...",
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.circular(30)),
                              borderSide: BorderSide.none,
                            ),
                            filled: true,
                            fillColor: Color(0xFFF3F3F3),
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 16),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap:
                            _isLoading ? null : () => sendMessage(_controller.text),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: green,
                            shape: BoxShape.circle,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.send,
                                  color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // NÚT GỢI Ý
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _quickButton("Bệnh cây"),
                      _quickButton("Tưới nước"),
                      _quickButton("Bón phân"),
                      _quickButton("Chọn giống"),
                      _quickButton("Thời điểm hạ"),
                    ],
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _quickButton(String text) {
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        backgroundColor: Colors.white,
        side: const BorderSide(color: Color(0xFF16B73C)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      onPressed: () {
        if (!_isLoading) sendMessage(text);
      },
      child: Text(
        text,
        style: const TextStyle(fontSize: 13, color: Color(0xFF16B73C)),
      ),
    );
  }
}
