import 'package:flutter_svg/flutter_svg.dart';

class AppAssets {
  /// The app's logo (wallet, M and coin), drawn by tool/render_brand.py.
  static const appLogo = 'assets/brand/app_logo.png';
  static const check = 'assets/icons/check.svg';
  static const plus = 'assets/icons/plus.svg';
  static const delete = 'assets/icons/delete.svg';
  static const more = 'assets/icons/more.svg';
  static const navigationBack = 'assets/icons/navigation-back.svg';
  static const navigationClose = 'assets/icons/navigation-close.svg';

  // onboarding Images

  static const onboarding_1 = 'assets/image/Manage money-bro.png';
  static const onboarding_2 = 'assets/image/Money stress-pana.png';
  static const onboarding_3 = 'assets/image/Personal finance-amico.png';

  // logo
  static const googleLogo = 'assets/image/google.png';

  // Categories

  static const airplane = 'assets/icons/airplane.svg';
  static const ambulance = 'assets/icons/ambulance.svg';
  static const beautyNails = 'assets/icons/beauty-nails.svg';
  static const beautySalon = 'assets/icons/beauty-salon.svg';
  static const beer = 'assets/icons/beer.svg';
  static const bike = 'assets/icons/bike.svg';
  static const book = 'assets/icons/book.svg';
  static const businessFinance = 'assets/icons/f-svgrepo-com.svg';
  static const businessFinance2 = 'assets/icons/finance-svgrepo-com.svg';
  static const businessFinance3 =
      'assets/icons/finance-symbol-of-four-currencies-on-a-hand-svgrepo-com.svg';
  static const carrot = 'assets/icons/carrot.svg';
  static const chef = 'assets/icons/chef.svg';
  static const coffee = 'assets/icons/coffee.svg';
  static const cosmetic = 'assets/icons/cosmetic.svg';
  static const display = 'assets/icons/display.svg';
  static const dumbell = 'assets/icons/dumbell.svg';
  static const education = 'assets/icons/education-learning.svg';
  static const entertainment = 'assets/icons/entertainment.svg';
  static const entertainment2 = 'assets/icons/entertainment2.svg';
  static const flask = 'assets/icons/flask.svg';
  static const foodDish = 'assets/icons/food-dish.svg';
  static const food = 'assets/icons/food.svg';
  static const groceries = 'assets/icons/groceries.svg';
  static const headphone = 'assets/icons/headphone.svg';
  static const healthcare = 'assets/icons/healthcare.svg';
  static const kitchen = 'assets/icons/kitchen.svg';
  static const medicalBox = 'assets/icons/medical-box.svg';
  static const moneyCash = 'assets/icons/money-cash.svg';
  static const phone = 'assets/icons/phone.svg';
  static const piggyBank = 'assets/icons/piggybank.svg';
  static const rentHouse = 'assets/icons/rent-house.svg';
  static const shakingHands =
      'assets/icons/hands-to-shake-hands-svgrepo-com.svg';
  static const shoppingCart = 'assets/icons/shopping-cart.svg';
  static const softDrink = 'assets/icons/soft-drink.svg';
  static const swimmer = 'assets/icons/swimmer.svg';
  static const taxi = 'assets/icons/taxi-4.svg';
  static const television = 'assets/icons/television.svg';
  static const waterBill = 'assets/icons/water-bill.svg';
  static const wholeCake = 'assets/icons/whole-cake.svg';

  static const currencyBitcoin = 'assets/icons/currency-bitcoin.svg';
  static const currencyDollar = 'assets/icons/currency-dollar.svg';
  static const currencyEuro = 'assets/icons/currency-euro.svg';
  static const currencyExhange = 'assets/icons/currency-exchange.svg';
  static const currencyPound = 'assets/icons/currency-pound.svg';
  static const currencyRuble = 'assets/icons/currency-ruble.svg';
  static const currencyRupee = 'assets/icons/currency-rupee.svg';
  static const currencyYen = 'assets/icons/currency-yen.svg';
  static const moneyCash2 = 'assets/icons/money-cash.svg';
  static const moneyDollars = 'assets/icons/money-dollars.svg';
  static const wallet = 'assets/icons/wallet.svg';
  static const walletMoney = 'assets/icons/wallet-money.svg';
  static const bank = 'assets/icons/bank.svg';
  static const moneyBag = 'assets/icons/money-bag.svg';
  static const moneyWallet = 'assets/icons/money-wallet.svg';
  static const money4 = 'assets/icons/money4.svg';

  static const allCategoriesICons = [
    airplane,
    ambulance,
    beautySalon,
    beer,
    bike,
    book,
    businessFinance2,
    businessFinance3,
    carrot,
    chef,
    coffee,
    cosmetic,
    display,
    dumbell,
    education,
    entertainment,
    entertainment2,
    flask,
    food,
    foodDish,
    groceries,
    headphone,
    healthcare,
    kitchen,
    medicalBox,
    phone,
    rentHouse,
    softDrink,
    shakingHands,
    swimmer,
    taxi,
    television,
    waterBill,
    wholeCake,
    currencyBitcoin,
    currencyDollar,
    currencyEuro,
    currencyExhange,
    currencyPound,
    currencyRuble,
    currencyRupee,
    currencyYen,
    wallet,
    walletMoney,
    bank,
  ];

  static const allAccountIcons = [
    currencyBitcoin,
    currencyDollar,
    currencyEuro,
    currencyExhange,
    currencyPound,
    currencyRuble,
    currencyRupee,
    currencyYen,
    wallet,
    walletMoney,
    bank,
    businessFinance2,
    moneyBag,
    moneyWallet,
    money4,
  ];

  static Future<void> preloadSVGs() async {
    final assets = [
      check,
      plus,
      delete,
      navigationClose,
      navigationBack,
      ...allCategoriesICons,
      ...allAccountIcons,
    ];

    for (final asset in assets) {
      final loader = SvgAssetLoader(asset);

      await svg.cache.putIfAbsent(
        loader.cacheKey(null),
        () => loader.loadBytes(null),
      );
    }
  }
}
