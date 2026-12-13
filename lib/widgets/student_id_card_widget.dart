import 'package:material_ui/material_ui.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/formatters.dart';

/// Official CR80-ratio Digital Student ID Card matching `StudentIdCard.tsx`
/// on the Instivra Web Management System:
/// - Deep Navy Header Band with Institute Logo & uppercase Serif Name
/// - Subtle architectural stripes & tagline ("LEARN. LEAD. SUCCEED.")
/// - Overlapping Right Student Portrait Photo
/// - Bottom-Left Translucent Institute Logo Watermark
/// - Authentic Scannable Code 39 Barcode + Issue Date + Diagonal Corner Accent
class StudentIdCardWidget extends StatelessWidget {
  final String studentName;
  final String studentCode;
  final String? studentAvatarUrl;
  final String instituteName;
  final String? instituteLogoUrl;
  final String? createdAtIso;
  final VoidCallback? onTap;

  const StudentIdCardWidget({
    super.key,
    required this.studentName,
    required this.studentCode,
    this.studentAvatarUrl,
    required this.instituteName,
    this.instituteLogoUrl,
    this.createdAtIso,
    this.onTap,
  });

  static const double _designWidth = 580;
  static const double _designHeight = 364;

  @override
  Widget build(BuildContext context) {
    final issueDate = Formatters.formatShortDate(
      createdAtIso ?? DateTime.now().toIso8601String(),
    );
    final hasLogo =
        instituteLogoUrl != null && instituteLogoUrl!.trim().isNotEmpty;
    final hasAvatar =
        studentAvatarUrl != null && studentAvatarUrl!.trim().isNotEmpty;

    final cardContent = Container(
      width: _designWidth,
      height: _designHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: AppColors.idNavyStart.withValues(alpha: 0.18),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // ── MAIN 3-BAND VERTICAL LAYOUT ──
          Column(
            children: [
              // 1. Top Deep Navy Header Band (36.3% => 132px)
              SizedBox(
                height: 132,
                width: double.infinity,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      stops: [0.0, 0.55, 1.0],
                      colors: [
                        AppColors.idNavyStart,
                        AppColors.idNavyMid,
                        AppColors.idNavyEnd,
                      ],
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Subtle architectural highlight stripes
                      Positioned(
                        left: 270,
                        top: 0,
                        bottom: 0,
                        child: Row(
                          children: [
                            Container(
                              width: 18,
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 11,
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                            const SizedBox(width: 12),
                            Container(
                              width: 18,
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                          ],
                        ),
                      ),

                      // Institute Logo + Name + Tagline
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 18, 210, 18),
                        child: Row(
                          children: [
                            // Institute Logo Box
                            Container(
                              width: 78,
                              height: 78,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.96),
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.15),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: hasLogo
                                  ? Image.network(
                                      instituteLogoUrl!,
                                      fit: BoxFit.contain,
                                      errorBuilder: (_, _, _) =>
                                          _logoInitials(instituteName),
                                    )
                                  : _logoInitials(instituteName),
                            ),
                            const SizedBox(width: 16),

                            // Institute Name & Tagline
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    instituteName.toUpperCase(),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.serifHeading(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      height: 1.12,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Container(
                                    height: 1.2,
                                    width: double.infinity,
                                    color: Colors.white.withValues(alpha: 0.35),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'LEARN. LEAD. SUCCEED.',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 2.1,
                                      color: const Color(0xFFE2EEFF)
                                          .withValues(alpha: 0.90),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 2. Middle White Body (36.8% => 134px)
              SizedBox(
                height: 134,
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(26, 0, 212, 0),
                  child: Row(
                    children: [
                      const Text(
                        'STUDENT\nID CARD',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          height: 1.15,
                          letterSpacing: -0.3,
                          color: AppColors.idNavyText,
                        ),
                      ),
                      Container(
                        width: 1.5,
                        height: 70,
                        margin: const EdgeInsets.symmetric(horizontal: 18),
                        color: const Color(0xFFCBD5E1),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              studentName.toUpperCase(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.idNavyText,
                                height: 1.15,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'STUDENT NUMBER',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                                color: AppColors.idNavyLabel,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              studentCode,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // 3. Bottom Light-Gray Footer Band (26.9% => 98px)
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: AppColors.idFooterBg,
                  child: Stack(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(126, 12, 24, 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Scannable Code 39 Barcode
                            Expanded(
                              flex: 6,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: 44,
                                    width: double.infinity,
                                    child: CustomPaint(
                                      painter: _Code39BarcodePainter(
                                        code: studentCode,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    studentCode,
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 2.2,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 28),

                            // Issue Date
                            Expanded(
                              flex: 4,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'ISSUE DATE',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.0,
                                      color: AppColors.idNavyLabel,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    issueDate,
                                    style: const TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Bottom-Right Dark Navy Diagonal Corner Triangle Accent
                      const Positioned(
                        right: 0,
                        bottom: 0,
                        child: SizedBox(
                          width: 68,
                          height: 68,
                          child: CustomPaint(
                            painter: _CornerTrianglePainter(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // ── BOTTOM-LEFT TRANSLUCENT INSTITUTE LOGO WATERMARK ──
          Positioned(
            left: 10,
            bottom: -8,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.10,
                child: SizedBox(
                  width: 112,
                  height: 112,
                  child: hasLogo
                      ? ColorFiltered(
                          colorFilter: const ColorFilter.matrix(<double>[
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0.2126, 0.7152, 0.0722, 0, 0,
                            0, 0, 0, 1, 0,
                          ]),
                          child: Image.network(
                            instituteLogoUrl!,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) =>
                                _watermarkFallback(instituteName),
                          ),
                        )
                      : _watermarkFallback(instituteName),
                ),
              ),
            ),
          ),

          // ── OVERLAPPING RIGHT STUDENT PORTRAIT PHOTO ──
          Positioned(
            top: 28,
            right: 26,
            child: Container(
              width: 178,
              height: 218,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.idNavyText.withValues(alpha: 0.22),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: hasAvatar
                    ? Image.network(
                        studentAvatarUrl!,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                        errorBuilder: (_, _, _) =>
                            _avatarFallback(studentName),
                      )
                    : _avatarFallback(studentName),
              ),
            ),
          ),
        ],
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: _designWidth / _designHeight,
        child: FittedBox(
          fit: BoxFit.contain,
          child: cardContent,
        ),
      ),
    );
  }

  Widget _logoInitials(String name) {
    return Center(
      child: Text(
        Formatters.initials(name),
        style: AppTheme.serifHeading(
          fontSize: 26,
          color: AppColors.idNavyText,
        ),
      ),
    );
  }

  Widget _watermarkFallback(String name) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.idNavyText, width: 4),
      ),
      child: Center(
        child: Text(
          Formatters.initials(name),
          style: AppTheme.serifHeading(
            fontSize: 34,
            color: AppColors.idNavyText,
          ),
        ),
      ),
    );
  }

  Widget _avatarFallback(String name) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFE2ECF7), Color(0xFFCBD9EA)],
        ),
      ),
      child: Center(
        child: Text(
          Formatters.initials(name),
          style: const TextStyle(
            fontSize: 52,
            fontWeight: FontWeight.w800,
            color: AppColors.idNavyText,
          ),
        ),
      ),
    );
  }
}

/// Authentic Code 39 Barcode Painter matching `StudentIdCard.tsx`.
class _Code39BarcodePainter extends CustomPainter {
  final String code;

  const _Code39BarcodePainter({required this.code});

  static const Map<String, String> _code39Map = {
    '0': 'nnnwwnwnn',
    '1': 'wnnwnnnnw',
    '2': 'nnwwnnnnw',
    '3': 'wnwwnnnnn',
    '4': 'nnnwwnnnw',
    '5': 'wnnwwnnnn',
    '6': 'nnwwwnnnn',
    '7': 'nnnwnnwnw',
    '8': 'wnnwnnwnn',
    '9': 'nnwwnnwnn',
    'A': 'wnnnnwnnw',
    'B': 'nnwnnwnnw',
    'C': 'wnwnnwnnn',
    'D': 'nnnnwwnnw',
    'E': 'wnnnwwnnn',
    'F': 'nnwnwwnnn',
    'G': 'nnnnnwwnw',
    'H': 'wnnnnwwnn',
    'I': 'nnwnnwwnn',
    'J': 'nnnnwwwnn',
    'K': 'wnnnnnnww',
    'L': 'nnwnnnnww',
    'M': 'wnwnnnnwn',
    'N': 'nnnnwnnww',
    'O': 'wnnnwnnwn',
    'P': 'nnwnwnnwn',
    'Q': 'nnnnnnwww',
    'R': 'wnnnnnwwn',
    'S': 'nnwnnnwwn',
    'T': 'nnnnwnwwn',
    'U': 'wwnnnnnnw',
    'V': 'nwwnnnnnw',
    'W': 'wwwnnnnnn',
    'X': 'nwnnwnnnw',
    'Y': 'wwnnwnnnn',
    'Z': 'nwwnwnnnn',
    '-': 'nwnnnnwnw',
    '.': 'wwnnnnwnn',
    ' ': 'nwwnnnwnn',
    '*': 'nwnnwnwnn',
  };

  @override
  void paint(Canvas canvas, Size size) {
    final clean =
        '*${code.toUpperCase().replaceAll(RegExp(r'[^0-9A-Z\-. ]'), '')}*';
    const narrow = 1.6;
    const wide = 4.0;
    const gap = 1.6;

    final bars = <({double x, double w})>[];
    double x = 0;

    for (int i = 0; i < clean.length; i++) {
      final pattern = _code39Map[clean[i]] ?? _code39Map['-']!;
      for (int j = 0; j < pattern.length; j++) {
        final w = pattern[j] == 'w' ? wide : narrow;
        if (j.isEven) {
          bars.add((x: x, w: w));
        }
        x += w;
      }
      x += gap;
    }

    final totalWidth = (x - gap).clamp(1.0, double.infinity);
    final scaleX = size.width / totalWidth;

    final paint = Paint()
      ..color = const Color(0xFF0F172A)
      ..style = PaintingStyle.fill;

    for (final bar in bars) {
      canvas.drawRect(
        Rect.fromLTWH(
          bar.x * scaleX,
          0,
          (bar.w * scaleX).clamp(1.0, double.infinity),
          size.height,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _Code39BarcodePainter oldDelegate) {
    return oldDelegate.code != code;
  }
}

class _CornerTrianglePainter extends CustomPainter {
  const _CornerTrianglePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.idNavyText
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
