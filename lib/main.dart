import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:math' as math;

void main() {
  runApp(const UmarProfileApp());
}

// ─── Theme Colors ───────────────────────────────────────────────────────────
const Color kPurpleDark   = Color(0xFF1A0533);
const Color kPurpleMid    = Color(0xFF3D0C6E);
const Color kPurpleAccent = Color(0xFF7B2FBE);
const Color kPurpleLight  = Color(0xFFB47FE8);
const Color kNeonPurple   = Color(0xFFCE93F8);
const Color kGoldAccent   = Color(0xFFFFD700);
const Color kWhite        = Color(0xFFFFFFFF);
const Color kWhiteSoft    = Color(0xFFF3E8FF);

class UmarProfileApp extends StatelessWidget {
  const UmarProfileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Umar Adha – Profile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kPurpleAccent,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: kPurpleDark,
        fontFamily: 'Georgia',
      ),
      home: const ProfileScreen(),
    );
  }
}

// ─── Profile Screen ──────────────────────────────────────────────────────────
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _pulseController;
  late AnimationController _slideController;

  late Animation<double> _floatAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  bool _showBio = false;
  bool _showHobbies = false;
  int _tappedHobby = -1;

  final List<Map<String, dynamic>> _hobbies = [
    {'icon': '🥾', 'label': 'Hiking'},
    {'icon': '🎱', 'label': 'Snooker'},
    {'icon': '🏐', 'label': 'Volleyball'},
    {'icon': '🎮', 'label': 'Gaming'},
  ];

  @override
  void initState() {
    super.initState();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();

    _floatAnimation = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.4),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeIn),
    );

    // Stagger bio & hobbies reveal
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) setState(() => _showBio = true);
    });
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _showHobbies = true);
    });
  }

  @override
  void dispose() {
    _floatController.dispose();
    _pulseController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  Future<void> _launchEmail() async {
    final uri = Uri(scheme: 'mailto', path: 'umaradha0@gmail.com');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _launchPhone() async {
    final uri = Uri(scheme: 'tel', path: '+60173852395');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied! ✨'),
        backgroundColor: kPurpleAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // ── Animated background ──
          const _AnimatedBackground(),

          // ── Main scrollable content ──
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Column(
                    children: [
                      // ── Profile avatar ──
                      _buildAvatar(),
                      const SizedBox(height: 20),

                      // ── Name & title card ──
                      _buildNameCard(),
                      const SizedBox(height: 16),

                      // ── Info cards row ──
                      _buildInfoRow(),
                      const SizedBox(height: 16),

                      // ── Contact card ──
                      _buildContactCard(),
                      const SizedBox(height: 16),

                      // ── Bio card ──
                      AnimatedOpacity(
                        opacity: _showBio ? 1 : 0,
                        duration: const Duration(milliseconds: 600),
                        child: _buildBioCard(),
                      ),
                      const SizedBox(height: 16),

                      // ── Hobbies card ──
                      AnimatedOpacity(
                        opacity: _showHobbies ? 1 : 0,
                        duration: const Duration(milliseconds: 600),
                        child: _buildHobbiesCard(),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Avatar ─────────────────────────────────────────────────────────────────
  Widget _buildAvatar() {
    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (_, child) => Transform.translate(
        offset: Offset(0, _floatAnimation.value),
        child: child,
      ),
      child: AnimatedBuilder(
        animation: _pulseAnimation,
        builder: (_, child) => Transform.scale(
          scale: _pulseAnimation.value,
          child: child,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer glow ring
            Container(
              width: 152,
              height: 152,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [kNeonPurple, kGoldAccent, kPurpleLight, kNeonPurple],
                ),
                boxShadow: [
                  BoxShadow(
                    color: kNeonPurple.withOpacity(0.6),
                    blurRadius: 30,
                    spreadRadius: 6,
                  ),
                ],
              ),
            ),
            // White border
            Container(
              width: 144,
              height: 144,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: kWhite,
              ),
            ),
            // Profile image
            ClipOval(
              child: Image.asset(
                'assets/images/profile.jpg',
                width: 138,
                height: 138,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 138,
                  height: 138,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [kPurpleAccent, kPurpleLight],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Text('UA', style: TextStyle(fontSize: 42, color: kWhite, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ),
            // Online badge
            Positioned(
              bottom: 6,
              right: 6,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: const Color(0xFF00E676),
                  shape: BoxShape.circle,
                  border: Border.all(color: kPurpleDark, width: 3),
                  boxShadow: [
                    BoxShadow(color: const Color(0xFF00E676).withOpacity(0.6), blurRadius: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Name Card ───────────────────────────────────────────────────────────────
  Widget _buildNameCard() {
    return _GlassCard(
      child: Column(
        children: [
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [kNeonPurple, kGoldAccent, kNeonPurple],
            ).createShader(bounds),
            child: const Text(
              'Umar Adha',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                color: kWhite,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const Text(
            'bin Ariffin',
            style: TextStyle(
              fontSize: 18,
              color: kWhiteSoft,
              fontStyle: FontStyle.italic,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [kPurpleAccent, kPurpleLight]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              '✦  Proud Selangorian  ✦',
              style: TextStyle(color: kWhite, fontSize: 12, letterSpacing: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Info Row ────────────────────────────────────────────────────────────────
  Widget _buildInfoRow() {
    return Row(
      children: [
        Expanded(
          child: _InfoTile(
            icon: Icons.cake_rounded,
            label: 'Date of Birth',
            value: '12 Feb 2026',
            iconColor: kGoldAccent,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _InfoTile(
            icon: Icons.location_on_rounded,
            label: 'Hometown',
            value: 'Selayang,\nSelangor',
            iconColor: kNeonPurple,
          ),
        ),
      ],
    );
  }

  // ─── Contact Card ────────────────────────────────────────────────────────────
  Widget _buildContactCard() {
    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel(text: 'Contact Me'),
          const SizedBox(height: 14),
          _ContactRow(
            icon: FontAwesomeIcons.envelope,
            label: 'umaradha0@gmail.com',
            color: const Color(0xFFEA4335),
            onTap: _launchEmail,
            onLongPress: () => _copyToClipboard('umaradha0@gmail.com', 'Email'),
          ),
          const SizedBox(height: 12),
          _ContactRow(
            icon: FontAwesomeIcons.phone,
            label: '+60 17-385 2395',
            color: const Color(0xFF25D366),
            onTap: _launchPhone,
            onLongPress: () => _copyToClipboard('+60173852395', 'Phone number'),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Text(
              'Tap to open  •  Long-press to copy',
              style: TextStyle(color: kPurpleLight, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Bio Card ────────────────────────────────────────────────────────────────
  Widget _buildBioCard() {
    return _GlassCard(
      child: Column(
        children: [
          const _SectionLabel(text: 'About Me'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: kPurpleMid.withOpacity(0.4),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: kPurpleLight.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                const Icon(Icons.format_quote, color: kGoldAccent, size: 28),
                const SizedBox(height: 6),
                const Text(
                  'I like hiking, snooker, volleyball\nand playing video games.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: kWhiteSoft,
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                    height: 1.6,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Text('— ', style: TextStyle(color: kGoldAccent)),
                    Text('Umar Adha', style: TextStyle(color: kNeonPurple, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Hobbies Card ────────────────────────────────────────────────────────────
  Widget _buildHobbiesCard() {
    return _GlassCard(
      child: Column(
        children: [
          const _SectionLabel(text: 'My Hobbies'),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 2.2,
            ),
            itemCount: _hobbies.length,
            itemBuilder: (_, i) {
              final isTapped = _tappedHobby == i;
              return GestureDetector(
                onTapDown: (_) => setState(() => _tappedHobby = i),
                onTapUp: (_) => Future.delayed(
                  const Duration(milliseconds: 200),
                  () { if (mounted) setState(() => _tappedHobby = -1); },
                ),
                onTapCancel: () => setState(() => _tappedHobby = -1),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  transform: isTapped
                      ? (Matrix4.identity()..scale(0.93))
                      : Matrix4.identity(),
                  decoration: BoxDecoration(
                    gradient: isTapped
                        ? LinearGradient(colors: [kGoldAccent.withOpacity(0.8), kPurpleAccent])
                        : LinearGradient(
                            colors: [kPurpleMid, kPurpleAccent.withOpacity(0.6)],
                          ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isTapped ? kGoldAccent : kPurpleLight.withOpacity(0.3),
                      width: isTapped ? 1.5 : 1,
                    ),
                    boxShadow: isTapped
                        ? [BoxShadow(color: kGoldAccent.withOpacity(0.3), blurRadius: 12)]
                        : [],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(_hobbies[i]['icon']!, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      Text(
                        _hobbies[i]['label']!,
                        style: TextStyle(
                          color: isTapped ? kPurpleDark : kWhite,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ─── Reusable Widgets ────────────────────────────────────────────────────────

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kPurpleMid.withOpacity(0.55),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: kPurpleLight.withOpacity(0.25), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: kPurpleAccent.withOpacity(0.2),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: child,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 4, height: 20, color: kGoldAccent, margin: const EdgeInsets.only(right: 10)),
        Text(
          text,
          style: const TextStyle(
            color: kNeonPurple,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: 1.2,
          ),
        ),
      ],
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color iconColor;
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kPurpleMid.withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kPurpleLight.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(color: kPurpleAccent.withOpacity(0.15), blurRadius: 14),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 26),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(color: kPurpleLight, fontSize: 11)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: kWhite, fontWeight: FontWeight.bold, fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  const _ContactRow({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            FaIcon(icon, color: color, size: 18),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: kWhite, fontSize: 13.5),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: color.withOpacity(0.6), size: 14),
          ],
        ),
      ),
    );
  }
}

// ─── Animated Background ─────────────────────────────────────────────────────
class _AnimatedBackground extends StatefulWidget {
  const _AnimatedBackground();

  @override
  State<_AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<_AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 8))
      ..repeat();
    _anim = Tween<double>(begin: 0, end: 2 * math.pi).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => CustomPaint(
        painter: _BgPainter(_anim.value),
        child: Container(),
      ),
    );
  }
}

class _BgPainter extends CustomPainter {
  final double angle;
  _BgPainter(this.angle);

  @override
  void paint(Canvas canvas, Size size) {
    // Base gradient
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [kPurpleDark, Color(0xFF0D001A), kPurpleMid],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Animated floating orbs
    final orbPaint = Paint()..blendMode = BlendMode.screen;

    final orbData = [
      (size.width * 0.2, size.height * 0.15, 120.0, kPurpleAccent.withOpacity(0.35)),
      (size.width * 0.8, size.height * 0.3, 90.0, kNeonPurple.withOpacity(0.2)),
      (size.width * 0.5, size.height * 0.75, 150.0, kPurpleMid.withOpacity(0.4)),
    ];

    for (var i = 0; i < orbData.length; i++) {
      final (cx, cy, r, color) = orbData[i];
      final dx = math.cos(angle + i * 2.1) * 20;
      final dy = math.sin(angle + i * 1.7) * 20;
      orbPaint.shader = RadialGradient(
        colors: [color, Colors.transparent],
      ).createShader(Rect.fromCircle(center: Offset(cx + dx, cy + dy), radius: r));
      canvas.drawCircle(Offset(cx + dx, cy + dy), r, orbPaint);
    }

    // Subtle grid dots
    final dotPaint = Paint()
      ..color = kPurpleLight.withOpacity(0.06)
      ..style = PaintingStyle.fill;
    const spacing = 40.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.angle != angle;
}
