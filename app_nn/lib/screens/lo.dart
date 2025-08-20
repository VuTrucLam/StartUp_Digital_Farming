import 'package:flutter/material.dart';

/// Trang Lô: Hiển thị 3 khối (Cà phê, Sầu riêng, Mắc ca)
/// mỗi khối có các nút Lô A/B/C/D. Khi bấm vào sẽ mở form
/// nhập "Ngày vào bầu" và "Số lượng" (bottom sheet).
class LoPage extends StatefulWidget {
  const LoPage({super.key});

  @override
  State<LoPage> createState() => _LoPageState();
}

class _LoPageState extends State<LoPage> {
  // Danh sách cây trồng + màu
  final List<_Crop> crops = const [
    _Crop(name: 'Cà phê', color: Color(0xFF22C55E)), // xanh lá
    _Crop(name: 'Sầu riêng', color: Color(0xFFF59E0B)), // vàng/amber
    _Crop(name: 'Mắc ca', color: Color(0xFF3B82F6)), // xanh dương
  ];

  final List<String> lots = const ['A', 'B', 'C', 'D'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: const Text('Quản lý lô'),
        backgroundColor: const Color(0xFF16A34A),
        centerTitle: true,
        elevation: 2,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: crops.length,
        itemBuilder: (context, index) {
          final crop = crops[index];
          return _CropCard(
            crop: crop,
            lots: lots,
            onTapLot: (lot) => _openForm(context, crop.name, lot),
          );
        },
      ),
    );
  }

  Future<void> _openForm(BuildContext context, String crop, String lot) async {
    final dateCtr = TextEditingController();
    final qtyCtr = TextEditingController();
    final formKey = GlobalKey<FormState>();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Nhập thông tin: $crop - Lô $lot',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: dateCtr,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Ngày vào bầu',
                    hintText: 'Chọn ngày',
                    border: OutlineInputBorder(),
                  ),
                  onTap: () async {
                    final now = DateTime.now();
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: now,
                      firstDate: DateTime(now.year - 5),
                      lastDate: DateTime(now.year + 5),
                    );
                    if (picked != null) {
                      dateCtr.text = _formatDate(picked);
                    }
                  },
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Vui lòng chọn ngày' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: qtyCtr,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Số lượng',
                    hintText: 'Nhập số lượng',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Vui lòng nhập số lượng';
                    final n = int.tryParse(v);
                    if (n == null || n <= 0) return 'Số lượng phải là số > 0';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.save),
                    label: const Text('Lưu'),
                    onPressed: () {
                      if (formKey.currentState?.validate() ?? false) {
                        // TODO: Gửi dữ liệu lên API/DB tại đây
                        debugPrint(
                          'Lưu: crop=$crop lot=$lot date=${dateCtr.text} qty=${qtyCtr.text}',
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Đã lưu $crop - Lô $lot')),
                        );
                        Navigator.pop(ctx);
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/home',
                          (route) => false,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    dateCtr.dispose();
    qtyCtr.dispose();
  }

  String _formatDate(DateTime d) {
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    final yy = d.year.toString();
    return '$dd/$mm/$yy';
  }
}

class _CropCard extends StatelessWidget {
  final _Crop crop;
  final List<String> lots;
  final ValueChanged<String> onTapLot;

  const _CropCard({
    required this.crop,
    required this.lots,
    required this.onTapLot,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: crop.color,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            offset: Offset(0, 6),
            blurRadius: 12,
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              crop.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              children: lots
                  .map(
                    (lot) => ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black87,
                        elevation: 1,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => onTapLot(lot),
                      child: Text(
                        'Lô $lot',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _Crop {
  final String name;
  final Color color;
  const _Crop({required this.name, required this.color});
}
