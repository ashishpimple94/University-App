import '../../core/api_client.dart';

class BackendDocument {
  const BackendDocument({
    required this.id,
    required this.title,
    required this.docType,
    required this.isPremium,
    this.subjectId,
  });

  final String id;
  final String title;
  final String docType;
  final bool isPremium;
  final String? subjectId;

  factory BackendDocument.fromJson(Map<String, dynamic> j) => BackendDocument(
        id: j['id'] as String,
        title: j['title'] as String,
        docType: j['docType'] as String? ?? 'other',
        isPremium: j['isPremium'] as bool? ?? false,
        subjectId: j['subjectId'] as String?,
      );

  /// Download URL served by backend
  String get fileUrl => '${ApiClient.baseUrl}/student/documents/$id/file';
}

class DocumentApiRepository {
  /// GET /student/documents?docType=notes
  Future<List<BackendDocument>> listDocuments({String? docType}) async {
    final query = docType != null ? '?docType=$docType' : '';
    final data = await ApiClient.get('/student/documents$query');
    final list = data['documents'] as List<dynamic>;
    return list
        .map((d) => BackendDocument.fromJson(d as Map<String, dynamic>))
        .toList();
  }
}
