// İLK TASARIMDAN KALAN, UYGULAMADA HİÇBİR YERDEN AÇILMAYAN EKRANLAR.
// Yerlerini ManagerOperationsScreen ve FieldOperationsScreen almıştır.
// Kullanıcı onayıyla silinmek üzere main.dart'tan buraya ayrıldı; değişiklik yapılmadı.
// ignore_for_file: unused_element

import 'package:flutter/material.dart';

import 'package:kentbag/screens/citizen/notifications_screen.dart';
import 'package:kentbag/screens/profile/profile_screen.dart';

class ServiceCatalogScreen extends StatelessWidget {
  const ServiceCatalogScreen({super.key});

  static const _services = [
    _ServiceOption(
      title: 'Arıza ve şikâyet',
      subtitle: 'Yol, ışık, çöp, su ve kanalizasyon',
      icon: Icons.report_problem_outlined,
      color: Color(0xFF0C6E73),
    ),
    _ServiceOption(
      title: 'Sokak hayvanları',
      subtitle: 'Yaralı hayvan, besleme ve destek talebi',
      icon: Icons.pets_outlined,
      color: Color(0xFF8B5A1F),
    ),
    _ServiceOption(
      title: 'Cenaze hizmetleri',
      subtitle: 'Defin, nakil ve hizmet talebi',
      icon: Icons.volunteer_activism_outlined,
      color: Color(0xFF5C5A91),
    ),
    _ServiceOption(
      title: 'Park ve çevre',
      subtitle: 'Ağaç, park bakımı ve ilaçlama',
      icon: Icons.park_outlined,
      color: Color(0xFF337B5E),
    ),
    _ServiceOption(
      title: 'Sosyal destek',
      subtitle: 'Danışmanlık ve sosyal yardım başvurusu',
      icon: Icons.diversity_3_outlined,
      color: Color(0xFF9A563F),
    ),
    _ServiceOption(
      title: 'İstek ve öneri',
      subtitle: 'Belediyeye genel görüşünü ilet',
      icon: Icons.lightbulb_outline_rounded,
      color: Color(0xFF3569A8),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Belediye hizmetleri')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            'Size nasıl yardımcı olabiliriz?',
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 7),
          const Text(
            'Doğru hizmeti seçerek talebinizi ilgili birime hızlıca iletebilirsiniz.',
            style: TextStyle(color: Color(0xFF627576), height: 1.4),
          ),
          const SizedBox(height: 22),
          ..._services.map(
            (service) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _ServiceListTile(
                service: service,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        NewRequestScreen(initialService: service.title),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class NewRequestScreen extends StatefulWidget {
  const NewRequestScreen({super.key, required this.initialService});

  final String initialService;

  @override
  State<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends State<NewRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  late String _selectedService;
  bool _photoAdded = false;
  bool _locationAdded = false;

  static const _serviceNames = [
    'Arıza ve şikâyet',
    'Sokak hayvanları',
    'Cenaze hizmetleri',
    'Park ve çevre',
    'Sosyal destek',
    'İstek ve öneri',
  ];

  @override
  void initState() {
    super.initState();
    _selectedService = _serviceNames.contains(widget.initialService)
        ? widget.initialService
        : _serviceNames.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submitRequest() {
    if (!_formKey.currentState!.validate()) return;
    if (!_locationAdded) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Lütfen konum ekleyin.')));
      return;
    }
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Talebiniz oluşturuldu ve incelemeye gönderildi.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Yeni talep oluştur')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Text(
                'Talebinizi iletin',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 7),
              const Text(
                'Bilgileriniz ilgili belediye birimine yönlendirilecektir.',
                style: TextStyle(color: Color(0xFF627576)),
              ),
              const SizedBox(height: 24),
              DropdownButtonFormField<String>(
                initialValue: _selectedService,
                decoration: const InputDecoration(
                  labelText: 'Hizmet türü',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: _serviceNames
                    .map(
                      (service) => DropdownMenuItem(
                        value: service,
                        child: Text(service),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _selectedService = value);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Talep başlığı',
                  hintText: 'Örn. Sokak lambası çalışmıyor',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Talep başlığı girin.'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _descriptionController,
                minLines: 4,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Açıklama',
                  hintText: 'Talebinizi kısaca açıklayın.',
                  alignLabelWithHint: true,
                  prefixIcon: Padding(
                    padding: EdgeInsets.only(bottom: 70),
                    child: Icon(Icons.notes_rounded),
                  ),
                ),
                validator: (value) => value == null || value.trim().length < 10
                    ? 'En az 10 karakterlik bir açıklama girin.'
                    : null,
              ),
              const SizedBox(height: 16),
              _RequestAttachmentTile(
                icon: Icons.location_on_outlined,
                title: _locationAdded
                    ? 'Atatürk Caddesi, No: 28'
                    : 'Konum ekle',
                subtitle: _locationAdded
                    ? 'Konum talebe eklendi'
                    : 'Haritadan konumunuzu seçin',
                color: colors.primary,
                trailing: _locationAdded
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF137C5E),
                      )
                    : const Icon(Icons.chevron_right_rounded),
                onTap: () => setState(() => _locationAdded = true),
              ),
              const SizedBox(height: 10),
              _RequestAttachmentTile(
                icon: Icons.camera_alt_outlined,
                title: _photoAdded ? 'Fotoğraf eklendi' : 'Fotoğraf ekle',
                subtitle: _photoAdded
                    ? 'Saha ekibi için kanıt eklendi'
                    : 'İsterseniz sorunun fotoğrafını ekleyin',
                color: const Color(0xFF5C5A91),
                trailing: _photoAdded
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: Color(0xFF137C5E),
                      )
                    : const Icon(Icons.add_a_photo_outlined),
                onTap: () => setState(() => _photoAdded = true),
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  onPressed: _submitRequest,
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Talebi gönder'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServiceOption {
  const _ServiceOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
}

class _ServiceListTile extends StatelessWidget {
  const _ServiceListTile({required this.service, required this.onTap});

  final _ServiceOption service;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: service.color.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(service.icon, color: service.color),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      service.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      service.subtitle,
                      style: const TextStyle(
                        color: Color(0xFF627576),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF8DA0A2)),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestAttachmentTile extends StatelessWidget {
  const _RequestAttachmentTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.trailing,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: .08),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF627576),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()..color = const Color(0xFFFBFCFC);
    final thinRoad = Paint()..color = const Color(0xFFF5F8F8);
    canvas.save();
    canvas.rotate(-.22);
    canvas.drawRect(
      Rect.fromLTWH(-size.width * .2, size.height * .34, size.width * 1.5, 34),
      road,
    );
    canvas.drawRect(
      Rect.fromLTWH(size.width * .05, size.height * .64, size.width * 1.3, 18),
      thinRoad,
    );
    canvas.restore();
    canvas.save();
    canvas.rotate(.47);
    canvas.drawRect(
      Rect.fromLTWH(size.width * .06, -size.height * .3, 25, size.height * 1.5),
      road,
    );
    canvas.restore();
    _pin(
      canvas,
      Offset(size.width * .30, size.height * .38),
      const Color(0xFFAE6A00),
    );
    _pin(
      canvas,
      Offset(size.width * .65, size.height * .50),
      const Color(0xFF0C6E73),
    );
    _pin(
      canvas,
      Offset(size.width * .48, size.height * .70),
      const Color(0xFF5C5A91),
    );
  }

