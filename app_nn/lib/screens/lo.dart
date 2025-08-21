import 'package:flutter/material.dart';

class LoPage extends StatefulWidget {
  const LoPage({super.key});

  @override
  State<LoPage> createState() => _LoPageState();
}

class _LoPageState extends State<LoPage> {
  // Danh sách các lô
  List<Map<String, dynamic>> lots = [];

  // Hàm mở form thêm lô
  void _showAddLotForm(BuildContext context) {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController datePlantedController = TextEditingController();
    final TextEditingController treeCountController = TextEditingController();
    final TextEditingController varietyController = TextEditingController();
    final TextEditingController statusController = TextEditingController();
    final TextEditingController expectedHarvestController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25.0)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 25,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Center(
                  child: Text(
                    "Thêm Lô Mới",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 20),

                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: "Tên lô",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: datePlantedController,
                  decoration: const InputDecoration(
                    labelText: "Ngày vào (dd/MM/yyyy)",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: treeCountController,
                  decoration: const InputDecoration(
                    labelText: "Số lượng cây",
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: varietyController,
                  decoration: const InputDecoration(
                    labelText: "Loại giống",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: statusController,
                  decoration: const InputDecoration(
                    labelText: "Trạng thái",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                TextField(
                  controller: expectedHarvestController,
                  decoration: const InputDecoration(
                    labelText: "Ngày xuất dự kiến",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  onPressed: () {
                    final newLot = {
                      "name": nameController.text,
                      "date_planted": datePlantedController.text,
                      "tree_count": int.tryParse(treeCountController.text) ?? 0,
                      "variety": varietyController.text,
                      "status": statusController.text,
                      "expected_harvest": expectedHarvestController.text,
                    };

                    setState(() {
                      lots.add(newLot);
                    });

                    Navigator.pop(context);
                  },
                  child: const Center(
                    child: Text("Lưu thông tin", style: TextStyle(fontSize: 16, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  // Giao diện hiển thị danh sách lô
  Widget _buildLotCard(Map<String, dynamic> lot) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(lot["name"], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text("Ngày vào: ${lot["date_planted"]}"),
            Text("Số lượng cây: ${lot["tree_count"]}"),
            Text("Loại giống: ${lot["variety"]}"),
            Text("Trạng thái: ${lot["status"]}"),
            Text("Ngày xuất dự kiến: ${lot["expected_harvest"]}"),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Quản lý Lô"),
        backgroundColor: Colors.green,
      ),
      body: lots.isEmpty
          ? const Center(child: Text("Chưa có lô nào, hãy thêm mới."))
          : ListView.builder(
              itemCount: lots.length,
              itemBuilder: (context, index) {
                return _buildLotCard(lots[index]);
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () => _showAddLotForm(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}
