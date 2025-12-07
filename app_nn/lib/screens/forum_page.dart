import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:app_nn/service/api_service.dart';

class ForumPage extends StatefulWidget {
  const ForumPage({super.key});

  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  final ApiService api = ApiService();
  List posts = [];

  final TextEditingController contentCtrl = TextEditingController();
  Uint8List? pickedBytes;
  String? pickedName;
  bool isImage = false;

  String userId = "1"; // Tạm thời dùng user id cố định (anh thay đúng id login sau)

  @override
  void initState() {
    super.initState();
    loadPosts();
  }

  Future<void> loadPosts() async {
    final data = await api.getPosts();
    setState(() {
      posts = data;
    });
  }

  // ----------------- PICK MEDIA WEB ------------------
  Future<void> pickMedia() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["jpg", "jpeg", "png", "mp4", "mov"],
      withData: true,
    );

    if (result != null && result.files.single.bytes != null) {
      pickedBytes = result.files.single.bytes!;
      pickedName = result.files.single.name;

      isImage = pickedName!.endsWith(".jpg") ||
          pickedName!.endsWith(".jpeg") ||
          pickedName!.endsWith(".png");

      setState(() {});
    }
  }

  // ---------------- CREATE POST ----------------
  Future<void> createPost() async {
    String? mediaUrl;

    if (pickedBytes != null) {
      mediaUrl = await api.uploadMediaBytes(pickedBytes!, pickedName!);
    }

    await api.createPost(
      userId: userId,
      content: contentCtrl.text,
      imageUrl: isImage ? mediaUrl : null,
      videoUrl: isImage ? null : mediaUrl,
      category: "general",
    );

    pickedBytes = null;
    pickedName = null;
    contentCtrl.clear();

    loadPosts();
  }

  // ------------------- UI ---------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Diễn đàn")),
      body: Column(
        children: [
          // Ô tạo bài post
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  controller: contentCtrl,
                  decoration: const InputDecoration(
                    hintText: "Bạn đang nghĩ gì?",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                // Hiển thị ảnh/video preview
                if (pickedBytes != null)
                  Container(
                    height: 200,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.black12,
                    ),
                    child: isImage
                        ? Image.memory(pickedBytes!, fit: BoxFit.cover)
                        : const Center(child: Icon(Icons.videocam, size: 50)),
                  ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    TextButton.icon(
                      onPressed: pickMedia,
                      icon: const Icon(Icons.photo),
                      label: const Text("Chọn ảnh/video"),
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: createPost,
                      child: const Text("Đăng"),
                    )
                  ],
                ),
              ],
            ),
          ),

          const Divider(),

          // Danh sách bài post
          Expanded(
            child: ListView.builder(
              itemCount: posts.length,
              itemBuilder: (ctx, i) {
                final p = posts[i];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p["content"] ?? "", style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 8),

                        if (p["image"] != null)
                          Image.network(p["image"], height: 200, fit: BoxFit.cover),

                        if (p["video"] != null)
                          const Text("📹 Video (web chưa play – anh add player sau)"),

                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.thumb_up_alt_outlined),
                              onPressed: () async {
                                await api.toggleLike(p["_id"], userId);
                                loadPosts();
                              },
                            ),
                            Text("${p['likes']?.length ?? 0} likes"),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
