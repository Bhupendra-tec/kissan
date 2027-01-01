import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../authentication/presentation/providers/auth_provider.dart'
    as auth_prov;
import '../authentication/screens/change_password_screen.dart';
import '../authentication/screens/auth_wrapper.dart';
import '../../shared/models/user_profile_model.dart';
import '../../shared/widgets/dark_profile_components.dart';
import '../kyc/shared/screens/universal_kyc_screen.dart';
import '../kyc/shared/theme/kyc_theme.dart' show KYCVerificationStatus;
import '../kyc/wholesaler/wholesaler_kyc_repository.dart';
import '../wholesaler/repository/wholesaler_profile_repository_impl.dart';
import '../wholesaler/viewmodel/wholesaler_profile_viewmodel.dart';

/// Wholesaler Profile Screen (View Layer following strict MVVM architecture).
/// Observes WholesalerProfileViewModel and delegates all data updates to the ViewModel.
class WholesalerProfilePage extends StatelessWidget {
  const WholesalerProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => WholesalerProfileViewModel(
        repository: WholesalerProfileRepositoryImpl(),
      ),
      child: const _WholesalerProfileView(),
    );
  }
}

class _WholesalerProfileView extends StatefulWidget {
  const _WholesalerProfileView();

  @override
  State<_WholesalerProfileView> createState() => _WholesalerProfileViewState();
}

