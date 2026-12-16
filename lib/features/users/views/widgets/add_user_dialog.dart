import 'package:flutter/material.dart';

/// Placeholder dialog for adding a new user (Name, Age, Phone Number, Image).
class AddUserDialog extends StatelessWidget {
  const AddUserDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return const AlertDialog(
      title: Text('Add A New User'),
    );
  }
}
