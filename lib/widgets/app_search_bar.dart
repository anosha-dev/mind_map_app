import 'package:flutter/material.dart';

class AppSearchBar extends StatelessWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;
  final VoidCallback? onFilter;

  const AppSearchBar({
    super.key,
    this.hint = 'Search....',
    this.onChanged,
    this.controller,
    this.onFilter,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search, size: 28),
        suffixIcon: IconButton(
          onPressed: onFilter,
          tooltip: 'Filter',
          icon: const Icon(Icons.tune_rounded),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }
}
