import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';

import '../../../authentication/presentation/providers/auth_provider.dart';
import '../../../home/screens/main_navigation_screen.dart';
import '../../models/kyc_document_model.dart';
import '../../models/kyc_role_config.dart';
import '../../services/kyc_storage_service.dart';
import '../theme/kyc_theme.dart';
import '../widgets/kyc_button.dart';

class UniversalKycScreen extends StatefulWidget {
  const UniversalKycScreen({super.key});

  @override
  State<UniversalKycScreen> createState() => _UniversalKycScreenState();
}

class _UniversalKycScreenState extends State<UniversalKycScreen> {
  final KycStorageService _storageService = KycStorageService();
  final ImagePicker _imagePicker = ImagePicker();

  bool _isLoading = false;
  String? _errorMessage;

  // Stores selected files in memory before upload: documentKey -> File
  final Map<String, File> _selectedFiles = {};

  Future<void> _pickImage(String documentKey, ImageSource source) async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: source,
        imageQuality: 80,
      );
      if (pickedFile != null) {
        // Enforce 5MB limit loosely
        final file = File(pickedFile.path);
        final size = await file.length();
        if (size > 5 * 1024 * 1024) {
          if (mounted)
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('File must be less than 5MB.')),
            );
          return;
        }
        setState(() {
          _selectedFiles[documentKey] = file;
        });
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error picking image: $e')));
    }
  }

  Future<void> _pickFile(String documentKey) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final size = await file.length();
        if (size > 5 * 1024 * 1024) {
          if (mounted)
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('File must be less than 5MB.')),
            );
          return;
        }
        setState(() {
          _selectedFiles[documentKey] = file;
        });
      }
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error picking file: $e')));
    }
  }

  void _showPickerOptions(String documentKey) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(documentKey, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(documentKey, ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file),
              title: const Text('Upload PDF/Document'),
              onTap: () {
                Navigator.pop(ctx);
                _pickFile(documentKey);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubmit(
    UserRole role,
    String uid,
    String fullName,
    String email,
    List<KycDocumentConfig> requiredDocs,
  ) async {
    // Validate required documents.
    for (final doc in requiredDocs) {
      if (doc.isRequired && !_selectedFiles.containsKey(doc.key)) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Please provide: ${doc.title}')));
        return;
      }
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final List<KycDocumentData> uploadedDocs = [];

      // Upload selected documents to Cloudinary.
      for (final entry in _selectedFiles.entries) {
        final docKey = entry.key;
        final file = entry.value;

        final fileName = file.path.split('/').last;
        final extension = fileName.contains('.')
            ? fileName.split('.').last.toLowerCase()
            : '';

        final uploadResult = await _storageService.uploadDocument(
          uid,
          docKey,
          file,
        );

        final mimeType = extension == 'pdf'
            ? 'application/pdf'
            : extension == 'png'
            ? 'image/png'
            : 'image/jpeg';

        uploadedDocs.add(
          KycDocumentData(
            documentKey: docKey,
            publicId: uploadResult.publicId,
            assetId: uploadResult.assetId,
            resourceType: uploadResult.resourceType,
            assetType: uploadResult.assetType,
            format: uploadResult.format,
            fileName: fileName,
            fileSize: uploadResult.fileSize,
            mimeType: mimeType,
          ),
        );
      }

      final textFieldsData = {
        'submissionDate': DateTime.now().toIso8601String(),
        'role': role.name,
      };

      // Save KYC metadata and update Firestore status.
      await _storageService.submitKycData(
        userId: uid,
        fullName: fullName,
        email: email,
        role: role,
        textFieldsData: textFieldsData,
        uploadedDocuments: uploadedDocs,
      );

      if (mounted) {
        await Provider.of<AuthProvider>(context, listen: false).reloadUser();

        if (!mounted) return;

        Navigator.pop(context, KYCVerificationStatus.submitted);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('KYC Submitted successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit KYC: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildDocTile(KycDocumentConfig doc) {
    final file = _selectedFiles[doc.key];
    final bool hasFile = file != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasFile
              ? KYCDashboardTheme.primaryBlue
              : KYCDashboardTheme.borderLight,
          width: hasFile ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  doc.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
              if (!doc.isRequired)
                const Chip(
                  label: Text('Optional', style: TextStyle(fontSize: 10)),
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                ),
              if (doc.isRequired)
                const Text(
                  '* Required',
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            doc.description,
            style: const TextStyle(color: Colors.grey, fontSize: 13),
          ),
          const SizedBox(height: 16),

          if (hasFile) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: KYCDashboardTheme.lightBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    file.path.endsWith('.pdf')
                        ? Icons.picture_as_pdf
                        : Icons.image,
                    color: KYCDashboardTheme.primaryBlue,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      file.path.split('/').last,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        _selectedFiles.remove(doc.key);
                      });
                    },
                  ),
                ],
              ),
            ),
          ] else ...[
            OutlinedButton.icon(
              onPressed: () => _showPickerOptions(doc.key),
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload Document'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.appUser;

    if (user == null || user.role == null) {
      return const Scaffold(
        body: Center(child: Text('User profile or role not found.')),
      );
    }

    final role = user.role!;
    final docsConfig = KycRoleConfig.getDocumentsForRole(role);

    return Scaffold(
      backgroundColor: KYCDashboardTheme.lightBg,
      appBar: AppBar(
        title: Text('${role.label} KYC Submission'),
        backgroundColor: KYCDashboardTheme.primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Document Verification',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Please upload clear, legible copies of the following documents to verify your profile. Max file size: 5MB.',
                    style: TextStyle(color: Colors.grey, height: 1.4),
                  ),
                  const SizedBox(height: 24),

                  ...docsConfig.map((doc) => _buildDocTile(doc)),

                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),

                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: KYCPrimaryButton(
                      label: 'Submit Documents',
                      onPressed: () => _handleSubmit(
                        role,
                        user.uid,
                        user.fullName,
                        user.email,
                        docsConfig,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }
}