  void _pin(Canvas canvas, Offset offset, Color color) {
    final paint = Paint()..color = color;
    canvas.drawCircle(offset, 16, paint);
    canvas.drawCircle(offset, 6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class RequestDetailScreen extends StatelessWidget {
  const RequestDetailScreen({
    super.key,
    required this.title,
    required this.status,
  });

  final String title;
  final String status;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Talep detayı')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          _StatusPill(label: status),
          const SizedBox(height: 22),
          const _DetailSection(
            title: 'Talep bilgisi',
            child: Text('Atatürk Caddesi, No: 28\n12 Ekim 2026 · 10:42'),
          ),
          const SizedBox(height: 12),
          const _DetailSection(
            title: 'Açıklama',
            child: Text(
              'Cadde üzerindeki sokak lambası akşam saatlerinde yanmıyor.',
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Süreç takibi',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          const _TimelineRow(
            icon: Icons.check_circle_rounded,
            title: 'Talep oluşturuldu',
            subtitle: '12 Ekim · 10:42',
            active: true,
          ),
          const _TimelineRow(
            icon: Icons.assignment_turned_in_outlined,
            title: 'İncelemeye alındı',
            subtitle: '12 Ekim · 11:05',
            active: true,
          ),
          const _TimelineRow(
            icon: Icons.engineering_outlined,
            title: 'Saha ekibine atanacak',
            subtitle: 'Sıradaki adım',
            active: false,
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label});
  final String label;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1D8),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFFAE6A00),
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 7),
        DefaultTextStyle.merge(
          style: const TextStyle(color: Color(0xFF627576), height: 1.45),
          child: child,
        ),
      ],
    ),
  );
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.active,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final bool active;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      children: [
        Icon(
          icon,
          color: active ? const Color(0xFF0C6E73) : const Color(0xFF9AAEAF),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: active ? null : const Color(0xFF718486),
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF627576), fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yönetim merkezi'),
        actions: [
          IconButton(
            tooltip: 'Haber yönetimi',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NewsManagementScreen(),
              ),
            ),
            icon: const Icon(Icons.article_outlined),
          ),
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationsScreen(),
              ),
            ),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: _index == 0
          ? _AdminDashboard(onOpenQueue: _openQueue)
          : _index == 1
          ? const AdminRequestQueueScreen()
          : const StaffManagementScreen(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) {
          if (value == 3) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ProfileScreen(
                  name: 'Zeynep Demir',
                  roleLabel: 'Üst yönetici',
                  initials: 'Z',
                ),
              ),
            );
            return;
          }
          setState(() => _index = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Genel durum',
          ),
          NavigationDestination(
            icon: Icon(Icons.inbox_outlined),
            selectedIcon: Icon(Icons.inbox_rounded),
            label: 'Talepler',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Personel',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  void _openQueue() => setState(() => _index = 1);
}

