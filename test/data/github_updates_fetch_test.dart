import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sshift/core/app_links.dart';
import 'package:sshift/data/repositories/github_updates_repository.dart';
import 'package:sshift/domain/models/update_channel.dart';
import 'package:sshift/domain/models/updates_rate_limited_exception.dart';

const _stableManifestUrl = '$updateManifestsBaseUrl/stable.json';
const _devManifestUrl = '$updateManifestsBaseUrl/dev.json';

String _manifest(String version) {
  return jsonEncode({
    'version': version,
    'notes': '',
    'apkUrl': 'https://example.com/$version.apk',
    'apkSize': 1,
    'releaseUrl': '',
  });
}

String _release(String tag) {
  return jsonEncode({
    'tag_name': tag,
    'assets': [
      {'name': 'sshift.apk', 'browser_download_url': 'https://example.com/$tag.apk', 'size': 1},
    ],
  });
}

GithubUpdatesRepository _repository(Map<String, http.Response> responses, List<String> requested) {
  final client = MockClient((request) async {
    final url = request.url.toString();

    requested.add(url);

    return responses[url] ?? http.Response('', HttpStatus.notFound);
  });

  return GithubUpdatesRepository(client: client, downloadsDirectory: () async => Directory.systemTemp);
}

void main() {
  test('stable channel reads the stable manifest without calling the GitHub API', () async {
    final requested = <String>[];
    final repository = _repository({_stableManifestUrl: http.Response(_manifest('1.0.7'), HttpStatus.ok)}, requested);

    final update = await repository.fetchLatest(UpdateChannel.stable);

    expect(update?.version, '1.0.7');
    expect(requested, [_stableManifestUrl]);
  });

  test('dev channel picks the newest of the stable and dev manifests', () async {
    final requested = <String>[];
    final repository = _repository({
      _stableManifestUrl: http.Response(_manifest('1.0.8'), HttpStatus.ok),
      _devManifestUrl: http.Response(_manifest('1.0.8-dev.3'), HttpStatus.ok),
    }, requested);

    expect((await repository.fetchLatest(UpdateChannel.dev))?.version, '1.0.8');
  });

  test('falls back to the GitHub API when a manifest is unavailable', () async {
    final requested = <String>[];
    final repository = _repository({
      _stableManifestUrl: http.Response('', HttpStatus.internalServerError),
      githubLatestReleaseApiUrl: http.Response(_release('v1.0.7'), HttpStatus.ok),
    }, requested);

    final update = await repository.fetchLatest(UpdateChannel.stable);

    expect(update?.version, '1.0.7');
    expect(requested, [_stableManifestUrl, githubLatestReleaseApiUrl]);
  });

  test('reports a rate limit with the reset time when the GitHub API refuses', () async {
    const reset = 1800000000;
    final repository = _repository({
      _stableManifestUrl: http.Response('not json', HttpStatus.ok),
      githubLatestReleaseApiUrl: http.Response(
        '{"message":"API rate limit exceeded"}',
        HttpStatus.forbidden,
        headers: {'x-ratelimit-remaining': '0', 'x-ratelimit-reset': '$reset'},
      ),
    }, []);

    await expectLater(
      repository.fetchLatest(UpdateChannel.stable),
      throwsA(
        isA<UpdatesRateLimitedException>()
            .having((e) => e.retryAt, 'retryAt', DateTime.fromMillisecondsSinceEpoch(reset * 1000))
            .having((e) => e.details, 'details', contains('API rate limit exceeded')),
      ),
    );
  });
}
