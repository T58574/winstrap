import 'dart:async';
import 'dart:convert';
import 'dart:io';

class InstallerService {
  static Stream<double> downloadFile(String url, String savePath) async* {
    final client = HttpClient();
    final request = await client.getUrl(Uri.parse(url));
    final response = await request.close();
    if (response.statusCode != 200) {
      throw HttpException('Failed to download: ${response.statusCode}');
    }
    final file = File(savePath);
    final sink = file.openWrite();
    final totalLength = response.contentLength;
    var receivedLength = 0;
    try {
      await for (final chunk in response) {
        sink.add(chunk);
        receivedLength += chunk.length;
        if (totalLength > 0) {
          yield receivedLength / totalLength;
        } else {
          yield -1.0;
        }
      }
    } finally {
      await sink.close();
      client.close();
    }
  }

  static Future<bool> verifyChecksum(
    String filePath,
    String expectedSha256,
  ) async {
    if (expectedSha256.isEmpty) {
      return true;
    }
    try {
      final result = await Process.run('certutil', [
        '-hashfile',
        filePath,
        'SHA256',
      ]);
      if (result.exitCode != 0) {
        return false;
      }
      final lines = result.stdout.toString().split('\n');
      if (lines.length < 2) {
        return false;
      }
      final hashLine = lines[1].trim().replaceAll(' ', '').toLowerCase();
      final regex = RegExp(r'^[a-f0-9]{64}$');
      if (!regex.hasMatch(hashLine)) {
        return false;
      }
      return hashLine == expectedSha256.trim().toLowerCase();
    } catch (_) {
      return false;
    }
  }

  static Stream<String> installWinget(String packageId) async* {
    try {
      final process = await Process.start('winget', [
        'install',
        '--id',
        packageId,
        '--silent',
        '--accept-package-agreements',
        '--accept-source-agreements',
      ]);
      final stdoutStream = process.stdout
          .transform(utf8.decoder)
          .transform(const LineSplitter());
      final stderrStream = process.stderr
          .transform(utf8.decoder)
          .transform(const LineSplitter());

      final controller = StreamController<String>();
      stdoutStream.listen((line) {
        controller.add(line);
      });
      stderrStream.listen((line) {
        controller.add('error: $line');
      });

      process.exitCode.then((code) {
        if (code != 0) {
          controller.add('error: process exited with code $code');
        } else {
          controller.add('completed');
        }
        controller.close();
      });

      yield* controller.stream;
    } catch (e) {
      yield 'error: ${e.toString()}';
    }
  }

  static Future<bool> installLocalFile(String filePath) async {
    try {
      final isMsi = filePath.toLowerCase().endsWith('.msi');
      ProcessResult result;
      if (isMsi) {
        result = await Process.run('powershell', [
          '-Command',
          'Start-Process msiexec.exe -ArgumentList "/i \\"$filePath\\" /qn /norestart" -Verb RunAs -Wait',
        ]);
      } else {
        result = await Process.run('powershell', [
          '-Command',
          'Start-Process \\"$filePath\\" -ArgumentList "/S /silent /verysilent" -Verb RunAs -Wait',
        ]);
      }
      return result.exitCode == 0;
    } catch (_) {
      return false;
    }
  }
}