class _AdminDashboard extends StatelessWidget {
  const _AdminDashboard({required this.onOpenQueue});
  final VoidCallback onOpenQueue;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
      children: [
        Text(
          'Günaydın, Zeynep',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 5),
        const Text(
          'Şehirdeki talepleri ve saha ekiplerini buradan yönetin.',
          style: TextStyle(color: Color(0xFF627576)),
        ),
        const SizedBox(height: 22),
        const _DashboardMetricGrid(),
        const SizedBox(height: 24),
        Row(
          children: [
            Text(
              'Öncelikli talepler',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            TextButton(onPressed: onOpenQueue, child: const Text('Tümünü gör')),
          ],
        ),
        const SizedBox(height: 4),
        _AdminRequestTile(
          title: 'Yaralı sokak hayvanı',
          detail: 'Güven Mahallesi · Yüksek öncelik',
          color: const Color(0xFFB45B29),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const AdminRequestDetailScreen(),
            ),
          ),
        ),
        _AdminRequestTile(
          title: 'Sokak lambası çalışmıyor',
          detail: 'Atatürk Caddesi · İnceleme bekliyor',
          color: const Color(0xFFAE6A00),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const AdminRequestDetailScreen(),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Şehir yoğunluğu',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 10),
        Container(
          height: 150,
          decoration: BoxDecoration(
            color: const Color(0xFFE0EFEB),
            borderRadius: BorderRadius.circular(20),
          ),
          child: CustomPaint(painter: _MapPainter()),
        ),
        const SizedBox(height: 18),
        Text(
          'Onay bekleyen çözümler',
          style: Theme.of(context).textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        _AdminRequestTile(
          title: 'Konteyner temizliği',
          detail: 'Saha ekibi çözüm kanıtı yükledi',
          color: const Color(0xFF137C5E),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const QualityReviewScreen(),
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardMetricGrid extends StatelessWidget {
  const _DashboardMetricGrid();
  @override
  Widget build(BuildContext context) => GridView.count(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    crossAxisCount: 3,
    crossAxisSpacing: 10,
    childAspectRatio: 1.0,
    children: const [
      _MetricCard(value: '36', label: 'Açık talep', color: Color(0xFFAE6A00)),
      _MetricCard(
        value: '18',
        label: 'Bugün çözülen',
        color: Color(0xFF137C5E),
      ),
      _MetricCard(
        value: '3,4 sa',
        label: 'Ort. süre',
        color: Color(0xFF0C6E73),
      ),
    ],
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.value,
    required this.label,
    required this.color,
  });
  final String value;
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: color.withValues(alpha: .10),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10, color: Color(0xFF627576)),
        ),
      ],
    ),
  );
}

