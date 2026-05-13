import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../models/article.dart';
import '../services/api_service.dart';

class ArticleController extends GetxController {
  final String type;
  ArticleController({required this.type});

  // ── Observables ────────────────────────────────────────────────────────────
  final articles = <Article>[].obs;
  final detail = Rx<Article?>(null);
  final isLoading = false.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchList();
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  String get screenTitle {
    switch (type) {
      case 'news':
        return 'Berita Terkini';
      case 'blog':
        return 'Blog Terbaru';
      case 'report':
        return 'Laporan Terbaru';
      default:
        return 'Data';
    }
  }

  String formatDate(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      return DateFormat('MMMM dd, yyyy', 'en_US').format(dt);
    } catch (_) {
      return dateStr;
    }
  }

  // ── Fetch list ─────────────────────────────────────────────────────────────
  Future<void> fetchList() async {
    isLoading.value = true;
    hasError.value = false;
    try {
      final result = await ApiService.fetchList(type);
      articles.assignAll(result);
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // ── Fetch detail ───────────────────────────────────────────────────────────
  Future<void> fetchDetail(int id) async {
    isLoading.value = true;
    hasError.value = false;
    detail.value = null;
    try {
      detail.value = await ApiService.fetchDetail(type, id);
    } catch (e) {
      hasError.value = true;
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
