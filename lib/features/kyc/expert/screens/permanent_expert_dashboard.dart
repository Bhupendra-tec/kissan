import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../shared/state/profile_avatar_store.dart';
import '../../../../shared/widgets/app_bottom_nav_bar.dart';
import '../../../experts/screens/vet_profile.dart' show VetProfilePage;
import '../../../market/screens/marketplace_screen.dart';
import '../../shared/theme/kyc_theme.dart';

class _C {
  static const bg = Color(0xFFF5F8F6);
  static const card = Colors.white;
  static const border = Color(0xFFE3EAE6);
  static const text = Color(0xFF16231C);
  static const muted = Color(0xFF6F7C75);

  static const green = Color(0xFF1E7B4B);
  static const greenLight = Color(0xFFE6F3EB);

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
    this.currentStatus = KYCVerificationStatus.verified,
  });

  @override
  State<ExpertDashboardPage> createState() => _ExpertDashboardPageState();
}

class _ExpertDashboardPageState extends State<ExpertDashboardPage> {
  int _selectedIndex = 0;
  bool _onDuty = true;
  late KYCVerificationStatus _status;

  @override
  void initState() {
    super.initState();
    _status = widget.currentStatus;
    ProfileAvatarStore.instance.addListener(_onChange);

    if (_status == KYCVerificationStatus.verified) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Your KYC verified'),
              backgroundColor: Color(0xFF10B981),
              duration: Duration(seconds: 3),
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    ProfileAvatarStore.instance.removeListener(_onChange);
    super.dispose();
  }

  void _onChange() {
    if (mounted) setState(() {});
  }

  String get _displayName {
    final n = widget.name.trim();
    if (n.isEmpty) return 'डा. समीर वाग्ले';
    return n[0].toUpperCase() + n.substring(1);
  }

  void _onStatusTap(KYCVerificationStatus target) {
    if (target == KYCVerificationStatus.verified) {
      setState(() => _status = target);
    } else {
      Navigator.pop(context, target);
    }
  }

