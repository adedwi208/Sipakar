import 'package:flutter/material.dart';

// Membatasi lebar konten agar di layar lebar (web/desktop) tampil
// rapi di tengah seperti aplikasi HP, sementara di HP tampilannya
// tidak berubah karena lebar layar sudah di bawah batas maksimal.
class CenteredContent extends StatelessWidget {
  final Widget child;

  const CenteredContent({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: child,
      ),
    );
  }
}
