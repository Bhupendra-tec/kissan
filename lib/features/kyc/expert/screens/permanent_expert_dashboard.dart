import 'dart:io';

import 'package:flutter/material.dart';
import 'package:kissan/features/chat/screens/chat_list_screen.dart';

import '../../../../shared/state/profile_avatar_store.dart';
import '../../shared/theme/kyc_theme.dart';
import '../../shared/widgets/kyc_alert_banner.dart';
import '../../shared/widgets/kyc_dialog.dart';
import '../../shared/screens/universal_kyc_screen.dart';
import '../expert_kyc_repository.dart';

class _C {
  static const bg = Color(0xFFF8FAF9);
  static const card = Colors.white;
  static const border = Color(0xFFE2E8F0);
  static const text = Color(0xFF1E293B);
  static const muted = Color(0xFF64748B);

  static const green = Color(0xFF0F7D3A);
  static const greenLight = Color(0xFFE8F5E9);

  static const red = Color(0xFFD32F2F);
  static const redLight = Color(0xFFFDECEC);

  static const orange = Color(0xFFE8890C);
  static const orangeLight = Color(0xFFFFF5E3);
  static const orangeBorder = Color(0xFFF3D9A8);
  static const brown = Color(0xFFA35F0B);
}

class ExpertDashboardPage extends StatefulWidget {
  final String name;
  final KYCVerificationStatus currentStatus;

  const ExpertDashboardPage({
    super.key,
    required this.name,
    this.currentStatus = KYCVerificationStatus.unverified,
  });

  @override
  State<ExpertDashboardPage> createState() => _ExpertDashboardPageState();
}

class _ExpertDashboardPageState extends State<ExpertDashboardPage> {
  bool _onDuty = true;
  late KYCVerificationStatus _status;
  bool _prompted = false;
  final ExpertKYCRepository _kycRepo = ExpertKYCRepository();

  @override
  void initState() {
    super.initState();
    // An explicitly passed status wins; otherwise restore the shared
    // status so a previously verified expert stays verified this run.
    _status = widget.currentStatus != KYCVerificationStatus.unverified
        ? widget.currentStatus
        : _kycRepo.status;
    _kycRepo.updateStatus(_status);
    ProfileAvatarStore.instance.addListener(_onChange);
    WidgetsBinding.instance.addPostFrameCallback((_) => _maybePromptKyc());
  }

