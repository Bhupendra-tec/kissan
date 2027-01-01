import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../authentication/screens/change_password_screen.dart';
import '../../../authentication/screens/auth_wrapper.dart';
import '../../../../shared/widgets/dark_profile_components.dart' as dark;
import '../repository/logistics_profile_repository_impl.dart';
import '../viewmodel/logistics_profile_viewmodel.dart';

class DriverProfilePage extends StatelessWidget {
  const DriverProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LogisticsProfileViewModel(
        repository: LogisticsProfileRepositoryImpl(),
      ),
      child: const _DriverProfileView(),
    );
  }
}

class _DriverProfileView extends StatefulWidget {
  const _DriverProfileView();

  @override
  State<_DriverProfileView> createState() => _DriverProfileViewState();
}

class _DriverProfileViewState extends State<_DriverProfileView> {
  void _onImagePicked(String newPath) async {
    if (!context.mounted) return;
    dark.showProfileUploadLoading(context);
    final viewModel = Provider.of<LogisticsProfileViewModel>(context, listen: false);
    final success = await viewModel.updateProfileImage(newPath);
    if (mounted) Navigator.pop(context);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Logistics profile picture updated!' : 'Failed to update profile picture'),
          backgroundColor: success ? dark.DarkProfileTheme.primaryGreen : Colors.redAccent,
        ),
      );
    }
  }

  void _openEditProfileSheet() {
    final viewModel = Provider.of<LogisticsProfileViewModel>(context, listen: false);
    final profile = viewModel.profile;

    final fullNameCtrl = TextEditingController(text: profile?.fullName ?? '');
    final addressCtrl = TextEditingController(text: profile?.address ?? '');
    final vehicleTypeCtrl = TextEditingController(text: profile?.vehicleType ?? '');
    final plateNumberCtrl = TextEditingController(text: profile?.plateNumber ?? '');
    final tempCtrl = TextEditingController(text: profile?.temperatureControl ?? '');
    final licenseExpiryCtrl = TextEditingController(text: profile?.licenseExpiry ?? '');
    final bluebookExpiryCtrl = TextEditingController(text: profile?.bluebookExpiry ?? '');
    final insuranceExpiryCtrl = TextEditingController(text: profile?.insuranceExpiry ?? '');
    final baseCentreCtrl = TextEditingController(text: profile?.baseCentre ?? '');
    final operatingDaysCtrl = TextEditingController(text: profile?.operatingDays ?? '');
    final expCtrl = TextEditingController(text: '${profile?.experienceYears ?? 0}');

    final existingRoute = (profile?.serviceRoutes.isNotEmpty == true) ? profile!.serviceRoutes.first : null;
    final routeTitleCtrl = TextEditingController(text: existingRoute?['title'] ?? '');
    final routeDescCtrl = TextEditingController(text: existingRoute?['description'] ?? '');

    final existingRate = (profile?.freightRates.isNotEmpty == true) ? profile!.freightRates.first : null;
    final rateTitleCtrl = TextEditingController(text: existingRate?['title'] ?? '');
    final rateDescCtrl = TextEditingController(text: existingRate?['description'] ?? '');
    final ratePriceCtrl = TextEditingController(text: existingRate?['price'] ?? '');
    final rateUnitCtrl = TextEditingController(text: existingRate?['unit'] ?? '');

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
                      'Edit Logistics & Rates',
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
                const Text('Basic & Vehicle Info', style: TextStyle(color: dark.DarkProfileTheme.primaryGreen, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildEditTextField('Full Name', fullNameCtrl, Icons.person_outline),
                _buildEditTextField('Address / Location', addressCtrl, Icons.location_on_outlined),
                _buildEditTextField('Vehicle Type (e.g. Mini Truck)', vehicleTypeCtrl, Icons.local_shipping_outlined),
                _buildEditTextField('Plate Number', plateNumberCtrl, Icons.pin_outlined),
                _buildEditTextField('Temperature Control', tempCtrl, Icons.thermostat_outlined),
                _buildEditTextField('License Expiry', licenseExpiryCtrl, Icons.description_outlined),
                _buildEditTextField('Bluebook Expiry', bluebookExpiryCtrl, Icons.description_outlined),
                _buildEditTextField('Insurance Expiry', insuranceExpiryCtrl, Icons.description_outlined),
                _buildEditTextField('Base Centre', baseCentreCtrl, Icons.business_outlined),
                _buildEditTextField('Operating Days', operatingDaysCtrl, Icons.date_range_outlined),
                _buildEditTextField('Experience (Years)', expCtrl, Icons.workspace_premium, keyboardType: TextInputType.number),

                const SizedBox(height: 16),
                const Text('Service Routes (सेवा क्षेत्र)', style: TextStyle(color: dark.DarkProfileTheme.primaryGreen, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildEditTextField('Route Title (e.g. चितवन ⇄ काठमाडौं)', routeTitleCtrl, Icons.alt_route),
                _buildEditTextField('Route Description', routeDescCtrl, Icons.description_outlined),

                const SizedBox(height: 16),
                const Text('Freight Rates (ढुवानी शुल्क दर)', style: TextStyle(color: dark.DarkProfileTheme.primaryGreen, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _buildEditTextField('Rate Title (e.g. प्रति किलोमिटर दर)', rateTitleCtrl, Icons.route_outlined),
                _buildEditTextField('Rate Description', rateDescCtrl, Icons.description_outlined),
                _buildEditTextField('Price (e.g. रु ६५)', ratePriceCtrl, Icons.attach_money),
                _buildEditTextField('Unit (e.g. प्रति कि.मि.)', rateUnitCtrl, Icons.straighten),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final rTitle = routeTitleCtrl.text.trim();
                      final rDesc = routeDescCtrl.text.trim();
                      List<Map<String, dynamic>> routesList = profile?.serviceRoutes ?? [];
                      if (rTitle.isNotEmpty) {
                        routesList = [
                          {
                            'title': rTitle,
                            'description': rDesc,
                          }
                        ];
                      }

                      final rateTitle = rateTitleCtrl.text.trim();
                      final rateDesc = rateDescCtrl.text.trim();
                      final ratePrice = ratePriceCtrl.text.trim();
                      final rateUnit = rateUnitCtrl.text.trim();
                      List<Map<String, dynamic>> ratesList = profile?.freightRates ?? [];
                      if (rateTitle.isNotEmpty) {
                        ratesList = [
                          {
                            'title': rateTitle,
                            'description': rateDesc,
                            'price': ratePrice,
                            'unit': rateUnit,
                          }
                        ];
                      }

                      final success = await viewModel.updateProfileData({
                        'fullName': fullNameCtrl.text.trim(),
                        'address': addressCtrl.text.trim(),
                        'vehicleType': vehicleTypeCtrl.text.trim(),
                        'plateNumber': plateNumberCtrl.text.trim(),
                        'temperatureControl': tempCtrl.text.trim(),
                        'licenseExpiry': licenseExpiryCtrl.text.trim(),
                        'bluebookExpiry': bluebookExpiryCtrl.text.trim(),
                        'insuranceExpiry': insuranceExpiryCtrl.text.trim(),
                        'baseCentre': baseCentreCtrl.text.trim(),
                        'operatingDays': operatingDaysCtrl.text.trim(),
                        'experienceYears': int.tryParse(expCtrl.text.trim()) ?? profile?.experienceYears ?? 0,
                        'serviceRoutes': routesList,
                        'freightRates': ratesList,
                      });

                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(success ? 'Logistics profile updated successfully!' : 'Failed to update profile'),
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

  @override
  Widget build(BuildContext context) {
    final viewModel = Provider.of<LogisticsProfileViewModel>(context);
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

    final displayName = profile?.fullName ?? '';
    final hasImage = profile?.profileImage != null && profile!.profileImage.isNotEmpty;
    final verified = profile?.vehicleType.isNotEmpty == true && profile?.plateNumber.isNotEmpty == true;

    final role = verified
        ? profile!.vehicleType
        : 'KYC Pending';
    final address = (profile?.address.isNotEmpty ?? false) ? profile!.address : '';
    final avatarInitials = dark.computeProfileInitials(displayName);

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
              initials: avatarInitials,
              cacheVersion: viewModel.profileImageVersion,
              name: displayName.isNotEmpty ? displayName : '',
              role: role,
              location: address,
              isVerified: verified,
              onEditPressed: _openEditProfileSheet,
              onImagePicked: _onImagePicked,
              stats: verified ? [
                dark.StatItem(icon: Icons.workspace_premium, value: '${profile?.experienceYears ?? 0}+ वर्ष', label: 'अनुभव'),
                dark.StatItem(icon: Icons.local_shipping_outlined, value: '${profile?.deliveriesCount ?? 0}+', label: 'ढुवानी'),
              ] : [
                dark.StatItem(icon: Icons.workspace_premium, value: '—', label: 'अनुभव'),
                dark.StatItem(icon: Icons.local_shipping_outlined, value: '0', label: 'ढुवानी'),
              ],
            ),
            const SizedBox(height: 16),
            if (!verified) ...[
              const dark.DarkVerificationBanner(
                title: 'KYC Pending',
                subtitle: 'Complete KYC to unlock your full profile, earnings, vehicle details and verification status.',
              ),
              const SizedBox(height: 16),
            ],
            if (verified) ...[
              _activeTripCard(),
              const SizedBox(height: 16),
            ],

            // Vehicle Section
            dark.DarkSectionHeader(icon: Icons.local_shipping_outlined, title: 'सवारी विवरण (Vehicle)'),
            dark.DarkProfileCard(
              child: Column(children: [
                dark.DarkInfoRow(icon: Icons.local_shipping_outlined, label: 'सवारी साधन', value: profile?.vehicleType ?? '', onTap: _openEditProfileSheet),
                dark.DarkInfoRow(icon: Icons.pin_outlined, label: 'नम्बर प्लेट', value: profile?.plateNumber ?? '', onTap: _openEditProfileSheet),
                dark.DarkInfoRow(icon: Icons.thermostat_outlined, label: 'तापक्रम नियन्त्रण', value: profile?.temperatureControl ?? '', onTap: _openEditProfileSheet),
                dark.DarkInfoRow(icon: Icons.gps_fixed, label: 'GPS ट्र्याकिङ', value: (profile?.gpsActive ?? true) ? 'सक्रिय छ' : 'निष्क्रिय', onTap: _openEditProfileSheet),
              ]),
            ),
            const SizedBox(height: 16),

            // Documents Section
            dark.DarkSectionHeader(icon: Icons.description_outlined, title: 'कागजात तथा इजाजतपत्र (Documents)'),
            dark.DarkProfileCard(
              child: Column(children: [
                dark.DarkInfoRow(icon: Icons.description_outlined, label: 'चालक अनुमतिपत्र', value: profile?.licenseExpiry ?? '', onTap: _openEditProfileSheet),
                dark.DarkInfoRow(icon: Icons.description_outlined, label: 'दर्ता किताब (Bluebook)', value: profile?.bluebookExpiry ?? '', onTap: _openEditProfileSheet),
                dark.DarkInfoRow(icon: Icons.description_outlined, label: 'बीमा (Vehicle Insurance)', value: profile?.insuranceExpiry ?? '', onTap: _openEditProfileSheet),
              ]),
            ),
            const SizedBox(height: 16),

            // Service Routes Section
            dark.DarkSectionHeader(icon: Icons.alt_route, title: 'सेवा क्षेत्र (Service Routes)'),
            dark.DarkProfileCard(
              child: profile?.serviceRoutes.isNotEmpty == true
                  ? Column(
                      children: profile!.serviceRoutes.map((route) => _routeRow(
                            Icons.alt_route,
                            route['title'] ?? '',
                            route['description'] ?? '',
                          )).toList(),
                    )
                  : const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      child: Text(
                        'No service routes added yet.',
                        style: TextStyle(color: dark.DarkProfileTheme.textMuted, fontSize: 13),
                      ),
                    ),
            ),
            const SizedBox(height: 16),

            // Freight Rates Section
            dark.DarkSectionHeader(icon: Icons.route_outlined, title: 'ढुवानी शुल्क दर (Freight Rates)'),
            dark.DarkProfileCard(
              child: profile?.freightRates.isNotEmpty == true
                  ? Column(
                      children: profile!.freightRates.map((rate) => _feeRow(
                            Icons.route_outlined,
                            rate['title'] ?? '',
                            rate['description'] ?? '',
                            rate['price'] ?? '',
                            rate['unit'] ?? '',
                          )).toList(),
                    )
                  : const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      child: Text(
                        'No freight rates configured yet.',
                        style: TextStyle(color: dark.DarkProfileTheme.textMuted, fontSize: 13),
                      ),
                    ),
            ),
            const SizedBox(height: 16),

            // Availability Section
            dark.DarkSectionHeader(icon: Icons.schedule, title: 'कार्यतालिका (Availability)'),
            dark.DarkProfileCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  dark.DarkInfoRow(icon: Icons.location_on_outlined, label: 'आधार केन्द्र (Base)', value: profile?.baseCentre ?? '', onTap: _openEditProfileSheet),
                  dark.DarkInfoRow(icon: Icons.schedule, label: 'कार्य समय', value: profile?.operatingDays ?? '', onTap: _openEditProfileSheet),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _openEditProfileSheet,
                      icon: const Icon(Icons.edit_calendar_outlined),
                      label: const Text('समय मिलाउनुहोस्'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _settingsSection(viewModel),
          ],
        ),
      ),
    );
  }

  Widget _activeTripCard() {
    return dark.DarkProfileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.local_shipping, color: dark.DarkProfileTheme.primaryGreen),
            SizedBox(width: 8),
            Expanded(child: Text('हालको ढुवानी (Active Trip)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
          ]),
          const SizedBox(height: 12),
          const Row(children: [
            Expanded(child: Text('भरतपुर, चितवन', style: TextStyle(fontWeight: FontWeight.w600))),
            Icon(Icons.arrow_forward, size: 18, color: Colors.black45),
            Expanded(child: Text('कलंकी, काठमाडौं', textAlign: TextAlign.end, style: TextStyle(fontWeight: FontWeight.w600))),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const LinearProgressIndicator(value: 0.62, minHeight: 8),
          ),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('६२% पूरा', style: TextStyle(fontSize: 12, color: Colors.black54)),
              Text('ETA: १ घण्टा ४० मिनेट', style: TextStyle(fontSize: 12, color: Colors.black54)),
            ],
          ),
          const Divider(height: 22),
          dark.DarkInfoRow(icon: Icons.inventory_2_outlined, label: 'दूध ४०० लि. (Cold chain)', value: 'धादिङ सहकारी → काठमाडौं डेरी'),
          const SizedBox(height: 4),
          Row(children: [
            Expanded(child: OutlinedButton.icon(onPressed: () {}, icon: const Icon(Icons.call_outlined), label: const Text('सम्पर्क'))),
            const SizedBox(width: 8),
            Expanded(child: FilledButton.icon(onPressed: () {}, icon: const Icon(Icons.navigation_outlined), label: const Text('नक्सा'))),
          ]),
        ],
      ),
    );
  }

  Widget _routeRow(IconData icon, String title, String sub) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: dark.DarkProfileTheme.textMuted, size: 20),
        const SizedBox(width: 14),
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

  Widget _settingsSection(LogisticsProfileViewModel viewModel) {
    final profile = viewModel.profile;
    final isNepali = profile?.isNepaliLanguage ?? true;

    return dark.DarkProfileCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('खाता व्यवस्थापन तथा सेटिङहरू', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 10),
          ListTile(
            leading: const Icon(Icons.lock_outline, color: dark.DarkProfileTheme.primaryGreen),
            title: const Text('सुरक्षा तथा पिन (Security & PIN)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            subtitle: const Text('सेटअप गरिएको छैन (Set 4-digit PIN)', style: TextStyle(color: dark.DarkProfileTheme.textMuted)),
            trailing: const Icon(Icons.chevron_right, color: dark.DarkProfileTheme.textMuted),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Security & PIN Setup'),
                  content: const Text('Configure your 4-digit haulage security PIN for secure transactions.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
                  ],
                ),
              );
            },
          ),
          const Divider(color: dark.DarkProfileTheme.dividerDark, height: 1),
          ListTile(
            leading: const Icon(Icons.language, color: dark.DarkProfileTheme.primaryGreen),
            title: const Text('एपको भाषा (App Language)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
            subtitle: const Text('नेपाली / English (द्विभाषी सक्रिय)', style: TextStyle(color: dark.DarkProfileTheme.textMuted)),
            trailing: SegmentedButton<bool>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                backgroundColor: dark.DarkProfileTheme.cardDark,
                foregroundColor: Colors.white70,
                selectedForegroundColor: Colors.white,
                selectedBackgroundColor: dark.DarkProfileTheme.primaryGreen,
              ),
              segments: const [
                ButtonSegment(value: true, label: Text('नेपाली', style: TextStyle(color: Colors.white))),
                ButtonSegment(value: false, label: Text('EN', style: TextStyle(color: Colors.white))),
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
              title: const Text('पासवर्ड परिवर्तन गर्नुहोस् (Change Password)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              trailing: const Icon(Icons.chevron_right, color: dark.DarkProfileTheme.textMuted),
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
