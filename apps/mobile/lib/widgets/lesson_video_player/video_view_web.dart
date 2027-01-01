import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/material.dart';
import '../../constants/app_styles.dart';
import 'video_url_helper.dart';

// Triển khai trên Chrome / Web bằng HtmlElementView.fromTagName (iframe YouTube / thẻ <video> MP4)
// Sử dụng dart:js_interop chuẩn của Flutter Web (không cần thêm package ngoài).
// Lưu ý: Trên Flutter 3.x, rawElement trong onElementCreated là JSObject (package:web),
// tuyệt đối không gán closure Dart thô vào el.onload / el.onerror (sẽ lỗi JS interop
// khiến Timer tắt loading phía sau không bao giờ chạy -> che kín video dù âm thanh vẫn phát).
Widget buildPlatformVideoView({
  required ParsedLessonVideo video,
  required VoidCallback onLoaded,
  required void Function(String message) onError,
}) {
  return _WebHtmlVideoView(
    video: video,
    onLoaded: onLoaded,
    onError: onError,
  );
}

class _WebHtmlVideoView extends StatefulWidget {
  final ParsedLessonVideo video;
  final VoidCallback onLoaded;
  final void Function(String message) onError;

  const _WebHtmlVideoView({
    required this.video,
    required this.onLoaded,
    required this.onError,
  });

  @override
  State<_WebHtmlVideoView> createState() => _WebHtmlVideoViewState();
}

class _WebHtmlVideoViewState extends State<_WebHtmlVideoView> {
  bool _reported = false;
  Timer? _fallbackTimer;

  @override
  void initState() {
    super.initState();
    _scheduleFallback();
  }

  @override
  void didUpdateWidget(covariant _WebHtmlVideoView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.video.url != widget.video.url ||
        oldWidget.video.youtubeEmbedUrl != widget.video.youtubeEmbedUrl) {
      _reported = false;
      _scheduleFallback();
    }
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    super.dispose();
  }

  void _scheduleFallback() {
    _fallbackTimer?.cancel();
    if (widget.video.type == LessonVideoType.youtube) {
      // Đảm bảo lớp loading không bao giờ che kín iframe YouTube quá lâu
      // (một số trình duyệt / extension không bắn sự kiện load cho cross-origin iframe).
      _fallbackTimer = Timer(const Duration(milliseconds: 1200), _notifyLoaded);
    } else if (widget.video.type == LessonVideoType.mp4) {
      // Với MP4 trực tiếp, nếu quá thời gian chờ không tải được metadata thì báo lỗi rõ ràng.
      _fallbackTimer = Timer(
        const Duration(seconds: 12),
        () => _notifyError(
          AppSettings.tr(
            'Không thể tải video MP4. Vui lòng kiểm tra lại đường dẫn video.',
            'Could not load MP4 video. Please check the video URL.',
          ),
        ),
      );
    }
  }

  void _notifyLoaded() {
    if (_reported) return;
    _reported = true;
    _fallbackTimer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onLoaded();
    });
  }

  void _notifyError([String? message]) {
    if (_reported) return;
    _reported = true;
    _fallbackTimer?.cancel();
    final text = message ??
        AppSettings.tr(
          'Không thể tải video bài giảng hoặc video bị chặn nhúng.',
          'Failed to load lesson video or embedding is blocked.',
        );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onError(text);
    });
  }

  void _setAttr(JSObject element, String name, String value) {
    element.callMethod<JSAny?>('setAttribute'.toJS, name.toJS, value.toJS);
  }

  void _setStyle(JSObject style, String property, String value) {
    style.callMethod<JSAny?>('setProperty'.toJS, property.toJS, value.toJS);
  }

  void _listen(JSObject element, String eventName, VoidCallback callback) {
    element.callMethod<JSAny?>(
      'addEventListener'.toJS,
      eventName.toJS,
      ((JSAny? _) => callback()).toJS,
    );
  }

  String _buildYouTubeSrc(String embedUrl) {
    final uri = Uri.tryParse(embedUrl);
    if (uri == null) return embedUrl;
    final params = Map<String, String>.from(uri.queryParameters);
    params.putIfAbsent('rel', () => '0');
    params.putIfAbsent('playsinline', () => '1');
    return uri.replace(queryParameters: params).toString();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.video.type == LessonVideoType.youtube &&
        widget.video.youtubeEmbedUrl != null) {
      final embedSrc = _buildYouTubeSrc(widget.video.youtubeEmbedUrl!);
      return HtmlElementView.fromTagName(
        key: ValueKey('yt_$embedSrc'),
        tagName: 'iframe',
        onElementCreated: (Object rawElement) {
          try {
            final element = rawElement as JSObject;
            final style = element.getProperty<JSObject>('style'.toJS);

            // Thiết lập style trước để khung iframe phủ kín 100% khung 16:9
            // Để nền trong suốt để spinner phía sau hiển thị khi iframe chưa vẽ frame đầu,
            // sau khi YouTube tải xong sẽ hiển thị toàn bộ hình ảnh video không bị che.
            _setStyle(style, 'border', '0');
            _setStyle(style, 'width', '100%');
            _setStyle(style, 'height', '100%');
            _setStyle(style, 'display', 'block');
            _setStyle(style, 'background-color', 'transparent');

            // Gắn event listener bằng .toJS TRƯỚC khi gán src
            _listen(element, 'load', _notifyLoaded);
            _listen(element, 'error', _notifyError);

            // Thuộc tính chuẩn cho YouTube Embed
            _setAttr(element, 'title', 'Slearning YouTube Video Player');
            _setAttr(element, 'frameborder', '0');
            _setAttr(
              element,
              'allow',
              'accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share',
            );
            _setAttr(element, 'referrerpolicy', 'strict-origin-when-cross-origin');
            _setAttr(element, 'allowfullscreen', 'true');
            _setAttr(element, 'src', embedSrc);
          } catch (_) {
            _notifyError(
              AppSettings.tr(
                'Không thể khởi tạo khung phát video trên trình duyệt.',
                'Failed to initialize video player in browser.',
              ),
            );
          }
        },
      );
    }

    final mp4Url = widget.video.url!;
    return HtmlElementView.fromTagName(
      key: ValueKey('mp4_$mp4Url'),
      tagName: 'video',
      onElementCreated: (Object rawElement) {
        try {
          final element = rawElement as JSObject;
          final style = element.getProperty<JSObject>('style'.toJS);

          _setStyle(style, 'width', '100%');
          _setStyle(style, 'height', '100%');
          _setStyle(style, 'display', 'block');
          _setStyle(style, 'object-fit', 'contain');
          _setStyle(style, 'background-color', '#0F172A');

          // Gắn event listener bằng .toJS TRƯỚC khi gán src
          _listen(element, 'loadedmetadata', _notifyLoaded);
          _listen(element, 'canplay', _notifyLoaded);
          _listen(
            element,
            'error',
            () => _notifyError(
              AppSettings.tr(
                'Không thể phát video MP4. Đường dẫn có thể không hợp lệ hoặc bị chặn truy cập.',
                'Cannot play MP4 video. The URL may be invalid or blocked.',
              ),
            ),
          );

          _setAttr(element, 'controls', 'true');
          _setAttr(element, 'playsinline', 'true');
          _setAttr(element, 'preload', 'metadata');
          _setAttr(element, 'src', mp4Url);
        } catch (_) {
          _notifyError(
            AppSettings.tr(
              'Không thể khởi tạo trình phát MP4 trên trình duyệt.',
              'Failed to initialize MP4 player in browser.',
            ),
          );
        }
      },
    );
  }
}