class AdminRequestQueueScreen extends StatelessWidget {
  const AdminRequestQueueScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
    children: [
      Text(
        'Talep havuzu',
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 6),
      const Text(
        'Yeni talepleri inceleyin, ilgili birime atayın veya reddedin.',
        style: TextStyle(color: Color(0xFF627576)),
      ),
      const SizedBox(height: 16),
      const Wrap(
        spacing: 8,
        children: [
          Chip(label: Text('Tümü')),
          Chip(label: Text('Yeni · 12')),
          Chip(label: Text('Öncelikli · 3')),
        ],
      ),
      const SizedBox(height: 10),
      _AdminRequestTile(
        title: 'Yaralı sokak hayvanı',
        detail: 'Veteriner İşleri · Yeni',
        color: const Color(0xFFB45B29),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const AdminRequestDetailScreen(),
          ),
        ),
      ),
      _AdminRequestTile(
        title: 'Sokak lambası çalışmıyor',
        detail: 'Aydınlatma · Yeni',
        color: const Color(0xFFAE6A00),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const AdminRequestDetailScreen(),
          ),
        ),
      ),
      _AdminRequestTile(
        title: 'Cenaze nakil talebi',
        detail: 'Mezarlıklar Müdürlüğü · Yeni',
        color: const Color(0xFF5C5A91),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const AdminRequestDetailScreen(),
          ),
        ),
      ),
    ],
  );
}

class _AdminRequestTile extends StatelessWidget {
  const _AdminRequestTile({
    required this.title,
    required this.detail,
    required this.color,
    required this.onTap,
  });
  final String title;
  final String detail;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        onTap: onTap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: .12),
          foregroundColor: color,
          child: const Icon(Icons.priority_high_rounded),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(detail),
        trailing: const Icon(Icons.chevron_right_rounded),
      ),
    ),
  );
}

class AdminRequestDetailScreen extends StatelessWidget {
  const AdminRequestDetailScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Talep inceleme')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          'Yaralı sokak hayvanı',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        const _StatusPill(label: 'Yeni talep'),
        const SizedBox(height: 20),
        const _DetailSection(
          title: 'Vatandaş açıklaması',
          child: Text(
            'Köşedeki kedi yürümekte zorlanıyor. Veteriner desteği rica ediyorum.',
          ),
        ),
        const SizedBox(height: 12),
        const _DetailSection(
          title: 'Konum',
          child: Text('Güven Mahallesi · İnönü Sokak, No: 12'),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AssignmentScreen()),
          ),
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text('Birim ve görevli ata'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Talep reddedildi ve vatandaşa bilgi gönderildi.'),
            ),
          ),
          icon: const Icon(Icons.close_rounded),
          label: const Text('Talebi reddet'),
        ),
      ],
    ),
  );
}

class AssignmentScreen extends StatefulWidget {
  const AssignmentScreen({super.key});
  @override
  State<AssignmentScreen> createState() => _AssignmentScreenState();
}

