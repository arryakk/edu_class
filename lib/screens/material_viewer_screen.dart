import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/academic_models.dart';
import '../providers/academic_provider.dart';
import '../providers/class_provider.dart';

/// Learning material screen supporting reading lecturer materials and downloading files to the device.
class MaterialViewerScreen extends StatefulWidget {
  const MaterialViewerScreen({super.key});

  @override
  State<MaterialViewerScreen> createState() => _MaterialViewerScreenState();
}

class _MaterialViewerScreenState extends State<MaterialViewerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshMaterials();
    });
  }

  Future<void> _refreshMaterials() async {
    final classProv = Provider.of<ClassProvider>(context, listen: false);
    final ids = (classProv.joinedClasses.isNotEmpty
            ? classProv.joinedClasses
            : classProv.masterClasses)
        .map((c) => c.id)
        .toList();
    await Provider.of<AcademicProvider>(context, listen: false)
        .syncMaterials(ids);
  }

  Future<void> _openExternalUrl(BuildContext context, String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return;
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka tautan materi di browser.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
    }
  }

  Future<void> _handleDownload(
    BuildContext context,
    ClassMaterialModel mat,
    AcademicProvider provider,
  ) async {
    try {
      final savedPath = await provider.downloadMaterial(mat);
      if (!context.mounted) return;
      final fileName = savedPath.split(RegExp(r'[/\\]')).last;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Materi "$fileName" berhasil diunduh ke perangkat.'),
          backgroundColor: const Color(0xFF10B981),
          action: (mat.fileUrl != null && mat.fileUrl!.startsWith('http'))
              ? SnackBarAction(
                  label: 'Buka',
                  textColor: Colors.white,
                  onPressed: () => _openExternalUrl(context, mat.fileUrl!),
                )
              : null,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengunduh materi: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  void _openMaterialReader(
    BuildContext context,
    ClassMaterialModel mat,
    AcademicProvider provider,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.72,
        minChildSize: 0.45,
        maxChildSize: 0.92,
        expand: false,
        builder: (ctx, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
          children: [
            Center(
              child: Container(
                width: 44,
                height: 5,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            Text(
              '${mat.className} • ${mat.weekLabel}',
              style: const TextStyle(
                color: Colors.indigo,
                fontWeight: FontWeight.w700,
                fontSize: 12.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              mat.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                Chip(
                  label: Text('${mat.fileType} (${mat.durationOrPages})'),
                  visualDensity: VisualDensity.compact,
                ),
                if (mat.isDownloaded)
                  const Chip(
                    avatar: Icon(Icons.download_done_rounded,
                        size: 16, color: Color(0xFF059669)),
                    label: Text('Tersimpan'),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const Divider(height: 22),
            const Text(
              'Ringkasan Materi',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            const SizedBox(height: 6),
            Text(
              mat.summary,
              style: const TextStyle(fontSize: 13.5, height: 1.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'Isi / Catatan Modul Dosen',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text(
                mat.contentBody ?? mat.summary,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.55,
                  color: Color(0xFF1E293B),
                ),
              ),
            ),
            if (mat.localFilePath != null) ...[
              const SizedBox(height: 12),
              Text(
                'Lokasi unduhan: ${mat.localFilePath}',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF059669),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 18),
            if (mat.fileUrl != null && mat.fileUrl!.startsWith('http')) ...[
              OutlinedButton.icon(
                onPressed: () => _openExternalUrl(ctx, mat.fileUrl!),
                icon: const Icon(Icons.open_in_new_rounded),
                label: const Text('Buka Lampiran Asli Dosen'),
              ),
              const SizedBox(height: 10),
            ],
            OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _handleDownload(context, mat, provider);
              },
              icon: const Icon(Icons.download_rounded),
              label: Text(
                mat.isDownloaded
                    ? 'Download Ulang Materi'
                    : 'Download Materi ke Perangkat',
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () {
                provider.toggleMaterialCompletion(mat.id);
                Navigator.pop(ctx);
              },
              icon: Icon(
                mat.isCompleted
                    ? Icons.replay_rounded
                    : Icons.check_circle_outline_rounded,
              ),
              label: Text(
                mat.isCompleted
                    ? 'Tandai Belum Selesai'
                    : 'Tandai Sudah Dipelajari',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final academicProv = Provider.of<AcademicProvider>(context);
    final materials = academicProv.materials;
    final progress = academicProv.materialCompletionRate;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Materi & Modul Kuliah',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Sinkronkan Materi',
            onPressed: academicProv.isSyncingMaterials ? null : _refreshMaterials,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshMaterials,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Progres Belajar Materi',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          '${(progress * 100).round()}%',
                          style: const TextStyle(
                            color: Colors.indigo,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 8,
                        color: Colors.indigo,
                        backgroundColor: Colors.indigo.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            if (materials.isEmpty)
              const Center(child: Text('Belum ada materi tersedia.'))
            else
              ...materials.map((mat) {
                final downloading = academicProv.isDownloadingMaterial(mat.id);
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: (mat.isCompleted
                                        ? const Color(0xFF10B981)
                                        : Colors.indigo)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                mat.isCompleted
                                    ? Icons.check_circle_rounded
                                    : Icons.menu_book_rounded,
                                color: mat.isCompleted
                                    ? const Color(0xFF10B981)
                                    : Colors.indigo,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    mat.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${mat.className} • ${mat.weekLabel}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.indigo,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${mat.fileType} (${mat.durationOrPages})',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (mat.isDownloaded) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFECFDF5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'Tersimpan di perangkat',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF059669),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                ),
                                onPressed: () => _openMaterialReader(
                                  context,
                                  mat,
                                  academicProv,
                                ),
                                icon: const Icon(Icons.visibility_outlined,
                                    size: 18),
                                label: const Text('Lihat Materi'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 10),
                                ),
                                onPressed: downloading
                                    ? null
                                    : () => _handleDownload(
                                          context,
                                          mat,
                                          academicProv,
                                        ),
                                icon: downloading
                                    ? const SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        mat.isDownloaded
                                            ? Icons.download_done_rounded
                                            : Icons.download_rounded,
                                        size: 18,
                                      ),
                                label: Text(
                                  downloading
                                      ? 'Mengunduh...'
                                      : (mat.isDownloaded
                                          ? 'Unduh Ulang'
                                          : 'Download'),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
