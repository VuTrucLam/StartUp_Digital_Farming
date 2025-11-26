import 'package:flutter/material.dart';

class ForumPage extends StatefulWidget {
  const ForumPage({super.key});
  @override
  State<ForumPage> createState() => _ForumPageState();
}

class _ForumPageState extends State<ForumPage> {
  final List<Map<String, dynamic>> posts = [
    {
      "id": 1,
      "author": "Anh Tư Cần Thơ",
      "avatar": Icons.person,
      "time": "2 giờ trước",
      "title": "Cần bán 500 cây sầu riêng Monthong 18 tháng tuổi",
      "content": "Vườn nhà em đang thu hoạch lô Ri6, chuyển sang trồng sầu riêng...",
      "price": "85.000đ/cây (càng nhiều càng rẻ)",
      "images": 3,
      "likes": 42,
      "liked": false,
      "comments": 18,
      "comments_list": [],
      "category": "Bán cây giống",
      "isInvestor": false,
    },
    {
      "id": 2,
      "author": "Chị Lan - Nhà đầu tư Đồng Nai",
      "avatar": Icons.business,
      "time": "5 giờ trước",
      "title": "Tìm đối tác trồng vốn 2ha bưởi da xanh xuất khẩu",
      "content": "Công ty mình đang tìm nông dân có vườn đẹp...",
      "price": "Đầu tư 3–5 tỷ/ha",
      "images": 2,
      "likes": 89,
      "liked": true,
      "comments": 31,
      "comments_list": [],
      "category": "Tìm đối tác đầu tư",
      "isInvestor": true,
    },
    {
      "id": 3,
      "author": "Chú Ba Vĩnh Long",
      "avatar": Icons.person,
      "time": "1 ngày trước",
      "title": "Cần thu mua chanh không hạt số lượng lớn",
      "content": "Nhà máy nước ép cần thu mua chanh không hạt quanh năm...",
      "price": "8.000–12.000đ/kg tùy chất lượng",
      "images": 1,
      "likes": 27,
      "liked": false,
      "comments": 9,
      "comments_list": [],
      "category": "Thu mua nông sản",
      "isInvestor": false,
    },
  ];

  final List<String> categories = [
    "Tất cả",
    "Bán cây giống",
    "Thu mua nông sản",
    "Tìm đối tác đầu tư",
    "Cho thuê đất",
    "Khác"
  ];

