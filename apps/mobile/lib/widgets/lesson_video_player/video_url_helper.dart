// ===============================================================
// HỖ TRỢ PHÂN TÍCH URL VIDEO BÀI HỌC (YouTube & MP4 trực tiếp)
// - Không tạo URL video giả khi backend trả về null / rỗng
// ===============================================================
enum LessonVideoType {
  empty,
  youtube,
  mp4,
  unsupported,
}

class ParsedLessonVideo {
  final LessonVideoType type;
  final String? url;
  final String? youtubeEmbedUrl;

  const ParsedLessonVideo({
    required this.type,
    this.url,
    this.youtubeEmbedUrl,
  });
}

class VideoUrlHelper {
  static ParsedLessonVideo parse(String? rawUrl) {
    final clean = (rawUrl ?? '').trim();
    if (clean.isEmpty) {
      return const ParsedLessonVideo(type: LessonVideoType.empty);
    }

    final uri = Uri.tryParse(clean);
    if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
      return ParsedLessonVideo(type: LessonVideoType.unsupported, url: clean);
    }

    final youtubeId = extractYouTubeId(uri);
    if (youtubeId != null) {
      return ParsedLessonVideo(
        type: LessonVideoType.youtube,
        url: clean,
        youtubeEmbedUrl: 'https://www.youtube.com/embed/$youtubeId?rel=0',
      );
    }

    final pathLower = uri.path.toLowerCase();
    if (pathLower.endsWith('.mp4') ||
        pathLower.endsWith('.webm') ||
        pathLower.endsWith('.m4v')) {
      return ParsedLessonVideo(type: LessonVideoType.mp4, url: clean);
    }

    return ParsedLessonVideo(type: LessonVideoType.unsupported, url: clean);
  }

  static String? extractYouTubeId(Uri uri) {
    final host = uri.host.toLowerCase();
    if (host == 'youtu.be' || host.endsWith('.youtu.be')) {
      final seg = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : '';
      return _isValidYouTubeId(seg) ? seg : null;
    }

    if (host == 'youtube.com' ||
        host.endsWith('.youtube.com') ||
        host == 'youtube-nocookie.com' ||
        host.endsWith('.youtube-nocookie.com')) {
      final vParam = uri.queryParameters['v'];
      if (vParam != null && _isValidYouTubeId(vParam)) {
        return vParam;
      }
      final segments = uri.pathSegments;
      if (segments.length >= 2 &&
          (segments[0] == 'embed' ||
              segments[0] == 'shorts' ||
              segments[0] == 'live')) {
        return _isValidYouTubeId(segments[1]) ? segments[1] : null;
      }
    }
    return null;
  }

  static bool _isValidYouTubeId(String value) {
    return RegExp(r'^[a-zA-Z0-9_-]{6,20}$').hasMatch(value);
  }
}
