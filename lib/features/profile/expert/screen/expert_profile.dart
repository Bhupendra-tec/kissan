import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../authentication/screens/change_password_screen.dart';
import '../../../authentication/screens/auth_wrapper.dart';
import '../../../../shared/widgets/dark_profile_components.dart' as dark;
import '../repository/expert_profile_repository_impl.dart';
import '../viewmodel/expert_profile_viewmodel.dart';

class VetProfilePage extends StatelessWidget {
  final String name;
  const VetProfilePage({super.key, this.name = ''});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ExpertProfileViewModel(
        repository: ExpertProfileRepositoryImpl(),
      ),
      child: const _VetProfileView(),
    );
  }
}

class _VetProfileView extends StatefulWidget {
  const _VetProfileView();

  @override
  State<_VetProfileView> createState() => _VetProfileViewState();
}

class _VetProfileViewState extends State<_VetProfileView> {
  void _onImagePicked(String newPath) async {
    if (!context.mounted) return;
    dark.showProfileUploadLoading(context);
    final viewModel = Provider.of<ExpertProfileViewModel>(context, listen: false);
    final success = await viewModel.updateProfileImage(newPath);
    if (mounted) Navigator.pop(context);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Expert profile picture updated!' : 'Failed to update profile picture'),
          backgroundColor: success ? dark.DarkProfileTheme.primaryGreen : Colors.redAccent,
        ),
      );
    }
  }

  void _openEditProfileSheet() {
    final viewModel = Provider.of<ExpertProfileViewModel>(context, listen: false);
    final profile = viewModel.profile;

    final fullNameCtrl = TextEditingController(text: profile?.fullName ?? '');
    final titleCtrl = TextEditingController(text: profile?.professionalTitle ?? '');
    final addressCtrl = TextEditingController(text: profile?.address ?? '');
    final licenseCtrl = TextEditingController(text: profile?.licenseNumber ?? '');
    final licenseYearCtrl = TextEditingController(text: profile?.licenseYear ?? '');
    final degreeCtrl = TextEditingController(text: profile?.degree ?? '');
    final universityCtrl = TextEditingController(text: profile?.university ?? '');
    final institutionCtrl = TextEditingController(text: profile?.institution ?? '');
    final expCtrl = TextEditingController(text: '${profile?.experienceYears ?? 0}');

    final profRegCtrl = TextEditingController(text: profile?.professionalRegistration ?? '');
    final councilRegCtrl = TextEditingController(text: profile?.councilRegistrationNumber ?? '');
    final recognitionCtrl = TextEditingController(text: profile?.recognitionInfo ?? '');
    final specializationsCtrl = TextEditingController(text: profile?.specializations.join(', ') ?? '');

    final existingService = (profile?.consultationServices.isNotEmpty == true) ? profile!.consultationServices.first : null;
    final consultNameCtrl = TextEditingController(text: existingService?['name'] ?? '');
    final consultPriceCtrl = TextEditingController(text: existingService?['price'] != null ? '${existingService!['price']}' : '');

    final clinicNameCtrl = TextEditingController(text: profile?.clinicName ?? '');
    final clinicAddressCtrl = TextEditingController(text: profile?.clinicAddress ?? '');
    final serviceCentreCtrl = TextEditingController(text: profile?.serviceCentre ?? '');
    final operatingDaysCtrl = TextEditingController(text: profile?.operatingDays ?? '');
    final teleconsultHoursCtrl = TextEditingController(text: profile?.teleconsultationHours ?? '');
    final farmVisitScheduleCtrl = TextEditingController(text: profile?.farmVisitSchedule ?? '');
    final emergencyAvailCtrl = TextEditingController(text: profile?.emergencyAvailability ?? '');
    final appointmentAvailCtrl = TextEditingController(text: profile?.appointmentAvailability ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: dark.DarkProfileTheme.cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Edit Expert Profile & Credentials',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: dark.DarkProfileTheme.textWhite,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: dark.DarkProfileTheme.textMuted),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('Basic & Professional Info', style: TextStyle(color: dark.DarkProfileTheme.primaryGreen, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildEditTextField('Full Name', fullNameCtrl, Icons.person_outline),
                _buildEditTextField('Professional Title / Role', titleCtrl, Icons.badge_outlined),
                _buildEditTextField('Address / Location', addressCtrl, Icons.location_on_outlined),
                _buildEditTextField('License Number', licenseCtrl, Icons.shield_outlined),
                _buildEditTextField('License Year', licenseYearCtrl, Icons.date_range_outlined),
                _buildEditTextField('Degree', degreeCtrl, Icons.school_outlined),
                _buildEditTextField('University', universityCtrl, Icons.domain_outlined),
                _buildEditTextField('Institution', institutionCtrl, Icons.business_outlined),
                _buildEditTextField('Professional Registration', profRegCtrl, Icons.app_registration),
                _buildEditTextField('Council Registration Number', councilRegCtrl, Icons.assignment_outlined),
                _buildEditTextField('Recognition Information', recognitionCtrl, Icons.verified_outlined),
                _buildEditTextField('Experience (Years)', expCtrl, Icons.workspace_premium, keyboardType: TextInputType.number),

                const SizedBox(height: 16),
                const Text('Scope of Practice / Specializations', style: TextStyle(color: dark.DarkProfileTheme.primaryGreen, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildEditTextField('Specializations (comma separated)', specializationsCtrl, Icons.pets),

                const SizedBox(height: 16),
                const Text('Consultation Fee (Primary Service)', style: TextStyle(color: dark.DarkProfileTheme.primaryGreen, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildEditTextField('Service Name (e.g. Video Consultation)', consultNameCtrl, Icons.videocam_outlined),
                _buildEditTextField('Price in NPR (e.g. 450)', consultPriceCtrl, Icons.attach_money, keyboardType: TextInputType.number),

                const SizedBox(height: 16),
                const Text('Clinic & Availability Schedule', style: TextStyle(color: dark.DarkProfileTheme.primaryGreen, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildEditTextField('Clinic Name', clinicNameCtrl, Icons.business_outlined),
                _buildEditTextField('Clinic Address', clinicAddressCtrl, Icons.location_on_outlined),
                _buildEditTextField('Service Centre', serviceCentreCtrl, Icons.storefront_outlined),
                _buildEditTextField('Operating Days', operatingDaysCtrl, Icons.date_range_outlined),
                _buildEditTextField('Teleconsultation Hours', teleconsultHoursCtrl, Icons.schedule),
                _buildEditTextField('Farm Visit Schedule', farmVisitScheduleCtrl, Icons.agriculture_outlined),
                _buildEditTextField('Emergency Availability', emergencyAvailCtrl, Icons.emergency_outlined),
                _buildEditTextField('Appointment Availability', appointmentAvailCtrl, Icons.event_available_outlined),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final specsText = specializationsCtrl.text.trim();
                      final specsList = specsText.isNotEmpty 
                          ? specsText.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() 
                          : <String>[];

                      final servName = consultNameCtrl.text.trim();
                      final servPrice = double.tryParse(consultPriceCtrl.text.trim());
                      List<Map<String, dynamic>> servicesList = profile?.consultationServices ?? [];
                      if (servName.isNotEmpty && servPrice != null) {
                        servicesList = [
                          {
                            'name': servName,
                            'description': 'Professional consultation session',
                            'price': servPrice,
                            'currency': 'NPR',
                            'pricingUnit': 'per session',
                          }
                        ];
                      }

                      final success = await viewModel.updateProfileData({
                        'fullName': fullNameCtrl.text.trim(),
                        'professionalTitle': titleCtrl.text.trim(),
                        'address': addressCtrl.text.trim(),
                        'licenseNumber': licenseCtrl.text.trim(),
                        'licenseYear': licenseYearCtrl.text.trim(),
                        'degree': degreeCtrl.text.trim(),
                        'university': universityCtrl.text.trim(),
                        'institution': institutionCtrl.text.trim(),
                        'professionalRegistration': profRegCtrl.text.trim(),
                        'councilRegistrationNumber': councilRegCtrl.text.trim(),
                        'recognitionInfo': recognitionCtrl.text.trim(),
                        'experienceYears': int.tryParse(expCtrl.text.trim()) ?? profile?.experienceYears ?? 0,
                        'specializations': specsList,
                        'consultationServices': servicesList,
                        'clinicName': clinicNameCtrl.text.trim(),
                        'clinicAddress': clinicAddressCtrl.text.trim(),
                        'serviceCentre': serviceCentreCtrl.text.trim(),
                        'operatingDays': operatingDaysCtrl.text.trim(),
                        'teleconsultationHours': teleconsultHoursCtrl.text.trim(),
                        'farmVisitSchedule': farmVisitScheduleCtrl.text.trim(),
                        'emergencyAvailability': emergencyAvailCtrl.text.trim(),
                        'appointmentAvailability': appointmentAvailCtrl.text.trim(),
                      });

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(success ? 'Expert credentials updated successfully!' : 'Failed to update profile'),
                            backgroundColor: success ? dark.DarkProfileTheme.primaryGreen : Colors.redAccent,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: dark.DarkProfileTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEditTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: dark.DarkProfileTheme.textWhite),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: dark.DarkProfileTheme.textMuted),
          prefixIcon: Icon(icon, color: dark.DarkProfileTheme.primaryGreen),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: dark.DarkProfileTheme.cardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: dark.DarkProfileTheme.primaryGreen),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
    );
  }

  Map<String, String> _getTexts(bool isNepali) {
    if (isNepali) {
      return {
        'credentials': 'योग्यता र अनुमतिपत्र (License)',
        'scope': 'विशेषज्ञता क्षेत्र (Scope of Practice)',
        'fees': 'परामर्श शुल्क दर (Consult Fees)',
        'schedule': 'कार्यतालिका र क्लिनिक ठेगाना',
        'settings': 'खाता व्यवस्थापन तथा सेटिङहरू',
        'signature': 'डिजिटल हस्ताक्षर र आधिकारिक छाप',
        'signatureActive': 'सक्रिय छ (Verified NVC Stamp Attached)',
        'signatureInactive': 'अझै अपलोड गरिएको छैन',
        'change': 'बदल्नुहोस्',
        'emergency': 'आपतकालीन केस अलार्म र SMS',
        'emergencySub': 'गोठ कल अलर्ट २ मिनेट भित्र साइरन बज्ने',
        'language': 'एपको भाषा (App Language)',
        'languageSub': 'नेपाली / English (द्विभाषी सक्रिय)',
        'password': 'पासवर्ड परिवर्तन गर्नुहोस् (Change Password)',
        'noSpecs': 'कुनै विशेषज्ञता थपिएको छैन।',
        'noFees': 'कुनै परामर्श शुल्क सेट गरिएको छैन।',
        'manageTime': 'समय मिलाउनुहोस्',
      };
    } else {
      return {
        'credentials': 'Qualifications & License',
        'scope': 'Scope of Practice',
        'fees': 'Consultation Fees',
        'schedule': 'Clinic Address & Availability',
        'settings': 'Account Management & Settings',
        'signature': 'Digital Signature & Official Stamp',
        'signatureActive': 'Active (Verified NVC Stamp Attached)',
        'signatureInactive': 'Not uploaded yet',
        'change': 'Change',
        'emergency': 'Emergency Alarm & SMS',
        'emergencySub': 'Barn call alert siren within 2 minutes',
        'language': 'App Language',
        'languageSub': 'Nepali / English (Bilingual Active)',
        'password': 'Change Password',
        'noSpecs': 'No specializations added yet.',
        'noFees': 'No consultation fees configured yet.',
        'manageTime': 'Manage Schedule',
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<ExpertProfileViewModel>(context);
    final profile = viewModel.profile;

    if (viewModel.isLoading && profile == null) {
      return const Scaffold(
        backgroundColor: dark.DarkProfileTheme.bgDark,
        body: Center(
          child: CircularProgressIndicator(
            color: dark.DarkProfileTheme.primaryGreen,
          ),
        ),
      );
    }

    final isNepali = profile?.isNepaliLanguage ?? true;
    final t = _getTexts(isNepali);

    final displayName = profile?.fullName ?? '';
    final hasImage = profile?.profileImage != null && profile!.profileImage.isNotEmpty;
    final hasLicense = profile?.licenseNumber.isNotEmpty == true;
    final hasSpecializations = profile?.specializations.isNotEmpty == true;
    final hasServices = profile?.consultationServices.isNotEmpty == true;

    return Scaffold(
      backgroundColor: dark.DarkProfileTheme.bgDark,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 10),
              child: Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  tooltip: 'Log Out',
                  onPressed: () async {
                    final auth = Provider.of<AuthProvider>(context, listen: false);
                    await auth.logout();
                    if (context.mounted) {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const AuthWrapper()),
                        (route) => false,
                      );
                    }
                  },
                  icon: const Icon(
                    Icons.logout,
                    color: Colors.redAccent,
                    size: 24,
                  ),
                ),
              ),
            ),
            dark.DarkBannerCard(
              avatarPath: null,
              avatarUrl: hasImage ? profile.profileImage : null,
              initials: dark.computeProfileInitials(displayName.isNotEmpty ? 'Dr. $displayName' : ''),
              cacheVersion: viewModel.profileImageVersion,
              name: displayName.isNotEmpty ? 'Dr. $displayName' : '',
              role: profile?.professionalTitle ?? '',
              location: profile?.address != null && profile!.address.isNotEmpty ? profile.address : '',
              isVerified: hasLicense,
              onEditPressed: _openEditProfileSheet,
              onImagePicked: _onImagePicked,
              stats: [
                dark.StatItem(icon: Icons.workspace_premium, value: '${profile?.experienceYears ?? 0} वर्ष', label: 'अनुभव'),
                dark.StatItem(icon: Icons.forum_outlined, value: '${profile?.consultationCount ?? 0}', label: 'परामर्श'),
              ],
            ),
            const SizedBox(height: 16),

            // A. Professional Credentials and Qualifications Section
            dark.DarkSectionHeader(icon: Icons.verified_user_outlined, title: t['credentials']!),
            dark.DarkProfileCard(
              child: Column(
                children: [
                  _licenseRow(Icons.verified_user_outlined, profile?.licenseNumber.isNotEmpty == true ? 'License Number: ${profile!.licenseNumber}' : 'License Number: ', _openEditProfileSheet),
                  const Divider(color: dark.DarkProfileTheme.dividerDark, height: 1),
                  _licenseRow(Icons.date_range_outlined, profile?.licenseYear.isNotEmpty == true ? 'License Year: ${profile!.licenseYear}' : 'License Year: ', _openEditProfileSheet),
                  const Divider(color: dark.DarkProfileTheme.dividerDark, height: 1),
                  _eduTile('Degree', profile?.degree ?? '', null),
                  const Divider(color: dark.DarkProfileTheme.dividerDark, height: 1),
                  _eduTile('University', profile?.university ?? '', null),
                  const Divider(color: dark.DarkProfileTheme.dividerDark, height: 1),
                  _eduTile('Institution', profile?.institution ?? '', null),
                  const Divider(color: dark.DarkProfileTheme.dividerDark, height: 1),
                  _eduTile('Professional Registration', profile?.professionalRegistration ?? '', null),
                  const Divider(color: dark.DarkProfileTheme.dividerDark, height: 1),
                  _eduTile('Council Registration Number', profile?.councilRegistrationNumber ?? '', null),
                  const Divider(color: dark.DarkProfileTheme.dividerDark, height: 1),
                  _eduTile('Recognition Information', profile?.recognitionInfo ?? '', null),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // B. Scope of Practice / Specialization Section
            dark.DarkSectionHeader(icon: Icons.pets, title: t['scope']!),
            dark.DarkProfileCard(
              child: hasSpecializations
                  ? Column(
                      children: profile!.specializations.map((spec) => _scopeRow(Icons.pets, spec, '')).toList(),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Text(
                        t['noSpecs']!,
                        style: const TextStyle(color: dark.DarkProfileTheme.textMuted, fontSize: 13),
                      ),
                    ),
            ),
            const SizedBox(height: 16),

            // C. Consultation Fees Section
            dark.DarkSectionHeader(icon: Icons.videocam_outlined, title: t['fees']!),
            dark.DarkProfileCard(
              child: hasServices
                  ? Column(
                      children: profile!.consultationServices.map((svc) => _feeRow(
                            Icons.videocam_outlined,
                            svc['name'] ?? '',
                            svc['description'] ?? '',
                            svc['price'] != null ? '${svc['price']} ${svc['currency'] ?? 'NPR'}' : '',
                            svc['pricingUnit'] ?? '',
                          )).toList(),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12.0),
                      child: Text(
                        t['noFees']!,
                        style: const TextStyle(color: dark.DarkProfileTheme.textMuted, fontSize: 13),
                      ),
                    ),
            ),
            const SizedBox(height: 16),

            // D. Clinic Address and Availability Section
            dark.DarkSectionHeader(icon: Icons.schedule, title: t['schedule']!),
            dark.DarkProfileCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  dark.DarkInfoRow(icon: Icons.business_outlined, label: 'Clinic Name', value: profile?.clinicName ?? '', onTap: _openEditProfileSheet),
                  dark.DarkInfoRow(icon: Icons.location_on_outlined, label: 'Clinic Address', value: profile?.clinicAddress.isNotEmpty == true ? profile!.clinicAddress : (profile?.address ?? ''), onTap: _openEditProfileSheet),
                  dark.DarkInfoRow(icon: Icons.storefront_outlined, label: 'Service Centre', value: profile?.serviceCentre ?? '', onTap: _openEditProfileSheet),
                  dark.DarkInfoRow(icon: Icons.date_range_outlined, label: 'Operating Days', value: profile?.operatingDays ?? '', onTap: _openEditProfileSheet),
                  dark.DarkInfoRow(icon: Icons.schedule, label: 'Teleconsultation Hours', value: profile?.teleconsultationHours ?? '', onTap: _openEditProfileSheet),
                  dark.DarkInfoRow(icon: Icons.agriculture_outlined, label: 'Farm Visit Schedule', value: profile?.farmVisitSchedule ?? '', onTap: _openEditProfileSheet),
                  dark.DarkInfoRow(icon: Icons.emergency_outlined, label: 'Emergency Availability', value: profile?.emergencyAvailability ?? '', onTap: _openEditProfileSheet),
                  dark.DarkInfoRow(icon: Icons.event_available_outlined, label: 'Appointment Availability', value: profile?.appointmentAvailability ?? '', onTap: _openEditProfileSheet),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _openEditProfileSheet,
                      icon: const Icon(Icons.edit_calendar_outlined),
                      label: Text(t['manageTime']!),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // E. Account Management and Settings Section
            _settingsSection(viewModel, t, isNepali),
          ],
        ),
      ),
    );
  }

  Widget _licenseRow(IconData icon, String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          Icon(icon, color: dark.DarkProfileTheme.textMuted, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white))),
          TextButton(onPressed: onTap, child: const Text('Digital Seal')),
        ]),
      ),
    );
  }

  Widget _eduTile(String title, String sub, String? note) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.school_outlined, color: dark.DarkProfileTheme.primaryGreen, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
            if (sub.isNotEmpty) Text(sub, style: const TextStyle(color: dark.DarkProfileTheme.textMuted, fontSize: 12)),
            if (note != null && note.isNotEmpty) Text(note, style: TextStyle(color: dark.DarkProfileTheme.primaryGreen, fontSize: 12)),
          ]),
        ),
      ]),
    );
  }

  Widget _scopeRow(IconData icon, String title, String sub) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(backgroundColor: dark.DarkProfileTheme.cardDark, child: Icon(icon, color: dark.DarkProfileTheme.primaryGreen)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white)),
            if (sub.isNotEmpty) Text(sub, style: const TextStyle(color: dark.DarkProfileTheme.textMuted, fontSize: 12)),
          ]),
        ),
      ]),
    );
  }

  Widget _feeRow(IconData icon, String title, String sub, String price, String unit) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        CircleAvatar(backgroundColor: dark.DarkProfileTheme.cardDark, child: Icon(icon, color: dark.DarkProfileTheme.primaryGreen)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Colors.white)),
            if (sub.isNotEmpty) Text(sub, style: const TextStyle(color: dark.DarkProfileTheme.textMuted, fontSize: 12)),
          ]),
        ),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          if (price.isNotEmpty) Text(price, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
          if (unit.isNotEmpty) Text(unit, style: const TextStyle(fontSize: 11, color: dark.DarkProfileTheme.textMuted)),
        ]),
      ]),
    );
  }

  Widget _settingsSection(ExpertProfileViewModel viewModel, Map<String, String> t, bool isNepali) {
    final profile = viewModel.profile;
    final emergencyEnabled = profile?.emergencyAlarmEnabled ?? true;
    final hasSignature = profile?.digitalSignaturePath != null && profile!.digitalSignaturePath!.isNotEmpty;

    return dark.DarkProfileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(t['settings']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(Icons.draw_outlined, color: dark.DarkProfileTheme.primaryGreen),
            title: Text(t['signature']!, style: const TextStyle(color: Colors.white)),
            subtitle: Text(
              hasSignature ? t['signatureActive']! : t['signatureInactive']!,
              style: const TextStyle(color: dark.DarkProfileTheme.textMuted),
            ),
            trailing: TextButton(onPressed: _openEditProfileSheet, child: Text(t['change']!)),
          ),
          const Divider(color: dark.DarkProfileTheme.dividerDark, height: 1),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined, color: Colors.redAccent),
            title: Text(t['emergency']!, style: const TextStyle(color: Colors.white)),
            subtitle: Text(t['emergencySub']!, style: const TextStyle(color: dark.DarkProfileTheme.textMuted)),
            value: emergencyEnabled,
            onChanged: (v) async {
              await viewModel.updateProfileData({'emergencyAlarmEnabled': v});
            },
          ),
          const Divider(color: dark.DarkProfileTheme.dividerDark, height: 1),
          ListTile(
            leading: const Icon(Icons.language, color: dark.DarkProfileTheme.primaryGreen),
            title: Text(t['language']!, style: const TextStyle(color: Colors.white)),
            subtitle: Text(t['languageSub']!, style: const TextStyle(color: dark.DarkProfileTheme.textMuted)),
            trailing: SegmentedButton<bool>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                backgroundColor: dark.DarkProfileTheme.cardDark,
                foregroundColor: Colors.white,
                selectedForegroundColor: Colors.white,
                selectedBackgroundColor: dark.DarkProfileTheme.primaryGreen,
              ),
              segments: const [
                ButtonSegment(value: true, label: Text('नेपाली')),
                ButtonSegment(value: false, label: Text('EN')),
              ],
              selected: {isNepali},
              onSelectionChanged: (s) async {
                await viewModel.updateProfileData({'isNepaliLanguage': s.first});
              },
            ),
          ),
          const Divider(color: dark.DarkProfileTheme.dividerDark, height: 1),
          Builder(
            builder: (context) => ListTile(
              leading: const Icon(Icons.lock_outline, color: Colors.blueGrey),
              title: Text(t['password']!, style: const TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChangePasswordScreen()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
