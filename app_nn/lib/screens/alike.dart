import 'package:flutter/material.dart';

class alike extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Phân Tích Giống Cà Phê"),
        actions: [
          TextButton.icon(
            onPressed: () {},
            icon: Icon(Icons.compare, color: Colors.black),
            label: Text("So sánh", style: TextStyle(color: Colors.black)),
          )
        ],
        backgroundColor: const Color.fromARGB(255, 243, 243, 243),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 6,
                spreadRadius: 2,
              )
            ],
          ),
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tên giống + Giá
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Arabica Typica",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "85,000đ/kg",
                      style: TextStyle(
                        color: Colors.green[900],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                ],
              ),
              SizedBox(height: 16),

              // Thông tin thời gian và giá
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(Icons.timer_outlined, size: 20, color: Colors.blue),
                      SizedBox(width: 6),
                      Text("18-24 tháng"),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(Icons.attach_money, color: Colors.green),
                      SizedBox(width: 4),
                      Text(
                        "85,000đ/kg",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      )
                    ],
                  )
                ],
              ),
              SizedBox(height: 16),

              // Sức đề kháng
              Row(
                children: [
                  Icon(Icons.shield_outlined, color: Colors.purple),
                  SizedBox(width: 6),
                  Text("Sức đề kháng: "),
                  buildStars(7),
                  SizedBox(width: 4),
                  Text("7/10")
                ],
              ),
              SizedBox(height: 8),

              // Năng suất
              Row(
                children: [
                  Icon(Icons.local_florist, color: Colors.orange),
                  SizedBox(width: 6),
                  Text("Năng suất: "),
                  buildStars(8),
                  SizedBox(width: 4),
                  Text("8/10")
                ],
              ),
              SizedBox(height: 16),

              // Mô tả
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text("Chất lượng cao, hương vị đặc trưng"),
              ),
              SizedBox(height: 16),

              // Ưu điểm / Nhược điểm
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Ưu điểm
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Ưu điểm",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[700])),
                          SizedBox(height: 6),
                          buildCheck("Chất lượng tốt"),
                          buildCheck("Giá cao"),
                          buildCheck("Thích nghi khí hậu cao nguyên")
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  // Nhược điểm
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Nhược điểm",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red[700])),
                          SizedBox(height: 6),
                          buildCross("Kháng bệnh kém"),
                          buildCross("Năng suất thấp")
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),

              // Nút chọn
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {},
                  child: Text("Chọn giống này"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    textStyle: TextStyle(fontSize: 16),
                  ),
                ),
              )
            ],
          ),
        ),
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
        Icon(Icons.check_circle, size: 16, color: Colors.green),
        SizedBox(width: 6),
        Expanded(child: Text(text)),
      ],
    );
  }

  Widget buildCross(String text) {
    return Row(
      children: [
        Icon(Icons.cancel, size: 16, color: Colors.red),
        SizedBox(width: 6),
        Expanded(child: Text(text)),
      ],
    );
  }
}
