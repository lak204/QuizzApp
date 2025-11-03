import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:simple_quiz_app/view_models/profile/profile_viewmodel.dart';
import 'package:simple_quiz_app/core/validators/profile_validators.dart';

/// Screen for editing user profile information
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _displayNameController;
  late TextEditingController _avatarUrlController;
  late TextEditingController _bioController;
  late TextEditingController _emailController;
  
  bool _isLoading = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController();
    _avatarUrlController = TextEditingController();
    _bioController = TextEditingController();
    _emailController = TextEditingController();
    
    // Initialize controllers with current user data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<ProfileViewModel>();
      final user = viewModel.user;
      
      if (user != null) {
        _displayNameController.text = user.displayName ?? '';
        _avatarUrlController.text = user.avatarUrl ?? '';
        _bioController.text = user.bio ?? '';
        _emailController.text = user.email;
      }
    });
    
    // Listen for changes
    _displayNameController.addListener(_onFieldChanged);
    _avatarUrlController.addListener(_onFieldChanged);
    _bioController.addListener(_onFieldChanged);
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _avatarUrlController.dispose();
    _bioController.dispose();
    _emailController.dispose();
    super.dispose();
  }
  
  void _onFieldChanged() {
    if (!_hasChanges) {
      setState(() {
        _hasChanges = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasChanges || !_isLoading,
      onPopInvoked: (didPop) async {
        if (!didPop && _hasChanges && !_isLoading) {
          final shouldPop = await _showDiscardChangesDialog();
          if (shouldPop == true && mounted) {
            final navigator = Navigator.of(context);
            navigator.pop(false);
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Edit Profile'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Theme.of(context).colorScheme.onPrimaryContainer,
            onPressed: () async {
              final navigator = Navigator.of(context);
              if (_hasChanges && !_isLoading) {
                final shouldPop = await _showDiscardChangesDialog();
                if (shouldPop == true && mounted) {
                  navigator.pop(false);
                }
              } else {
                navigator.pop(false);
              }
            },
            tooltip: 'Back',
          ),
        ),
        body: Consumer<ProfileViewModel>(
          builder: (context, viewModel, child) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildInfoCard(context),
                    const SizedBox(height: 24),
                    _buildDisplayNameField(context),
                    const SizedBox(height: 16),
                    _buildAvatarUrlField(context),
                    const SizedBox(height: 16),
                    _buildBioField(context),
                    const SizedBox(height: 16),
                    _buildEmailField(context),
                    const SizedBox(height: 32),
                    _buildActionButtons(context, viewModel),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Build info card explaining the form
  Widget _buildInfoCard(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer.withAlpha(76),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Update your profile information. Changes will be saved to your account.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build display name field
  Widget _buildDisplayNameField(BuildContext context) {
    return TextFormField(
      controller: _displayNameController,
      decoration: InputDecoration(
        labelText: 'Display Name',
        hintText: 'Enter your display name',
        prefixIcon: const Icon(Icons.person),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        helperText: 'This name will be shown on your profile',
      ),
      validator: ProfileValidators.validateDisplayName,
      enabled: !_isLoading,
      textInputAction: TextInputAction.next,
    );
  }

  /// Build avatar URL field
  Widget _buildAvatarUrlField(BuildContext context) {
    return TextFormField(
      controller: _avatarUrlController,
      decoration: InputDecoration(
        labelText: 'Avatar URL (Optional)',
        hintText: 'https://example.com/avatar.jpg',
        prefixIcon: const Icon(Icons.image),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        helperText: 'Enter a URL to your profile picture',
      ),
      validator: ProfileValidators.validateAvatarUrl,
      enabled: !_isLoading,
      keyboardType: TextInputType.url,
      textInputAction: TextInputAction.next,
    );
  }

  /// Build bio field
  Widget _buildBioField(BuildContext context) {
    return TextFormField(
      controller: _bioController,
      decoration: InputDecoration(
        labelText: 'Bio (Optional)',
        hintText: 'Tell us about yourself...',
        prefixIcon: const Icon(Icons.notes),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        helperText: 'Maximum 500 characters',
      ),
      validator: ProfileValidators.validateBio,
      enabled: !_isLoading,
      maxLines: 4,
      maxLength: 500,
      textInputAction: TextInputAction.done,
    );
  }

  /// Build email field (read-only)
  Widget _buildEmailField(BuildContext context) {
    return TextFormField(
      controller: _emailController,
      decoration: InputDecoration(
        labelText: 'Email',
        prefixIcon: const Icon(Icons.email),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        helperText: 'Email cannot be changed',
        filled: true,
        fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withAlpha(76),
      ),
      enabled: false,
      readOnly: true,
    );
  }

  /// Build action buttons
  Widget _buildActionButtons(BuildContext context, ProfileViewModel viewModel) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isLoading ? null : () {
              Navigator.of(context).pop(false);
            },
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Cancel'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _isLoading ? null : () => _saveChanges(viewModel),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text('Save Changes'),
          ),
        ),
      ],
    );
  }

  /// Save profile changes
  Future<void> _saveChanges(ProfileViewModel viewModel) async {
    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Update profile
      final success = await viewModel.updateProfile(
        displayName: _displayNameController.text.trim().isEmpty 
            ? null 
            : _displayNameController.text.trim(),
        avatarUrl: _avatarUrlController.text.trim().isEmpty 
            ? null 
            : _avatarUrlController.text.trim(),
        bio: _bioController.text.trim().isEmpty 
            ? null 
            : _bioController.text.trim(),
      );

      if (mounted) {
        if (success) {
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
          
          // Return to profile screen with success flag
          Navigator.of(context).pop(true);
        } else {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(viewModel.errorMessage ?? 'Failed to update profile'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('An unexpected error occurred'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /// Show discard changes dialog
  Future<bool?> _showDiscardChangesDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard Changes?'),
        content: const Text(
          'You have unsaved changes. Are you sure you want to discard them?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              'Discard',
              style: TextStyle(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

