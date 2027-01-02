import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../screens/user_profile_detail_screen.dart';

const _kGreen = Color(0xFF15963F);
const _kCard = Color(0xFFFFFFFF);
const _kBorder = Color(0xFFE6ECE8);
const _kMuted = Color(0xFF7A8A80);
const _kDark = Color(0xFF1A1A1A);

class CommunityUserSearch extends StatefulWidget {
  const CommunityUserSearch({super.key});

  @override
  State<CommunityUserSearch> createState() => _CommunityUserSearchState();
}

class _CommunityUserSearchState extends State<CommunityUserSearch> {
  final _ctrl = TextEditingController();

  Timer? _debounce;
  List<QueryDocumentSnapshot<Map<String, dynamic>>> _matches = [];

  bool _isLoading = false;
  String? _error;
  int _searchVersion = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _filter(String query) {
    _debounce?.cancel();

    if (query.trim().isEmpty) {
      _searchVersion++;

      setState(() {
        _matches = [];
        _isLoading = false;
        _error = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
      _matches = [];
    });

    _debounce = Timer(
      const Duration(milliseconds: 300),
      () => _loadMatches(query.trim()),
    );
  }

  Future<void> _loadMatches(String query) async {
    final version = ++_searchVersion;
    final normalizedQuery = query.toLowerCase();

    try {
      final currentUserId = FirebaseAuth.instance.currentUser?.uid;

      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .where('kycStatus', isEqualTo: 'approved')
          .limit(200)
          .get();

      if (!mounted || version != _searchVersion) return;

      final results = snapshot.docs.where((doc) {
        final data = doc.data();

        final name = (data['fullName'] ?? '').toString().toLowerCase();
        final accountStatus = (data['accountStatus'] ?? '').toString();

        return doc.id != currentUserId &&
            accountStatus == 'active' &&
            name.contains(normalizedQuery);
      }).toList();

      results.sort((a, b) {
        final nameA = (a.data()['fullName'] ?? '').toString().toLowerCase();
        final nameB = (b.data()['fullName'] ?? '').toString().toLowerCase();

        final startsA = nameA.startsWith(normalizedQuery);
        final startsB = nameB.startsWith(normalizedQuery);

        if (startsA != startsB) {
          return startsA ? -1 : 1;
        }

        return nameA.compareTo(nameB);
      });

      setState(() {
        _matches = results;
        _isLoading = false;
      });
    } catch (error) {
      debugPrint('Community user search failed: $error');

      if (!mounted || version != _searchVersion) return;

      setState(() {
        _matches = [];
        _isLoading = false;
        _error = 'Could not search users. Please try again.';
      });
    }
  }

  String _roleLabel(dynamic role) {
    switch (role?.toString()) {
      case 'farmer':
        return 'Farmer';
      case 'buyer':
        return 'Buyer';
      case 'wholesaler':
        return 'Wholesaler';
      case 'vet':
        return 'Vet / Agriculture Expert';
      case 'logisticProvider':
        return 'Logistic Provider';
      default:
        return 'Kissan Member';
    }
  }

  void _openProfile(QueryDocumentSnapshot<Map<String, dynamic>> user) {
    final userId = user.id;

    _debounce?.cancel();
    _searchVersion++;

    setState(() {
      _ctrl.clear();
      _matches = [];
      _isLoading = false;
      _error = null;
    });

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => UserProfileDetailScreen(userId: userId),
      ),
    );
  }

  bool get _showResults => _ctrl.text.trim().isNotEmpty;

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
                  ? const Icon(Icons.tune_rounded, color: _kMuted, size: 20)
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
              child: _buildResults(),
            ),
          ),
      ],
    );
  }

  Widget _buildResults() {
    if (_isLoading) {
      return const SizedBox(
        height: 64,
        child: Center(
          child: CircularProgressIndicator(color: _kGreen, strokeWidth: 2),
        ),
      );
    }

    if (_error != null) {
      return SizedBox(
        height: 64,
        child: Center(
          child: Text(
            _error!,
            style: const TextStyle(fontSize: 13, color: _kMuted),
          ),
        ),
      );
    }

    if (_matches.isEmpty) {
      return const SizedBox(
        height: 56,
        child: Center(
          child: Text(
            'No verified user found',
            style: TextStyle(fontSize: 13, color: _kMuted),
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      itemCount: _matches.length,
      itemBuilder: (context, index) {
        final user = _matches[index];
        final data = user.data();

        final name = (data['fullName'] ?? 'Kissan Member').toString();
        final role = _roleLabel(data['role']);
        final imageUrl = (data['profileImage'] ?? '').toString().trim();

        return ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 2,
          ),
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: Colors.grey.shade300,
            child: imageUrl.isEmpty
                ? const Icon(Icons.person, color: _kGreen, size: 22)
                : ClipOval(
                    child: Image.network(
                      imageUrl,
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.person, color: _kGreen, size: 22),
                    ),
                  ),
          ),
          title: Text(
            name,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: _kDark,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            role,
            style: const TextStyle(fontSize: 12, color: _kMuted),
          ),
          trailing: const Icon(Icons.chevron_right_rounded, color: _kMuted),
          onTap: () => _openProfile(user),
        );
      },
    );
  }
}
