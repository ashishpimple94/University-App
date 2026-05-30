import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../features/document/document_api_repository.dart';
import '../../../features/subscription/subscription_controller.dart';
import 'pdf_viewer_screen.dart';

final _documentApiRepoProvider = Provider((ref) => DocumentApiRepository());

final _documentsProvider =
    FutureProvider.family<List<BackendDocument>, String?>((ref, docType) async {
  return ref.watch(_documentApiRepoProvider).listDocuments(docType: docType);
});

class PdfLibraryScreen extends ConsumerStatefulWidget {
  const PdfLibraryScreen({super.key});

  @override
  ConsumerState<PdfLibraryScreen> createState() => _PdfLibraryScreenState();
}

class _PdfLibraryScreenState extends ConsumerState<PdfLibraryScreen> {
  String? _selectedType;

  static const _types = [
    (null, 'All'),
    ('notes', 'Notes'),
    ('pyq', 'PYQ'),
    ('syllabus', 'Syllabus'),
    ('book', 'Books'),
  ];

  @override
  Widget build(BuildContext context) {
    final docsAsync = ref.watch(_documentsProvider(_selectedType));
    final subAsync = ref.watch(subscriptionControllerProvider);
    final isPro = subAsync.valueOrNull?.isPro ?? false;

    return Scaffold(
      appBar: AppBar(title: const Text('PDF Library')),
      body: SafeArea(
        child: Column(
          children: [
            // Filter chips
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: _types.map(((String?, String) t) {
                  final selected = _selectedType == t.$1;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(t.$2),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedType = t.$1),
                    ),
                  );
                }).toList(),
              ),
            ),

            Expanded(
              child: docsAsync.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator()),
                error: (e, _) => _ErrorState(
                  message: e.toString(),
                  onRetry: () =>
                      ref.invalidate(_documentsProvider(_selectedType)),
                ),
                data: (docs) {
                  if (docs.isEmpty) {
                    return const _EmptyState();
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: docs.length,
                    itemBuilder: (context, i) {
                      final doc = docs[i];
                      final locked = doc.isPremium && !isPro;
                      return _DocTile(
                        doc: doc,
                        locked: locked,
                        onTap: () => _openDoc(context, doc, locked),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openDoc(BuildContext context, BackendDocument doc, bool locked) {
    if (locked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Subscribe to unlock premium documents.')),
      );
      context.push('/home/subscription');
      return;
    }

    // Open PDF viewer
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PdfViewerScreen(
          docId: doc.id,
          title: doc.title,
        ),
      ),
    );
  }
}

class _DocTile extends StatelessWidget {
  const _DocTile({
    required this.doc,
    required this.locked,
    required this.onTap,
  });

  final BackendDocument doc;
  final bool locked;
  final VoidCallback onTap;

  static const _typeColors = {
    'notes': Color(0xFFEEF2FF),
    'pyq': Color(0xFFF5F3FF),
    'syllabus': Color(0xFFECFDF5),
    'book': Color(0xFFFFF7ED),
  };

  @override
  Widget build(BuildContext context) {
    final bgColor =
        _typeColors[doc.docType] ?? const Color(0xFFF8FAFC);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: bgColor,
          child: Icon(
            locked ? Icons.lock_outline : Icons.picture_as_pdf_outlined,
            color: locked
                ? Theme.of(context).colorScheme.error
                : Theme.of(context).colorScheme.primary,
            size: 20,
          ),
        ),
        title: Text(doc.title,
            maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Row(
          children: [
            _Badge(doc.docType),
            const SizedBox(width: 6),
            if (doc.isPremium) _Badge('Premium', color: Colors.amber.shade700),
          ],
        ),
        trailing: Icon(
          locked ? Icons.lock_outline : Icons.chevron_right,
          color: locked
              ? Theme.of(context).colorScheme.error
              : null,
        ),
        onTap: onTap,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.label, {this.color});
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: (color ?? Theme.of(context).colorScheme.primary)
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color ?? Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.folder_open_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text('No documents published yet.',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text('Upload PDFs from the Admin Panel.',
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off,
                size: 48,
                color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(height: 12),
            const Text('Could not load documents.\nMake sure backend is running.',
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
