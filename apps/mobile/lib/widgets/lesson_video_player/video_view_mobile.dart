import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import 'video_url_helper.dart';

// Triển khai trên Android / iOS bằng webview_flutter (nhúng YouTube iframe hoặc thẻ <video> MP4).
// Khi chạy flutter test (không có platform implementation), hiển thị khung preview an toàn.
Widget buildPlatformVideoView({
  required ParsedLessonVideo video,
  required VoidCallback onLoaded,
  required void Function(String message) onError,
}) {
  if (WebViewPlatform.instance == null) {
    return _TestSafePreview(video: video);
  }
  return _MobileWebViewVideo(
    video: video,
    onLoaded: onLoaded,
    onError: onError,
  );
}

class _TestSafePreview extends StatelessWidget {
  final ParsedLessonVideo video;

  const _TestSafePreview({required this.video});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.videoSurface,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.play_circle_outline, size: 42, color: Colors.white),
          const SizedBox(height: 8),
          Text(
            video.type == LessonVideoType.youtube
                ? AppSettings.tr('Video YouTube bài giảng', 'YouTube lesson video')
                : AppSettings.tr('Video MP4 bài giảng', 'MP4 lesson video'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
          ),
          if (video.url != null) ...[
            const SizedBox(height: 4),
            Text(
              video.url!,
              style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 11.5),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

class _MobileWebViewVideo extends StatefulWidget {
  final ParsedLessonVideo video;
  final VoidCallback onLoaded;
  final void Function(String message) onError;

  const _MobileWebViewVideo({
    required this.video,
    required this.onLoaded,
    required this.onError,
  });

  @override
  State<_MobileWebViewVideo> createState() => _MobileWebViewVideoState();
}

class _MobileWebViewVideoState extends State<_MobileWebViewVideo> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.videoSurface)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) => widget.onLoaded(),
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? true) {
              widget.onError(
                AppSettings.tr(
                  'Không thể tải video bài giảng.',
                  'Failed to load lesson video.',
                ),
              );
            }
          },
        ),
      );

    if (widget.video.type == LessonVideoType.youtube &&
        widget.video.youtubeEmbedUrl != null) {
      _controller.loadRequest(Uri.parse(widget.video.youtubeEmbedUrl!));
    } else if (widget.video.type == LessonVideoType.mp4 &&
        widget.video.url != null) {
      final safeUrl = widget.video.url!.replaceAll('"', '&quot;');
      final html = '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    html, body { margin: 0; padding: 0; background: #0F172A; height: 100%; overflow: hidden; }
    video { width: 100%; height: 100%; object-fit: contain; background: #0F172A; }
  </style>
</head>
<body>
  <video controls playsinline src="$safeUrl"></video>
</body>
</html>
''';
      _controller.loadHtmlString(html);
    }
  }

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: _controller);
  }
}
