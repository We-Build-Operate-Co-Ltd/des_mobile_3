import 'package:des/main.dart';
import 'package:des/shared/theme_data.dart';
import 'package:flutter/material.dart';

class TrainingDetailPage extends StatelessWidget {
  final Map<String, dynamic> item;

  const TrainingDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).custom.w_b_b,
        automaticallyImplyLeading: false,
        flexibleSpace: Container(
          width: double.infinity,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 10,
            left: 15,
            right: 15,
          ),
          child: Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Container(
                  width: 35.0,
                  height: 35.0,
                  margin: EdgeInsets.all(5),
                  child: InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: Image.asset(
                      MyApp.themeNotifier.value == ThemeModeThird.light
                          ? 'assets/images/back_arrow.png'
                          : "assets/images/2024/back_balckwhite.png",
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'รายละเอียดการฝึกอบรม',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Theme.of(context).custom.b_w_y,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(width: 40),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              item['title'],
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 28),
            _infoRow(
              Icons.calendar_today_outlined,
              'วันที่เริ่มต้น/สิ้นสุด',
              item['trainingDate'],
            ),
            const SizedBox(height: 18),
            _infoRow(
              Icons.event_outlined,
              'วันที่จัดอบรม',
              item['trainingDate'],
            ),
            const SizedBox(height: 18),
            _infoRow(
              Icons.groups_outlined,
              'กลุ่มเป้าหมาย',
              item['target'],
            ),
            const SizedBox(height: 18),
            _infoRow(
              Icons.person_outline,
              'เจ้าภาพ',
              item['owner'],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String? value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20, // 👈 icon เล็กลง
          color: Colors.black87,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value ?? '-',
                style: const TextStyle(
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
