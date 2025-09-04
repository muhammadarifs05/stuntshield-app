import 'package:flutter/material.dart';
import 'package:stunt_shield_app/app/models/article.dart';
import 'package:stunt_shield_app/app/models/infographic.dart';
import 'package:stunt_shield_app/app/models/poster.dart';
import 'package:stunt_shield_app/app/models/response/favorite_id.dart';
import 'package:stunt_shield_app/app/models/response/food_recipe_detail.dart';
import 'package:stunt_shield_app/app/models/response/food_recipe_favorite.dart';
import 'package:stunt_shield_app/app/models/response/food_recipe_list.dart';
import 'package:stunt_shield_app/app/models/response/food_recipe_search_result.dart';
import 'package:stunt_shield_app/app/models/response/profile_me.dart';
import 'package:stunt_shield_app/app/models/user.dart';
import 'package:stunt_shield_app/app/models/desa.dart';
// import 'package:stunt_shield_app/app/models/posyandu.dart';
import 'package:stunt_shield_app/app/models/response/anak.dart';
import 'package:stunt_shield_app/app/networking/dio/interceptors/RetryOnServerInterceptor.dart';
import 'package:stunt_shield_app/app/networking/dio/interceptors/bearer_auth_interceptor.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import '../../app/networking/dio/base_api_service.dart';
import 'package:nylo_framework/nylo_framework.dart';

class ApiService extends BaseApiService {
  ApiService({BuildContext? buildContext}) : super(buildContext);

  @override
  BaseOptions get baseOptions => BaseOptions(
        baseUrl: getEnv('API_BASE_URL'),
        headers: {
          "Content-type": "application/json",
          "Accept": "application/json",
        },
        connectTimeout: Duration(seconds: 10),
        receiveTimeout: Duration(seconds: 10),
      );

  @override
  final interceptors = {
    if (getEnv('APP_DEBUG') == true) PrettyDioLogger: PrettyDioLogger(),
    BearerAuthInterceptor: BearerAuthInterceptor(),
    RetryOnServerErrorInterceptor: RetryOnServerErrorInterceptor(maxRetries: 3),
  };

  Future<User?> fetchUser(String identifier, String password) async {
    return await network<User>(
      request: (request) => request.post("/auth/local",
          data: {"identifier": identifier, "password": password}),
    );
  }

  Future<List<FoodRecipeList>?> getAllFoodRecipes(
      int page, int pageSize) async {
    return await network<List<FoodRecipeList>>(
      request: (request) => request.get(
        "/food-recipes?fields[0]=name&sort=name&fields[1]=age&fields[2]=nutritions&populate[img][fields][1]=url&sort=name&pagination[page]=$page&pagination[pageSize]=$pageSize",
      ),
    );
  }

  Future<FoodRecipeDetail?> getRecipeDetail(int id) async {
    return await network<FoodRecipeDetail>(
      request: (request) => request.get(
        "/food-recipes/$id?populate[img][fields][0]=url",
      ),
    );
  }

  Future<List<FoodRecipeSearchResult>?> searchRecipes({
    required String category,
    required String age,
  }) async {
    // encode biar spasi, strip, dan karakter khusus aman
    final encodedCategory = Uri.encodeComponent(category);
    final encodedAge = Uri.encodeComponent(age);

    String url = '/food-recipes?fields[0]=name&fields[1]=age&fields[2]=category'
        '&sort=name&populate[img][fields][0]=url';

    if (category.isNotEmpty) {
      url += "&filters[category][\$eq]=$encodedCategory";
    }

    if (age.isNotEmpty) {
      // pakai containsi biar nggak harus persis sama
      url += "&filters[age][\$containsi]=$encodedAge";
    }

    return await network<List<FoodRecipeSearchResult>>(
      request: (request) => request.get(url),
      handleSuccess: (response) async {
        final List data = response.data['data'];
        return data
            .map((item) => FoodRecipeSearchResult.fromJson(item))
            .toList();
      },
    );
  }

  // Future<List<FoodRecipeSearchResult>?> searchRecipes(String query) async {
  //   return await network(
  //     request: (request) => request.get(
  //       '/food-recipes?fields[0]=name&sort=name&fields[1]=age&populate[img][fields][1]=url&filters[\$or][0][name][\$containsi]=$query&filters[\$or][1][age][\$containsi]=$query',
  //     ),
  //   );
  // }

  Future<List<FoodRecipeFavorite>?> getFavoriteRecipe() async {
    return await network(
      request: (request) => request.get('/favorite-recipe'),
    );
  }

  Future<FavoriteId?> addFavoriteRecipe(int userId, int recipeId) async {
    return await network(
      request: (request) => request.post(
        '/favorites',
        data: {
          "data": {
            "user": userId,
            "recipes": recipeId,
          }
        },
      ),
    );
  }

  Future<FavoriteId?> removeFavoriteRecipe(int favoriteId) async {
    return await network(
      request: (request) => request.delete('/favorites/$favoriteId'),
    );
  }

  Future<ProfileMe?> getProfileMe() async {
    return await network(
      request: (request) => request.get('/users/me'),
    );
  }

 Future<List<Anak>?> fetchAnakByNoKK(String noKK) async {
    return await network<List<Anak>>(
      request: (request) => request.get(
        '/anaks?filters[no_kk][\$eq]=$noKK&populate=*',
      ),
      handleSuccess: (response) async {
        print("Response anak => ${response.data}");
        final List<dynamic> data = response.data['data'];
        return data.map((item) => Anak.fromJson(item)).toList();
      },
    );
  }

