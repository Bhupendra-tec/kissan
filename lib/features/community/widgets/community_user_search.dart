import 'dart:async';

import 'package:flutter/material.dart';

import '../screens/user_profile_detail_screen.dart';
import '../services/community_user_search_service.dart';

const _kGreen = Color(0xFF15963F);
const _kCard = Color(0xFFFFFFFF);
const _kBorder = Color(0xFFE6ECE8);
const _kMuted = Color(0xFF7A8A80);
const _kDark = Color(0xFF1A1A1A);

/// Converts the stored [UserRole] enum value to a human-readable label.
String _roleLabel(dynamic role) {
  if (role == null) return '';
  final name = role.toString();
  switch (name) {
    case 'UserRole.farmer':
      return 'Farmer';
    case 'UserRole.buyer':
      return 'Buyer';
    case 'UserRole.wholesaler':
      return 'Wholesaler';
    case 'UserRole.vet':
      return 'Vet or Agriculture Expert';
    case 'UserRole.logisticProvider':
      return 'Logistic Provider';
    default:
      return name;
  }
}

/// People search for the community feed.
///
/// Searches registered users from Firebase Firestore (`users` collection)
/// as the user types, with debouncing to avoid unnecessary requests.
/// Shows only active accounts, excludes the logged-in user, and supports
/// case-insensitive partial name matching.
///
/// The search field sits at the top and matching results drop down in a
/// contained card directly below it, so they never blend with the feed
/// posts underneath.
class CommunityUserSearch extends StatefulWidget {
  const CommunityUserSearch({super.key});

  @override
  State<CommunityUserSearch> createState() => _CommunityUserSearchState();
}

class _CommunityUserSearchState extends State<CommunityUserSearch> {
  final _ctrl = TextEditingController();
  final _service = CommunityUserSearchService.instance;
  List<Map<String, dynamic>> _matches = const [];
  bool _isLoading = false;
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _onChanged(String query) {
    _debounce?.cancel();
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _matches = const [];
        _isLoading = false;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () {
      _search(trimmed);
    });
  }

  Future<void> _search(String query) async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final users = await _service.searchUsers(query: query, limit: 50);
      if (!mounted) return;
      setState(() {
        _matches = users
            .map((u) => <String, dynamic>{
                  'uid': u.uid,
                  'fullName': u.fullName,
                  'role': _roleLabel(u.role),
                  'avatarUrl': u.profileImage,
                  'address': u.fullName.isNotEmpty ? '' : '',
                })
            .toList();
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _pick(Map<String, dynamic> user) {
    setState(() {
      _ctrl.text = user['fullName'] as String? ?? '';
      _matches = const [];
    });
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => UserProfileDetailScreen(
          userId: user['uid'] as String,
          userName: user['fullName'] as String? ?? '',
          role: user['role'] as String? ?? '',
          avatarUrl: user['avatarUrl'] as String?,
          bio: '',
          address: '',
          phone: '',
          email: '',
        ),
      ),
    );
  }

  bool get _showResults => _matches.isNotEmpty || _ctrl.text.trim().isNotEmpty;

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
            onChanged: _onChanged,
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
                  ? const Icon(Icons.tune_rounded, color: _kMuted, size: 20)
                  : IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: _kMuted,
                        size: 20,
                      ),
                      onPressed: () {
                        _ctrl.clear();
                        _onChanged('');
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
              child: _isLoading && _matches.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: _kGreen,
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Searching...',
                            style: TextStyle(fontSize: 13, color: _kMuted),
                          ),
                        ],
                      ),
                    )
                  : _matches.isEmpty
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
                                    (user['avatarUrl'] as String?) != null
                                        ? NetworkImage(
                                            user['avatarUrl'] as String,
                                          )
                                        : null,
                                child: (user['avatarUrl'] as String?) == null
                                    ? const Icon(
                                        Icons.person,
                                        color: _kGreen,
                                        size: 22,
                                      )
                                    : null,
                              ),
                              title: Text(
                                user['fullName'] as String? ?? '',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: _kDark,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                user['role'] as String? ?? '',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: _kMuted,
                                ),
                              ),
                              onTap: () => _pick(user),
                            );
                          },
                        ),
            ),
          ),
      ],
    );
  }
}