  int selectedCategory = 0;
  final TextEditingController _commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: const Text("Diễn đàn Nông nghiệp", style: TextStyle(color: Colors.white)),
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Tìm kiếm sắp ra mắt!"))),
          ),
        ],
      ),

      body: Column(
        children: [
          /// CATEGORY TAB
          Container(
            height: 50,
            color: Colors.grey[50],
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              itemCount: categories.length,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(categories[index]),
                  selected: selectedCategory == index,
                  onSelected: (v) => setState(() => selectedCategory = index),
                  selectedColor: Colors.green,
                  backgroundColor: Colors.grey[300],
                  labelStyle: TextStyle(
                      color: selectedCategory == index
                          ? Colors.white
                          : Colors.black87,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: posts.length,
              itemBuilder: (context, index) => _buildPostCard(posts[index]),
            ),
          )
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        heroTag: "forum_fab",
        backgroundColor: Colors.orange,
        onPressed: _showCreatePostBottomSheet,
        icon: const Icon(Icons.post_add, color: Colors.white),
        label: const Text("Đăng tin",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildPostCard(Map<String, dynamic> post) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// HEADER (Đã sửa lỗi overflow ở các câu trả lời trước)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  backgroundColor:
                      post['isInvestor'] ? Colors.amber[100] : Colors.green[100],
                  child: Icon(post['avatar'],
                      color: post['isInvestor']
                          ? Colors.orange[800]
                          : Colors.green[800]),
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded( // Bọc Expanded để tên tác giả không tràn
                            child: Text(
                              post['author'],
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (post['isInvestor'])
                            Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                "NHÀ ĐẦU TƯ",
                                style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.brown,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                        ],
                      ),
                      Text(post['time'],
                          style: TextStyle(
                              color: Colors.grey[600], fontSize: 12)),
                    ],
                  ),
                ),

                const SizedBox(width: 6),

                Flexible( // Đảm bảo Category có thể co lại
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      post['category'],
                      style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.w600,
                          fontSize: 11),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
              ],
            ),

            const SizedBox(height: 12),

            /// TITLE
            Text(
              post['title'],
              style: const TextStyle(
                  fontSize: 17, fontWeight: FontWeight.bold),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),

            const SizedBox(height: 8),

            /// CONTENT
            Text(
              post['content'],
              style: const TextStyle(fontSize: 14, height: 1.5),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),

            if (post['price'] != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange)),
                child: Text(
                  post['price'],
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                      fontSize: 15),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],

            const SizedBox(height: 12),

            /// ACTIONS (ĐÃ SỬA LỖI OVERFLOW VÀ TỐI ƯU HÓA)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Bọc nhóm Icons bằng Flexible để nó co lại khi cần
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min, // Đảm bảo Row chỉ chiếm không gian tối thiểu
                    children: [
                    if (post['images'] > 0)
                      Row(
                        children: [
                          Icon(Icons.image, color: Colors.grey[600], size: 20),
                          const SizedBox(width: 4),
                          // Chỉ hiển thị số ảnh
                          Text("${post['images']}",
                              style: TextStyle(color: Colors.grey[600])),
                          // Giảm khoảng cách từ 16 xuống 8
                          const SizedBox(width: 8), 
                        ],
                      ),

                    /// LIKE
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          post['liked']
                              ? post['likes']--
                              : post['likes']++;
                          post['liked'] = !post['liked'];
                        });
                      },
                      child: Row(
                        children: [
                          Icon(
                            post['liked']
                                ? Icons.thumb_up
                                : Icons.thumb_up_outlined,
                            color: post['liked'] ? Colors.blue : Colors.grey,
                            size: 20,
                          ),
                          const SizedBox(width: 4),
                          Text("${post['likes']}",
                              style: TextStyle(
                                  color: post['liked']
                                      ? Colors.blue
                                      : Colors.grey)),
                        ],
                      ),
                    ),

                    // Giảm khoảng cách từ 16 xuống 8
                    const SizedBox(width: 8), 

                    /// COMMENT
                    GestureDetector(
                      onTap: () => _showCommentDialog(post),
                      child: Row(
                        children: [
                          Icon(Icons.comment_outlined,
                              color: Colors.grey, size: 20),
                          const SizedBox(width: 4),
                          // Rút gọn text thành "Cmt"
                          Text(
                            post['comments'] > 0 ? "${post['comments']} Cmt" : "Cmt",
                            style: const TextStyle(color: Colors.grey)
                          ),
                        ],
                      ),
                    ),
                  ]),
                ),

                // TextButton sẽ chiếm không gian cố định cần thiết của nó
                TextButton(
                  onPressed: () => _showCommentDialog(post),
                  child: const Text(
                    "Xem chi tiết →",
                    style: TextStyle(
                        color: Colors.green, fontWeight: FontWeight.bold),
                  ),
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  /// COMMENT POPUP (giữ nguyên)
  void _showCommentDialog(Map<String, dynamic> post) {
    _commentController.clear();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text("Bình luận (${post['comments']})"),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 300,
                child: post['comments_list'].isEmpty
                    ? const Center(child: Text("Chưa có bình luận nào"))
                    : ListView.builder(
                        itemCount: post['comments_list'].length,
                        itemBuilder: (c, i) {
                          final comment = post['comments_list'][i];
                          return ListTile(
                            leading: const CircleAvatar(
                                radius: 16, child: Icon(Icons.person)),
                            title: Text(comment['user'],
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14)),
                            subtitle: Text(comment['content']),
                          );
                        },
                      ),
              ),
              const Divider(),
              Row(
                children: [
                  const CircleAvatar(
                      radius: 16, child: Icon(Icons.person)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _commentController,
                      decoration: const InputDecoration(
                          hintText: "Viết bình luận...",
                          border: InputBorder.none),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send, color: Colors.green),
                    onPressed: () {
                      if (_commentController.text.trim().isNotEmpty) {
                        setState(() {
                          post['comments_list'].add({
                            "user": "Bạn",
                            "content": _commentController.text.trim()
                          });
                          post['comments']++;
                        });
                        _commentController.clear();
                        Navigator.pop(ctx);
                      }
                    },
                  )
                ],
              )
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Đóng"))
        ],
      ),
    );
  }

  /// CREATE POST SHEET (giữ nguyên)
  void _showCreatePostBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Đăng tin mới",
                  style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              const TextField(
                  decoration: InputDecoration(
                      labelText: "Tiêu đề (bắt buộc)",
                      border: OutlineInputBorder()),
                  maxLength: 100),
              const SizedBox(height: 16),
              const TextField(
                  decoration: InputDecoration(
                      labelText: "Nội dung chi tiết",
                      border: OutlineInputBorder()),
                  maxLines: 6),
              const SizedBox(height: 16),
              const TextField(
                  decoration: InputDecoration(
                      labelText: "Giá / Điều kiện (không bắt buộc)",
                      border: OutlineInputBorder())),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                      child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.photo_camera),
                          label: const Text("Thêm ảnh"))),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange),
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text(
                                  "Đăng tin thành công! Đang chờ duyệt..."),
                              backgroundColor: Colors.green),
                        );
                      },
                      child: const Text("ĐĂNG TIN",
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}