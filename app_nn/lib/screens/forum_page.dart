import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import '../service/api_service.dart';

class ForumPage extends StatefulWidget {
  const ForumPage({Key? key}) : super(key: key);

  @override
  _ForumPageState createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  List<dynamic> posts = [];
  bool loading = true;
  late ApiService api;

  @override
  void initState() {
    super.initState();
    api = ApiService();
    loadPosts();
  }

  Future<void> loadPosts() async {
    setState(() => loading = true);
    posts = await api.getForumPosts();
    setState(() => loading = false);
  }

  Future<void> createTextPost(String content) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString("user_id") ?? "";
    String userName = prefs.getString("username") ?? "Người dùng";
    String avatar = prefs.getString("avatar") ?? "";

    bool ok = await api.createForumPost(
      userId: userId,
      userName: userName,
      userAvatar: avatar,
      content: content,
    );

    if (ok) await loadPosts();
  }

  Future<void> createMediaPost({String content = "", PlatformFile? file}) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString("user_id") ?? "";
    String userName = prefs.getString("username") ?? "Người dùng";
    String avatar = prefs.getString("avatar") ?? "";

    String? imageUrl;
    String? videoUrl;

    if (file != null) {
      String? fileUrl = await api.uploadFile(file);

      if (fileUrl != null) {
        fileUrl = "${api.baseUrl}$fileUrl";

        if (file.extension == "mp4" || file.extension == "mov") {
          videoUrl = fileUrl;
        } else {
          imageUrl = fileUrl;
        }
      }
    }

    bool ok = await api.createMediaPost(
      userId: userId,
      userName: userName,
      userAvatar: avatar,
      content: content,
      image: imageUrl,
      video: videoUrl,
    );

    if (ok) await loadPosts();
  }

  // ==========================
  // COMMENT FUNCTION
  // ==========================
  Future<void> _addComment(String postId, String comment) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString("user_id") ?? "";
    String username = prefs.getString("username") ?? "Người dùng";

    if (comment.trim().isEmpty) return;

    bool ok = await api.addComment(postId, userId, comment.trim());

    if (ok) {
      setState(() {
        final postIndex = posts.indexWhere((p) => p["_id"] == postId);
        if (postIndex != -1) {
          posts[postIndex]["comments"] ??= [];
          posts[postIndex]["comments"].add({
            "user_name": username,
            "content": comment.trim(),
          });
        }
      });
    }
  }

  void _showCommentDialog(String postId) {
    final TextEditingController c = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Thêm bình luận"),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(hintText: "Nhập bình luận..."),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          TextButton(
            onPressed: () {
              _addComment(postId, c.text);
              Navigator.pop(context);
            },
            child: const Text("Đăng"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildTabs(),
            _buildCreateBox(),
            const Divider(height: 1),
            Expanded(
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildPostList(),
            ),
          ],
        ),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: const [
          Text(
            "Agriculture",
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          Row(
            children: [
              Icon(Icons.search, size: 28),
              SizedBox(width: 20),
              Icon(Icons.notifications_none, size: 28),
            ],
          )
        ],
      ),
    );
  }

  // TABS
  Widget _buildTabs() {
    return SizedBox(
      height: 50,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: const [
          _TabItem(label: "Home", active: true),
          _TabItem(label: "Videos"),
          _TabItem(label: "Shorts"),
          _TabItem(label: "Groups"),
          _TabItem(label: "Notifications"),
        ],
      ),
    );
  }

  // CREATE POST BOX
  Widget _buildCreateBox() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 20,
                backgroundImage: AssetImage("assets/avatar.png"),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: GestureDetector(
                  onTap: _showCreateDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: const Text("What's on your mind?"),
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              GestureDetector(
                onTap: _pickPhoto,
                child: const _CreateButton(
                    icon: Icons.photo_camera, label: "Photo"),
              ),
              GestureDetector(
                onTap: _pickVideo,
                child:
                    const _CreateButton(icon: Icons.videocam, label: "Video"),
              ),
              const _CreateButton(icon: Icons.location_on, label: "Location"),
            ],
          )
        ],
      ),
    );
  }

  Future<void> _pickPhoto() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image);
    if (result != null) {
      await createMediaPost(file: result.files.first);
    }
  }

  Future<void> _pickVideo() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.video);
    if (result != null) {
      await createMediaPost(file: result.files.first);
    }
  }

  // POST LIST
  Widget _buildPostList() {
    if (posts.isEmpty) {
      return const Center(child: Text("Chưa có bài viết nào."));
    }

    return ListView.builder(
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final p = posts[index];
        return _buildPostItem(
          username: p["user_name"] ?? "Người dùng",
          content: p["content"] ?? "",
          avatar: p["user_avatar"] ?? "",
          image: p["image"] ?? "",
          video: p["video"] ?? "",
          postId: p["_id"],
          comments: p["comments"] ?? [],
        );
      },
    );
  }

  // POST ITEM
  Widget _buildPostItem({
    required String username,
    required String content,
    required String avatar,
    required String image,
    required String video,
    String? postId,
    List<dynamic>? comments,
  }) {
    comments ??= [];

    return Container(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundImage: avatar.isEmpty
                    ? const AssetImage("assets/avatar.png")
                    : NetworkImage(
                        avatar.startsWith("http")
                            ? avatar
                            : "${api.baseUrl}$avatar",
                      ) as ImageProvider,
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(username,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  const Text("Just now",
                      style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
              const Spacer(),
              const Icon(Icons.more_horiz)
            ],
          ),

          const SizedBox(height: 10),
          Text(content),

          if (image.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 10),
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  image.startsWith("http")
                      ? image
                      : "${api.baseUrl}$image",
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      const Center(child: Text("Image error")),
                ),
              ),
            ),

          if (video.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 10),
              height: 250,
              child: VideoPlayerWidget(videoUrl: video),
            ),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              const _ActionButton(
                  icon: Icons.thumb_up_alt_outlined, label: "Like"),
              GestureDetector(
                  onTap: () {
                    if (postId != null) _showCommentDialog(postId);
                  },
                  child: const _ActionButton(
                      icon: Icons.comment_outlined, label: "Comment")),
              const _ActionButton(icon: Icons.share_outlined, label: "Share"),
            ],
          ),

          // SHOW COMMENTS IMMEDIATELY
          if (comments.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                children: comments.map<Widget>((c) {
                  String user = c["user_name"] ?? "Người dùng";
                  String text = c["content"] ?? "";
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        const CircleAvatar(
                            radius: 12,
                            backgroundImage:
                                AssetImage("assets/avatar.png")),
                        const SizedBox(width: 5),
                        Expanded(child: Text("$user: $text")),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  void _showCreateDialog() {
    final TextEditingController c = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Tạo bài viết"),
        content: TextField(
          controller: c,
          decoration: const InputDecoration(hintText: "Nhập nội dung"),
        ),
        actions: [
          TextButton(
            child: const Text("Hủy"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Đăng"),
            onPressed: () async {
              if (c.text.trim().isNotEmpty) {
                await createTextPost(c.text.trim());
              }
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}

// =========================================================
// COMPONENTS
// =========================================================

class _TabItem extends StatelessWidget {
  final String label;
  final bool active;

  const _TabItem({required this.label, this.active = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
              color: active ? Colors.green : Colors.black,
            ),
          ),
          if (active)
            Container(
              margin: const EdgeInsets.only(top: 4),
              height: 3,
              width: 35,
              color: Colors.green,
            )
        ],
      ),
    );
  }
}

class _CreateButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const _CreateButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.green),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(color: Colors.green)),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;

  const _ActionButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 4),
        Text(label),
      ],
    );
  }
}

// =========================================================
// VIDEO PLAYER WIDGET
// =========================================================

class VideoPlayerWidget extends StatefulWidget {
  final String videoUrl;

  const VideoPlayerWidget({required this.videoUrl, Key? key})
      : super(key: key);

  @override
  _VideoPlayerWidgetState createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  bool ready = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.network(widget.videoUrl)
      ..initialize().then((_) {
        setState(() {
          ready = true;
        });
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ready
        ? Stack(
            alignment: Alignment.center,
            children: [
              AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              ),
              IconButton(
                icon: Icon(
                  _controller.value.isPlaying
                      ? Icons.pause_circle
                      : Icons.play_circle_fill,
                  size: 60,
                  color: Colors.white,
                ),
                onPressed: () {
                  setState(() {
                    _controller.value.isPlaying
                        ? _controller.pause()
                        : _controller.play();
                  });
                },
              ),
            ],
          )
        : const Center(child: CircularProgressIndicator());
  }
}
