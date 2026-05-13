import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../controllers/article_controller.dart';
import '../models/article.dart';

// ── Solid accent per type ──────────────────────────────────────────────────────
Color _accent(String type) {
  switch (type) {
    case 'news':   return const Color(0xFF4776E6);
    case 'blog':   return const Color(0xFF11998E);
    case 'report': return const Color(0xFFE8700A);
    default:       return const Color(0xFF6C63FF);
  }
}

class ListScreen extends StatelessWidget {
  const ListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String type = Get.arguments as String? ?? 'news';
    final ctrl = Get.put(ArticleController(type: type), tag: type);
    final color = _accent(type);

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            // ── Custom AppBar ────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 12, 16, 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        color: Colors.white, size: 20),
                    onPressed: () => Get.back(),
                  ),
                  Expanded(
                    child: Text(
                      ctrl.screenTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Obx(() => ctrl.isLoading.value
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: color,
                            strokeWidth: 2,
                          ),
                        )
                      : IconButton(
                          icon: Icon(Icons.refresh_rounded, color: color),
                          onPressed: ctrl.fetchList,
                        )),
                ],
              ),
            ),

            // ── Body ─────────────────────────────────────────────────────
            Expanded(
              child: Obx(() {
                if (ctrl.isLoading.value && ctrl.articles.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation(color)),
                  );
                }

                if (ctrl.hasError.value) {
                  return _ErrorState(
                    message: ctrl.errorMessage.value,
                    onRetry: ctrl.fetchList,
                    color: color,
                  );
                }

                if (ctrl.articles.isEmpty) {
                  return Center(
                    child: Text(
                      'Tidak ada data tersedia',
                      style: TextStyle(color: Colors.white.withOpacity(0.5)),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: ctrl.articles.length,
                  itemBuilder: (_, i) => _ArticleCard(
                    article: ctrl.articles[i],
                    type: type,
                    accent: color,
                    formattedDate:
                        ctrl.formatDate(ctrl.articles[i].publishedAt),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Article Card ───────────────────────────────────────────────────────────────
class _ArticleCard extends StatelessWidget {
  final Article article;
  final String type;
  final Color accent;
  final String formattedDate;

  const _ArticleCard({
    required this.article,
    required this.type,
    required this.accent,
    required this.formattedDate,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.toNamed(
        '/detail',
        arguments: {'id': article.id, 'type': type},
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF16213E),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.07)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(18)),
              child: article.imageUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: article.imageUrl,
                      height: 175,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      placeholder: (_, __) =>
                          _ImagePlaceholder(color: accent, icon: Icons.image_rounded),
                      errorWidget: (_, __, ___) =>
                          _ImagePlaceholder(color: accent, icon: Icons.broken_image_rounded),
                    )
                  : _ImagePlaceholder(
                      color: accent,
                      icon: Icons.image_not_supported_rounded,
                    ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    article.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      if (article.newsSite.isNotEmpty) ...[
                        // Solid badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            article.newsSite,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      const Spacer(),
                      Icon(Icons.schedule_rounded,
                          size: 13,
                          color: Colors.white.withOpacity(0.4)),
                      const SizedBox(width: 4),
                      Text(
                        formattedDate,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.4),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right_rounded,
                          color: accent, size: 20),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Helpers ────────────────────────────────────────────────────────────────────
class _ImagePlaceholder extends StatelessWidget {
  final Color color;
  final IconData icon;
  const _ImagePlaceholder({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 175,
      width: double.infinity,
      color: color.withOpacity(0.12),
      child: Icon(icon, size: 44, color: color.withOpacity(0.5)),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final Color color;
  const _ErrorState(
      {required this.message, required this.onRetry, required this.color});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.wifi_off_rounded,
                size: 64, color: color.withOpacity(0.7)),
            const SizedBox(height: 16),
            Text(
              'Gagal memuat data',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.4), fontSize: 12),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Coba Lagi'),
              style: ElevatedButton.styleFrom(
                backgroundColor: color,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
