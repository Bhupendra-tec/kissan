import 'package:flutter/material.dart';
import '../screens/user_profile_detail_screen.dart';

const _kGreen = Color(0xFF15963F);
const _kCard = Color(0xFFFFFFFF);
const _kBorder = Color(0xFFE6ECE8);
const _kMuted = Color(0xFF7A8A80);
const _kDark = Color(0xFF1A1A1A);

/// A single KYC-verified community member discoverable through the people
/// search. In a production app this would come from a user directory
/// backend; here it is a small in-memory directory so the search works
/// without Firebase and without touching any other feature.
class CommunityVerifiedUser {
  const CommunityVerifiedUser({
    required this.id,
    required this.name,
    required this.role,
    this.avatarUrl,
  });

  final String id;
  final String name;
  final String role;
  final String? avatarUrl;
}

/// In-memory directory of KYC-verified community members.
final List<CommunityVerifiedUser> kCommunityVerifiedUsers = const [
  CommunityVerifiedUser(
    id: 'usr_001',
    name: 'Ram Bahadur Thapa',
    role: 'Farmer',
    avatarUrl:
        'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&auto=format&fit=crop&q=80',
  ),
  CommunityVerifiedUser(
    id: 'usr_002',
    name: 'Sita Devkota',
    role: 'Buyer',
    avatarUrl:
        'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400&auto=format&fit=crop&q=80',
  ),
  CommunityVerifiedUser(
    id: 'usr_003',
    name: 'Hari Prasad Sharma',
    role: 'Wholesaler',
    avatarUrl:
        'https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?w=400&auto=format&fit=crop&q=80',
  ),
  CommunityVerifiedUser(
    id: 'usr_004',
    name: 'Gita Tamang',
    role: 'Vet / Agriculture Expert',
    avatarUrl:
        'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400&auto=format&fit=crop&q=80',
  ),
  CommunityVerifiedUser(
    id: 'usr_005',
    name: 'Bikash Gurung',
    role: 'Logistic Provider',
    avatarUrl:
        'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=400&auto=format&fit=crop&q=80',
  ),
  CommunityVerifiedUser(
    id: 'usr_006',
    name: 'Mina Rai',
    role: 'Farmer',
    avatarUrl:
        'https://images.unsplash.com/photo-1527980965255-d3b416303d12?w=400&auto=format&fit=crop&q=80',
  ),
];

/// People search for the community feed.
///
/// Shows only KYC-verified users whose name matches the typed query. The
/// search field sits at the top and matching results drop down in a
/// contained card directly below it, so they never blend with the feed
/// posts underneath.
class CommunityUserSearch extends StatefulWidget {
  const CommunityUserSearch({super.key});

  @override
  State<CommunityUserSearch> createState() => _CommunityUserSearchState();
}

class _CommunityUserSearchState extends State<CommunityUserSearch> {
  final _ctrl = TextEditingController();
  List<CommunityVerifiedUser> _matches = const [];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _filter(String query) {
    final q = query.trim().toLowerCase();
    setState(() {
      _matches = q.isEmpty
          ? <CommunityVerifiedUser>[]
          : kCommunityVerifiedUsers
              .where((u) => u.name.toLowerCase().startsWith(q))
              .toList();
    });
  }

  bool get _showResults =>
      _matches.isNotEmpty || _ctrl.text.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _kBorder),
          ),
          child: TextField(
            controller: _ctrl,
            onChanged: _filter,
            textInputAction: TextInputAction.search,
            style: const TextStyle(fontSize: 15, color: _kDark),
            decoration: InputDecoration(
              hintText: 'Search people',
              hintStyle: const TextStyle(fontSize: 14, color: _kMuted),
              prefixIcon: const Icon(
                Icons.search_rounded,
                color: _kGreen,
                size: 22,
              ),
              suffixIcon: _ctrl.text.isEmpty
                  ? const Icon(
                      Icons.tune_rounded,
                      color: _kMuted,
                      size: 20,
                    )
                  : IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: _kMuted,
                        size: 20,
                      ),
                      onPressed: () {
                        _ctrl.clear();
                        _filter('');
                      },
                    ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        if (_showResults)
          Material(
            color: _kCard,
            elevation: 4,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 260),
              child: _matches.isEmpty
                  ? const SizedBox(
                      height: 56,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'No user found',
                            style: TextStyle(fontSize: 13, color: _kMuted),
                          ),
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: _matches.length,
                      itemBuilder: (_, i) {
                        final user = _matches[i];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 2,
                          ),
                          leading: CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.grey.shade300,
                            backgroundImage:
                                user.avatarUrl != null
                                    ? NetworkImage(user.avatarUrl!)
                                    : null,
                            child: user.avatarUrl == null
                                ? const Icon(
                                    Icons.person,
                                    color: _kGreen,
                                    size: 22,
                                  )
                                : null,
                          ),
                          title: Text(
                            user.name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: _kDark,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            user.role,
                            style: const TextStyle(
                              fontSize: 12,
                              color: _kMuted,
                            ),
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => UserProfileDetailScreen(
                                  userId: user.id,
                                  userName: user.name,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ),
      ],
    );
  }
}
