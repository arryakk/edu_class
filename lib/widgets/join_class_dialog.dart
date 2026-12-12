import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import '../providers/task_provider.dart';

class JoinClassDialog {
  static void show(BuildContext context) {
    final TextEditingController tokenController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.indigo.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.add_to_photos_rounded,
                      color: Colors.indigo,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gabung Kelas Baru',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      Text(
                        'Minta kode kelas dari dosen pengampu Anda',
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextField(
                controller: tokenController,
                textCapitalization: TextCapitalization.characters,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Masukkan Token Kelas Baru',
                  hintText: 'Misal: BASDAT-2026',
                  prefixIcon: const Icon(Icons.key_rounded, color: Colors.indigo),
                  suffixIcon: IconButton(
                    tooltip: 'Paste Kode',
                    icon: const Icon(Icons.content_paste_rounded, size: 20),
                    onPressed: () async {
                      final data = await Clipboard.getData('text/plain');
                      if (data?.text != null) {
                        tokenController.text = data!.text!.trim().toUpperCase();
                      }
                    },
                  ),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Colors.indigo, width: 1.8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Token demo siap pakai:',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.storage_rounded,
                        size: 14, color: Color(0xFF0D9488)),
                    label: const Text('BASDAT-2026'),
                    onPressed: () => tokenController.text = 'BASDAT-2026',
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.cloud_queue_rounded,
                        size: 14, color: Color(0xFFEA580C)),
                    label: const Text('JARKOM-2026'),
                    onPressed: () => tokenController.text = 'JARKOM-2026',
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.phone_android_rounded,
                        size: 14, color: Colors.indigo),
                    label: const Text('MOBILE-2026'),
                    onPressed: () => tokenController.text = 'MOBILE-2026',
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final token = tokenController.text.trim();
                    Navigator.pop(ctx);

                    if (token.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Silakan masukkan token kelas!'),
                          backgroundColor: Color(0xFFEA580C),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }

                    final authProv =
                        Provider.of<AuthProvider>(context, listen: false);
                    final classProv =
                        Provider.of<ClassProvider>(context, listen: false);
                    final taskProv =
                        Provider.of<TaskProvider>(context, listen: false);

                    final newClass = await classProv.joinClassWithToken(
                      userId: authProv.userId,
                      token: token,
                    );

                    if (newClass != null) {
                      taskProv.addTasksForNewClass(
                        newClass.id,
                        newClass.name,
                        newClass.code,
                      );

                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded,
                                    color: Colors.white),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Berhasil bergabung ke kelas ${newClass.name}!',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                            backgroundColor: const Color(0xFF10B981),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    } else if (classProv.errorMessage != null &&
                        context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(classProv.errorMessage!),
                          backgroundColor: const Color(0xFFEF4444),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 20),
                  label: const Text(
                    'Gabung ke Kelas',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
