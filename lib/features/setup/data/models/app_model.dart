enum InstallMethod { winget, directLink }

enum AppStatus { idle, selected, downloading, installing, completed, error }

class AppModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String group;
  final String version;
  final InstallMethod installMethod;
  final String installParameter;
  final String sha256;
  final List<String> tags;
  AppStatus status;
  double progress;
  String statusMessage;

  AppModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.group,
    required this.version,
    required this.installMethod,
    required this.installParameter,
    required this.sha256,
    required this.tags,
    this.status = AppStatus.idle,
    this.progress = 0.0,
    this.statusMessage = "",
  });

  factory AppModel.fromMap(Map<String, dynamic> map) {
    return AppModel(
      id: map['id']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      group: map['group']?.toString() ?? '',
      version: map['version']?.toString() ?? '',
      installMethod: map['install_method']?.toString() == 'direct_link'
          ? InstallMethod.directLink
          : InstallMethod.winget,
      installParameter: map['install_parameter']?.toString() ?? '',
      sha256: map['sha256']?.toString() ?? '',
      tags: map['tags'] != null ? List<String>.from(map['tags'] as List) : [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'group': group,
      'version': version,
      'install_method': installMethod == InstallMethod.directLink
          ? 'direct_link'
          : 'winget',
      'install_parameter': installParameter,
      'sha256': sha256,
      'tags': tags,
    };
  }

  AppModel copyWith({
    AppStatus? status,
    double? progress,
    String? statusMessage,
  }) {
    return AppModel(
      id: id,
      name: name,
      description: description,
      category: category,
      group: group,
      version: version,
      installMethod: installMethod,
      installParameter: installParameter,
      sha256: sha256,
      tags: tags,
      status: status ?? this.status,
      progress: progress ?? this.progress,
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }
}
