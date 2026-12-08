import 'package:flutter/material.dart';

import 'citizen_home.dart';
import 'citizen_map.dart';
import 'infrastructure_report.dart';
import 'map_report_detail.dart';
import 'profile_screen.dart';
import 'funeral_requests_store.dart';
import 'funeral_request_detail.dart';
import 'infrastructure_requests_store.dart';
import 'manager_operations_screen.dart';
import 'field_operations_screen.dart';

void _returnToLogin(BuildContext context) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    (route) => false,
  );
}

void main() => runApp(const SmartCityApp());

class SmartCityApp extends StatelessWidget {
  const SmartCityApp({super.key});

  @override
  Widget build(BuildContext context) {
    const brandColor = Color(0xFF0C6E73);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Akıllı Şehir',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: brandColor),
        scaffoldBackgroundColor: const Color(0xFFF7FAFA),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: _fieldBorder(const Color(0xFFD5E1E1)),
          enabledBorder: _fieldBorder(const Color(0xFFD5E1E1)),
          focusedBorder: _fieldBorder(brandColor, width: 1.5),
        ),
      ),
      home: const LoginScreen(),
    );
  }

  static OutlineInputBorder _fieldBorder(Color color, {double width = 1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(22),
      borderSide: BorderSide(color: color, width: width),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim().toLowerCase();
    final Widget destination = switch (email) {
      'yonetici@demo.com' => const ManagerOperationsScreen(onLogout: _returnToLogin),
      'usta@demo.com' => const FieldOperationsScreen(onLogout: _returnToLogin),
      _ => const CitizenHomeScreen(),
    };
    Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => destination));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: SmartCityLogo(size: 136)),
                    const SizedBox(height: 12),
                    const Text(
                      'ŞEHİR',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF111111),
                        fontSize: 31,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 7),
                    const Text(
                      'Akıllı Şehir Yönetim Platformu',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF242424),
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 42),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'E-posta adresi',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'E-posta adresinizi girin.';
                        }
                        if (!value.contains('@')) {
                          return 'Geçerli bir e-posta adresi girin.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _login(),
                      decoration: InputDecoration(
                        hintText: 'Şifre',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          tooltip: _obscurePassword
                              ? 'Şifreyi göster'
                              : 'Şifreyi gizle',
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Şifrenizi girin.';
                        }
                        if (value.length < 6) {
                          return 'Şifre en az 6 karakter olmalı.';
                        }
                        return null;
                      },
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => ScaffoldMessenger.of(context)
                            .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Şifre yenileme ekranı sonraki adımda eklenecek.',
                                ),
                              ),
                            ),
                        child: const Text('Şifremi unuttum'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed: _login,
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                          ),
                        ),
                        child: const Text('Giriş yap'),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        const Expanded(child: Divider()),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'Vize Demo Girişi',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        const Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DemoRoleButton(
                            title: 'Vatandaş',
                            person: 'Ayşe Y.',
                            onPressed: () => Navigator.of(context)
                                .pushReplacement(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const CitizenHomeScreen(),
                                  ),
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DemoRoleButton(
                            title: 'Yönetici',
                            person: 'Zeynep D.',
                            onPressed: () => Navigator.of(context)
                                .pushReplacement(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const ManagerOperationsScreen(onLogout: _returnToLogin),
                                  ),
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: DemoRoleButton(
                            title: 'Saha Ekibi',
                            person: 'Emre K.',
                            onPressed: () => Navigator.of(context)
                                .pushReplacement(
                                  MaterialPageRoute<void>(
                                    builder: (_) => const FieldOperationsScreen(onLogout: _returnToLogin),
                                  ),
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 38),
                    Center(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('Hesabın yok mu? '),
                          TextButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    const CitizenRegistrationScreen(),
                              ),
                            ),
                            child: const Text('Vatandaş olarak kayıt ol'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SmartCityLogo extends StatelessWidget {
  const SmartCityLogo({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _SmartCityLogoPainter(const Color(0xFF0C5A5F)),
      ),
    );
  }
}

class _SmartCityLogoPainter extends CustomPainter {
  const _SmartCityLogoPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final w = size.width;
    final h = size.height;
    final base = h * .76;

    final leftBuilding = Path()
      ..moveTo(w * .20, base)
      ..lineTo(w * .20, h * .47)
      ..lineTo(w * .37, h * .37)
      ..lineTo(w * .37, base)
      ..close();
    final centerBuilding = Path()
      ..moveTo(w * .37, base)
      ..lineTo(w * .37, h * .24)
      ..lineTo(w * .57, h * .24)
      ..lineTo(w * .57, base)
      ..close();
    final rightBuilding = Path()
      ..moveTo(w * .57, base)
      ..lineTo(w * .57, h * .42)
      ..lineTo(w * .76, h * .42)
      ..lineTo(w * .76, base)
      ..close();
    canvas.drawPath(leftBuilding, stroke);
    canvas.drawPath(centerBuilding, stroke);
    canvas.drawPath(rightBuilding, stroke);
    canvas.drawLine(Offset(w * .25, base), Offset(w * .50, h * .89), stroke);
    canvas.drawLine(Offset(w * .50, h * .89), Offset(w * .73, base), stroke);

    for (final point in [
      Offset(w * .27, h * .54),
      Offset(w * .27, h * .64),
      Offset(w * .47, h * .36),
      Offset(w * .47, h * .49),
      Offset(w * .65, h * .53),
      Offset(w * .65, h * .63),
    ]) {
      canvas.drawCircle(point, w * .025, fill);
    }

    final nodes = [
      Offset(w * .08, h * .39),
      Offset(w * .25, h * .17),
      Offset(w * .50, h * .08),
      Offset(w * .76, h * .18),
      Offset(w * .92, h * .40),
      Offset(w * .08, h * .67),
      Offset(w * .92, h * .67),
    ];
    final connections = [
      [0, 1],
      [1, 2],
      [2, 3],
      [3, 4],
      [0, 5],
      [4, 6],
      [5, 0],
      [6, 4],
    ];
    for (final line in connections) {
      canvas.drawLine(nodes[line[0]], nodes[line[1]], stroke);
    }
    for (final node in nodes) {
      canvas.drawCircle(node, w * .058, Paint()..color = Colors.white);
      canvas.drawCircle(node, w * .058, stroke);
      canvas.drawCircle(node, w * .018, fill);
    }
  }

  @override
  bool shouldRepaint(covariant _SmartCityLogoPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class DemoRoleButton extends StatelessWidget {
  const DemoRoleButton({
    super.key,
    required this.title,
    required this.person,
    required this.onPressed,
  });

  final String title;
  final String person;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(86),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
        foregroundColor: const Color(0xFF111111),
        side: const BorderSide(color: Color(0xFFC9D1D2)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '($person)',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class CitizenRegistrationScreen extends StatefulWidget {
  const CitizenRegistrationScreen({super.key});

  @override
  State<CitizenRegistrationScreen> createState() =>
      _CitizenRegistrationScreenState();
}

class _CitizenRegistrationScreenState extends State<CitizenRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hidePassword = true;
  bool _acceptedTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _register() {
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptedTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Devam etmek için kullanım koşullarını onaylayın.'),
        ),
      );
      return;
    }
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const CitizenHomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'ŞEHİR',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            children: [
              Text(
                'Hesabını oluştur',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF111111),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Vatandaş hesabınızla belediye hizmetlerine erişebilirsiniz.',
                style: TextStyle(
                  color: Color(0xFF242424),
                  fontSize: 16,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 36),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Ad ve soyad',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: _requiredValidator,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'E-posta adresi',
                  hintText: 'ornek@eposta.com',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'E-posta adresinizi girin.';
                  }
                  return value.contains('@')
                      ? null
                      : 'Geçerli bir e-posta adresi girin.';
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Telefon numarası',
                  hintText: '05XX XXX XX XX',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Telefon numaranızı girin.';
                  }
                  return value.replaceAll(RegExp(r'[^0-9]'), '').length >= 10
                      ? null
                      : 'Geçerli bir telefon numarası girin.';
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passwordController,
                obscureText: _hidePassword,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _register(),
                decoration: InputDecoration(
                  labelText: 'Şifre',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    tooltip: _hidePassword ? 'Şifreyi göster' : 'Şifreyi gizle',
                    onPressed: () =>
                        setState(() => _hidePassword = !_hidePassword),
                    icon: Icon(
                      _hidePassword
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.length < 6) {
                    return 'Şifreniz en az 6 karakter olmalı.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              CheckboxListTile(
                value: _acceptedTerms,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: const Text(
                  'KVKK ve Kullanım Koşullarını okudum, onaylıyorum',
                  style: TextStyle(fontSize: 14, height: 1.35),
                ),
                onChanged: (value) =>
                    setState(() => _acceptedTerms = value ?? false),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: _register,
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: const Text('Vatandaş hesabı oluştur'),
                ),
              ),
              const SizedBox(height: 14),
              Center(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('Zaten hesabın var mı?'),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Giriş yap'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String? _requiredValidator(String? value) {
    return value == null || value.trim().isEmpty ? 'Bu alan zorunludur.' : null;
  }
}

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

class MyRequestsScreen extends StatefulWidget {
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() => _MyRequestsScreenState();
}

class _MyRequestsScreenState extends State<MyRequestsScreen> {
  String _filter = 'Tümü';
  final _sampleSelections = <String>{};

  static const _samples = [
    (
      icon: Icons.lightbulb_outline_rounded,
      title: 'Sokak lambası çalışmıyor',
      address: 'Atatürk Caddesi',
      date: '12 Ekim',
      status: 'İnceleniyor',
      color: Color(0xFFAE6A00),
      group: 'İnceleniyor',
      category: 'Aydınlatma',
    ),
    (
      icon: Icons.pets_outlined,
      title: 'Yaralı hayvan bildirimi',
      address: 'Güven Mahallesi',
      date: '10 Ekim',
      status: 'Saha ekibine atandı',
      color: Color(0xFFAE6A00),
      group: 'İnceleniyor',
      category: 'Sokak Hayvanı',
    ),
    (
      icon: Icons.cleaning_services_outlined,
      title: 'Konteyner temizliği',
      address: 'Cumhuriyet Mahallesi',
      date: '4 Ekim',
      status: 'Çözüldü',
      color: Color(0xFF137C5E),
      group: 'Çözüldü',
      category: 'Çöp & Temizlik',
    ),
  ];

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF07575E);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'İşlemlerim',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(58),
            child: Container(
              height: 48,
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              decoration: BoxDecoration(
                color: const Color(0xFFE7EDED),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: teal,
                  borderRadius: BorderRadius.circular(14),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: const Color(0xFF263D3E),
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
                tabs: const [
                  Tab(text: 'Arıza Bildirimleri'),
                  Tab(text: 'Cenaze Talepleri'),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            ValueListenableBuilder<List<InfrastructureRequest>>(
              valueListenable: infrastructureRequests,
              builder: (context, requests, _) {
                final showDrafts = _filter == 'Tümü';
                final samples = _samples
                    .where((item) => _filter == 'Tümü' || item.group == _filter)
                    .toList();
                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final filter in [
                            'Tümü',
                            'Açık',
                            'İnceleniyor',
                            'Çözüldü',
                          ])
                            Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: ChoiceChip(
                                label: Text(filter),
                                selected: _filter == filter,
                                showCheckmark: false,
                                onSelected: (_) =>
                                    setState(() => _filter = filter),
                                selectedColor: teal,
                                backgroundColor: const Color(0xFFF0F4F3),
                                side: BorderSide(
                                  color: _filter == filter
                                      ? teal
                                      : const Color(0xFFD8E2E1),
                                ),
                                labelStyle: TextStyle(
                                  color: _filter == filter
                                      ? Colors.white
                                      : const Color(0xFF304446),
                                  fontSize: 12,
                                ),
                                shape: const StadiumBorder(),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (showDrafts)
                      for (final request in requests)
                        _RequestListItem(
                          icon: Icons.report_problem_outlined,
                          title: '${request.category} bildirimi',
                          subtitle: '${request.address} · Örnek',
                          date: _date(request.createdAt),
                          status: 'Taslak (demo)',
                          color: teal,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => MapReportDetailScreen(
                                title: '${request.category} bildirimi',
                                address: '${request.address} (örnek)',
                                category: request.category,
                                status: 'Taslak (demo)',
                                isResolved: false,
                                count: null,
                                selected: false,
                                onToggle: () {},
                                onDirections: () {},
                                isDraft: true,
                                note: request.note,
                                dateLabel: _date(request.createdAt),
                                previousReportTitle:
                                    request.previousReportTitle,
                              ),
                            ),
                          ),
                        ),
                    for (final item in samples)
                      _RequestListItem(
                        icon: item.icon,
                        title: item.title,
                        subtitle: item.address,
                        date: item.date,
                        status: item.status,
                        color: item.color,
                        onTap: () => _openDetail(
                          context,
                          item.title,
                          item.status,
                          item.address,
                          item.date,
                          item.category,
                        ),
                      ),
                    if (samples.isEmpty && (!showDrafts || requests.isEmpty))
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Text(
                          'Bu durumda bildirim bulunmuyor.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                );
              },
            ),
            ValueListenableBuilder(
              valueListenable: funeralRequests,
              builder: (context, requests, _) {
                if (requests.isEmpty) {
                  return const Center(
                    child: Text('Henüz cenaze talebiniz bulunmuyor.'),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    final request = requests[index];
                    return _RequestListItem(
                      icon: Icons.volunteer_activism_outlined,
                      title: 'Cenaze ve defin talebi',
                      subtitle: 'Talep No: ${request.id}',
                      date: _date(request.createdAt),
                      status: 'Taslak (demo)',
                      color: teal,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => FuneralRequestDetailScreen(
                            title: request.deceasedName,
                            code: request.id,
                            date: request.createdAt,
                            services: request.services,
                            status: 'Taslak (demo)',
                            location: request.locationAddress,
                            initialNote: request.notes,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 6),
            child: Row(
              children: [
                _MyRequestsNavItem(
                  icon: Icons.home_outlined,
                  label: 'Ana sayfa',
                  onTap: () => Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute<void>(
                      builder: (_) => const CitizenHomeScreen(),
                    ),
                    (route) => false,
                  ),
                ),
                _MyRequestsNavItem(
                  icon: Icons.map_outlined,
                  label: 'Harita',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CitizenMapScreen(),
                    ),
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Material(
                        color: teal,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  const InfrastructureReportScreen(),
                            ),
                          ),
                          child: const SizedBox(
                            width: 52,
                            height: 52,
                            child: Icon(
                              Icons.add_rounded,
                              size: 34,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Arıza Bildir',
                        style: TextStyle(fontSize: 10),
                      ),
                    ],
                  ),
                ),
                _MyRequestsNavItem(
                  icon: Icons.format_list_bulleted_rounded,
                  label: 'İşlemlerim',
                  selected: true,
                  onTap: () {},
                ),
                _MyRequestsNavItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Profil',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ProfileScreen(
                        name: 'Ayşe Yılmaz',
                        roleLabel: 'Vatandaş hesabı',
                        initials: 'A',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openDetail(
    BuildContext context,
    String title,
    String status,
    String address,
    String date,
    String category,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MapReportDetailScreen(
          title: title,
          status: status,
          address: address,
          category: category,
          dateLabel: '$date (örnek)',
          isResolved: status == 'Çözüldü',
          count: null,
          selected: _sampleSelections.contains(title),
          onToggle: () => setState(() {
            if (!_sampleSelections.add(title)) {
              _sampleSelections.remove(title);
            }
          }),
          onDirections: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Yol tarifi henüz bağlantılı değil.')),
          ),
        ),
      ),
    );
  }
}

class _MyRequestsNavItem extends StatelessWidget {
  const _MyRequestsNavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 2),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF07575E) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : Colors.black87,
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: selected ? Colors.white : Colors.black87,
              ),
            ),
          ],
        ),
      ),
    ),
  );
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

class _RequestListItem extends StatelessWidget {
  const _RequestListItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.status,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String date;
  final String status;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE3EAE9)),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F0EE),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: const Color(0xFF07575E), size: 23),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF627576),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 12,
                          color: Color(0xFF627576),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            date,
                            style: const TextStyle(
                              color: Color(0xFF627576),
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        status,
                        style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF718788)),
            ],
          ),
        ),
      ),
    ),
  );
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