class _AssignmentScreenState extends State<AssignmentScreen> {
  String _staff = 'Selin Acar';
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Görev ata')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        const _DetailSection(
          title: 'Talep',
          child: Text('Yaralı sokak hayvanı\nGüven Mahallesi · Yüksek öncelik'),
        ),
        const SizedBox(height: 18),
        DropdownButtonFormField<String>(
          initialValue: 'Veteriner İşleri',
          decoration: const InputDecoration(labelText: 'Sorumlu birim'),
          items: const [
            DropdownMenuItem(
              value: 'Veteriner İşleri',
              child: Text('Veteriner İşleri'),
            ),
          ],
          onChanged: (_) {},
        ),
        const SizedBox(height: 14),
        DropdownButtonFormField<String>(
          initialValue: _staff,
          decoration: const InputDecoration(labelText: 'Saha görevlisi'),
          items: const [
            DropdownMenuItem(
              value: 'Selin Acar',
              child: Text('Selin Acar · 0,8 km · Müsait'),
            ),
            DropdownMenuItem(
              value: 'Emre Kaya',
              child: Text('Emre Kaya · 1,3 km · 2 açık görev'),
            ),
          ],
          onChanged: (value) => setState(() => _staff = value ?? _staff),
        ),
        const SizedBox(height: 26),
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Görev $_staff adlı saha görevlisine atandı.'),
                ),
              );
            },
            child: const Text('Görevi ata ve bildir'),
          ),
        ),
      ],
    ),
  );
}

class QualityReviewScreen extends StatelessWidget {
  const QualityReviewScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Çözüm kalite onayı')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          'Konteyner temizliği',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 7),
        const Text(
          'Saha ekibinin yüklediği kanıtları inceleyip sonucu onaylayın.',
          style: TextStyle(color: Color(0xFF627576)),
        ),
        const SizedBox(height: 22),
        Row(
          children: const [
            Expanded(
              child: _EvidencePhoto(
                label: 'Öncesi',
                icon: Icons.image_outlined,
              ),
            ),
            SizedBox(width: 12),
            Expanded(
              child: _EvidencePhoto(
                label: 'Sonrası',
                icon: Icons.task_alt_rounded,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const _DetailSection(
          title: 'Saha ekibi notu',
          child: Text('Konteyner alanı temizlendi ve çevre dezenfekte edildi.'),
        ),
        const SizedBox(height: 26),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: () => _finishReview(context, true),
            icon: const Icon(Icons.verified_rounded),
            label: const Text('Çözümü onayla'),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 52,
          child: OutlinedButton.icon(
            onPressed: () => _finishReview(context, false),
            icon: const Icon(Icons.reply_rounded),
            label: const Text('Eksik işlem için sahaya iade et'),
          ),
        ),
      ],
    ),
  );

  void _finishReview(BuildContext context, bool approved) {
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          approved
              ? 'Çözüm onaylandı, vatandaşa bildirim gönderildi.'
              : 'Görev saha ekibine iade edildi.',
        ),
      ),
    );
  }
}

class _EvidencePhoto extends StatelessWidget {
  const _EvidencePhoto({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    height: 140,
    decoration: BoxDecoration(
      color: const Color(0xFFE5F1F0),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 34, color: const Color(0xFF0C6E73)),
        const SizedBox(height: 8),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        const Text(
          'Çözüm kanıtı',
          style: TextStyle(fontSize: 11, color: Color(0xFF627576)),
        ),
      ],
    ),
  );
}

