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

  CoffeeBreed({
    required this.name,
    required this.price,
    required this.duration,
    required this.resistance,
    required this.productivity,
    required this.description,
    required this.advantages,
    required this.disadvantages,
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
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 8 : 16),
        child: Center(
          child: Container(
            width: isMobile ? double.infinity : 1000,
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
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: breeds.map((breed) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: _buildBreedColumn(context, breed, isMobile),
                ),
              )).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBreedColumn(BuildContext context, CoffeeBreed breed, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          breed.name,
          style: TextStyle(
            fontSize: isMobile ? 16 : 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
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
        const SizedBox(height: 16),
        Row(
          children: [
            const Icon(Icons.timer_outlined, size: 20, color: Colors.blue),
            const SizedBox(width: 6),
            Text(breed.duration),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.shield_outlined, color: Colors.purple),
            const SizedBox(width: 6),
            Text("Sức đề kháng: "),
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
            Text("Năng suất: "),
            buildStars(breed.productivity),
            const SizedBox(width: 4),
            Text("${breed.productivity}/10"),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(breed.description),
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
    return Row(
      children: [
        const Icon(Icons.check_circle, size: 16, color: Colors.green),
        const SizedBox(width: 6),
        Expanded(child: Text(text)),
      ],
    );
  }

  Widget buildCross(String text) {
    return Row(
      children: [
        const Icon(Icons.cancel, size: 16, color: Colors.red),
        const SizedBox(width: 6),
        Expanded(child: Text(text)),
      ],
    );
  }
}

class Alike extends StatelessWidget {
  static const double smallSpacing = 8;
  static const double mediumSpacing = 16;

  Alike({Key? key}) : super(key: key);

  // Dữ liệu mẫu
  final List<CoffeeBreed> breeds = [
    CoffeeBreed(
      name: "Arabica Typica",
      price: 85000,
      duration: "18-24 tháng",
      resistance: 7,
      productivity: 8,
      description: "Chất lượng cao, hương vị đặc trưng",
      advantages: [
        "Chất lượng tốt",
        "Giá cao",
        "Thích nghi khí hậu cao nguyên",
      ],
      disadvantages: [
        "Kháng bệnh kém",
        "Năng suất thấp",
      ],
    ),
    CoffeeBreed(
      name: "Robusta",
      price: 60000,
      duration: "12-18 tháng",
      resistance: 9,
      productivity: 9,
      description: "Hương vị đậm, dễ trồng",
      advantages: [
        "Kháng bệnh tốt",
        "Năng suất cao",
        "Dễ thích nghi",
      ],
      disadvantages: [
        "Giá thấp hơn",
        "Hương vị kém đặc trưng",
      ],
    ),
  ];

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
                  builder: (context) => ComparisonScreen(breeds: breeds),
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
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? smallSpacing : mediumSpacing),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: Column(
              children: breeds.map((breed) => _buildBreedCard(context, breed, isMobile)).toList(),
            ),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.timer_outlined, size: 20, color: Colors.blue),
                  const SizedBox(width: 6),
                  Text(breed.duration),
                ],
              ),
              Row(
                children: [
                  const Icon(Icons.attach_money, color: Colors.green),
                  const SizedBox(width: 4),
                  Text(
                    "${currencyFormat.format(breed.price)}/kg",
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(breed.description),
          ),
          const SizedBox(height: 16),
          Flex(
            direction: isMobile ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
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
              ),
              SizedBox(width: isMobile ? 0 : 12, height: isMobile ? 12 : 0),
              Expanded(
                child: Container(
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
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 14),
                textStyle: const TextStyle(fontSize: 16),
              ),
              child: const Text("Chọn giống này"),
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
    return Row(
      children: [
        const Icon(Icons.check_circle, size: 16, color: Colors.green),
        const SizedBox(width: 6),
        Expanded(child: Text(text)),
      ],
    );
  }

  Widget buildCross(String text) {
    return Row(
      children: [
        const Icon(Icons.cancel, size: 16, color: Colors.red),
        const SizedBox(width: 6),
        Expanded(child: Text(text)),
      ],
    );
  }
}