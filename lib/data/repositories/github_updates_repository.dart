import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/app_links.dart';
import '../../core/logger.dart';
import '../../core/utils/versions.dart';
import '../../domain/models/app_update.dart';
import '../../domain/models/download_progress.dart';
import '../../domain/models/update_channel.dart';
import '../../domain/models/updates_rate_limited_exception.dart';
import '../../domain/repositories/updates_repository.dart';
import '../mappers/app_update_json_mapper.dart';
import '../mappers/github_release_mapper.dart';

class GithubUpdatesRepository implements UpdatesRepository {
  GithubUpdatesRepository({required this._client, Future<Directory> Function()? downloadsDirectory})
    : _downloadsDirectory = downloadsDirectory ?? _defaultDownloadsDirectory;

  static const _apiHeaders = {
    'Accept': 'application/vnd.github+json',
    'X-GitHub-Api-Version': '2022-11-28',
  };
  static const _stableManifest = 'stable.json';
  static const _devManifest = 'dev.json';
  static const _manifestTimeout = Duration(seconds: 10);
  static const _progressSteps = 200;
  static const _releasesPageSize = 30;
  static const _responseExcerptLength = 300;
  static const _partialSuffix = '.part';

  final http.Client _client;
  final Future<Directory> Function() _downloadsDirectory;

  static Future<Directory> _defaultDownloadsDirectory() async {
    final temp = await getTemporaryDirectory();

    return Directory(p.join(temp.path, 'updates'));
  }

  static String _fileName(AppUpdate update) {
    return 'sshift-${update.version}.apk';
  }

  static List<String> _manifestsFor(UpdateChannel channel) {
    return switch (channel) {
      UpdateChannel.stable => const [_stableManifest],
      UpdateChannel.dev => const [_stableManifest, _devManifest],
    };
  }

  static AppUpdate? _newest(Iterable<AppUpdate> updates) {
    AppUpdate? newest;

    for (final update in updates) {
      if (newest == null || isNewerVersion(update.version, newest.version)) {
        newest = update;
      }
    }

    return newest;
  }

  static String _excerpt(String body) {
    final text = body.trim();

    return text.length <= _responseExcerptLength ? text : '${text.substring(0, _responseExcerptLength)}…';
  }

  static DateTime? _rateLimitRetryAt(Map<String, String> headers) {
    final reset = int.tryParse(headers['x-ratelimit-reset'] ?? '');

    if (reset != null) {
      return DateTime.fromMillisecondsSinceEpoch(reset * Duration.millisecondsPerSecond);
    }

    final retryAfter = int.tryParse(headers['retry-after'] ?? '');

    return retryAfter == null ? null : DateTime.now().add(Duration(seconds: retryAfter));
  }

  @override
  Future<AppUpdate?> fetchLatest(UpdateChannel channel) async {
    try {
      return await _fetchFromManifests(channel);
    } on Exception catch (error) {
      talker.warning('Update manifests unavailable, falling back to GitHub API: $error');

      return _fetchFromApi(channel);
    }
  }

  Future<AppUpdate?> _fetchFromManifests(UpdateChannel channel) async {
    final updates = await Future.wait(_manifestsFor(channel).map(_fetchManifest));

    return _newest(updates);
  }

  Future<AppUpdate> _fetchManifest(String name) async {
    final uri = Uri.parse('$updateManifestsBaseUrl/$name');
    final response = await _client.get(uri).timeout(_manifestTimeout);

    if (response.statusCode != HttpStatus.ok) {
      throw HttpException('Update manifest $name responded with ${response.statusCode}', uri: uri);
    }

    final json = jsonDecode(response.body);
    final update = json is Map<String, Object?> ? appUpdateFromJson(json) : null;

    if (update == null) {
      throw FormatException('Update manifest $name is malformed', _excerpt(response.body));
    }

    return update;
  }

  Future<AppUpdate?> _fetchFromApi(UpdateChannel channel) async {
    switch (channel) {
      case UpdateChannel.stable:
        final body = await _getApiJson(Uri.parse(githubLatestReleaseApiUrl));

        return body is Map<String, Object?> ? appUpdateFromGithubRelease(body) : null;
      case UpdateChannel.dev:
        final uri = Uri.parse(githubReleasesApiUrl).replace(queryParameters: {'per_page': '$_releasesPageSize'});
        final body = await _getApiJson(uri);

        return body is List<Object?> ? _newest(appUpdatesFromGithubReleases(body)) : null;
    }
  }

  Future<Object?> _getApiJson(Uri uri) async {
    final response = await _client.get(uri, headers: _apiHeaders);
    final status = response.statusCode;

    if (status == HttpStatus.notFound) {
      return null;
    }

    if (status == HttpStatus.forbidden || status == HttpStatus.tooManyRequests) {
      throw UpdatesRateLimitedException(
        retryAt: _rateLimitRetryAt(response.headers),
        details: 'GitHub API responded with $status: ${_excerpt(response.body)}',
      );
    }

    if (status != HttpStatus.ok) {
      throw HttpException('GitHub API responded with $status: ${_excerpt(response.body)}', uri: uri);
    }

    return jsonDecode(response.body);
  }

  @override
  Stream<DownloadProgress> downloadApk(AppUpdate update) {
    final client = http.Client();
    late final StreamController<DownloadProgress> controller;

    Future<void> download() async {
      try {
        final directory = await _downloadsDirectory();

        await directory.create(recursive: true);
        final target = File(p.join(directory.path, _fileName(update)));
        final partial = File('${target.path}$_partialSuffix');
        final response = await client.send(http.Request('GET', Uri.parse(update.apkUrl)));

        if (response.statusCode != HttpStatus.ok) {
          throw HttpException('APK download responded with ${response.statusCode}');
        }

        final total = response.contentLength ?? update.apkSize;
        final step = total > 0 ? total ~/ _progressSteps : 0;
        final sink = partial.openWrite();
        var received = 0;
        var reported = 0;

        try {
          await for (final chunk in response.stream) {
            sink.add(chunk);
            received += chunk.length;

            if (received - reported >= step) {
              reported = received;
              controller.add(DownloadProgress(received: received, total: total));
            }
          }
        } finally {
          await sink.close();
        }

        if (total > 0 && received != total) {
          throw HttpException('APK download incomplete: $received of $total bytes');
        }

        await partial.rename(target.path);
        controller.add(DownloadProgress(received: received, total: total, filePath: target.path));
      } on Exception catch (error, stack) {
        controller.addError(error, stack);
      } finally {
        client.close();
        await controller.close();
      }
    }

    controller = StreamController<DownloadProgress>(onListen: download, onCancel: client.close);

    return controller.stream;
  }

  @override
  Future<String?> findDownloadedApk(AppUpdate update) async {
    final directory = await _downloadsDirectory();
    final file = File(p.join(directory.path, _fileName(update)));

    if (!await file.exists()) {
      return null;
    }

    if (update.apkSize > 0 && await file.length() != update.apkSize) {
      await file.delete();

      return null;
    }

    return file.path;
  }

  @override
  Future<void> clearDownloads({AppUpdate? keep}) async {
    final directory = await _downloadsDirectory();

    if (!await directory.exists()) {
      return;
    }

    final kept = keep == null ? null : p.join(directory.path, _fileName(keep));

    await for (final entity in directory.list()) {
      if (entity.path != kept) {
        await entity.delete(recursive: true);
      }
    }
  }
}
