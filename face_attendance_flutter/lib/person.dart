import 'dart:typed_data';

class Person {
  final String? name;
  final String? personnelId;
  final Uint8List faceJpg;
  final Uint8List templates;

  const Person({
    required this.name,
    required this.personnelId,
    required this.faceJpg,
    required this.templates,
  });

  factory Person.fromMap(Map<String, dynamic> data) {
    return Person(
      name: data['name'],
      personnelId: data['personnelId'],
      faceJpg: data['faceJpg'],
      templates: data['templates'],
    );
  }

  Map<String, Object?> toMap() {
    var map = <String, Object?>{
      'name': name,
      'personnelId': personnelId,
      'faceJpg': faceJpg,
      'templates': templates,
    };
    return map;
  }

}
