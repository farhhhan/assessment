import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/utils/validators.dart';
import '../../bloc/users_bloc.dart';
import '../../bloc/users_event.dart';
import '../../bloc/users_state.dart';

/// Modal dialog matching Figma Frame 1 ("Add A New User").
class AddUserDialog extends StatefulWidget {
  const AddUserDialog({super.key});

  @override
  State<AddUserDialog> createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  final _imagePicker = ImagePicker();

  File? _selectedImage;
  bool _showImageError = false;
  bool _submitted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 70,
      maxWidth: 600,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedImage = File(picked.path);
        _showImageError = false;
      });
    }
  }

  void _showImageSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt_outlined),
                  title: const Text('Take a Photo'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: const Text('Choose from Gallery'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _submit() {
    final isFormValid = _formKey.currentState?.validate() ?? false;
    final hasImage = _selectedImage != null;
    setState(() {
      _submitted = true;
      _showImageError = !hasImage;
    });
    if (!isFormValid || !hasImage) return;

    context.read<UsersBloc>().add(
          UserAdded(
            name: _nameController.text.trim(),
            age: int.parse(_ageController.text.trim()),
            phoneNumber: _phoneController.text.trim(),
            imageFile: _selectedImage,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final avatarSize = Responsive.w(context, 75).clamp(68.0, 88.0);

    return BlocListener<UsersBloc, UsersState>(
      listenWhen: (prev, curr) => prev.isAddingUser && !curr.isAddingUser,
      listener: (context, state) {
        if (state.errorMessage == null && mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Dialog(
        backgroundColor: Colors.white,
        insetPadding: EdgeInsets.symmetric(
          horizontal: Responsive.w(context, 18),
          vertical: 24,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: Responsive.maxContentWidth(context),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              Responsive.w(context, 20),
              Responsive.h(context, 20),
              Responsive.w(context, 20),
              Responsive.h(context, 18),
            ),
            child: Form(
              key: _formKey,
              autovalidateMode: _submitted
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add A New User',
                    style: TextStyle(
                      fontSize: Responsive.sp(context, 16),
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: Responsive.h(context, 16)),
                  Center(
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _showImageSourceSheet,
                          child: Container(
                            width: avatarSize,
                            height: avatarSize,
                            decoration: _showImageError
                                ? BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.errorRed,
                                      width: 2,
                                    ),
                                  )
                                : null,
                            child: ClipOval(
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  if (_selectedImage != null)
                                    Image.file(
                                      _selectedImage!,
                                      fit: BoxFit.cover,
                                    )
                                  else
                                    Image.asset(
                                      'assets/images/user_add_picture.png',
                                      fit: BoxFit.cover,
                                    ),
                                  Align(
                                    alignment: Alignment.bottomCenter,
                                    child: Container(
                                      width: double.infinity,
                                      height: avatarSize * 0.30,
                                      color:
                                          Colors.black.withValues(alpha: 0.48),
                                      child: Icon(
                                        Icons.camera_alt_outlined,
                                        color: Colors.white,
                                        size: avatarSize * 0.22,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (_showImageError) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Please select a profile picture',
                            style: TextStyle(
                              fontSize: Responsive.sp(context, 12),
                              color: AppColors.errorRed,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  SizedBox(height: Responsive.h(context, 16)),
                  _FieldLabel(label: 'Name'),
                  SizedBox(height: Responsive.h(context, 6)),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    validator: Validators.validateName,
                    style: TextStyle(fontSize: Responsive.sp(context, 14)),
                    decoration: const InputDecoration(
                      hintText: 'Name',
                      hintStyle: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                  SizedBox(height: Responsive.h(context, 12)),
                  _FieldLabel(label: 'Age'),
                  SizedBox(height: Responsive.h(context, 6)),
                  TextFormField(
                    controller: _ageController,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: Validators.validateAge,
                    style: TextStyle(fontSize: Responsive.sp(context, 14)),
                    decoration: const InputDecoration(
                      hintText: 'Age',
                      hintStyle: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                  SizedBox(height: Responsive.h(context, 12)),
                  _FieldLabel(label: 'Phone Number'),
                  SizedBox(height: Responsive.h(context, 6)),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.done,
                    validator: Validators.validatePhone,
                    style: TextStyle(fontSize: Responsive.sp(context, 14)),
                    decoration: const InputDecoration(
                      hintText: 'Phone number',
                      hintStyle: TextStyle(color: AppColors.textSecondary),
                    ),
                  ),
                  SizedBox(height: Responsive.h(context, 20)),
                  BlocBuilder<UsersBloc, UsersState>(
                    buildWhen: (prev, curr) =>
                        prev.isAddingUser != curr.isAddingUser,
                    builder: (context, state) {
                      final isSaving = state.isAddingUser;
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Flexible(
                            child: SizedBox(
                              height:
                                  Responsive.h(context, 38).clamp(36.0, 44.0),
                              width:
                                  Responsive.w(context, 90).clamp(80.0, 110.0),
                              child: TextButton(
                                onPressed: isSaving
                                    ? null
                                    : () => Navigator.of(context).pop(),
                                style: TextButton.styleFrom(
                                  backgroundColor: const Color(0xFFE5E5E5),
                                  foregroundColor: const Color(0xFF6B7280),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    'Cancel',
                                    style: TextStyle(
                                      fontSize: Responsive.sp(context, 13),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: Responsive.w(context, 10)),
                          Flexible(
                            child: SizedBox(
                              height:
                                  Responsive.h(context, 38).clamp(36.0, 44.0),
                              width:
                                  Responsive.w(context, 90).clamp(80.0, 110.0),
                              child: ElevatedButton(
                                onPressed: isSaving ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryBlue,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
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
                                    : FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          'Save',
                                          style: TextStyle(
                                            fontSize:
                                                Responsive.sp(context, 13),
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: Responsive.sp(context, 12.5),
        color: AppColors.textSecondary,
        fontWeight: FontWeight.w400,
      ),
    );
  }
}
