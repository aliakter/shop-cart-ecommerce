import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_cart/blocs/add_to_cart/add_to_cart_bloc.dart';
import 'package:shop_cart/blocs/address/choose_address_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_bloc.dart';
import 'package:shop_cart/blocs/auth/auth_even.dart';
import 'package:shop_cart/blocs/cart_bloc.dart';
import 'package:shop_cart/blocs/Category/category_bloc.dart';
import 'package:shop_cart/blocs/category_product/category_products_bloc.dart';
import 'package:shop_cart/blocs/chat/chat_details_bloc.dart';
import 'package:shop_cart/blocs/chat_bloc.dart';
import 'package:shop_cart/blocs/create_shipment/create_shipment_bloc.dart';
import 'package:shop_cart/blocs/home/home_bloc.dart';
import 'package:shop_cart/blocs/home/home_event.dart';
import 'package:shop_cart/blocs/local_cubit.dart';
import 'package:shop_cart/blocs/order/order_bloc.dart';
import 'package:shop_cart/blocs/popular_seller/popular_seller_bloc.dart';
import 'package:shop_cart/blocs/product/product_bloc.dart';
import 'package:shop_cart/blocs/review_rating/review_rating_bloc.dart';
import 'package:shop_cart/blocs/single_category/single_category_bloc.dart';
import 'package:shop_cart/blocs/vendor/vendor_profile_bloc.dart';
import 'package:shop_cart/repositories/cart_repository.dart';
import 'package:shop_cart/repositories/category_product_repository.dart';
import 'package:shop_cart/repositories/category_repository.dart';
import 'package:shop_cart/repositories/choose_address_repository.dart';
import 'package:shop_cart/repositories/popular_seller_repository.dart';
import 'package:shop_cart/repositories/review_rating_repository.dart';
import 'package:shop_cart/repositories/single_category_repository.dart';
import 'l10n/app_localizations.dart';
import 'package:shop_cart/repositories/auth_repository.dart';
import 'package:shop_cart/repositories/chat_repository.dart';
import 'package:shop_cart/repositories/home_repository.dart';
import 'package:shop_cart/repositories/order_repository.dart';
import 'package:shop_cart/repositories/product_repository.dart';
import 'package:shop_cart/repositories/vendor_repository.dart';
import 'package:shop_cart/screens/auth/personal_info_screen.dart';
import 'package:shop_cart/screens/auth/login_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'package:shop_cart/screens/language_screen.dart';
import 'package:shop_cart/screens/audio_language_screen.dart';
import 'package:shop_cart/blocs/favourite/favourite_products_bloc.dart';
import 'package:shop_cart/repositories/favourite_product_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Get the saved language preference
  final prefs = await SharedPreferences.getInstance();
  final savedLanguage = prefs.getString('language') ?? 'English';
  final locale = savedLanguage == 'Polish' ? const Locale('pl') : const Locale('en');
  runApp(
    RepositoryProvider(
      create: (context) => HomeRepository(),
      child: RepositoryProvider(
        create: (context) => ProductRepository(),
        child: MyApp(locale: locale),
      ),
    ),
  );
}

class MyApp extends StatefulWidget {
  final Locale locale;

  const MyApp({super.key, required this.locale});

  @override
  State<MyApp> createState() => MyAppState();

  static MyAppState? of(BuildContext context) => context.findAncestorStateOfType<MyAppState>();
}

class MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (_) => AuthRepository(baseUrl: ''),
        ),
        RepositoryProvider<HomeRepository>(
          create: (_) => HomeRepository(),
        ),
        RepositoryProvider<VendorProfileRepository>(
          create: (_) => VendorProfileRepository(api: VendorProfileApi()),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(
              authRepository: AuthRepository(baseUrl: ''),
            )..add(CheckAuthStatus()),
          ),
          BlocProvider(
            create: (context) => HomeBloc(
              repository: RepositoryProvider.of<HomeRepository>(context),
            )..add(FetchHomeData()),
          ),
          BlocProvider(create: (_) => AddToCartBloc(repository: CartRepository(api: CartApi()))),
          BlocProvider(create: (_) => CreateShipmentBloc()),
          BlocProvider(create: (_) => ProductBloc(productRepository: ProductRepository())),
          BlocProvider(create: (_) => ChatDetailsBloc()),
          BlocProvider(create: (_) => FavouriteProductsBloc(repository: FavouriteProductRepository(api: FavouriteProductApi()))),
          BlocProvider(create: (context) => VendorProfileBloc(vendorRepository: VendorProfileRepository(api: VendorProfileApi()))),
          BlocProvider(create: (context) => ProductBloc(productRepository: RepositoryProvider.of<ProductRepository>(context))),
          BlocProvider(create: (_) => CategoryBloc(repository: CategoryRepository(api: CategoryApi()))),
          BlocProvider(create: (_) => CategoryProductsBloc(repository: CategoryProductsRepository(api: CategoryProductsApi()))),
          BlocProvider(create: (_) => SingleCategoryBloc(repository: SingleCategoryRepository(api: SingleCategoryApi()))),
          BlocProvider(create: (_) => ChooseAddressBloc(repository: ChooseAddressRepository(api: ChooseAddressApi()))),
          BlocProvider(create: (_) => PopularSellerBloc(repository: PopularSellerRepository(api: PopularSellerApi()))),
          BlocProvider(create: (_) => ReviewRatingBloc(repository: ReviewRatingRepository(api: ReviewRatingApi()))),
          BlocProvider(create: (_) => CartCubit()),
          BlocProvider(create: (_) => LocalCubit()),
          BlocProvider(create: (_) => ChatBloc(ChatRepository())),
          BlocProvider(create: (context) => OrderBloc(orderRepository: OrderRepository()))
        ],
        child: BlocBuilder<LocalCubit, Locale>(
            builder: (context, locale) {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                title: 'Flutter App',
                theme: ThemeData(
                  primarySwatch: Colors.blue,
                ),
                locale: locale,
                supportedLocales: const [
                  Locale('hi'), // Hindi
                  Locale('en'), // English
                  Locale('bn'), // Bengali
                  Locale('mr'), // Marathi
                  Locale('ta'), // Tamil
                  Locale('te'), // Telugu
                  Locale('gu'), // Gujarati
                  Locale('kn'), // Kannada
                  Locale('ml'), // Malayalam
                  Locale('pa'), // Punjabi
                  Locale('or'), // Odia
                  Locale('as'), // Assamese
                  Locale('ur'), // Urdu
                ],
                localizationsDelegates: const [
                  AppLocalizations.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                initialRoute: '/splash',
                routes: {
                  '/splash': (context) => SplashScreen(),
                  '/dashboard': (context) => DashboardScreen(),
                  '/phoneNumber': (context) => LoginScreen(),
                  '/personal-info': (context) {
                    final phone = ModalRoute.of(context)!.settings.arguments as String;
                    return PersonalInfoScreen(phone: phone);
                  },
                  '/app-language': (context) => const LanguageScreen(),
                  '/audio-language': (context) => const AudioLanguageScreen(),
                },
              );
            },
        ),
      ),
    );
  }
}
