import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:super_app/core/constants/app_colors.dart';
import 'package:super_app/core/constants/app_icons.dart';
import 'package:super_app/core/localization/generated/strings.g.dart';
import 'package:super_app/core/utils/validators.dart';
import 'package:super_app/features/user/domain/entities/user_entity.dart';
import 'package:super_app/features/user/presentation/bloc/edit_profile/edit_profile_cubit.dart';
import 'package:super_app/features/user/presentation/bloc/edit_profile/edit_profile_state.dart';
import 'package:super_app/features/user/presentation/widgets/user_avatar.dart';
import 'package:super_app/shared/widgets/app_indicator.dart';
import 'package:super_app/shared/widgets/toast_service.dart';

class EditProfilePage extends StatefulWidget {
  final UserEntity user;

  const EditProfilePage({super.key, required this.user});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _usernameController;
  late TextEditingController _bioController;
  late TextEditingController _websiteController;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _firstNameController = TextEditingController(text: widget.user.firstName);
    _lastNameController = TextEditingController(text: widget.user.lastName);
    _usernameController = TextEditingController(text: widget.user.username);
    _bioController = TextEditingController(text: widget.user.bio ?? '');
    _websiteController = TextEditingController(text: widget.user.website ?? '');
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  /// 📸 Resim Kaynağı Seçimi (Kamera / Galeri)
  void _showImageSourcePicker({required bool isHeader}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(AppIcons.gallery),
                title: Text(t.strings.media.gallery), // "Galeri"
                onTap: () {
                  Navigator.pop(context);
                  context.read<EditProfileCubit>().pickImage(
                    isHeader: isHeader,
                    source: ImageSource.gallery,
                  );
                },
              ),
              ListTile(
                leading: const Icon(AppIcons.camera),
                title: Text(t.strings.media.camera), // "Kamera"
                onTap: () {
                  Navigator.pop(context);
                  context.read<EditProfileCubit>().pickImage(
                    isHeader: isHeader,
                    source: ImageSource.camera,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _onSave() {
    if (_formKey.currentState!.validate()) {
      context.read<EditProfileCubit>().updateProfile(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
        username: _usernameController.text.trim(),
        bio: _bioController.text.trim(),
        website: _websiteController.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EditProfileCubit, EditProfileState>(
      listener: (context, state) {
        if (state.status == EditProfileStatus.success) {
          ToastService.showSuccess(t.strings.profile.update_success);
          // Başarılı olduğunda geri dön ve güncel user'ı taşı (opsiyonel)
          context.pop(true);
        } else if (state.status == EditProfileStatus.failure) {
          ToastService.showError(state.errorMessage ?? "Hata");
        }
      },
      child: BlocBuilder<EditProfileCubit, EditProfileState>(
        builder: (context, state) {
          // Eğer güncelleme yapıldıysa (state.user doluysa) onu kullan, yoksa widget.user'ı kullan
          final currentUser = state.user ?? widget.user;
          final isLoading = state.status == EditProfileStatus.loading;

          return Scaffold(
            appBar: AppBar(
              title: Text(t.strings.profile.edit_profile),
              actions: [
                TextButton(
                  onPressed: isLoading ? null : _onSave,
                  child: isLoading
                      ? const AppIndicator(size: 20)
                      : Text(
                    t.strings.general.save,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // =========================================================
                    // 🖼️ HEADER & AVATAR BÖLÜMÜ
                    // =========================================================
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.bottomLeft,
                      children: [
                        // 1. Kapak Fotoğrafı
                        GestureDetector(
                          onTap: () => _showImageSourcePicker(isHeader: true),
                          child: Container(
                            height: 150,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.subtitleGrey,
                              image: currentUser.headerImage != null
                                  ? DecorationImage(
                                image: NetworkImage(currentUser.headerImage!),
                                fit: BoxFit.cover,
                              )
                                  : null,
                            ),
                            child: currentUser.headerImage == null
                                ? const Center(
                              child: Icon(AppIcons.addPhoto, color: Colors.grey, size: 32),
                            )
                                : Container(
                              color: Colors.black26,
                              child: const Center(
                                child: Icon(AppIcons.edit, color: Colors.white),
                              ),
                            ),
                          ),
                        ),

                        // 2. Profil Fotoğrafı
                        Positioned(
                          top: 100, // Header yüksekliği (150) - Avatar yarıçapı (40-50)
                          left: 16,
                          child: GestureDetector(
                            onTap: () => _showImageSourcePicker(isHeader: false),
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.white, width: 4),
                                  ),
                                  child: UserAvatar(
                                    user: currentUser,
                                    radius: 40,
                                  ),
                                ),
                                Positioned(
                                  bottom: 0,
                                  right: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: AppColors.primary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(AppIcons.camera, color: Colors.white, size: 14),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 60), // Avatar taşması için boşluk

                    // =========================================================
                    // 📝 FORM ALANLARI
                    // =========================================================
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _firstNameController,
                                  decoration: InputDecoration(
                                    labelText: t.strings.user.first_name,
                                    hintText: "Adınız",
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  controller: _lastNameController,
                                  decoration: InputDecoration(
                                    labelText: t.strings.user.last_name,
                                    hintText: "Soyadınız",
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _usernameController,
                            decoration: InputDecoration(
                              labelText: t.strings.user.user_name,
                              prefixText: '@',
                            ),
                            validator: Validators.username,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _bioController,
                            decoration: InputDecoration(
                              labelText: t.strings.profile.bio,
                              hintText: "Kendinizden bahsedin...",
                              alignLabelWithHint: true,
                            ),
                            maxLines: 3,
                            maxLength: 160, // Twitter/Bio standardı
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _websiteController,
                            decoration: InputDecoration(
                              labelText: t.strings.profile.web_site,
                              hintText: "https://...",
                              prefixIcon: const Icon(AppIcons.link),
                            ),
                            keyboardType: TextInputType.url,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}