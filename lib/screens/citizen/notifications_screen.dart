import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bildirimler')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: const [
          _NotificationItem(
            icon: Icons.assignment_turned_in_outlined,
            title: 'Talebiniz inceleniyor',
            body: 'Sokak lambası bildiriminiz ilgili birime iletildi.',
            time: '2 saat önce',
          ),
          _NotificationItem(
            icon: Icons.pets_outlined,
            title: 'Saha ekibi atandı',
            body: 'Yaralı hayvan bildiriminiz için ekip görevlendirildi.',
            time: 'Dün',
          ),
          _NotificationItem(
            icon: Icons.campaign_outlined,
            title: 'Yeni belediye duyurusu',
            body: 'Merkez Park yenileme çalışmalarını inceleyin.',
            time: '2 gün önce',
          ),
        ],
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  const _NotificationItem({
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
  });
  final IconData icon;
  final String title;
  final String body;
  final String time;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          backgroundColor: const Color(0xFFE4F2F0),
          foregroundColor: const Color(0xFF0C6E73),
          child: Icon(icon),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(
                body,
                style: const TextStyle(
                  color: Color(0xFF627576),
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                time,
                style: const TextStyle(color: Color(0xFF8A9B9C), fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
