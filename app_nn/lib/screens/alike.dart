import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Lớp dữ liệu cho giống cà phê (giữ nguyên)
class CoffeeBreed {
  final String name;
  final int price;
  final String duration;
  final int resistance;
  final int productivity;
  final String description;
  final List<String> advantages;
  final List<String> disadvantages;
  final String climateSoil; // Khí hậu và thổ nhưỡng
  final String grainCharacteristics; // Đặc tính hạt
  final String flavorQuality; // Hương vị và phẩm chất
  CoffeeBreed({
    required this.name,
    required this.price,
    required this.duration,
    required this.resistance,
    required this.productivity,
    required this.description,
    required this.advantages,
    required this.disadvantages,
    required this.climateSoil,
    required this.grainCharacteristics,
    required this.flavorQuality,
  });
}

// Màn hình so sánh (chuyển thành hai bảng riêng biệt cho mỗi giống)
class ComparisonScreen extends StatefulWidget {
  final List<CoffeeBreed> breeds;
  const ComparisonScreen({Key? key, required this.breeds}) : super(key: key);
  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen>
    with SingleTickerProviderStateMixin {
  final NumberFormat currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'VND');
  late AnimationController _animationController;
  late Animation<double> _animation;
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _conclusionKey = GlobalKey(); // Key để scroll đến kết luận