  @override
  void dispose() {
    ProfileAvatarStore.instance.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  void _maybePromptKyc() {
    if (_prompted) return;
    _prompted = true;
    if (_status == KYCVerificationStatus.unverified) {
      _showKycPromptDialog();
    }
  }

  void _showKycPromptDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return KYCVerificationDialog(
          onLater: () => Navigator.pop(context),
          onClickHere: () {
            Navigator.pop(context);
            _openExpertKYCScreen();
          },
        );
      },
    );
  }

  Future<void> _openExpertKYCScreen() async {
    final result = await Navigator.push<KYCVerificationStatus?>(
      context,
      MaterialPageRoute(builder: (context) => const UniversalKycScreen()),
    );

    if (result != null && mounted) {
      setState(() {
        _status = result;
      });
      _kycRepo.updateStatus(result);
      if (result == KYCVerificationStatus.submitted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Expert KYC verification request submitted. Waiting for admin approval.',
            ),
            backgroundColor: Color(0xFFD97706),
            duration: Duration(seconds: 4),
          ),
        );
      }
    }
  }

  String get _displayName {
    final n = widget.name.trim();
    if (n.isEmpty) return 'डा. समीर वाग्ले';
    return n[0].toUpperCase() + n.substring(1);
  }

  void _onStatusTap(KYCVerificationStatus target) {
    setState(() => _status = target);
    _kycRepo.updateStatus(target);
    if (target == KYCVerificationStatus.verified) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Expert KYC verified successfully! All features unlocked.',
          ),
          backgroundColor: Color(0xFF10B981),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  void _showRestrictedActionDialog() {
    final isSubmitted = _status == KYCVerificationStatus.submitted;
    final message = isSubmitted
        ? 'Your KYC verification is currently under review. This feature will become available after administrator approval.'
        : 'Complete your KYC verification to access this Expert feature.';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.lock_outline, color: Colors.orange, size: 24),
            const SizedBox(width: 8),
            const Text('Feature Locked'),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _openExpertKYCScreen();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F7D3A),
              foregroundColor: Colors.white,
            ),
            child: const Text('Complete KYC'),
          ),
        ],
      ),
    );
  }

  void _onFeatureTap(String featureName, bool isRestricted) {
    if (isRestricted) {
      _showRestrictedActionDialog();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Opening $featureName...'),
          backgroundColor: const Color(0xFF0F7D3A),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildQuickActionCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String subtitle,
    required bool isRestricted,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRestricted
                ? Colors.orange.withValues(alpha: 0.5)
                : const Color(0xFFE2E8F0),
            width: isRestricted ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                if (isRestricted)
                  const Icon(Icons.lock, size: 14, color: Colors.orange),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: isRestricted
                    ? Colors.orange.shade800
                    : const Color(0xFF64748B),
                fontWeight: isRestricted ? FontWeight.bold : FontWeight.normal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBar() {
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          const Text(
            'Expert KYC Mode:',
            style: TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          _buildStateChip('Unverified', KYCVerificationStatus.unverified),
          const SizedBox(width: 6),
          _buildStateChip('Submitted', KYCVerificationStatus.submitted),
          const SizedBox(width: 6),
          _buildStateChip('Verified', KYCVerificationStatus.verified),
        ],
      ),
    );
  }

  Widget _buildStateChip(String label, KYCVerificationStatus targetStatus) {
    final isSelected = _status == targetStatus;
    return GestureDetector(
      onTap: () => _onStatusTap(targetStatus),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? _C.green : Colors.white12,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white70,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isVerified = _status == KYCVerificationStatus.verified;

    return Scaffold(
      backgroundColor: _C.bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildStatusBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // TOP BAR: Kisan Logo, Notification, Profile Avatar
                    _TopBar(isVerified: isVerified),
                    const SizedBox(height: 16),

                    // KYC Status Alert Banner
                    KYCStatusAlertBanner(
                      status: _status,
                      onClickHere: _openExpertKYCScreen,
                    ),
                    const SizedBox(height: 16),

                    // GREETING & ON-DUTY TOGGLE
                    _Greeting(
                      name: _displayName,
                      onDuty: _onDuty && isVerified,
                      onToggle: () {
                        if (!isVerified) {
                          _showRestrictedActionDialog();
                        } else {
                          setState(() => _onDuty = !_onDuty);
                        }
                      },
                      isVerified: isVerified,
                    ),
                    const SizedBox(height: 16),

                    // WEATHER CARD
                    const _WeatherCard(),
                    const SizedBox(height: 20),

                    // QUICK ACTIONS HEADER
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'QUICK ACTIONS',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          'Instant Access',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F7D3A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // QUICK ACTIONS GRID (2x2)
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.6,
                      children: [
                        _buildQuickActionCard(
                          icon: Icons.medication,
                          iconBg: const Color(0xFFE8F5E9),
                          iconColor: const Color(0xFF0F7D3A),
                          title: 'औषधी सूची',
                          subtitle: 'Rx Directory',
                          isRestricted: !isVerified,
                          onTap: () => _onFeatureTap('औषधी सूची', !isVerified),
                        ),
                        _buildQuickActionCard(
                          icon: Icons.camera_alt,
                          iconBg: const Color(0xFFFFFBEB),
                          iconColor: const Color(0xFFB45309),
                          title: 'रोग स्क्यानर',
                          subtitle: 'AI Plant/Vet',
                          isRestricted: !isVerified,
                          onTap: () =>
                              _onFeatureTap('रोग स्क्यानर', !isVerified),
                        ),
                        _buildQuickActionCard(
                          icon: Icons.description,
                          iconBg: const Color(0xFFEFF6FF),
                          iconColor: const Color(0xFF2563EB),
                          title: 'प्रमाणपत्र',
                          subtitle: 'NVC Digital ID',
                          isRestricted: !isVerified,
                          onTap: () => _onFeatureTap('प्रमाणपत्र', !isVerified),
                        ),
                        _buildQuickActionCard(
                          icon: Icons.pin_drop,
                          iconBg: const Color(0xFFF3E8FF),
                          iconColor: const Color(0xFF7C3AED),
                          title: 'गोठ निरीक्षण',
                          subtitle: '१२ कि.मी. टाढा',
                          isRestricted: !isVerified,
                          onTap: () =>
                              _onFeatureTap('गोठ निरीक्षण', !isVerified),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const _StatsGrid(),
                    const SizedBox(height: 20),
                    _SectionHeader(
                      title: 'तत्काल आपतकालीन परामर्श',
                      trailing: GestureDetector(
                        onTap: () {
                          if (!isVerified) _showRestrictedActionDialog();
                        },
                        child: const _Pill(
                          text: '२ प्रतिक्षामा',
                          color: _C.red,
                          filled: true,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    _UrgentCaseCard(
                      onTap: () {
                        if (!isVerified) {
                          _showRestrictedActionDialog();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Opening consultation case...'),
                            ),
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    _CropConsultCard(
                      onTap: () {
                        if (!isVerified) {
                          _showRestrictedActionDialog();
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Opening crop consult case...'),
                            ),
                          );
                        }
                      },
                    ),
                    Align(
                      alignment: Alignment.center,
                      child: TextButton(
                        onPressed: () {
                          if (!isVerified) _showRestrictedActionDialog();
                        },
                        child: const Text(
                          'सबै ६ परामर्शहरू हेर्नुहोस् (View All Cases)',
                          style: TextStyle(
                            color: _C.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const _SectionHeader(
                      title: 'क्षेत्रीय महामारी तथा बाली रोग चेतावनी',
                      trailing: Text(
                        'उच्च सतर्कता',
                        style: TextStyle(
                          color: _C.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const _SurveillanceCard(),
                    const SizedBox(height: 20),
                    const _SectionHeader(
                      title: 'आजको फिल्ड खटनपटन (Field Visit)',
                      trailing: Text(
                        '१२ कि.मी. टाढा',
                        style: TextStyle(color: _C.muted, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const _FieldDispatchCard(),
                    const SizedBox(height: 20),
                    _SectionHeader(
                      title: 'हालै जारी गरिएका पुर्जी (Recent Rx)',
                      trailing: GestureDetector(
                        onTap: () {},
                        child: const Text(
                          'सबै पुर्जी',
                          style: TextStyle(
                            color: _C.green,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const _RxTile(
                      id: '#KC-8910',
                      status: 'डेलिभर भयो',
                      title: 'जर्सी गाई थुनेलो नियन्त्रण (Mastitis Rx)',
                      subtitle: 'औषधी पसल: काभ्रे एग्रोभेट • आज बिहान ९:१५',
                    ),
                    const SizedBox(height: 8),
                    const _RxTile(
                      id: '#KC-8902',
                      status: 'सम्पन्न',
                      title: 'गोलभेंडा डढुवा (Tomato Late Blight)',
                      subtitle: 'किसान: रामकुमार श्रेष्ठ • ५.० ★ मूल्याङ्कन',
                    ),
                    const SizedBox(height: 20),
                    const _BalanceCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Top bar (same arrangement as the farmer/buyer dashboards)
// ---------------------------------------------------------------------------
class _TopBar extends StatelessWidget {
  final bool isVerified;
  const _TopBar({required this.isVerified});

  @override
  Widget build(BuildContext context) {
    final avatarPath = ProfileAvatarStore.instance.avatarPath;
    final hasAvatar =
        avatarPath != null &&
        avatarPath.isNotEmpty &&
        File(avatarPath).existsSync();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: _C.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.eco, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kisan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: _C.text,
                  ),
                ),
                Text(
                  'Nepal Krishi',
                  style: TextStyle(
                    fontSize: 12,
                    color: _C.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              tooltip: 'Chats',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChatListScreen()),
                );
              },
              icon: const Icon(
                Icons.chat_bubble_outline,
                color: Color(0xFF15963F),
              ),
            ),
            Stack(
              children: [
                IconButton(
                  onPressed: () {},
                  icon: const Icon(
                    Icons.notifications_outlined,
                    color: _C.text,
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 4),
            Stack(
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: Colors.grey.shade300,
                  backgroundImage: hasAvatar
                      ? FileImage(File(avatarPath))
                      : null,
                  child: hasAvatar
                      ? null
                      : const Icon(Icons.person, color: _C.green, size: 22),
                ),
                if (isVerified)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check,
                        size: 12,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Greeting (expert name + credential, on-duty toggle on the right)
// ---------------------------------------------------------------------------
class _Greeting extends StatelessWidget {
  final bool onDuty;
  final VoidCallback onToggle;
  final String name;
  final bool isVerified;
  const _Greeting({
    required this.name,
    required this.onDuty,
    required this.onToggle,
    required this.isVerified,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _C.text,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'NVC #4128 • वरिष्ठ पशु चिकित्सक तथा बाली विज्ञ (MoALD)',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: _C.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.fromLTRB(10, 6, 6, 6),
            decoration: BoxDecoration(
              color: onDuty ? _C.greenLight : const Color(0xFFEDEFEE),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: onDuty ? _C.green : _C.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isVerified ? (onDuty ? 'खुला छ' : 'बन्द छ') : 'लगाइएको (KYC)',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: isVerified
                        ? (onDuty ? _C.green : _C.muted)
                        : Colors.orange.shade800,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: isVerified
                        ? (onDuty ? _C.green : _C.muted)
                        : Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Weather card (same as the farmer/buyer dashboards)
// ---------------------------------------------------------------------------
class _WeatherCard extends StatelessWidget {
  const _WeatherCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF5EE),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.wb_sunny_rounded,
              color: Colors.amber,
              size: 32,
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '26°C',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _C.text,
                      ),
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Partly Cloudy',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _C.green,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2),
                Text(
                  'Bharatpur Valley • Updated now',
                  style: TextStyle(fontSize: 11, color: _C.muted),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.water_drop, size: 12, color: Colors.blue),
                    SizedBox(width: 4),
                    Text(
                      'HUM 68%',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.umbrella, size: 12, color: Colors.blueAccent),
                    SizedBox(width: 4),
                    Text(
                      'RAIN 20%',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Stats (2 x 2)
// ---------------------------------------------------------------------------
class _StatsGrid extends StatelessWidget {
  const _StatsGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.55,
      children: const [
        _StatCard(
          icon: Icons.event_available,
          tag: 'आज',
          tagColor: _C.green,
          value: '८',
          label: 'आजका अपोइन्टमेन्ट',
        ),
        _StatCard(
          icon: Icons.receipt_long,
          tag: 'बाँकी',
          tagColor: _C.orange,
          value: '३',
          label: 'बाँकी ई-पुर्जी (Rx)',
        ),
        _StatCard(
          icon: Icons.agriculture,
          tag: '१२ कि.मी.',
          tagColor: _C.muted,
          value: '१',
          label: 'फिल्ड • प्रत्यक्ष गोठ भ्रमण',
        ),
        _StatCard(
          icon: Icons.account_balance_wallet_outlined,
          tag: '+१४%',
          tagColor: _C.green,
          value: 'रु. ५,४५०',
          label: 'आजको आम्दानी',
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String tag, value, label;
  final Color tagColor;
  const _StatCard({
    required this.icon,
    required this.tag,
    required this.tagColor,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: _C.green, size: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: tagColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  tag,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: tagColor,
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: _C.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 11, color: _C.muted),
          ),
        ],
      ),
    );
  }
}

class _UrgentCaseCard extends StatelessWidget {
  final VoidCallback onTap;
  const _UrgentCaseCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _C.redLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.red.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _C.red.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.emergency, color: _C.red, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'गाई गोठ, धुनीवेश्वर-७ • दुध सुकेको र ज्वरो',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: _C.text,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'किसान: रमेश आचार्य • आपतकालीन कल',
                    style: TextStyle(fontSize: 11.5, color: _C.muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: _C.red),
          ],
        ),
      ),
    );
  }
}

class _CropConsultCard extends StatelessWidget {
  final VoidCallback onTap;
  const _CropConsultCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _C.orangeLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _C.orangeBorder),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _C.orange.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.grass, color: _C.brown, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'सुन्तला बोट सुक्ने समस्या (Citrus Decline)',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: _C.text,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'किसान: सीता देवकोटा • गोरखा नगरपालिका-३',
                    style: TextStyle(fontSize: 11.5, color: _C.muted),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: _C.brown),
          ],
        ),
      ),
    );
  }
}

class _SurveillanceCard extends StatelessWidget {
  const _SurveillanceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _C.orangeLight,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: _C.orange,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'चितवन र नवलपरासी क्षेत्रमा लम्पी स्किन रोग (Lumpy Skin) को उच्च जोखिम',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: _C.text,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'विशेषज्ञ सल्लाह: गोठ सरसफाई र भ्याक्सिनेसन अनिवार्य गर्नुहोस्।',
                  style: TextStyle(fontSize: 11, color: _C.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldDispatchCard extends StatelessWidget {
  const _FieldDispatchCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.pin_drop, color: _C.green, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'नारायणगढ कृषि फर्म • गोठ निरीक्षण',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: _C.text,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'निर्धारित समय: दिउँसो २:०० बजे • जिपिएस ट्र्याक चालू',
                  style: TextStyle(fontSize: 11, color: _C.muted),
                ),
              ],
            ),
          ),
          const _Pill(text: 'स्वीकृत', color: _C.green),
        ],
      ),
    );
  }
}

class _RxTile extends StatelessWidget {
  final String id, status, title, subtitle;
  const _RxTile({
    required this.id,
    required this.status,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _C.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      id,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: _C.green,
                      ),
                    ),
                    const SizedBox(width: 6),
                    _Pill(text: status, color: _C.green),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: _C.text,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: _C.muted),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: _C.muted),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _C.greenLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.green.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'कुल जम्मा आम्दानी (Total Payout)',
                style: TextStyle(
                  fontSize: 11,
                  color: _C.muted,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'रु. १,२४,८००',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: _C.text,
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: _C.green,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            child: const Text(
              'Withdraw (भक्तानी)',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: _C.text,
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  final bool filled;
  const _Pill({required this.text, required this.color, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: filled ? color : color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: filled ? Colors.white : color,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