  Widget _buildStatusBar() {
    return Container(
      color: Colors.black87,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          const Text(
            'Expert KYC:',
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
          color: isSelected ? KYCDashboardTheme.primaryBlue : Colors.white12,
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
    return Scaffold(
      backgroundColor: _C.bg,
      // Reusable component: index 0 = Home
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
      body: SafeArea(
        child: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return Column(
          children: [
            _buildStatusBar(),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                children: [
                  _Header(
                    name: _displayName,
                    onDuty: _onDuty,
                    onToggle: () => setState(() => _onDuty = !_onDuty),
                  ),
                  const SizedBox(height: 16),
                  const _StatsGrid(),
                  const SizedBox(height: 20),
                  const _SectionHeader(
                    title: 'तत्काल आपतकालीन परामर्श',
                    trailing: _Pill(text: '२ प्रतिक्षामा', color: _C.red, filled: true),
                  ),
                  const SizedBox(height: 10),
                  const _UrgentCaseCard(),
                  const SizedBox(height: 12),
                  const _CropConsultCard(),
                  Align(
                    alignment: Alignment.center,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text('सबै ६ परामर्शहरू हेर्नुहोस् (View All Cases)',
                          style: TextStyle(color: _C.green, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const _SectionHeader(
                    title: 'क्षेत्रीय महामारी तथा बाली रोग चेतावनी',
                    trailing: Text('उच्च सतर्कता',
                        style: TextStyle(
                            color: _C.orange, fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 10),
                  const _SurveillanceCard(),
                  const SizedBox(height: 20),
                  const _SectionHeader(
                    title: 'आजको फिल्ड खटनपटन (Field Visit)',
                    trailing: Text('१२ कि.मी. टाढा',
                        style: TextStyle(color: _C.muted, fontSize: 12)),
                  ),
                  const SizedBox(height: 10),
                  const _FieldDispatchCard(),
                  const SizedBox(height: 20),
                  const _SectionHeader(title: 'विशेषज्ञ क्लिनिकल औजारहरू'),
                  const SizedBox(height: 10),
                  const _ToolsGrid(),
                  const SizedBox(height: 20),
                  _SectionHeader(
                    title: 'हालै जारी गरिएका पुर्जी (Recent Rx)',
                    trailing: GestureDetector(
                      onTap: () {},
                      child: const Text('सबै पुर्जी',
                          style: TextStyle(
                              color: _C.green, fontSize: 12, fontWeight: FontWeight.w700)),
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
          ],
        );
      case 1:
        return const MarketplaceScreen();
      case 3:
        return const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.people_outline, size: 75, color: Color(0xFF15963F)),
              SizedBox(height: 18),
              Text('Community', style: TextStyle(fontSize: 27, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('Connect with the Kissan community', style: TextStyle(fontSize: 16, color: Colors.grey)),
            ],
          ),
        );
      case 4:
        return VetProfilePage(name: widget.name);
      default:
        return const SizedBox.shrink();
    }
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------
class _Header extends StatelessWidget {
  final bool onDuty;
  final VoidCallback onToggle;
  final String name;
  const _Header({required this.name, required this.onDuty, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final avatarPath = ProfileAvatarStore.instance.avatarPath;
    final hasAvatar =
        avatarPath != null && avatarPath.isNotEmpty && File(avatarPath).existsSync();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: _C.greenLight,
              backgroundImage: hasAvatar ? FileImage(File(avatarPath)) : null,
              child:
                  hasAvatar ? null : const Icon(Icons.person, color: _C.green, size: 28),
            ),
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: onDuty ? _C.green : _C.muted,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800, color: _C.text)),
              const SizedBox(height: 2),
              const Text('NVC #4128 • वरिष्ठ पशु चिकित्सक तथा बाली विज्ञ (MoALD)',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: _C.muted)),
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
                Text(onDuty ? 'खुला छ' : 'बन्द छ',
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: onDuty ? _C.green : _C.muted)),
                const SizedBox(width: 6),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: onDuty ? _C.green : _C.muted,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Stack(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: _C.border),
              ),
              child: const Icon(Icons.notifications_none, color: _C.text),
            ),
            Positioned(
              right: 9,
              top: 9,
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  color: _C.red,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
              ),
            ),
          ],
        ),
      ],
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
    return _Card(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _IconBox(icon: icon, size: 32),
              const Spacer(),
              _Pill(text: tag, color: tagColor),
            ],
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.w800, color: _C.text)),
          ),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, color: _C.muted)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Urgent consultation (red left border)