class NewsManagementScreen extends StatelessWidget {
  const NewsManagementScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Belediye gündemi yönetimi')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _showCreateNewsSheet(context),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Haber ekle'),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 92),
      children: [
        const Text(
          'Vatandaş ana sayfasında görünecek duyuru, çalışma ve etkinlik içeriklerini yönetin.',
          style: TextStyle(color: Color(0xFF627576), height: 1.4),
        ),
        const SizedBox(height: 18),
        const _NewsManageTile(
          title: 'Merkez Park yenileme çalışmaları başladı',
          category: 'Çalışma · Yayında',
        ),
        const _NewsManageTile(
          title: 'Hafta sonu çocuk atölyeleri başlıyor',
          category: 'Etkinlik · Yayında',
        ),
        const _NewsManageTile(
          title: 'Su kesintisi duyurusu',
          category: 'Duyuru · Taslak',
        ),
      ],
    ),
  );

  void _showCreateNewsSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          4,
          24,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Gündem içeriği oluştur',
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            const TextField(decoration: InputDecoration(labelText: 'Başlık')),
            const SizedBox(height: 10),
            const TextField(
              maxLines: 3,
              decoration: InputDecoration(labelText: 'Kısa açıklama'),
            ),
            const SizedBox(height: 10),
            const TextField(
              decoration: InputDecoration(
                labelText: 'Görsel ekle (final aşaması)',
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Haber taslak olarak kaydedildi.'),
                  ),
                );
              },
              child: const Text('Taslağı kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewsManageTile extends StatelessWidget {
  const _NewsManageTile({required this.title, required this.category});

  final String title;
  final String category;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: ListTile(
      leading: const CircleAvatar(
        backgroundColor: Color(0xFFE4F2F0),
        foregroundColor: Color(0xFF0C6E73),
        child: Icon(Icons.article_outlined),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(category),
      trailing: const Icon(Icons.more_horiz_rounded),
    ),
  );
}

class StaffManagementScreen extends StatelessWidget {
  const StaffManagementScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'Personel',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            onPressed: () => _showAddStaffSheet(context),
            icon: const Icon(Icons.person_add_alt_1_rounded),
          ),
        ],
      ),
      const SizedBox(height: 6),
      const Text(
        'Saha ekiplerini, birimlerini ve açık görevlerini yönetin.',
        style: TextStyle(color: Color(0xFF627576)),
      ),
      const SizedBox(height: 18),
      const _StaffTile(
        name: 'Selin Acar',
        unit: 'Veteriner İşleri',
        tasks: '1 açık görev',
        initials: 'S',
      ),
      const _StaffTile(
        name: 'Emre Kaya',
        unit: 'Elektrik ve Aydınlatma',
        tasks: '2 açık görev',
        initials: 'E',
      ),
      const _StaffTile(
        name: 'Mert Çelik',
        unit: 'Fen İşleri',
        tasks: 'Müsait',
        initials: 'M',
      ),
    ],
  );
  void _showAddStaffSheet(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Personel hesabı oluştur',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 16),
          const TextField(decoration: InputDecoration(labelText: 'Ad soyad')),
          const SizedBox(height: 10),
          const TextField(
            decoration: InputDecoration(labelText: 'E-posta adresi'),
          ),
          const SizedBox(height: 10),
          const TextField(decoration: InputDecoration(labelText: 'Birim')),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Personel daveti oluşturuldu.')),
                );
              },
              child: const Text('Davet oluştur'),
            ),
          ),
        ],
      ),
    ),
  );
}

class _StaffTile extends StatelessWidget {
  const _StaffTile({
    required this.name,
    required this.unit,
    required this.tasks,
    required this.initials,
  });
  final String name;
  final String unit;
  final String tasks;
  final String initials;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
    ),
    child: ListTile(
      leading: CircleAvatar(
        backgroundColor: const Color(0xFFE4F2F0),
        foregroundColor: const Color(0xFF0C6E73),
        child: Text(initials),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text('$unit · $tasks'),
      trailing: const Icon(Icons.chevron_right_rounded),
    ),
  );
}

class StaffHomeScreen extends StatefulWidget {
  const StaffHomeScreen({super.key});
  @override
  State<StaffHomeScreen> createState() => _StaffHomeScreenState();
}