  @override
  void initState() {
    super.initState();
    // Animation cho fade-in
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward(); // Bắt đầu animation khi load
    // Tự động scroll xuống kết luận sau khi build xong
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_conclusionKey.currentContext != null) {
        Scrollable.ensureVisible(
          _conclusionKey.currentContext!,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    return Scaffold(
      appBar: AppBar(
        title: const Text("So Sánh Giống Cà Phê", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color.fromARGB(255, 243, 243, 243),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: EdgeInsets.all(isMobile ? 8 : 16),
        child: Center(
          child: Container(
            constraints: BoxConstraints(maxWidth: isMobile ? double.infinity : 1000),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  blurRadius: 6,
                  spreadRadius: 2,
                ),
              ],
            ),
            padding: EdgeInsets.all(isMobile ? 12 : 16),
            child: widget.breeds.isEmpty
                ? const Center(child: Text("Không có giống nào được chọn"))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Fade-in cho phần bảng riêng biệt
                      FadeTransition(
                        opacity: _animation,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: widget.breeds
                              .asMap()
                              .entries
                              .map(
                                (entry) => Padding(
                                  padding: const EdgeInsets.only(bottom: 24),
                                  child: _buildBreedTable(context, entry.value, isMobile),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Phần kết luận với key để scroll
                      _buildConclusionSection(
                        widget.breeds[0],
                        widget.breeds[1],
                        key: _conclusionKey,
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  // Hàm xây dựng bảng cho từng giống cà phê
  Widget _buildBreedTable(BuildContext context, CoffeeBreed breed, bool isMobile) {
    final fontSizeTitle = isMobile ? 16.0 : 18.0;
    final fontSizeText = isMobile ? 12.0 : 14.0;
    final iconSize = isMobile ? 18.0 : 20.0;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            breed.name,
            style: TextStyle(
              fontSize: fontSizeTitle,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "${currencyFormat.format(breed.price)}/kg",
              style: TextStyle(
                color: Colors.green[900],
                fontWeight: FontWeight.bold,
                fontSize: fontSizeText,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 16),
          _buildCriteriaSection(
            "Khí hậu và thổ nhưỡng",
            breed.climateSoil,
            Icons.terrain,
            Colors.brown,
            fontSizeText,
            iconSize,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.shield_outlined, color: Colors.purple, size: iconSize),
              const SizedBox(width: 6),
              Text("Sức đề kháng: ", style: TextStyle(fontSize: fontSizeText)),
              buildStars(breed.resistance, isMobile),
              const SizedBox(width: 4),
              Text("${breed.resistance}/10", style: TextStyle(fontSize: fontSizeText)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.local_florist, color: Colors.orange, size: iconSize),
              const SizedBox(width: 6),
              Text("Năng suất: ", style: TextStyle(fontSize: fontSizeText)),
              buildStars(breed.productivity, isMobile),
              const SizedBox(width: 4),
              Text("${breed.productivity}/10", style: TextStyle(fontSize: fontSizeText)),
            ],
          ),
          const SizedBox(height: 16),
          _buildCriteriaSection(
            "Đặc tính hạt",
            breed.grainCharacteristics,
            Icons.grain,
            Colors.amber,
            fontSizeText,
            iconSize,
          ),
          const SizedBox(height: 16),
          _buildCriteriaSection(
            "Hương vị và phẩm chất",
            breed.flavorQuality,
            Icons.local_dining,
            Colors.redAccent,
            fontSizeText,
            iconSize,
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              breed.description,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: fontSizeText),
            ),
          ),
          const SizedBox(height: 16),
          if (isMobile)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAdvantagesContainer(breed, fontSizeText, iconSize),
                const SizedBox(height: 12),
                _buildDisadvantagesContainer(breed, fontSizeText, iconSize),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildAdvantagesContainer(breed, fontSizeText, iconSize)),
                const SizedBox(width: 12),
                Expanded(child: _buildDisadvantagesContainer(breed, fontSizeText, iconSize)),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildCriteriaSection(
      String title, String content, IconData icon, Color iconColor, double fontSize, double iconSize) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: iconSize),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: fontSize),
                ),
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(fontSize: fontSize - 2),
                  maxLines: 5,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStars(int count, bool isMobile) {
    return Row(
      children: List.generate(
        10,
        (index) => Icon(
          index < count ? Icons.star : Icons.star_border,
          size: isMobile ? 14 : 16,
          color: Colors.amber,
        ),
      ),
    );
  }

  Widget buildCheck(String text, double fontSize, double iconSize) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: iconSize, color: Colors.green),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: fontSize - 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCross(String text, double fontSize, double iconSize) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(Icons.cancel, size: iconSize, color: Colors.red),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: fontSize - 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvantagesContainer(CoffeeBreed breed, double fontSize, double iconSize) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Ưu điểm",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green[700],
              fontSize: fontSize,
            ),
          ),
          const SizedBox(height: 6),
          ...breed.advantages.map((adv) => buildCheck(adv, fontSize, iconSize)).toList(),
        ],
      ),
    );
  }

  Widget _buildDisadvantagesContainer(CoffeeBreed breed, double fontSize, double iconSize) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Nhược điểm",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.red[700],
              fontSize: fontSize,
            ),
          ),
          const SizedBox(height: 6),
          ...breed.disadvantages.map((dis) => buildCross(dis, fontSize, iconSize)).toList(),
        ],
      ),
    );
  }

  Widget _buildConclusionSection(CoffeeBreed breed1, CoffeeBreed breed2, {Key? key}) {
    double score1 = breed1.resistance + breed1.productivity - (breed1.price / 10000);
    double score2 = breed2.resistance + breed2.productivity - (breed2.price / 10000);
    String overallConclusion;
    if (score1 > score2) {
      overallConclusion = "${breed1.name} có điểm tổng thể cao hơn (${score1.toStringAsFixed(1)} so với ${score2.toStringAsFixed(1)}), nên có thể tốt hơn nếu ưu tiên sức đề kháng và năng suất.";
    } else if (score2 > score1) {
      overallConclusion = "${breed2.name} có điểm tổng thể cao hơn (${score2.toStringAsFixed(1)} so với ${score1.toStringAsFixed(1)}), nên có thể tốt hơn nếu ưu tiên sức đề kháng và năng suất.";
    } else {
      overallConclusion = "Hai giống có điểm tổng thể tương đương (${score1.toStringAsFixed(1)}), tùy thuộc vào nhu cầu cụ thể.";
    }
    return SizedBox(
      width: double.infinity, // Đảm bảo độ rộng bằng container cha
      child: Container(
        key: key, // Key cho scroll
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue[50],
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Kết luận đánh giá",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue[800],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "- Giá cả: ${breed1.name} (${currencyFormat.format(breed1.price)}/kg) ${breed1.price < breed2.price ? 'rẻ hơn' : 'đắt hơn'} so với ${breed2.name} (${currencyFormat.format(breed2.price)}/kg).",
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              "- Sức đề kháng: ${breed1.name} (${breed1.resistance}/10) ${breed1.resistance > breed2.resistance ? 'tốt hơn' : breed1.resistance < breed2.resistance ? 'kém hơn' : 'tương đương'} so với ${breed2.name} (${breed2.resistance}/10).",
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              "- Năng suất: ${breed1.name} (${breed1.productivity}/10) ${breed1.productivity > breed2.productivity ? 'cao hơn' : breed1.productivity < breed2.productivity ? 'thấp hơn' : 'tương đương'} so với ${breed2.name} (${breed2.productivity}/10).",
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              "- Thời gian sinh trưởng: ${breed1.name} (${breed1.duration}) ${breed1.duration.compareTo(breed2.duration) < 0 ? 'ngắn hơn' : 'dài hơn'} so với ${breed2.name} (${breed2.duration}).",
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 12),
            Text(
              "Tổng kết: $overallConclusion\nLưu ý: Đánh giá dựa trên dữ liệu chung, nên xem xét điều kiện trồng trọt cụ thể và giá thị trường hiện tại.",
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color.fromARGB(221, 10, 120, 50)),
            ),
          ],
        ),
      ),
    );
  }
}

