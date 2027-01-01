import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import 'video_url_helper.dart';
import 'video_view_mobile.dart'
    if (dart.library.js_interop) 'video_view_web.dart';

// ===============================================================
// WIDGET PHÁT VIDEO BÀI HỌC (YouTube & MP4 trực tiếp)
// - Hiển thị ngay trong LessonScreen theo tỷ lệ 16:9 vuông góc
// - Có trạng thái Loading và thông báo lỗi rõ ràng
// - Khi videoUrl rỗng/null -> hiện thông báo "Bài học này không có video."
// ===============================================================
class LessonVideoPlayer extends StatefulWidget {
  final String? videoUrl;

  const LessonVideoPlayer({
    super.key,
    required this.videoUrl,
  });

  @override
  State<LessonVideoPlayer> createState() => _LessonVideoPlayerState();
}

class _LessonVideoPlayerState extends State<LessonVideoPlayer> {
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void didUpdateWidget(covariant LessonVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _isLoading = true;
      _errorMessage = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.of(context).isDark;
    final parsed = VideoUrlHelper.parse(widget.videoUrl);

    // Không có video -> thông báo gọn gàng (không tạo URL giả)
    if (parsed.type == LessonVideoType.empty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(isDark),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderOf(isDark), width: 1),
        ),
        child: Row(
          children: [
            Icon(
              Icons.videocam_off_outlined,
              size: 20,
              color: AppColors.textMutedOf(isDark),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppSettings.tr(
                  'Bài học này không có video.',
                  'This lesson has no video.',
                ),
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textSecondaryOf(isDark),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // URL không phải YouTube hoặc MP4 trực tiếp -> thông báo rõ ràng
    if (parsed.type == LessonVideoType.unsupported) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warningSoftOf(isDark),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.warningOf(isDark), width: 1),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              size: 20,
              color: AppColors.warningOf(isDark),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppSettings.tr(
                      'Định dạng video chưa được hỗ trợ phát trực tiếp (chỉ hỗ trợ YouTube hoặc MP4).',
                      'Video format is not supported for inline playback (YouTube or MP4 only).',
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.warningOf(isDark),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    parsed.url ?? '',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondaryOf(isDark),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: AppColors.videoSurface,
        child: _errorMessage != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 36,
                        color: AppColors.dangerOf(isDark),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13.5,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  // Trên Web, đặt spinner ở lớp DƯỚI iframe để Flutter Web (CanvasKit)
                  // không tạo lớp overlay che kín hình ảnh video của YouTube / MP4.
                  if (kIsWeb && _isLoading)
                    const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  buildPlatformVideoView(
                    video: parsed,
                    onLoaded: () {
                      if (mounted) setState(() => _isLoading = false);
                    },
                    onError: (msg) {
                      if (mounted) {
                        setState(() {
                          _isLoading = false;
                          _errorMessage = msg;
                        });
                      }
                    },
                  ),
                  // Trên Android/iOS, phủ spinner nhẹ khi WebView đang tải trang
                  if (!kIsWeb && _isLoading)
                    const IgnorePointer(
                      child: ColoredBox(
                        color: AppColors.videoSurface,
                        child: Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
