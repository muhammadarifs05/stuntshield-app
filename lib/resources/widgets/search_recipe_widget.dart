import 'package:flutter/material.dart';
import 'package:stunt_shield_app/app/models/response/food_recipe_search_result.dart';
import 'package:stunt_shield_app/app/networking/api_service.dart';
import 'package:stunt_shield_app/bootstrap/helpers.dart';
import 'package:stunt_shield_app/resources/pages/food_recipe_detail_page.dart';
import 'package:stunt_shield_app/resources/widgets/custom_back_button_widget.dart';
import 'package:stunt_shield_app/resources/themes/text_theme/default_text_theme.dart';
import 'package:stunt_shield_app/resources/widgets/loader_widget.dart';
import 'package:nylo_framework/nylo_framework.dart';

class SearchRecipe extends StatefulWidget {
  SearchRecipe({Key? key}) : super(key: key);

  @override
  _SearchRecipeState createState() => _SearchRecipeState();
}

class _SearchRecipeState extends NyState<SearchRecipe> {
  bool _isDarkMode = Backpack.instance.read('isDarkmode') ?? false;
  List<FoodRecipeSearchResult> recipes = [];
  bool isResultEmpty = false;

  String? selectedCategory;
  String? selectedAge;

  final List<String> categories = ['Ibu Hamil', 'Balita'];
  List<String> get agesByCategory {
    if (selectedCategory == 'Ibu Hamil') {
      return ['6-8 bulan'];
    } else if (selectedCategory == 'Balita') {
      return ['9-11 bulan', '12-23 bulan', '24-59 bulan'];
    }
    return [];
  }

  @override
  init() async {
    super.init();
  }

 @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isDarkMode
          ? ThemeColor.get(context).dark100
          : ThemeColor.get(context).grey50,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20.0, 20.0, 20.0, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
               Row(
                  children: [
                    CustomBackButton(), 
                    const SizedBox(width: 8),
                    Text(
                      'Cari Resep Makanan Disini',
                      style: defaultTextTheme.titleMedium!.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: ThemeColor.get(context).black,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.0),

                 // 🔽 Dropdown kategori
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: "Pilih Kategori",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  value: selectedCategory,
                  items: categories
                      .map((cat) =>
                          DropdownMenuItem(value: cat, child: Text(cat)))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedCategory = value;
                      selectedAge = null; // reset umur biar sesuai kategori
                    });
                  },
                ),
                SizedBox(height: 12),

                // 🔽 Dropdown umur
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: "Pilih Umur",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  value: selectedAge,
                  items: agesByCategory
                      .map((age) =>
                          DropdownMenuItem(value: age, child: Text(age)))
                      .toList(),
                  onChanged: (value) {
                    setState(() => selectedAge = value);
                    if (selectedCategory != null && selectedAge != null) {
                      _fetchSearchRecipe();
                    }
                  },
                ),
                SizedBox(height: 16),

                // TextField(
                //   decoration: InputDecoration(
                //     filled: true,
                //     fillColor: _isDarkMode
                //         ? ThemeColor.get(context).dark200
                //         : ThemeColor.get(context).grey200,
                //     border: OutlineInputBorder(
                //       borderRadius: BorderRadius.circular(8.0),
                //       borderSide: BorderSide.none,
                //     ),
                //     hintText: 'ex: Bubur',
                //     hintStyle: defaultTextTheme.bodySmall!.copyWith(
                //       color: _isDarkMode
                //           ? ThemeColor.get(context).white
                //           : ThemeColor.get(context).grey600,
                //     ),
                //     prefixIcon: Icon(Icons.search),
                //     prefixIconColor: _isDarkMode
                //         ? ThemeColor.get(context).white
                //         : ThemeColor.get(context).grey600,
                //   ),
                //   onChanged: (query) {
                //     if (query.length >= 3) {
                //       _fetchSearchRecipe(query);
                //     }
                //   },
                // ),
                // SizedBox(height: 16.0),

                isLoading(name: 'loadSearchRecipes')
                    ? Expanded(child: Loader())
                    : Expanded(
                        child: recipes.isEmpty && !isResultEmpty
                            ? Center(
                                child: Text(
                                  'Silakan cari resep terlebih dahulu.',
                                  style: defaultTextTheme.bodyMedium,
                                ),
                              )
                            : ListView.builder(
                                itemCount: isResultEmpty ? 1 : recipes.length,
                                shrinkWrap: true,
                                itemBuilder: (context, index) {
                                  if (isResultEmpty) {
                                    return Text(
                                      'Data resep tidak ditemukan :(',
                                      style: defaultTextTheme.bodyMedium,
                                    );
                                  } else {
                                    final recipe = recipes[index];
                                    return GestureDetector(
                                      onTap: () {
                                        routeTo(FoodRecipeDetailPage.path,
                                            data: recipe.id);
                                      },
                                      child: Card(
                                        surfaceTintColor: _isDarkMode
                                            ? ThemeColor.get(context).dark200
                                            : ThemeColor.get(context).white,
                                        color: _isDarkMode
                                            ? ThemeColor.get(context).dark200
                                            : ThemeColor.get(context).white,
                                        child: ListTile(
                                          contentPadding: EdgeInsets.all(8.0),
                                          leading: AspectRatio(
                                            aspectRatio: 1 / 1,
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                              child: Image.network(
                                                recipe.imgUrl ?? '-',
                                                fit: BoxFit.cover,
                                                height: 100,
                                              ),
                                            ),
                                          ),
                                          title: Text(
                                            recipe.name ?? '-',
                                            style: defaultTextTheme.bodySmall,
                                          ),
                                          trailing: Badge(
                                            label: Text(recipe.age ?? '-'),
                                            textStyle: defaultTextTheme
                                                .labelSmall!
                                                .copyWith(fontSize: 10),
                                            textColor: recipe.age == 'Bumil'
                                                ? ThemeColor.get(context)
                                                    .blue700
                                                : ThemeColor.get(context)
                                                    .yellow700,
                                            backgroundColor: recipe.age ==
                                                    'Bumil'
                                                ? ThemeColor.get(context).blue50
                                                : ThemeColor.get(context)
                                                    .yellow50,
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }

//  void _fetchSearchRecipe(String query) async {
//     setLoading(true, name: 'loadSearchRecipes');

//     List<FoodRecipeSearchResult> recipeListResult =
//         await api<ApiService>((request) => request.searchRecipes(query));

//     setState(() {
//       recipes.clear();
//       if (recipeListResult.isEmpty) {
//         isResultEmpty = true;
//       } else {
//         recipes.addAll(recipeListResult);
//         isResultEmpty = false;
//       }
//     });

//     setLoading(false, name: 'loadSearchRecipes');
//   }

void _fetchSearchRecipe() async {
    if (selectedCategory == null || selectedAge == null) return;

    setLoading(true, name: 'loadSearchRecipes');

    List<FoodRecipeSearchResult> recipeListResult =
        await api<ApiService>((request) => request.searchRecipes(
              category: selectedCategory!,
              age: selectedAge!,
            ));

    setState(() {
      recipes.clear();
      if (recipeListResult.isEmpty) {
        isResultEmpty = true;
      } else {
        recipes.addAll(recipeListResult);
        isResultEmpty = false;
      }
    });

    setLoading(false, name: 'loadSearchRecipes');
  }
}
