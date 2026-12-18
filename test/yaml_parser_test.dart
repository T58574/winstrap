import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumin_tweaker/core/config/yaml_parser.dart';

void main() {
  group('YamlParser Tests', () {
    test('should parse correctly valid apps config yaml', () {
      const yaml = '''
apps:
  - id: git
    name: Git
    description: Distributed version control
    category: development
    install_method: winget
    install_parameter: Git.Git
    sha256: ""
    tags:
      - vcs
      - dev
''';
      final apps = YamlParser.parseApps(yaml);
      expect(apps.length, equals(1));
      expect(apps[0]['id'], equals('git'));
      expect(apps[0]['name'], equals('Git'));
      expect(apps[0]['category'], equals('development'));
      expect(apps[0]['tags'], contains('vcs'));
    });

    test('should append app entry safely to yaml structure', () async {
      final tempFile = File('${Directory.systemTemp.path}/temp_apps.yaml');
      await tempFile.writeAsString('apps:\n');

      final newApp = {
        'id': 'vscode',
        'name': 'VS Code',
        'description': 'Code editor',
        'category': 'development',
        'install_method': 'winget',
        'install_parameter': 'Microsoft.VisualStudioCode',
        'sha256': 'aabbcc',
        'tags': ['editor', 'dev'],
      };

      await YamlParser.appendAppToYamlFile(tempFile.path, newApp);

      final content = await tempFile.readAsString();
      expect(content, contains('- id: vscode'));
      expect(content, contains('name: VS Code'));
      expect(content, contains('sha256: "aabbcc"'));
      expect(content, contains('- editor'));

      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    });

    test('should verify certutil string format extraction successfully', () {
      const certutilOutput = '''
SHA256 hash of c:\\temp\\git.exe:
e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
CertUtil: -hashfile command completed successfully.
''';
      final lines = certutilOutput.split('\n');
      expect(lines.length, greaterThanOrEqualTo(2));
      final hashLine = lines[1].trim().replaceAll(' ', '').toLowerCase();
      final regex = RegExp(r'^[a-f0-9]{64}$');
      expect(regex.hasMatch(hashLine), isTrue);
      expect(
        hashLine,
        equals(
          'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
        ),
      );
    });
  });
}