// ---------------------------------------------------------------------------
class _UrgentCaseCard extends StatelessWidget {
  const _UrgentCaseCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 4, color: _C.red),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        _Pill(
                          text: 'गम्भीर आपतकालीन • ३ मिनेट अघि',
                          color: _C.red,
                          icon: Icons.warning_amber_rounded,
                        ),
                        Spacer(),
                        Text('रु. ४५०',
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _C.muted)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Replace with Image.network / Image.asset of the animal.
                        Container(
                          width: 72,
                          height: 72,
                          decoration: BoxDecoration(
                            color: _C.greenLight,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.pets, color: _C.green, size: 32),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('होल्सटिन गाई: पेट फुलेको र श्वासप्रश्वास समस्या',
                                  style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      color: _C.text)),
                              SizedBox(height: 2),
                              Text('Acute Ruminal Bloat & Respiratory Distress',
                                  style: TextStyle(fontSize: 11, color: _C.muted)),
                              SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.person_outline,
                                      size: 14, color: _C.muted),
                                  SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      'रामबहादुर केसी • थाक्रे-३, धादिङ',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontSize: 11.5, color: _C.muted),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const _VoiceNote(),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              foregroundColor: _C.green,
                              side: const BorderSide(color: _C.green),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('केस विवरण'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 3,
                          child: ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _C.green,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('भिडियो कल सुरु (रु. ४५०)'),
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _VoiceNote extends StatefulWidget {
  const _VoiceNote();

  @override
  State<_VoiceNote> createState() => _VoiceNoteState();
}

class _VoiceNoteState extends State<_VoiceNote> {
  bool _playing = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: _C.greenLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => setState(() => _playing = !_playing),
            child: CircleAvatar(
              radius: 17,
              backgroundColor: _C.green,
              child: Icon(_playing ? Icons.pause : Icons.play_arrow,
                  color: Colors.white, size: 20),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                      child: Text('लक्षण अडियो • ट्याप गरी सुन्नुहोस्',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: _C.text)),
                    ),
                    Text('०:४८',
                        style: TextStyle(fontSize: 11.5, color: _C.muted)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: const LinearProgressIndicator(
                    value: 0.0,
                    minHeight: 4,
                    backgroundColor: Colors.white,
                    color: _C.green,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Crop consultation
// ---------------------------------------------------------------------------
class _CropConsultCard extends StatelessWidget {
  const _CropConsultCard();

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              _Pill(
                text: '११:३० AM • १५ मिनेट बाँकी',
                color: _C.green,
                icon: Icons.schedule,
              ),
              Spacer(),
              Text('बाली परामर्श • रु. ३५०',
                  style: TextStyle(fontSize: 11.5, color: _C.muted)),
            ],
          ),
          const SizedBox(height: 10),
          const Text('कागती/सुन्तला खैरो खटिरा र पात डढुवा',
              style: TextStyle(
                  fontSize: 15.5, fontWeight: FontWeight.w800, color: _C.text)),
          const SizedBox(height: 4),
          const Row(
            children: [
              Icon(Icons.person_outline, size: 14, color: _C.muted),
              SizedBox(width: 4),
              Expanded(
                child: Text(
                  'सुनिता गुरुङ • पालुङटार, गोरखा (१.२ रोपनी बगैंचा)',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: _C.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Row(
            children: [
              Icon(Icons.photo_library_outlined, size: 14, color: _C.muted),
              SizedBox(width: 4),
              Text('३ तस्बिर संलग्न',
                  style: TextStyle(fontSize: 11.5, color: _C.muted)),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.videocam_outlined, size: 18),
              label: const Text('भिडियो रुम खोल्नुहोस्'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _C.greenLight,
                foregroundColor: _C.green,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Regional surveillance
// ---------------------------------------------------------------------------
class _SurveillanceCard extends StatelessWidget {
  const _SurveillanceCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _C.orangeLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _C.orangeBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: _C.orange,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.warning_amber_rounded,
                    color: Colors.white, size: 22),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('काभ्रेपलाञ्चोक र भक्तपुर',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: _C.text)),
                    SizedBox(height: 2),
                    Text(
                      'गहुँको पहेँलो सिन्दुरे र फौजी कीरा • ४२ रिपोर्ट दर्ता',
                      style: TextStyle(fontSize: 11.5, color: _C.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Yellow Rust (Puccinia striiformis) को प्रकोप तीव्र रूपमा फैलिएको पुष्टि। '
            '२५ किसान समूहद्वारा तत्काल सल्फर वा प्रोपिकोनाजोल स्प्रे सिफारिस अनुरोध। '
            '५५ हेक्टर जोखिम क्षेत्र • ७८% फैलावट • ४ स्थानीय तह • गहुँ / मकै।',
            style: TextStyle(fontSize: 12, height: 1.4, color: _C.text),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _C.brown,
                    side: const BorderSide(color: _C.brown),
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const FittedBox(
                      fit: BoxFit.scaleDown, child: Text('नयाँ क्लस्टर दर्ता')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _C.brown,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const FittedBox(
                      fit: BoxFit.scaleDown, child: Text('किसान SMS चेतावनी')),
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
// Field dispatch
// ---------------------------------------------------------------------------
class _FieldDispatchCard extends StatelessWidget {
  const _FieldDispatchCard();

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _Pill(
                      text: 'निर्धारित भ्रमण • २:०० PM आज',
                      color: Color(0xFF1565C0),
                      icon: Icons.access_time,
                    ),
                    const SizedBox(height: 8),
                    const Text('पाँचखाल दुग्ध उत्पादक सहकारी',
                        style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                            color: _C.text)),
                    const SizedBox(height: 2),
                    const Text('Panchkhal Dairy Farmers Cooperative, Kavre',
                        style: TextStyle(fontSize: 11, color: _C.muted)),
                    const SizedBox(height: 4),
                    const Text(
                      '१२ कि.मी. • अनुमानित २५ मिनेट\n'
                      'खोरेत रोग (FMD) खोप अभियान र ३४ गाईभैंसीको स्वास्थ्य परीक्षण तथा बाँझोपन निवारण परामर्श।',
                      style:
                          TextStyle(fontSize: 11.5, height: 1.4, color: _C.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Replace with a static map thumbnail if you have one.
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: _C.greenLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.map_outlined, color: _C.green),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SmallOutlinedButton(
                  icon: Icons.navigation_outlined,
                  label: 'GPS नक्सा',
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SmallOutlinedButton(
                  icon: Icons.call_outlined,
                  label: 'सम्पर्क',
                  onPressed: () {},
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.check_circle_outline, size: 16),
                  label: const FittedBox(
                      fit: BoxFit.scaleDown, child: Text('पुगेको जनाउ')),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _C.green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallOutlinedButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  const _SmallOutlinedButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
      style: OutlinedButton.styleFrom(
        foregroundColor: _C.text,
        side: const BorderSide(color: _C.border),
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Clinical tools workspace
// ---------------------------------------------------------------------------
class _ToolsGrid extends StatelessWidget {
  const _ToolsGrid();

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 1.9,
      children: [
        _ToolTile(
            icon: Icons.qr_code_2,
            label: 'ई-प्रेस्क्रिप्शन (QR)',
            onTap: () {}),
        _ToolTile(
            icon: Icons.medication_outlined,
            label: 'ड्रग सूची (NVC)',
            onTap: () {}),
        _ToolTile(
            icon: Icons.science_outlined,
            label: 'माटो तथा बाली ल्याब',
            onTap: () {}),
        _ToolTile(
            icon: Icons.calendar_month_outlined,
            label: 'भ्रमण तालिका',
            onTap: () {}),
      ],
    );
  }
}

class _ToolTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ToolTile(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _Card(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _IconBox(icon: icon, size: 32),
          const SizedBox(height: 8),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 12.5, fontWeight: FontWeight.w700, color: _C.text)),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Recent Rx + Balance
// ---------------------------------------------------------------------------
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
    return _Card(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(id,
                  style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: _C.muted)),
              const Spacer(),
              _Pill(text: status, color: _C.green),
            ],
          ),
          const SizedBox(height: 6),
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 14, color: _C.text)),
          const SizedBox(height: 2),
          Text(subtitle,
              style: const TextStyle(fontSize: 11.5, color: _C.muted)),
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
        gradient: const LinearGradient(
          colors: [Color(0xFF0F5C35), _C.green],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('निकासीयोग्य मौज्दात (Available Balance)',
              style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 6),
          const Text('रु. ४२,८५०.००',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          const Text('NIMB •••• ५६१२',
              style: TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: _C.green,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('खातामा पठाउनुहोस्'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white70),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('स्टेटमेन्ट'),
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
// Shared small widgets
// ---------------------------------------------------------------------------
class _SectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const _SectionHeader({required this.title, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w800, color: _C.text)),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}

class _IconBox extends StatelessWidget {
  final IconData icon;
  final double size;
  const _IconBox({required this.icon, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _C.greenLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: _C.green, size: size * 0.58),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  final IconData? icon;
  final bool filled;
  const _Pill({
    required this.text,
    required this.color,
    this.icon,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: filled ? color : Color.alphaBlend(color.withAlpha(30), Colors.white),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontSize: 10.5, fontWeight: FontWeight.w700, color: fg)),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  const _Card({
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _C.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _C.border),
          ),
          child: child,
        ),
      ),
    );
  }
}
