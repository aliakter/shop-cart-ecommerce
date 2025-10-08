import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shop_cart/blocs/Category/category_bloc.dart';
import 'package:shop_cart/blocs/Category/category_state.dart';
import 'package:shop_cart/screens/category_products/category_product_screen.dart';
import '../../blocs/Category/category_event.dart';
import '../dashboard/dashboard_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ScrollController _scrollController = ScrollController();
  final int _limit = 10;

  @override
  void initState() {
    super.initState();
    context.read<CategoryBloc>().add(FetchCategoryData(page: 1, limit: _limit));
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        final state = context.read<CategoryBloc>().state;
        if (state is CategoryLoaded && state.hasMore) {
          final nextPage = state.page + 1;
          context.read<CategoryBloc>().add(FetchCategoryData(page: nextPage, limit: _limit));
        }
      }
    });
  }

  Future<void> _onRefresh() async {
    context.read<CategoryBloc>().add(FetchCategoryData(page: 1, limit: _limit, refresh: true));
    // wait until loaded or error (simple approach)
    await context.read<CategoryBloc>().stream.firstWhere((s) => s is! CategoryLoading);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => DashboardScreen()),
            );
          },
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text('Categories', style: TextStyle(color: Colors.black)),
      ),
      body: BlocBuilder<CategoryBloc, CategoryState>(
        builder: (context, state) {
          if (state is CategoryLoading && state is! CategoryLoaded) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is CategoryError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.message),
                  const SizedBox(height: 12),
                ],
              ),
            );
          } else if (state is CategoryLoaded) {
            final items = state.categories;
            if (items.isEmpty) {
              return RefreshIndicator(
                onRefresh: _onRefresh,
                child: ListView(
                  children: const [SizedBox(height: 200), Center(child: Text('No categories'))],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                child: GridView.builder(
                  itemCount: items.length + (state.hasMore ? 1 : 0),
                  controller: _scrollController,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: (MediaQuery.of(context).size.width / 2) / (MediaQuery.of(context).size.height * 0.25),
                  ),
                  itemBuilder: (context, index) {
                    if (index >= items.length) {
                      return const Center(
                        child: SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }
                    final category = items[index];
                    double screenWidth = MediaQuery.of(context).size.width;
                    double cardWidth = (screenWidth / 2) - 24; // padding বাদ দিয়ে
                    double cardHeight = cardWidth * 1.2; // height ratio
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => CategoryProductsScreen(
                              categoryName: category.name,
                              categoryId: category.id,
                            ),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          width: cardWidth,
                          height: cardHeight,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
                            ],
                          ),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: category.image.isNotEmpty
                                    ? Image.network(
                                  category.image,
                                  width: cardWidth,
                                  height: cardHeight * 0.68,
                                  fit: BoxFit.cover,
                                )
                                    : Container(
                                  width: cardWidth,
                                  height: cardHeight * 0.65,
                                  color: Colors.grey[100],
                                  alignment: Alignment.center,
                                  child: Icon(Icons.category, size: 48, color: Colors.grey[400]),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Flexible(
                                child: Text(
                                  category.name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          } else {
            return const Center(child: Text(''));
          }
        },
      ),
    );
  }
}
