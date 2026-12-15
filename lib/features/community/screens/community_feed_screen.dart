import 'package:flutter/material.dart';

import '../widgets/create_post_card.dart';

const _kGreen = Color(0xFF15963F);
const _kBlue = Color(0xFF1877F2);

/// Community feed, shared by every role (farmer, buyer, wholesaler,
/// vet/expert, logistic provider) via `MainNavigationScreen`.
///
/// For now no posts exist, so the body keeps the previous placeholder
/// (people icon, "Community", "Connect with the Kissan community") with a
/// blue, rounded "Create post" button at the top. Tapping it opens the
/// create-post popup card over this page; posting dismisses the card and
/// shows a confirmation notification.
///
/// Only KYC-verified users may post: when [isKycVerified] is false, tapping
/// "Create post" does not open the composer and instead shows a
/// "Your KYC has not been verified" notification.
class CommunityFeedScreen extends StatefulWidget {
  final String? userName;
  final String? userRoleLabel;

  /// Whether the current user's KYC has been verified. Defaults to false
  /// so posting stays blocked until a verified status is passed in.
  final bool isKycVerified;

  const CommunityFeedScreen({
    super.key,
    this.userName,
    this.userRoleLabel,
    this.isKycVerified = false,
  });

  @override
  State<CommunityFeedScreen> createState() => _CommunityFeedScreenState();
}

class _CommunityFeedScreenState extends State<CommunityFeedScreen> {
  bool _showComposer = false;

  void _onCreatePostPressed() {
    if (!widget.isKycVerified) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Your KYC has not been verified'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }
    setState(() => _showComposer = true);
  }

  void _handlePost() {
    setState(() => _showComposer = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Post created successfully'),
          backgroundColor: _kGreen,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Community',
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _onCreatePostPressed,
                    icon: const Icon(Icons.add_rounded, size: 20),
                    label: const Text('Create post'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 12,
                      ),
                      shape: const StadiumBorder(),
                    ),
                  ),
                ],
              ),
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.people_outline, size: 75, color: _kGreen),
                      SizedBox(height: 18),
                      Text(
                        'Community',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Connect with the Kissan community',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (_showComposer)
          Positioned.fill(
            child: GestureDetector(
              onTap: () => setState(() => _showComposer = false),
              child: Container(
                color: Colors.black54,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: GestureDetector(
                      onTap: () {},
                      child: CreatePostCard(
                        userName: widget.userName ?? 'You',
                        userRoleLabel: widget.userRoleLabel,
                        onClose: () => setState(() => _showComposer = false),
                        onPost: (_) => _handlePost(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
