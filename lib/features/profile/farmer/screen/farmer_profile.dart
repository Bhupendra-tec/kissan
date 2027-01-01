import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../authentication/presentation/providers/auth_provider.dart'
    as auth_prov;
import '../../../authentication/screens/change_password_screen.dart';
import '../../../authentication/screens/auth_wrapper.dart';
import '../../../../shared/models/user_profile_model.dart';
import '../../../../shared/widgets/dark_profile_components.dart';
import '../viewmodel/farmer_profile_viewmodel.dart';

/// Farmer Profile Screen (View Layer following strict MVVM architecture).
/// Observes FarmerProfileViewModel and delegates all data updates to the ViewModel.
class FarmerProfilePage extends StatelessWidget {
  const FarmerProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FarmerProfileViewModel(),
      child: const _FarmerProfileView(),
    );
  }
}

class _FarmerProfileView extends StatefulWidget {
  const _FarmerProfileView();

  @override
  State<_FarmerProfileView> createState() => _FarmerProfileViewState();
}

class _FarmerProfileViewState extends State<_FarmerProfileView> {
  /// Interactive ImagePicker callback handler
  void _onImagePicked(String newPath) async {
    if (!context.mounted) return;
    showProfileUploadLoading(context);
    final viewModel = Provider.of<FarmerProfileViewModel>(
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
                ? 'Farmer profile picture updated!'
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
    final viewModel = Provider.of<FarmerProfileViewModel>(
      context,
      listen: false,
    );
    final profile = viewModel.profile;

    final firstNameCtrl = TextEditingController(text: profile?.firstName ?? '');
    final lastNameCtrl = TextEditingController(text: profile?.lastName ?? '');
    final emailCtrl = TextEditingController(text: profile?.email ?? '');
    final phoneCtrl = TextEditingController(text: profile?.phone ?? '');
    final addressCtrl = TextEditingController(text: profile?.address ?? '');
    final provinceCtrl = TextEditingController(text: profile?.province ?? '');
    final districtCtrl = TextEditingController(text: profile?.district ?? '');
    final municipalityCtrl = TextEditingController(
      text: profile?.municipality ?? '',
    );
    final wardCtrl = TextEditingController(text: profile?.wardNumber ?? '');
    final farmNameCtrl = TextEditingController(text: profile?.farmName ?? '');
    final landAreaCtrl = TextEditingController(
      text: profile?.totalLandArea ?? '',
    );
    final experienceCtrl = TextEditingController(
      text: profile?.farmingExperience ?? '',
    );
    final cropsCtrl = TextEditingController(text: profile?.primaryCrops ?? '');
    final soilStatusCtrl = TextEditingController(
      text: profile?.soilHealthCardStatus ?? '',
    );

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
                      'Edit Farmer Account',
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
                  'First Name',
                  firstNameCtrl,
                  Icons.person_outline,
                ),
                _buildEditTextField(
                  'Last Name',
                  lastNameCtrl,
                  Icons.person_outline,
                ),
                _buildEditTextField(
                  'Farm Name',
                  farmNameCtrl,
                  Icons.agriculture_outlined,
                ),
                _buildEditTextField(
                  'Total Land Area',
                  landAreaCtrl,
                  Icons.square_foot_outlined,
                ),
                _buildEditTextField(
                  'Farming Experience',
                  experienceCtrl,
                  Icons.history_edu_outlined,
                ),
                _buildEditTextField(
                  'Primary Crops Grown',
                  cropsCtrl,
                  Icons.eco_outlined,
                ),
                _buildEditTextField(
                  'Soil Health Card Status',
                  soilStatusCtrl,
                  Icons.card_membership_outlined,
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
                  'Address',
                  addressCtrl,
                  Icons.location_on_outlined,
                ),
                _buildEditTextField(
                  'Province',
                  provinceCtrl,
                  Icons.map_outlined,
                ),
                _buildEditTextField(
                  'District',
                  districtCtrl,
                  Icons.business_outlined,
                ),
                _buildEditTextField(
                  'Municipality',
                  municipalityCtrl,
                  Icons.account_balance_outlined,
                ),
                _buildEditTextField(
                  'Ward Number',
                  wardCtrl,
                  Icons.home_outlined,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final fName = firstNameCtrl.text.trim();
                      final lName = lastNameCtrl.text.trim();
                      final success = await viewModel.updateProfileData({
                        'firstName': fName,
                        'lastName': lName,
                        'fullName': '$fName $lName'.trim(),
                        'email': emailCtrl.text.trim(),
                        'phoneNumber': phoneCtrl.text.trim(),
                        'address': addressCtrl.text.trim(),
                        'province': provinceCtrl.text.trim(),
                        'district': districtCtrl.text.trim(),
                        'municipality': municipalityCtrl.text.trim(),
                        'wardNumber': wardCtrl.text.trim(),
                        'farmName': farmNameCtrl.text.trim(),
                        'totalLandArea': landAreaCtrl.text.trim(),
                        'farmingExperience': experienceCtrl.text.trim(),
                        'primaryCrops': cropsCtrl.text.trim(),
                        'soilHealthCardStatus': soilStatusCtrl.text.trim(),
                      });

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success
                                  ? 'Farmer profile updated successfully!'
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
    final viewModel = Provider.of<FarmerProfileViewModel>(context);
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

    final hasImage =
        profile?.profileImage != null && profile!.profileImage.isNotEmpty;

    final profileData = UserProfileData(
      id: profile?.uid ?? '',
      role: 'Farmer',
      firstName: profile?.firstName ?? 'Farmer',
      lastName: profile?.lastName ?? 'Partner',
      email: profile?.email ?? '',
      phone: profile?.phone ?? '',
      gender: '',
      dob: '',
      address: profile?.address ?? '',
      province: profile?.province ?? '',
      district: profile?.district ?? '',
      municipality: profile?.municipality ?? '',
      wardNumber: profile?.wardNumber ?? '',
      accountCreated: profile?.createdAt != null
          ? '${profile!.createdAt!.day}/${profile.createdAt!.month}/${profile.createdAt!.year}'
          : 'Recently',
      avatarPath: null,
      avatarUrl: hasImage ? profile.profileImage : null,
      cropsCount: profile?.cropsCount.toInt() ?? 0,
      followersCount: profile?.followersCount.toInt() ?? 0,
      transactionsCount: profile?.transactionsCount.toInt() ?? 0,
      isVerified: (profile?.farmName.isNotEmpty ?? false),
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
                          Icons.eco,
                          color: DarkProfileTheme.primaryGreen,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 8),
                      RichText(
                        text: const TextSpan(
                          text: 'Kissan ',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: DarkProfileTheme.textWhite,
                          ),
                          children: [
                            TextSpan(
                              text: 'Aap',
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
                'Profile',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: DarkProfileTheme.textWhite,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'Manage your account and information',
                style: TextStyle(
                  fontSize: 14,
                  color: DarkProfileTheme.textMuted,
                ),
              ),
              const SizedBox(height: 16),

              // 2. REUSABLE BANNER CARD FOR FARMER (Matching exact image)
              DarkBannerCard(
                avatarPath: profileData.avatarPath,
                avatarUrl: profileData.avatarUrl,
                initials: avatarInitials,
                cacheVersion: viewModel.profileImageVersion,
                name: profileData.fullName,
                role: profileData.role,
                location: profileData.address.isNotEmpty
                    ? profileData.address
                    : 'Address not set',
                isVerified: profileData.isVerified,
                onEditPressed: _openEditProfileSheet,
                onImagePicked: _onImagePicked,
                stats: [
                  StatItem(
                    icon: Icons.eco_outlined,
                    value: '${profileData.cropsCount}',
                    label: 'Crops',
                  ),
                  StatItem(
                    icon: Icons.people_outline,
                    value: '${profileData.followersCount}',
                    label: 'Followers',
                  ),
                  StatItem(
                    icon: Icons.handshake_outlined,
                    value: '${profileData.transactionsCount}',
                    label: 'Transactions',
                  ),
                ],
              ),

              // 3. PERSONAL INFORMATION CARD (Matching exact image)
              DarkProfileCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const DarkSectionHeader(
                      icon: Icons.person,
                      title: 'Personal Information',
                    ),
                    const SizedBox(height: 10),

                    // Profile Photo row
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

                    // First Name
                    DarkInfoRow(
                      icon: Icons.person_outline,
                      label: 'First Name',
                      value: profile?.firstName ?? '',
                      onTap: _openEditProfileSheet,
                    ),

                    // Last Name
                    DarkInfoRow(
                      icon: Icons.person_outline,
                      label: 'Last Name',
                      value: profile?.lastName ?? '',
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

                    // Address
                    DarkInfoRow(
                      icon: Icons.location_on_outlined,
                      label: 'Address',
                      trailingWidget: Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 14,
                            color: DarkProfileTheme.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            profile?.address ?? '',
                            style: const TextStyle(
                              color: DarkProfileTheme.textWhite,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      onTap: _openEditProfileSheet,
                    ),

                    // Province
                    DarkInfoRow(
                      icon: Icons.map_outlined,
                      label: 'Province',
                      trailingWidget: Row(
                        children: [
                          const Icon(
                            Icons.map,
                            size: 14,
                            color: DarkProfileTheme.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            profile?.province ?? '',
                            style: const TextStyle(
                              color: DarkProfileTheme.textWhite,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      onTap: _openEditProfileSheet,
                    ),

                    // District
                    DarkInfoRow(
                      icon: Icons.business_outlined,
                      label: 'District',
                      trailingWidget: Row(
                        children: [
                          const Icon(
                            Icons.domain,
                            size: 14,
                            color: DarkProfileTheme.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            profile?.district ?? '',
                            style: const TextStyle(
                              color: DarkProfileTheme.textWhite,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      onTap: _openEditProfileSheet,
                    ),

                    // Municipality
                    DarkInfoRow(
                      icon: Icons.account_balance_outlined,
                      label: 'Municipality',
                      trailingWidget: Row(
                        children: [
                          const Icon(
                            Icons.account_balance,
                            size: 14,
                            color: DarkProfileTheme.textMuted,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            profile?.municipality ?? '',
                            style: const TextStyle(
                              color: DarkProfileTheme.textWhite,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      onTap: _openEditProfileSheet,
                    ),

                    // Ward Number
                    DarkInfoRow(
                      icon: Icons.home_work_outlined,
                      label: 'Ward Number',
                      value: profile?.wardNumber ?? '',
                      onTap: _openEditProfileSheet,
                    ),

                    // Account Created
                    DarkInfoRow(
                      icon: Icons.date_range_outlined,
                      label: 'Account Created',
                      trailingWidget: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            size: 14,
                            color: DarkProfileTheme.textMuted,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            profileData.accountCreated,
                            style: const TextStyle(
                              color: DarkProfileTheme.textWhite,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      hasDivider: false,
                    ),
                  ],
                ),
              ),

              // 4. FARMER-SPECIFIC COMPONENT: FARM & AGRICULTURAL INFORMATION CARD
              _buildFarmerAgriculturalCard(profile),
              const SizedBox(height: 16),

              // 5. VERIFICATION STATUS BANNER
              DarkVerificationBanner(
                title: (profile?.farmName.isNotEmpty ?? false)
                    ? 'Your account is verified'
                    : 'KYC Verification Pending',
                subtitle: (profile?.farmName.isNotEmpty ?? false)
                    ? 'You can now access all features of Kissan Aap'
                    : 'Complete your KYC to unlock farm verification',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        (profile?.farmName.isNotEmpty ?? false)
                            ? 'Account Verification is Complete'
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

  /// Farmer-Specific Component: Farm & Agricultural Info Card
  Widget _buildFarmerAgriculturalCard(dynamic profile) {
    return DarkProfileCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const DarkSectionHeader(
            icon: Icons.agriculture,
            title: 'Farm & Agricultural Info',
          ),
          const SizedBox(height: 10),
          DarkInfoRow(
            icon: Icons.business_center_outlined,
            label: 'Farm Name',
            value: profile?.farmName ?? '',
            onTap: _openEditProfileSheet,
          ),
          DarkInfoRow(
            icon: Icons.square_foot_outlined,
            label: 'Total Land Area',
            value: profile?.totalLandArea ?? '',
            onTap: _openEditProfileSheet,
          ),
          DarkInfoRow(
            icon: Icons.history_edu_outlined,
            label: 'Farming Experience',
            value: profile?.farmingExperience ?? '',
            onTap: _openEditProfileSheet,
          ),
          DarkInfoRow(
            icon: Icons.grass_outlined,
            label: 'Primary Crops Grown',
            value: profile?.primaryCrops ?? '',
            onTap: _openEditProfileSheet,
          ),
          DarkInfoRow(
            icon: Icons.card_membership_outlined,
            label: 'Soil Health Card Status',
            value: profile?.soilHealthCardStatus ?? '',
            onTap: _openEditProfileSheet,
            hasDivider: false,
          ),
        ],
      ),
    );
  }
}