  Future<void> deleteAnak(int id) async {
    return await network(
      request: (request) => request.delete('/anaks/$id'),
      handleSuccess: (response) {
        return;
      },
    );
  }

  Future<String?> getCurrentUserNoKK() async {
    return await network(
      request: (request) => request.get("/users/me"),
      handleSuccess: (response) async {
        print("Response /users/me => ${response.data}"); // Sudah muncul di log
        return response.data["no_kk"]
            ?.toString(); // <- penting: pastikan ini return
      },
    );
  }

  Future<User?> changePassword(String oldPassword, String newPassword) async {
    return await network(
      request: (request) => request.post(
        '/auth/change-password',
        data: {
          'currentPassword': oldPassword,
          'password': newPassword,
          'passwordConfirmation': newPassword,
        },
      ),
    );
  }

  Future<void> requestResetPasswod(String email) async {
    return await network(
      request: (request) => request.post(
        '/auth/forgot-password',
        data: {'email': email},
      ),
      handleSuccess: (Response response) {
        dynamic data = response.data;
        return data["ok"] == true;
      },
    );
  }

  Future<void> registerUser(
    String firstNameController,
    String lastNameController,
    String noKK,
    String emailController,
    String passwordController,
  ) async {
    return await network(
      request: (request) => request.post(
        '/auth/local/register',
        data: {
          "firstName": firstNameController,
          "lastName": lastNameController,
          "no_kk": noKK,
          "username": emailController,
          "password": passwordController,
          "email": emailController,
        },
      ),
      handleSuccess: (Response response) {
        return response.statusCode == 200;
      },
    );
  }

 Future<bool> registerPosyandu(
    String namaPosyandu,
    String namaDesa,
    String alamat,
    String firstName,
    String lastName,
    String email,
    String phoneNumber,
    String password,
  ) async {
    return await network(
      request: (request) => request.post(
        '/auth/local/register',
        data: {
          "nama_posyandu": namaPosyandu,
          "nama_desa": namaDesa,
          "alamat": alamat,
          "firstName": firstName,
          "lastName": lastName,
          "username": email,
          "email": email,
          "phone": phoneNumber,
          "password": password,
        },
      ),
      handleSuccess: (Response response) {
        return response.statusCode == 200;
      },
    );
  }

  Future<void> registerPuskesmas(
    String provinsi,
    String kota,
    String namaPuskesmas,
    String namaDepan,
    String namaBelakang,
    String email,
    String telepon,
    String password,
    String confirmPassword,
  ) async {
    return await network(
      request: (request) => request.post(
        '/auth/local/register',
        data: {
          "provinsi": provinsi,
          "kota": kota,
          "nama_puskesmas": namaPuskesmas,
          "firstName": namaDepan,
          "lastName": namaBelakang,
          "username": email,
          "email": email,
          "telepon": telepon,
          "password": password,
        },
      ),
      handleSuccess: (Response response) {
        return response.statusCode == 200;
      },
    );
  }

  Future<List<Poster>?> fetchPoster(int limit) async {
    return await network<List<Poster>>(
      request: (request) => request.get(
        "/posters?populate=*&pagination[pageSize]=$limit&sort=createdAt:desc",
      ),
    );
  }

  Future<List<Article>?> fetchArticle(int limit) async {
    return await network<List<Article>>(
      request: (request) => request.get(
        "/articles?populate=*&pagination[pageSize]=$limit&sort=createdAt:desc",
      ),
    );
  }

  Future<List<Infographic>?> fetchInfoGraphic(int limit) async {
    return await network<List<Infographic>>(
      request: (request) => request.get(
        "/info-graphics?populate=*&pagination[pageSize]=$limit&sort=createdAt:desc",
      ),
    );
  }

  Future<List<Desa>?> fetchDesas() async {
    return await network<List<Desa>>(
      request: (request) => request.get('/desas?populate=posyandus'),
      handleSuccess: (response) async {
        final List data = response.data['data'];
        return data.map((item) => Desa.fromJson(item)).toList();
      },
    );
  }

  Future<List<Anak>?> fetchAnakByPosyanduId(String posyanduId) async {
    return await network<List<Anak>>(
      request: (request) =>
          request.get('/anaks?filters[posyandu][id]=${posyanduId}&populate=*'),
      handleSuccess: (response) async {
        final List data = response.data['data'];
        return data.map((item) => Anak.fromJson(item)).toList();
      },
    );
  }


  // Future<List<Posyandu>?> fetchPosyandus() async {
  //   return await network<List<Posyandu>>(
  //     request: (request) => request.get('/posyandus?populate=desa'),
  //     handleSuccess: (response) async {
  //       final List data = response.data['data'];
  //       return data.map((item) => Posyandu.fromJson(item)).toList();
  //     },
  //   );
  // }

  displayError(DioException dioException, BuildContext context) {
    if (dioException.response != null) {
      showToastNotification(
        context,
        title: dioException.response?.data['error']['name'],
        description: dioException.response?.data['error']['message'],
        style: ToastNotificationStyleType.DANGER,
      );
    } else {
      showToastNotification(
        context,
        title: 'Oops!',
        description: dioException.message.toString(),
        style: ToastNotificationStyleType.DANGER,
      );
    }
  }

  editAnak(anak) {}
}
