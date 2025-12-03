import 'package:flutter/material.dart';

class PlantMarketPage extends StatefulWidget {
  const PlantMarketPage({super.key});

  @override
  State<PlantMarketPage> createState() => _PlantMarketPageState();
}

class _PlantMarketPageState extends State<PlantMarketPage> {
  int selectedCategory = 0;

  final List<String> categories = [
    "Cây Giống ",
    "Phân Bón ",
    "Thuốc Bảo Vệ Thực Vật ",
    "Vật TƯ Nông Nghiệp",
    "Khác"
  ];

  final List<Map<String, dynamic>> plants = [
    {
      "name": "Cây Cà Phê con 1 tháng tuổi(robusta)",
      "price": 7000,
      "image": "assets/image/plan_market/1.jpg"
    },
    {
      "name": "Cây cà phê con 1 tháng tuổi(Arabica)",
      "price": 8500,
      "image": "assets/image/plan_market/2.jpg"
    },
    {
      "name": "Cây cà phê Typica (Arabica)",
      "price": 45000,
      "image": "assets/image/plan_market/3.jpg"
    },
    {
      "name": "Cây cà phê 3 tháng tuổi",
      "price": 10000,
      "image": "assets/image/plan_market/4.jpg"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "Sàn cây giống",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search Box
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const TextField(
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Tìm cây giống...",
                  icon: Icon(Icons.search),
                ),
              ),
            ),

            const SizedBox(height: 15),

            // 🔥 Categories + Cart icon (đã sửa)
            SizedBox(
              height: 45,
              child: Row(
                children: [
                  // LIST CATEGORY
                  Expanded(
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      itemBuilder: (context, index) {
                        bool isSelected = selectedCategory == index;
                        return GestureDetector(
                          onTap: () {
                            setState(() => selectedCategory = index);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 8),
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color:
                                  isSelected ? Colors.green : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.green
                                    : Colors.grey,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                categories[index],
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.black,
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // 🛒 CART ICON
                  GestureDetector(
                    onTap: () {
                      // TODO: chuyển sang trang giỏ hàng
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.shopping_cart,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            // GridView Products
            Expanded(
              child: GridView.builder(
                itemCount: plants.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 0,
                  mainAxisSpacing: 0,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (context, index) {
                  var item = plants[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10, right: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 2,
                          spreadRadius: 1,
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // IMG
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),
                            child: Image.asset(
                              item["image"],
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                        // NAME + PRICE
                        Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item["name"],
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "${item["price"]}đ",
                                style: const TextStyle(
                                  fontSize: 20,
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // ADD TO CART BUTTON
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: const BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(16),
                              bottomRight: Radius.circular(16),
                            ),
                          ),
                          child: const Center(
                            child: Text(
                              "Thêm vào giỏ",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