class _StaffHomeScreenState extends State<StaffHomeScreen> {
  int _index = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Saha ekibi')),
    body: const StaffTasksScreen(),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (value) {
        if (value == 1) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const NotificationsScreen(),
            ),
          );
          return;
        }
        if (value == 2) {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ProfileScreen(
                name: 'Emre Kaya',
                roleLabel: 'Saha görevlisi · Elektrik ve Aydınlatma',
                initials: 'E',
              ),
            ),
          );
          return;
        }
        setState(() => _index = value);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.assignment_outlined),
          selectedIcon: Icon(Icons.assignment_rounded),
          label: 'Görevlerim',
        ),
        NavigationDestination(
          icon: Icon(Icons.notifications_none_rounded),
          selectedIcon: Icon(Icons.notifications_rounded),
          label: 'Bildirimler',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profil',
        ),
      ],
    ),
  );
}

class StaffTasksScreen extends StatelessWidget {
  const StaffTasksScreen({super.key});
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
    children: [
      Text(
        'Bugünkü görevler',
        style: Theme.of(context).textTheme.headlineSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 6),
      const Text(
        'Görevlerini öncelik ve konum sırasıyla tamamla.',
        style: TextStyle(color: Color(0xFF627576)),
      ),
      const SizedBox(height: 18),
      _AdminRequestTile(
        title: 'Sokak lambası arızası',
        detail: 'Atatürk Caddesi · 0,8 km · Yüksek öncelik',
        color: const Color(0xFFAE6A00),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const StaffTaskDetailScreen(),
          ),
        ),
      ),
      _AdminRequestTile(
        title: 'Kaldırım taşı onarımı',
        detail: 'Güven Mahallesi · 1,4 km',
        color: const Color(0xFF0C6E73),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const StaffTaskDetailScreen(),
          ),
        ),
      ),
    ],
  );
}

class StaffTaskDetailScreen extends StatefulWidget {
  const StaffTaskDetailScreen({super.key});
  @override
  State<StaffTaskDetailScreen> createState() => _StaffTaskDetailScreenState();
}

class _StaffTaskDetailScreenState extends State<StaffTaskDetailScreen> {
  String _status = 'Atandı';
  bool _proofAdded = false;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Görev detayı')),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        Text(
          'Sokak lambası arızası',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        _StatusPill(label: _status),
        const SizedBox(height: 20),
        const _DetailSection(
          title: 'Konum',
          child: Text(
            'Atatürk Caddesi, No: 28\nVatandaşa ait not: “Akşamları cadde karanlık kalıyor.”',
          ),
        ),
        const SizedBox(height: 18),
        DropdownButtonFormField<String>(
          initialValue: _status,
          decoration: const InputDecoration(labelText: 'Görev durumu'),
          items: const [
            DropdownMenuItem(value: 'Atandı', child: Text('Atandı')),
            DropdownMenuItem(
              value: 'İncelemeye alındı',
              child: Text('İncelemeye alındı'),
            ),
            DropdownMenuItem(
              value: 'Müdahale ediliyor',
              child: Text('Müdahale ediliyor'),
            ),
            DropdownMenuItem(
              value: 'Onay bekliyor',
              child: Text('Onay bekliyor (çözüldü)'),
            ),
          ],
          onChanged: (value) => setState(() => _status = value ?? _status),
        ),
        const SizedBox(height: 12),
        _RequestAttachmentTile(
          icon: Icons.camera_alt_outlined,
          title: _proofAdded
              ? 'Çözüm fotoğrafı eklendi'
              : 'Çözüm fotoğrafı ekle',
          subtitle: 'Sorunun giderilmiş halini belgeleyin',
          color: const Color(0xFF5C5A91),
          trailing: _proofAdded
              ? const Icon(Icons.check_circle_rounded, color: Color(0xFF137C5E))
              : const Icon(Icons.add_a_photo_outlined),
          onTap: () => setState(() => _proofAdded = true),
        ),
        const SizedBox(height: 12),
        const TextField(
          maxLines: 4,
          decoration: InputDecoration(
            labelText: 'Teknik not',
            hintText: 'Yapılan işlemi kısaca açıklayın.',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 52,
          child: FilledButton.icon(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  'Görev güncellendi, yönetici ve vatandaşa bildirim gönderildi.',
                ),
              ),
            ),
            icon: const Icon(Icons.update_rounded),
            label: const Text('Durumu güncelle'),
          ),
        ),
      ],
    ),
  );
}
