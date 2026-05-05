import 'package:beautician/presentation/Service/ui/packages_screen.dart';
import 'package:flutter/material.dart';
import '../../../data/repositories/DioClient/dio_client.dart';
import '../model/main_categories_model.dart';
import 'customer_error.dart';
import 'dimensions.dart';

class ServicesGrid extends StatefulWidget {
  final String? title;
  const ServicesGrid({Key? key, this.title}) : super(key: key);

  @override
  State<ServicesGrid> createState() => _ServicesGridState();
}

class _ServicesGridState extends State<ServicesGrid>
    with AutomaticKeepAliveClientMixin {
  late Future<MainCategoriesModel?> mainCategoriesModel;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    mainCategoriesModel = DioClient().getMainCategories();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<MainCategoriesModel?>(
        future: mainCategoriesModel,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Show loading grid with dummy cards
            return GridView.builder(
              padding:
                  const EdgeInsets.only(top: Dimensions.PADDING_SIZE_DEFAULT),
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: 6, // Dummy count while loading
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3),
              itemBuilder: (BuildContext context, int index) {
                return dummyimageGridCard(
                    "assets/images/loading.png", "Loading...", 0, context);
              },
            );
          } else if (snapshot.hasError) {
            // Show error message and retry option
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 50, color: Colors.red),
                  const SizedBox(height: 10),
                  const Text(
                    'Failed to load data',
                    style: TextStyle(fontSize: 16),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        mainCategoriesModel = DioClient()
                            .getMainCategories(); // Retry loading data
                      });
                    },
                    child: const Text('Retry'),
                  )
                ],
              ),
            );
          } else if (snapshot.connectionState == ConnectionState.done &&
              snapshot.hasData &&
              snapshot.data?.status == "success") {
            // Successfully fetched data
            List<Maincat> mainCatModelData = snapshot.data?.maincat ?? [];
            return buildGrid(mainCatModelData);
          } else {
            // No data found or some other issue
            return const CustomError();
          }
        });
  }

  Widget buildGrid(List<Maincat> mainCatModelData) {
    return GridView.builder(
      padding: const EdgeInsets.only(top: Dimensions.PADDING_SIZE_DEFAULT),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: mainCatModelData.length,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
      itemBuilder: (BuildContext context, int index) {
        var mainCategory = mainCatModelData[index];
        return imageGridCard(
          mainCategory.mainCategoryImageUrl ?? "",
          mainCategory.name ?? "",
          mainCategory.id ?? 0,
          context,
        );
      },
    );
  }
}

Widget imageGridCard(
    String imageUrl, String title, int id, BuildContext context) {
  return InkWell(
    onTap: () {
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (context) => PackagesScreen(
                    mainCategoryId: id,
                    mainCategoryName: title,
                  )),
          ModalRoute.withName('/index'));
      print("mainCategoryId $id");
    },
    child: Column(
      children: [
        Card(
            surfaceTintColor: Colors.white,
            elevation: 4,
            shadowColor: const Color.fromARGB(255, 254, 19, 3),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: SizedBox(
                height: 70,
                width: 95,
                child: imageUrl.isNotEmpty
                    ? Image.network(imageUrl, fit: BoxFit.cover)
                    : Image.asset("assets/images/fallback.png"))),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w500),
          ),
        )
      ],
    ),
  );
}

Widget dummyimageGridCard(
    String imageUrl, String title, int id, BuildContext context) {
  return InkWell(
    onTap: () {
      Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
              builder: (context) => PackagesScreen(
                    mainCategoryId: id,
                    mainCategoryName: title,
                  )),
          ModalRoute.withName('/index'));
      print("mainCategoryId $id");
    },
    child: Column(
      children: [
        Card(
            surfaceTintColor: Colors.white,
            elevation: 4,
            shadowColor: const Color.fromARGB(255, 254, 19, 3),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: SizedBox(
                height: 70,
                width: 95,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 239, 233, 233),
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFFEBEBF4),
                        Color(0xFFF4F4F4),
                        Color(0xFFEBEBF4),
                      ],
                      stops: [0.1, 0.3, 0.4],
                      begin: Alignment(-1.0, -0.3),
                      end: Alignment(1.0, 0.3),
                      tileMode: TileMode.clamp,
                    ),
                  ),
                ))),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
          ),
        )
      ],
    ),
  );
}
