import 'package:nylo_framework/nylo_framework.dart';

/// FoodRecipeSearchResult Model.

class FoodRecipeSearchResult extends Model {
  int? id;
  String? name;
  String? category; // kategori: ibu hamil / balita
  String? age;
  String? imgUrl;

  FoodRecipeSearchResult();

  FoodRecipeSearchResult.fromJson(dynamic data) {
    id = data['id'];
    name = data['attributes']['name'];
    category = data['attributes']['category']; // pastikan field category ada di Strapi
    age = data['attributes']['age'];
    // final imgData = data['attributes']?['img']?['data']?['attributes']?['url'];
    // if (imgData != null) {
    //   imgUrl = "http://10.0.2.2:1338$imgData";
    // }
    imgUrl = "http://10.0.2.2:1338" + (data['attributes']['img']['data']['attributes']['url'] ?? '');
  }

  toJson() => {
        "id": id,
        "name": name,
        "category": category,
        "age": age,
        "imgUrl": imgUrl,
      };
}
