
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// Lớp dữ liệu cho giống cà phê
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

// Màn hình so sánh
class ComparisonScreen extends StatelessWidget {
  final List<CoffeeBreed> breeds;

  ComparisonScreen({Key? key, required this.breeds}) : super(key: key);

  final NumberFormat currencyFormat = NumberFormat.currency(locale: 'vi_VN', symbol: 'VND');

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text("So Sánh Giống Cà Phê"),
        backgroundColor: const Color.fromARGB(255, 243, 243, 243),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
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
            child: breeds.isEmpty
                ? const Center(child: Text("Không có giống nào được chọn"))
                : LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                            maxHeight: MediaQuery.of(context).size.height * 0.8, // Giới hạn chiều cao
                          ),
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: breeds.map((breed) => ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minWidth: isMobile ? 200 : 300,
                                      maxWidth: isMobile ? 300 : 400,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 8),
                                      child: _buildBreedColumn(context, breed, isMobile),
                                    ),
                                  )).toList(),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildBreedColumn(BuildContext context, CoffeeBreed breed, bool isMobile) {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8, // Giới hạn chiều cao mỗi cột
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              breed.name,
              style: TextStyle(
                fontSize: isMobile ? 16 : 18,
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
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 16),
            _buildCriteriaSection("Khí hậu và thổ nhưỡng", breed.climateSoil, Icons.terrain, Colors.brown),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.shield_outlined, color: Colors.purple),
                const SizedBox(width: 6),
                const Text("Sức đề kháng: "),
                buildStars(breed.resistance),
                const SizedBox(width: 4),
                Text("${breed.resistance}/10"),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.local_florist, color: Colors.orange),
                const SizedBox(width: 6),
                const Text("Năng suất: "),
                buildStars(breed.productivity),
                const SizedBox(width: 4),
                Text("${breed.productivity}/10"),
              ],
            ),
            const SizedBox(height: 16),
            _buildCriteriaSection("Đặc tính hạt", breed.grainCharacteristics, Icons.grain, Colors.amber),
            const SizedBox(height: 16),
            _buildCriteriaSection("Hương vị và phẩm chất", breed.flavorQuality, Icons.local_dining, Colors.redAccent),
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
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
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
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCriteriaSection(String title, String content, IconData icon, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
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
                const SizedBox(height: 4),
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
      ),
    );
  }

  Widget buildStars(int count) {
    return Row(
      children: List.generate(
        10,
        (index) => Icon(
          index < count ? Icons.star : Icons.star_border,
          size: 16,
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

// Màn hình chọn giống
class SelectionScreen extends StatefulWidget {
  final List<CoffeeBreed> allBreeds;

  const SelectionScreen({Key? key, required this.allBreeds}) : super(key: key);

  @override
  State<SelectionScreen> createState() => _SelectionScreenState();
}

class _SelectionScreenState extends State<SelectionScreen> {
  List<bool> selected = [false, false, false]; // Trạng thái chọn cho 3 giống

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chọn Giống Để So Sánh"),
        backgroundColor: const Color.fromARGB(255, 243, 243, 243),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              "Chọn 2 giống cà phê để so sánh (từ 3 giống: Robusta, Arabica, Liberica)",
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

// Màn hình chính
class Alike extends StatelessWidget {
  static const double smallSpacing = 8;
  static const double mediumSpacing = 16;

  const Alike({Key? key}) : super(key: key);

  List<CoffeeBreed> get allBreeds {
    return [
      CoffeeBreed(
        name: "Robusta (Cà phê vối)",
        price: 60000,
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
        price: 85000,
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
        price: 70000,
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
    ];
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Phân Tích Giống Cà Phê"),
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
          // Sửa lỗi: Thay thế SingleChildScrollView + Column bằng ListView.builder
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
              buildStars(breed.resistance),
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
              buildStars(breed.productivity),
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
          // Sửa lỗi: Bỏ Flex + Flexible và thay bằng Row + Expanded
          // để các Container không bị lỗi "unbounded height" trên mobile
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
              child: const Text("So sánh giống này"),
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

  Widget buildStars(int count) {
    return Row(
      children: List.generate(
        10,
        (index) => Icon(
          index < count ? Icons.star : Icons.star_border,
          size: 16,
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