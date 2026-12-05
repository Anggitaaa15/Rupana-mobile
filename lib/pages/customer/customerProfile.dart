
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/appColors.dart';
import '../../theme/appTextStyles.dart';
import '../../service/api.dart';
import 'customerNavigation.dart';

class Customerprofile extends StatefulWidget {
  const Customerprofile({super.key});

  @override
  State<Customerprofile> createState() => _CustomerprofileState();
}

class _CustomerprofileState extends State<Customerprofile> {
  final TextEditingController usernameController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController phoneController =
      TextEditingController();

  final TextEditingController addressController =
      TextEditingController();

  bool isLoading = true;
  bool isSaving = false;
  bool isUploading = false;

  String? profileImage;

  final ImagePicker imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    usernameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  // GET PROFILE
  Future<void> loadProfile() async {
    try {
      final response = await ApiService.get('/profile');

      final data = response['data'];

      if (!mounted) return;

      setState(() {
        usernameController.text = data['username']?.toString() ?? '';
        emailController.text = data['email']?.toString() ?? '';
        phoneController.text = data['phone']?.toString() ?? '';
        addressController.text = data['address']?.toString() ?? '';
        profileImage = data['profileImage']?.toString();
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil profil: $e'),
        ),
      );
    }
  }

  // UPDATE PROFILE
  Future<void> updateProfile() async {
    setState(() {
      isSaving = true;
    });

    try {
      await ApiService.put('/profile', {
        'username': usernameController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim().isEmpty
            ? null
            : phoneController.text.trim(),
        'address': addressController.text.trim().isEmpty
            ? null
            : addressController.text.trim(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile updated successfully'),
        ),
      );

      setState(() {
        isSaving = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update profile: $e'),
        ),
      );
    }
  }

  // UPLOAD PROFILE IMAGE
  Future<void> uploadProfileImage() async {
    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image == null) return;

      setState(() {
        isUploading = true;
      });

      final response = await ApiService.putMultipart(
        '/profile/image',
        image,
      );

      if (!mounted) return;

      setState(() {
        profileImage =
            response['data']['profileImage']?.toString();
        isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile photo updated successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to upload profile photo: $e'),
        ),
      );
    }
  }

  // DELETE PROFILE IMAGE
  Future<void> deleteProfileImage() async {
    try {
      setState(() {
        isUploading = true;
      });

      await ApiService.delete('/profile/image');

      if (!mounted) return;

      setState(() {
        profileImage = null;
        isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profile photo deleted successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to delete profile photo: $e'),
        ),
      );
    }
  }

  // PROFILE IMAGE OPTIONS
  void showProfileImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Change Photo'),
                onTap: () {
                  Navigator.pop(context);
                  uploadProfileImage();
                },
              ),
              if (profileImage != null && profileImage!.isNotEmpty)
                ListTile(
                  leading: const Icon(
                    Icons.delete,
                    color: Colors.red,
                  ),
                  title: const Text(
                    'Remove Photo',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    deleteProfileImage();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  // LOGOUT
  Future<void> logout() async {
    await ApiService.logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          // Profile Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(
              top: 55,
              bottom: 24,
            ),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(25),
                bottomRight: Radius.circular(25),
              ),
            ),
            child: Column(
              children: [
                Text(
                  'Profile',
                  style: AppTextStyles.subHeading.copyWith(
                    color: AppColors.white,
                    fontSize: 18,
                  ),
                ),

                const SizedBox(height: 25),

                // Profile Image
                GestureDetector(
                  onTap: isUploading ? null : showProfileImageOptions,
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white,
                        child: ClipOval(
                          child: profileImage != null &&
                                  profileImage!.isNotEmpty
                              ? Image.network(
                                  profileImage!,
                                  width: 80,
                                  height: 80,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.person,
                                      size: 45,
                                      color: AppColors.primary,
                                    );
                                  },
                                )
                              : const Icon(
                                  Icons.person,
                                  size: 45,
                                  color: AppColors.primary,
                                ),
                        ),
                      ),

                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: AppColors.secondary,
                            shape: BoxShape.circle,
                          ),
                          child: isUploading
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt,
                                  size: 14,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  usernameController.text,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),

                Text(
                  emailController.text,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.white,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          // Personal Information
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primary,
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Personal Information',
                          style: AppTextStyles.subHeading.copyWith(
                            color: Colors.black,
                            fontSize: 17,
                          ),
                        ),

                        const SizedBox(height: 16),

                        _buildTextField(
                          label: 'Username',
                          controller: usernameController,
                        ),

                        const SizedBox(height: 13),

                        _buildTextField(
                          label: 'Email',
                          controller: emailController,
                        ),

                        const SizedBox(height: 13),

                        _buildTextField(
                          label: 'Phone Number',
                          controller: phoneController,
                        ),

                        const SizedBox(height: 13),

                        _buildTextField(
                          label: 'Address',
                          controller: addressController,
                          maxLines: 3,
                        ),

                        const SizedBox(height: 15),

                        // Save Change Button
                        SizedBox(
                          width: double.infinity,
                          height: 43,
                          child: ElevatedButton(
                            onPressed: isSaving
                                ? null
                                : updateProfile,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(25),
                              ),
                            ),
                            child: isSaving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    'Save Change',
                                    style: AppTextStyles.body.copyWith(
                                      color: AppColors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                          ),
                        ),

                        const SizedBox(height: 13),

                        // Logout Button
                        SizedBox(
                          width: double.infinity,
                          height: 43,
                          child: OutlinedButton.icon(
                            onPressed: logout,
                            icon: const Icon(
                              Icons.logout,
                              size: 16,
                              color: Color(0xFFE45B65),
                            ),
                            label: Text(
                              'Logout',
                              style: AppTextStyles.body.copyWith(
                                color: const Color(0xFFE45B65),
                                fontSize: 13,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                color: Color(0xFFD8D8D8),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(25),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),

      bottomNavigationBar: const CustomerNavigation(
        currentIndex: 3,
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.body.copyWith(
            color: Colors.black,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),

        const SizedBox(height: 7),

        TextField(
          controller: controller,
          maxLines: maxLines,
          style: AppTextStyles.body.copyWith(
            fontSize: 12,
            color: Colors.black,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFFF3F3F3),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(18),
              borderSide: const BorderSide(
                color: AppColors.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
