import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import '../controllers/article_controller.dart';

// ── Solid accent per type ──────────────────────────────────────────────────────
Color _accent(String type) {
  switch (type) {
    case 'news':   return const Color(0xFF4776E6);
    case 'blog':   return const Color(0xFF11998E);
    case 'report': return const Color(0xFFE8700A);
    default:       return const Color(0xFF6C63FF);
  }
}

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments as Map<String, dynamic>;
    final int id   = args['id']   as int;
    final String type = args['type'] as String;

    final ctrl  = Get.find<ArticleController>(tag: type);
    final color = _accent(type);

    // Fetch detail after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ctrl.fetchDetail(id);
    });

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Obx(() {
          // ── Loading ──────────────────────────────────────────────────────
          if (ctrl.isLoading.value) {
            return Column(
              children: [
                _BackBar(color: color),
                Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation(color),
                    ),
                  ),
                ),
              ],
            );
          }

          // ── Error ────────────────────────────────────────────────────────
          if (ctrl.hasError.value) {
            return Column(
              children: [
                _BackBar(color: color),
                Expanded(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline_rounded,
                              size: 64, color: color.withOpacity(0.7)),
                          const SizedBox(height: 16),
                          Text(
                            'Gagal memuat detail',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            ctrl.errorMessage.value,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.4),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton.icon(
                            onPressed: () => ctrl.fetchDetail(id),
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
                  ),
                ),
              ],
            );
          }

          final article = ctrl.detail.value;
          if (article == null) {
            return Column(children: [_BackBar(color: color)]);
          }

          // ── Content ──────────────────────────────────────────────────────
          return Stack(
            children: [
              CustomScrollView(
                slivers: [
                  // ── SliverAppBar with hero image ───────────────────────
                  SliverAppBar(
                    expandedHeight: 260,
                    pinned: true,
                    backgroundColor: const Color(0xFF0D0D1A),
                    leading: IconButton(
                      icon: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white, size: 18),
                      ),
                      onPressed: () => Get.back(),
                    ),
                    flexibleSpace: FlexibleSpaceBar(
                      background: article.imageUrl.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: article.imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(
                                color: color.withOpacity(0.12),
                                child: Icon(Icons.image_rounded,
                                    color: color.withOpacity(0.5), size: 60),
                              ),
                              errorWidget: (_, __, ___) => Container(
                                color: color.withOpacity(0.12),
                                child: Icon(Icons.broken_image_rounded,
                                    color: color.withOpacity(0.5), size: 60),
                              ),
                            )
                          : Container(
                              color: color.withOpacity(0.12),
                              child: Icon(Icons.image_not_supported_rounded,
                                  color: color.withOpacity(0.5), size: 60),
                            ),
                    ),
                  ),

                  // ── Text Content ───────────────────────────────────────
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Title
                          Text(
                            article.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Meta row
                          Row(
                            children: [
                              if (article.newsSite.isNotEmpty) ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.source_rounded,
                                          color: Colors.white, size: 12),
                                      const SizedBox(width: 4),
                                      Text(
                                        article.newsSite,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                              ],
                              Icon(Icons.calendar_today_rounded,
                                  size: 13,
                                  color: Colors.white.withOpacity(0.4)),
                              const SizedBox(width: 4),
                              Text(
                                ctrl.formatDate(article.publishedAt),
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.4),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          Divider(
                            color: Colors.white.withOpacity(0.1),
                            height: 1,
                          ),
                          const SizedBox(height: 20),

                          // Summary
                          Text(
                            article.summary.isNotEmpty
                                ? article.summary
                                : 'Tidak ada ringkasan tersedia. Buka artikel untuk membaca selengkapnya.',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 15,
                              height: 1.75,
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Info box — solid border, no gradient
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: color.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.open_in_browser_rounded,
                                    color: color, size: 22),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Tekan tombol di bawah untuk membaca artikel lengkap di sumber aslinya.',
                                    style: TextStyle(
                                      color: color,
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              // ── Solid open-article button ──────────────────────────────
              Positioned(
                bottom: 24,
                left: 24,
                right: 24,
                child: SizedBox(
                  height: 54,
                  child: ElevatedButton.icon(
                    onPressed: () => _openUrl(article.url),
                    icon: const Icon(Icons.open_in_browser_rounded,
                        color: Colors.white),
                    label: const Text(
                      'Buka Artikel Lengkap',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar(
        'Error',
        'Tidak dapat membuka URL',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFE53935),
        colorText: Colors.white,
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
      );
    }
  }
}

// ── Simple back bar for loading/error states ───────────────────────────────────
class _BackBar extends StatelessWidget {
  final Color color;
  const _BackBar({required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 20),
            onPressed: () => Get.back(),
          ),
          const Text(
            'Detail',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