class _WholesalerProfileViewState extends State<_WholesalerProfileView> {
  /// Interactive ImagePicker callback handler
  void _onImagePicked(String newPath) async {
    if (!context.mounted) return;
    showProfileUploadLoading(context);
    final viewModel = Provider.of<WholesalerProfileViewModel>(
      context,
      listen: false,
    );
    final success = await viewModel.updateProfileImage(newPath);
    if (mounted) Navigator.pop(context);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Wholesaler profile picture updated!'
                : 'Failed to update profile picture',
          ),
          backgroundColor: success
              ? DarkProfileTheme.primaryGreen
              : Colors.redAccent,
        ),
      );
    }
  }

  /// Interactive Edit Profile modal bottom sheet
  void _openEditProfileSheet() {
    final viewModel = Provider.of<WholesalerProfileViewModel>(
      context,
      listen: false,
    );
    final profile = viewModel.profile;

    final nameCtrl = TextEditingController(text: profile?.fullName ?? '');
    final companyCtrl = TextEditingController(text: profile?.companyName ?? '');
    final emailCtrl = TextEditingController(text: profile?.email ?? '');
    final phoneCtrl = TextEditingController(text: profile?.phone ?? '');
    final addressCtrl = TextEditingController(text: profile?.address ?? '');
    final regCtrl = TextEditingController(
      text: profile?.registrationNumber ?? '',
    );
    final panCtrl = TextEditingController(text: profile?.panNumber ?? '');
    final licenseCtrl = TextEditingController(
      text: profile?.mandiLicense ?? '',
    );
    final provinceCtrl = TextEditingController(text: profile?.province ?? '');
    final districtCtrl = TextEditingController(text: profile?.district ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: DarkProfileTheme.cardDark,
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
                      'Edit Wholesaler Profile',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: DarkProfileTheme.textWhite,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: DarkProfileTheme.textMuted,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _buildEditTextField(
                  'Full Name',
                  nameCtrl,
                  Icons.person_outline,
                ),
                _buildEditTextField(
                  'Company / Firm Name',
                  companyCtrl,
                  Icons.business_outlined,
                ),
                _buildEditTextField(
                  'Email Address',
                  emailCtrl,
                  Icons.email_outlined,
                ),
                _buildEditTextField(
                  'Phone Number',
                  phoneCtrl,
                  Icons.phone_outlined,
                ),
                _buildEditTextField(
                  'Trade Hub Address',
                  addressCtrl,
                  Icons.location_on_outlined,
                ),
                _buildEditTextField(
                  'Registration #',
                  regCtrl,
                  Icons.shield_outlined,
                ),
                _buildEditTextField(
                  'PAN Number',
                  panCtrl,
                  Icons.badge_outlined,
                ),
                _buildEditTextField(
                  'Mandi License #',
                  licenseCtrl,
                  Icons.storefront_outlined,
                ),
                _buildEditTextField(
                  'Province',
                  provinceCtrl,
                  Icons.map_outlined,
                ),
                _buildEditTextField(
                  'District',
                  districtCtrl,
                  Icons.domain_outlined,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final success = await viewModel.updateProfileData({
                        'fullName': nameCtrl.text.trim(),
                        'companyName': companyCtrl.text.trim(),
                        'email': emailCtrl.text.trim(),
                        'phoneNumber': phoneCtrl.text.trim(),
                        'address': addressCtrl.text.trim(),
                        'registrationNumber': regCtrl.text.trim(),
                        'panNumber': panCtrl.text.trim(),
                        'mandiLicense': licenseCtrl.text.trim(),
                        'province': provinceCtrl.text.trim(),
                        'district': districtCtrl.text.trim(),
                      });

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success
                                  ? 'Wholesaler profile updated successfully!'
                                  : 'Failed to update profile',
                            ),
                            backgroundColor: success
                                ? DarkProfileTheme.primaryGreen
                                : Colors.redAccent,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: DarkProfileTheme.primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Save Changes',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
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
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: DarkProfileTheme.textWhite),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: DarkProfileTheme.textMuted),
          prefixIcon: Icon(icon, color: DarkProfileTheme.primaryGreen),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: DarkProfileTheme.cardBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: DarkProfileTheme.primaryGreen),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<WholesalerProfileViewModel>(context);
    final profile = viewModel.profile;

    if (viewModel.isLoading && profile == null) {
      return const Scaffold(
        backgroundColor: DarkProfileTheme.bgDark,
        body: Center(
          child: CircularProgressIndicator(
            color: DarkProfileTheme.primaryGreen,
          ),
        ),
      );
    }

    final imageUrl = profile?.effectiveProfileImageUrl ?? '';
    final hasImage = imageUrl.isNotEmpty;

    final profileData = UserProfileData(
      id: profile?.uid ?? '',
      role: 'Wholesaler',
      firstName: (profile?.fullName.isNotEmpty ?? false)
          ? profile!.fullName
          : 'Wholesaler Partner',
      lastName: '',
      email: profile?.email ?? '',
      phone: profile?.phone ?? '',
      gender: '',
      dob: '',
      address: profile?.address ?? '',
      province: profile?.province ?? '',
      district: profile?.district ?? '',
      municipality: '',
      wardNumber: '',
      accountCreated: profile?.createdAt != null
          ? '${profile!.createdAt!.day}/${profile.createdAt!.month}/${profile.createdAt!.year}'
          : 'Recently',
      avatarPath: null,
      avatarUrl: hasImage ? imageUrl : null,
      cropsCount: profile?.annualIntake.toInt() ?? 0,
      followersCount: profile?.totalDeals.toInt() ?? 0,
      transactionsCount: profile?.trustScore.toInt() ?? 0,
      isVerified: (profile?.registrationNumber.isNotEmpty ?? false),
    );

    final avatarInitials = computeProfileInitials(profile?.fullName);

    return Scaffold(
      backgroundColor: DarkProfileTheme.bgDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TOP APP BAR
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: DarkProfileTheme.primaryGreen.withValues(
                            alpha: 0.2,
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.agriculture_outlined,
                          color: DarkProfileTheme.primaryGreen,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 8),
                      RichText(
                        text: const TextSpan(
                          text: 'Wholesale ',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: DarkProfileTheme.textWhite,
                          ),
                          children: [
                            TextSpan(
                              text: 'Profile',
                              style: TextStyle(
                                color: DarkProfileTheme.primaryGreen,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Stack(
                        children: [
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(
                              Icons.notifications_outlined,
                              color: DarkProfileTheme.textWhite,
                              size: 24,
                            ),
                          ),
                          Positioned(
                            right: 12,
                            top: 12,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.redAccent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const ChangePasswordScreen(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.lock_outline,
                          color: Colors.blueGrey,
                          size: 24,
                        ),
                      ),
                      IconButton(
                        onPressed: () async {
                          final auth = Provider.of<auth_prov.AuthProvider>(
                            context,
                            listen: false,
                          );
                          await auth.logout();
                          if (context.mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AuthWrapper(),
                              ),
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
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // PAGE TITLE & SUBTITLE
              const Text(
                'Wholesaler Account',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: DarkProfileTheme.textWhite,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Manage Mandi credentials, procurement & business information',
                style: TextStyle(
                  fontSize: 14,
                  color: DarkProfileTheme.textMuted,
                ),
              ),
              const SizedBox(height: 16),

              // 2. REUSABLE BANNER CARD FOR WHOLESALER
              DarkBannerCard(
                avatarPath: profileData.avatarPath,
                avatarUrl: profileData.avatarUrl,
                initials: avatarInitials,
                cacheVersion: viewModel.profileImageVersion,
                name: profileData.fullName.isNotEmpty
                    ? profileData.fullName
                    : 'Wholesaler Partner',
                role: profileData.role,
                location: profileData.address.isNotEmpty
                    ? profileData.address
                    : 'Address not set',
                isVerified: profileData.isVerified,
                onEditPressed: _openEditProfileSheet,
                onImagePicked: _onImagePicked,
                stats: [
                  StatItem(
                    icon: Icons.inventory_2_outlined,
                    value: '${profileData.cropsCount} MT',
                    label: 'Annual Intake',
                  ),
                  StatItem(
                    icon: Icons.handshake_outlined,
                    value: '${profileData.followersCount}',
                    label: 'Total Deals',
                  ),
                  StatItem(
                    icon: Icons.verified_user_outlined,
                    value: '${profileData.transactionsCount}%',
                    label: 'Trust Score',
                  ),
                ],
              ),

              // 3. WHOLESALER BUSINESS & PERSONAL INFORMATION (REUSABLE COMPONENTS)
              DarkProfileCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const DarkSectionHeader(
                      icon: Icons.business_center,
                      title: 'Wholesaler Credentials & Details',
                    ),
                    const SizedBox(height: 10),

                    // Profile Photo row with ImagePicker
                    DarkInfoRow(
                      icon: Icons.camera_enhance_outlined,
                      label: 'Profile Photo',
                      trailingWidget: Row(
                        children: [
                          DarkProfileAvatar(
                            avatarPath: profileData.avatarPath,
                            avatarUrl: profileData.avatarUrl,
                            initials: avatarInitials,
                            size: 34,
                            isEditable: true,
                            onImagePicked: _onImagePicked,
                            cacheVersion: viewModel.profileImageVersion,
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.chevron_right,
                            color: DarkProfileTheme.textMuted,
                          ),
                        ],
                      ),
                      onTap: _openEditProfileSheet,
                    ),

                    // Wholesaler Owner Name
                    DarkInfoRow(
                      icon: Icons.person_outline,
                      label: 'Wholesaler Owner',
                      value: profile?.fullName ?? '',
                      onTap: _openEditProfileSheet,
                    ),

                    // Firm / Company Name
                    DarkInfoRow(
                      icon: Icons.business_outlined,
                      label: 'Firm / Company Name',
                      value: profile?.companyName ?? '',
                      onTap: _openEditProfileSheet,
                    ),

                    // Registration Number
                    DarkInfoRow(
                      icon: Icons.shield_outlined,
                      label: 'Registration Number',
                      value: profile?.registrationNumber ?? '',
                      onTap: _openEditProfileSheet,
                    ),

                    // PAN Number
                    DarkInfoRow(
                      icon: Icons.badge_outlined,
                      label: 'PAN Number',
                      value: profile?.panNumber ?? '',
                      onTap: _openEditProfileSheet,
                    ),

                    // Kalimati Mandi License Number
                    DarkInfoRow(
                      icon: Icons.storefront_outlined,
                      label: 'Mandi License',
                      value: profile?.mandiLicense ?? '',
                      onTap: _openEditProfileSheet,
                    ),

                    // Email Address
                    DarkInfoRow(
                      icon: Icons.email_outlined,
                      label: 'Email Address',
                      value: profile?.email ?? '',
                      onTap: _openEditProfileSheet,
                    ),

                    // Phone Number
                    DarkInfoRow(
                      icon: Icons.phone_outlined,
                      label: 'Phone Number',
                      value: profile?.phone ?? '',
                      onTap: _openEditProfileSheet,
                    ),

                    // Trade Hub Address
                    DarkInfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Trade Hub Location',
                      value: profile?.address ?? '',
                      onTap: _openEditProfileSheet,
                    ),

                    // Province
                    DarkInfoRow(
                      icon: Icons.map_outlined,
                      label: 'Province',
                      value: profile?.province ?? '',
                      onTap: _openEditProfileSheet,
                    ),

                    // District
                    DarkInfoRow(
                      icon: Icons.domain_outlined,
                      label: 'District',
                      value: profile?.district ?? '',
                      onTap: _openEditProfileSheet,
                    ),

                    // Account Created
                    DarkInfoRow(
                      icon: Icons.date_range_outlined,
                      label: 'Account Created',
                      value: profileData.accountCreated,
                      hasDivider: false,
                    ),
                    const SizedBox(height: 16),
                    // KYC Verification Link
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: DarkProfileTheme.cardDark,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: DarkProfileTheme.primaryGreen.withValues(
                            alpha: 0.3,
                          ),
                        ),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.verified_user_outlined,
                          color: DarkProfileTheme.primaryGreen,
                        ),
                        title: const Text(
                          'KYC Verification',
                          style: TextStyle(
                            color: DarkProfileTheme.textWhite,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: const Text(
                          'Verify Mandi credentials',
                          style: TextStyle(
                            color: DarkProfileTheme.textMuted,
                            fontSize: 12,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios,
                          size: 14,
                          color: DarkProfileTheme.textMuted,
                        ),
                        onTap: () async {
                          final result =
                              await Navigator.push<KYCVerificationStatus?>(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const UniversalKycScreen(),
                                ),
                              );
                          if (result != null) {
                            WholesalerKYCRepository().updateStatus(result);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // 4. REUSABLE VERIFICATION BANNER
              DarkVerificationBanner(
                title: (profile?.registrationNumber.isNotEmpty ?? false)
                    ? 'Corporate KYC & Mandi Validated'
                    : 'KYC Verification Pending',
                subtitle: (profile?.registrationNumber.isNotEmpty ?? false)
                    ? 'Authenticated by Nepal Agri Trade Directorate'
                    : 'Complete your KYC to validate corporate credentials',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        (profile?.registrationNumber.isNotEmpty ?? false)
                            ? 'KYC Verification is 100% Complete'
                            : 'Please complete KYC verification',
                      ),
                      backgroundColor: DarkProfileTheme.primaryGreen,
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
