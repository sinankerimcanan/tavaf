import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const TavafSayarApp());
}

class TavafSayarApp extends StatelessWidget {
  const TavafSayarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tavaf Sayar',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'serif',
      ),
      home: const TavafPage(),
    );
  }
}

class TavafPage extends StatefulWidget {
  const TavafPage({super.key});

  @override
  State<TavafPage> createState() => _TavafPageState();
}

class _TavafPageState extends State<TavafPage>
    with SingleTickerProviderStateMixin {
  int _turSayisi = 0;
  bool _tamamlandi = false;
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  static const int _maxTur = 7;

  // Tur isimleri
  static const List<String> _turIsimleri = [
    'Birinci Tur',
    'İkinci Tur',
    'Üçüncü Tur',
    'Dördüncü Tur',
    'Beşinci Tur',
    'Altıncı Tur',
    'Yedinci Tur',
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _turArti() {
    if (_tamamlandi) return;
    HapticFeedback.mediumImpact();
    _animController.forward().then((_) => _animController.reverse());
    setState(() {
      if (_turSayisi < _maxTur) {
        _turSayisi++;
        if (_turSayisi == _maxTur) {
          _tamamlandi = true;
        }
      }
    });
  }

  void _sifirla() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A3A1A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Sıfırla',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'Tavaf sayacı sıfırlansın mı?',
          style: TextStyle(color: Color(0xFFB8D4B8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal',
                style: TextStyle(color: Color(0xFF81C784))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              HapticFeedback.lightImpact();
              setState(() {
                _turSayisi = 0;
                _tamamlandi = false;
              });
            },
            child: const Text('Sıfırla'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A1F0A),
              Color(0xFF0D2B0D),
              Color(0xFF1A3A1A),
              Color(0xFF0D2B0D),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Üst bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '✦ TAVAF SAYAR ✦',
                          style: TextStyle(
                            color: Color(0xFFFFD700),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Kâbe-i Muazzama',
                          style: TextStyle(
                            color: Color(0xFF81C784),
                            fontSize: 11,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: _sifirla,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: const Color(0xFF4CAF50), width: 1),
                          borderRadius: BorderRadius.circular(20),
                          color: const Color(0xFF1B5E20).withValues(alpha: 0.4),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.refresh,
                                color: Color(0xFF81C784), size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Sıfırla',
                              style: TextStyle(
                                  color: Color(0xFF81C784), fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // İnce çizgi
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      const Color(0xFFFFD700).withValues(alpha: 0.5),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Kabe ikonlu dekoratif alan
              _buildKabeDecor(),

              const SizedBox(height: 16),

              // Tur göstergesi
              _buildTurGostergesi(),

              const SizedBox(height: 24),

              // Büyük sayaç
              Expanded(
                child: Center(
                  child: _tamamlandi
                      ? _buildTamamlandiEkrani()
                      : _buildSayacButon(size),
                ),
              ),

              // Alt bilgi
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Column(
                  children: [
                    if (!_tamamlandi && _turSayisi < _maxTur)
                      Text(
                        _turSayisi < _maxTur
                            ? '${_maxTur - _turSayisi} tur kaldı'
                            : '',
                        style: const TextStyle(
                          color: Color(0xFF66BB6A),
                          fontSize: 14,
                          letterSpacing: 1,
                        ),
                      ),
                    const SizedBox(height: 8),
                    const Text(
                      'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيم',
                      style: TextStyle(
                        color: Color(0xFFFFD700),
                        fontSize: 16,
                        letterSpacing: 1,
                      ),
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

  Widget _buildKabeDecor() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildOrnamentLine(),
          const SizedBox(width: 12),
          // Kabe simgesi (basit geometrik)
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              border: Border.all(color: const Color(0xFFFFD700), width: 1.5),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    border:
                        Border.all(color: const Color(0xFFFFD700), width: 1),
                  ),
                ),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFD700),
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _buildOrnamentLine(),
        ],
      ),
    );
  }

  Widget _buildOrnamentLine() {
    return Row(
      children: List.generate(
        4,
        (i) => Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: i % 2 == 0 ? 20 : 6,
          height: 1.5,
          color: const Color(0xFFFFD700).withValues(alpha: 0.5 + i * 0.1),
        ),
      ),
    );
  }

  Widget _buildTurGostergesi() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          // 7 daire
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_maxTur, (index) {
              final tamamlandi = index < _turSayisi;
              final aktif = index == _turSayisi && !_tamamlandi;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 5),
                width: aktif ? 36 : 28,
                height: aktif ? 36 : 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: tamamlandi
                      ? const Color(0xFF2E7D32)
                      : aktif
                          ? const Color(0xFF4CAF50).withValues(alpha: 0.2)
                          : const Color(0xFF1A3A1A),
                  border: Border.all(
                    color: tamamlandi
                        ? const Color(0xFF4CAF50)
                        : aktif
                            ? const Color(0xFF81C784)
                            : const Color(0xFF2E7D32).withValues(alpha: 0.4),
                    width: aktif ? 2 : 1.5,
                  ),
                  boxShadow: tamamlandi || aktif
                      ? [
                          BoxShadow(
                            color: const Color(0xFF4CAF50)
                                .withValues(alpha: tamamlandi ? 0.4 : 0.2),
                            blurRadius: 8,
                            spreadRadius: 1,
                          )
                        ]
                      : null,
                ),
                child: Center(
                  child: tamamlandi
                      ? const Icon(Icons.check,
                          color: Color(0xFF81C784), size: 14)
                      : Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: aktif
                                ? const Color(0xFF81C784)
                                : const Color(0xFF4CAF50).withValues(alpha: 0.4),
                            fontSize: aktif ? 14 : 11,
                            fontWeight: aktif
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                ),
              );
            }),
          ),
          const SizedBox(height: 12),
          // Aktif tur ismi
          if (_turSayisi < _maxTur)
            Text(
              _tamamlandi ? '' : _turIsimleri[_turSayisi],
              style: const TextStyle(
                color: Color(0xFF81C784),
                fontSize: 13,
                letterSpacing: 2,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSayacButon(Size size) {
    return GestureDetector(
      onTapDown: (_) => _turArti(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: Container(
          width: size.width * 0.72,
          height: size.width * 0.72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFF2E7D32).withValues(alpha: 0.8),
                const Color(0xFF1B5E20).withValues(alpha: 0.6),
                const Color(0xFF0A1F0A),
              ],
              stops: const [0.3, 0.7, 1.0],
            ),
            border: Border.all(
              color: const Color(0xFF4CAF50),
              width: 2.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
              BoxShadow(
                color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
                blurRadius: 60,
                spreadRadius: 10,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Dış halka dekor
              Container(
                width: size.width * 0.66,
                height: size.width * 0.66,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFFFFD700).withValues(alpha: 0.15),
                    width: 1,
                  ),
                ),
              ),
              // İç içerik
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$_turSayisi',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: size.width * 0.22,
                      fontWeight: FontWeight.w300,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'TUR',
                    style: TextStyle(
                      color: const Color(0xFF81C784),
                      fontSize: size.width * 0.038,
                      letterSpacing: 6,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF4CAF50).withValues(alpha: 0.4),
                        width: 1,
                      ),
                    ),
                    child: const Text(
                      'DOKUN',
                      style: TextStyle(
                        color: Color(0xFF81C784),
                        fontSize: 11,
                        letterSpacing: 4,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTamamlandiEkrani() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Altın daire
        Container(
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                const Color(0xFFFFD700).withValues(alpha: 0.3),
                const Color(0xFFFFD700).withValues(alpha: 0.05),
              ],
            ),
            border: Border.all(
              color: const Color(0xFFFFD700),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFFD700).withValues(alpha: 0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: const Center(
            child: Text(
              '✓',
              style: TextStyle(
                color: Color(0xFFFFD700),
                fontSize: 72,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
        ),
        const SizedBox(height: 32),
        const Text(
          'TAVAF TAMAMLANDI',
          style: TextStyle(
            color: Color(0xFFFFD700),
            fontSize: 20,
            fontWeight: FontWeight.bold,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          '7 Tur Başarıyla Tamamlandı',
          style: TextStyle(
            color: Color(0xFF81C784),
            fontSize: 14,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Allah kabul etsin 🤲',
          style: TextStyle(
            color: Color(0xFFB8D4B8),
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 32),
        GestureDetector(
          onTap: _sifirla,
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2E7D32), Color(0xFF1B5E20)],
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFF4CAF50), width: 1),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4CAF50).withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Text(
              'Yeni Tavaf Başlat',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
