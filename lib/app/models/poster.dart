import 'package:nylo_framework/nylo_framework.dart';

/// Poster Model.

class Poster extends Model {
  int? id;
  String? thumbnail;
  String? source;

  Poster();

  Poster.fromJson(dynamic data) {
    id = data['id'];
    thumbnail = "http://10.0.2.2:1338" + (data['attributes']['img']['data']['attributes']['url'] ?? '');
    source = data['attributes']['source'];
  }

  toJson() => {
        "id": id,
        "thumbnail": thumbnail,
        "source": source,
      };
}