// Màn hình chọn giống (giữ nguyên)
class SelectionScreen extends StatefulWidget {
  final List<CoffeeBreed> allBreeds;
  const SelectionScreen({Key? key, required this.allBreeds}) : super(key: key);
  @override
  State<SelectionScreen> createState() => _SelectionScreenState();
}

class _SelectionScreenState extends State<SelectionScreen> {
  late List<bool> selected;
  @override
  void initState() {
    super.initState();
    selected = List<bool>.filled(widget.allBreeds.length, false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chọn Giống Để So Sánh", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color.fromARGB(255, 243, 243, 243),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "Chọn 2 giống cà phê để so sánh (từ 8 giống: Robusta, Arabica, Liberica, Catimor, Bourbon, Moka, Culi, Excelsa)",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: widget.allBreeds.length,
                itemBuilder: (context, index) {
                  return Card(
                    child: ListTile(
                      leading: Checkbox(
                        value: selected[index],
                        onChanged: (bool? value) {
                          setState(() {
                            if (selected.where((s) => s).length >= 2 && !selected[index]) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Chỉ được chọn tối đa 2 giống!")),
                              );
                              return;
                            }
                            selected[index] = value ?? false;
                          });
                        },
                      ),
                      title: Text(widget.allBreeds[index].name),
                      subtitle: Text(
                        widget.allBreeds[index].description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final selectedBreeds = <CoffeeBreed>[];
                for (int i = 0; i < selected.length; i++) {
                  if (selected[i]) {
                    selectedBreeds.add(widget.allBreeds[i]);
                  }
                }
                if (selectedBreeds.length == 2) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ComparisonScreen(breeds: selectedBreeds),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Vui lòng chọn đúng 2 giống!")),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
              child: const Text("So Sánh", style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}

// Màn hình chính (giữ nguyên)
class Alike extends StatelessWidget {
  static const double smallSpacing = 8;
  static const double mediumSpacing = 16;
  const Alike({Key? key}) : super(key: key);

  List<CoffeeBreed> get allBreeds {
    return [
      CoffeeBreed(
        name: "Robusta (Cà phê vối)",
        price: 118200, // Từ web:0, giá trung bình 118,200 VND/kg ngày 12/9/2025
        duration: "12-18 tháng",
        resistance: 9,
        productivity: 9,
        description: "Hương vị đậm, dễ trồng, chiếm phần lớn sản lượng cà phê Việt Nam.",
        advantages: [
          "Kháng bệnh tốt",
          "Năng suất cao",
          "Dễ thích nghi với nhiều loại đất",
        ],
        disadvantages: [
          "Giá thấp hơn Arabica",
          "Hương vị kém đặc trưng, đắng mạnh",
        ],
        climateSoil: "Thích hợp với khí hậu nóng ẩm, độ cao dưới 1000m, đất đa dạng từ bazan đến phù sa.",
        grainCharacteristics: "Hạt lớn, hình tròn, màu xanh nhạt, vỏ cứng.",
        flavorQuality: "Vị đậm đà, đắng mạnh, ít chua, phù hợp pha phin hoặc cà phê hòa tan.",
      ),
      CoffeeBreed(
        name: "Arabica (Cà phê chè)",
        price: 187000, // Ước tính từ web:1 (Arabica ~396.85 US cent/lb, chuyển đổi ~187k VND/kg cho VN)
        duration: "18-24 tháng",
        resistance: 7,
        productivity: 8,
        description: "Chất lượng cao, hương vị đặc trưng, phù hợp với thị trường cao cấp.",
        advantages: [
          "Chất lượng hạt tốt",
          "Giá bán cao",
          "Thích nghi khí hậu cao nguyên",
        ],
        disadvantages: [
          "Kháng bệnh kém hơn Robusta",
          "Yêu cầu chăm sóc kỹ lưỡng",
        ],
        climateSoil: "Thích hợp với khí hậu mát mẻ, độ cao 1000-2000m, đất bazan giàu dinh dưỡng, thoát nước tốt.",
        grainCharacteristics: "Hạt nhỏ, hình oval, màu xanh đậm, vỏ mỏng.",
        flavorQuality: "Hương thơm phức tạp, vị chua thanh, hậu vị ngọt, phù hợp cà phê specialty.",
      ),
      CoffeeBreed(
        name: "Liberica (Cà phê mít/Cherry)",
        price: 140000, // Ước tính dựa trên tương tự Robusta/Arabica từ web:2
        duration: "24-30 tháng",
        resistance: 8,
        productivity: 6,
        description: "Giống hiếm, hương vị độc đáo, chiếm tỷ lệ nhỏ trong sản lượng cà phê Việt Nam.",
        advantages: [
          "Kháng bệnh tốt với rỉ sắt",
          "Hương vị đặc biệt, ít phổ biến",
          "Thích nghi với điều kiện khắc nghiệt",
        ],
        disadvantages: [
          "Năng suất thấp",
          "Thời gian sinh trưởng dài",
          "Khó xử lý sau thu hoạch",
        ],
        climateSoil: "Thích hợp với khí hậu nhiệt đới ẩm, độ cao thấp đến trung bình (dưới 1500m), đất chua nhẹ.",
        grainCharacteristics: "Hạt lớn nhất trong các giống, hình không đều, màu nâu sẫm.",
        flavorQuality: "Hương thơm hoa quả mạnh, vị đắng gỗ, chua nhẹ, độc đáo nhưng không phổ biến.",
      ),
      CoffeeBreed(
        name: "Catimor",
        price: 150000, // Ước tính lai giữa Robusta/Arabica từ web:4
        duration: "18-24 tháng",
        resistance: 8,
        productivity: 8,
        description: "Giống lai giữa Caturra và Timor, phổ biến ở Tây Nguyên nhờ năng suất và khả năng kháng bệnh tốt.",
        advantages: [
          "Kháng bệnh gỉ sắt khá tốt",
          "Năng suất ổn định",
          "Thích nghi tốt ở vùng cao nguyên",
        ],
        disadvantages: [
          "Chất lượng hạt không cao bằng Arabica thuần chủng",
          "Vị có thể hơi đắng gắt nếu trồng không chuẩn",
        ],
        climateSoil: "Thích hợp độ cao 800–1500m, đất bazan thoát nước tốt.",
        grainCharacteristics: "Hạt trung bình, hình oval, vỏ mỏng.",
        flavorQuality: "Hương vị cân bằng, chua nhẹ, ít ngọt hậu vị.",
      ),
      CoffeeBreed(
        name: "Bourbon",
        price: 180000, // Ước tính gần Arabica từ web:7
        duration: "24-30 tháng",
        resistance: 6,
        productivity: 7,
        description: "Giống Arabica cổ điển, hương vị ngọt ngào và phức tạp, thường dùng trong specialty coffee.",
        advantages: [
          "Chất lượng hạt cao",
          "Hương vị đặc trưng, hậu vị ngọt",
        ],
        disadvantages: [
          "Kháng bệnh kém",
          "Năng suất không cao",
        ],
        climateSoil: "Thích hợp ở độ cao trên 1200m, khí hậu mát mẻ.",
        grainCharacteristics: "Hạt nhỏ, oval, màu xanh đậm.",
        flavorQuality: "Ngọt ngào, vị chua thanh, hương thơm phức hợp.",
      ),
      CoffeeBreed(
        name: "Moka (Typica biến thể)",
        price: 240000, // Cao cấp hơn từ web:6
        duration: "30-36 tháng",
        resistance: 5,
        productivity: 5,
        description: "Giống hiếm ở Việt Nam, đặc biệt trồng ở Cầu Đất - Đà Lạt, hạt nhỏ, hương vị đặc biệt.",
        advantages: [
          "Chất lượng hạt thuộc hàng cao cấp",
          "Được thị trường specialty ưa chuộng",
        ],
        disadvantages: [
          "Rất khó trồng, năng suất thấp",
          "Kháng bệnh rất kém",
        ],
        climateSoil: "Chỉ thích hợp vùng núi cao trên 1500m, khí hậu lạnh.",
        grainCharacteristics: "Hạt rất nhỏ, thon dài, vỏ mỏng.",
        flavorQuality: "Hương vị phức tạp, chua thanh, hậu vị dài, thuộc loại cao cấp.",
      ),
      CoffeeBreed(
        name: "Culi (Peaberry)",
        price: 190000, // Gần Arabica từ web:8
        duration: "18-24 tháng",
        resistance: 7,
        productivity: 7,
        description: "Biến thể tự nhiên khi trong quả chỉ có 1 hạt, hạt tròn, hiếm và độc đáo.",
        advantages: [
          "Hạt đặc biệt, ít gặp",
          "Hương vị mạnh và đậm hơn bình thường",
        ],
        disadvantages: [
          "Sản lượng cực kỳ ít (5-10% tự nhiên)",
        ],
        climateSoil: "Xuất hiện ngẫu nhiên trong Robusta hoặc Arabica.",
        grainCharacteristics: "Hạt tròn, nhỏ, chắc.",
        flavorQuality: "Đậm đà, hương vị tập trung hơn, thường pha trộn trong blend.",
      ),
      CoffeeBreed(
        name: "Excelsa (một dạng Liberica)",
        price: 140000, // Tương tự Liberica từ web:2
        duration: "24-36 tháng",
        resistance: 8,
        productivity: 6,
        description: "Giống hiếm, thường gọi là cà phê mít, vị chua thanh, hương thơm trái cây.",
        advantages: [
          "Chịu hạn tốt",
          "Kháng bệnh cao",
        ],
        disadvantages: [
          "Năng suất thấp",
          "Khó chế biến sau thu hoạch",
        ],
        climateSoil: "Phát triển ở vùng thấp, đất chua nhẹ.",
        grainCharacteristics: "Hạt to, không đều.",
        flavorQuality: "Hương vị trái cây độc đáo, hơi chua.",
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Phân Tích Giống Cà Phê", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SelectionScreen(allBreeds: allBreeds),
                ),
              );
            },
            icon: const Icon(Icons.compare, color: Colors.black),
            label: const Text("So sánh", style: TextStyle(color: Colors.black)),
          ),
        ],
        backgroundColor: const Color.fromARGB(255, 243, 243, 243),
        elevation: 0,
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: ListView.builder(
            padding: EdgeInsets.all(isMobile ? smallSpacing : mediumSpacing),
            itemCount: allBreeds.length,
            itemBuilder: (context, index) {
              return _buildBreedCard(context, allBreeds[index], isMobile);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBreedCard(BuildContext context, CoffeeBreed breed, bool isMobile) {
    final NumberFormat currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'VND');
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 6,
            spreadRadius: 2,
          ),
        ],
      ),
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  breed.name,
                  style: TextStyle(
                    fontSize: isMobile ? 18 : 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  "${currencyFormat.format(breed.price)}/kg",
                  style: TextStyle(
                    color: Colors.green[900],
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCriteriaSectionInCard("Khí hậu và thổ nhưỡng", breed.climateSoil, Icons.terrain, Colors.brown),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.shield_outlined, color: Colors.purple),
              const SizedBox(width: 6),
              const Text("Sức đề kháng: "),
              buildStars(breed.resistance, isMobile),
              const SizedBox(width: 4),
              Text("${breed.resistance}/10"),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.local_florist, color: Colors.orange),
              const SizedBox(width: 6),
              const Text("Năng suất: "),
              buildStars(breed.productivity, isMobile),
              const SizedBox(width: 4),
              Text("${breed.productivity}/10"),
            ],
          ),
          const SizedBox(height: 8),
          _buildCriteriaSectionInCard("Đặc tính hạt", breed.grainCharacteristics, Icons.grain, Colors.amber),
          const SizedBox(height: 8),
          _buildCriteriaSectionInCard("Hương vị và phẩm chất", breed.flavorQuality, Icons.local_dining, Colors.redAccent),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              breed.description,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 16),
          if (isMobile)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAdvantagesContainer(breed),
                const SizedBox(height: 12),
                _buildDisadvantagesContainer(breed),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildAdvantagesContainer(breed)),
                const SizedBox(width: 12),
                Expanded(child: _buildDisadvantagesContainer(breed)),
              ],
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SelectionScreen(allBreeds: allBreeds),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(fontSize: 16),
              ),
              child: const Text("So sánh"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdvantagesContainer(CoffeeBreed breed) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Ưu điểm",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.green[700],
            ),
          ),
          const SizedBox(height: 6),
          ...breed.advantages.map((adv) => buildCheck(adv)).toList(),
        ],
      ),
    );
  }

  Widget _buildDisadvantagesContainer(CoffeeBreed breed) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Nhược điểm",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.red[700],
            ),
          ),
          const SizedBox(height: 6),
          ...breed.disadvantages.map((dis) => buildCross(dis)).toList(),
        ],
      ),
    );
  }

  Widget _buildCriteriaSectionInCard(String title, String content, IconData icon, Color iconColor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 20),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 2),
              Text(
                content,
                style: const TextStyle(fontSize: 12),
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildStars(int count, bool isMobile) {
    return Row(
      children: List.generate(
        10,
        (index) => Icon(
          index < count ? Icons.star : Icons.star_border,
          size: isMobile ? 14 : 16,
          color: Colors.amber,
        ),
      ),
    );
  }

  Widget buildCheck(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 16, color: Colors.green),
          const SizedBox(width: 6),
          Expanded(child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  Widget buildCross(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          const Icon(Icons.cancel, size: 16, color: Colors.red),
          const SizedBox(width: 6),
          Expanded(child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }
}