import 'package:matumizi/src/constants/app_assets.dart';
import 'package:matumizi/src/theme/app_colors.dart';
import 'package:matumizi/src/localization/app_localizations.dart';
import 'package:matumizi/src/features/category/domain/category.dart';
import 'package:matumizi/src/features/transaction/domain/transaction.dart';

/// Categories a new user starts with, named in [l10n]'s language. Created
/// once; then they are the user's data and keep their names.
List<Category> defaultCategories(AppLocalizations l10n) => [
  Category.create(
    title: l10n.categoryFood,
    iconName: AppAssets.food,
    iconColor: AppColors.brightGreen[0],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryGroceries,
    iconName: AppAssets.groceries,
    iconColor: AppColors.limeGreen[0],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryCoffee,
    iconName: AppAssets.coffee,
    iconColor: AppColors.yellow[0],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categorySoftDrink,
    iconName: AppAssets.softDrink,
    iconColor: AppColors.pink[0],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryTransport,
    iconName: AppAssets.taxi,
    iconColor: AppColors.lightBlue[0],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryBike,
    iconName: AppAssets.bike,
    iconColor: AppColors.lightBlue[1],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryBeautyNails,
    iconName: AppAssets.beautyNails,
    iconColor: AppColors.magenta[1],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryBeautySalon,
    iconName: AppAssets.beautySalon,
    iconColor: AppColors.magenta[2],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryHealthcare,
    iconName: AppAssets.healthcare,
    iconColor: AppColors.red[0],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryMedical,
    iconName: AppAssets.medicalBox,
    iconColor: AppColors.red[2],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryFitness,
    iconName: AppAssets.dumbell,
    iconColor: AppColors.brightGreen[1],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryEntertainment,
    iconName: AppAssets.entertainment,
    iconColor: AppColors.purple[0],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryStreaming,
    iconName: AppAssets.television,
    iconColor: AppColors.purple[1],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryEducation,
    iconName: AppAssets.education,
    iconColor: AppColors.yellow[1],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryBooks,
    iconName: AppAssets.book,
    iconColor: AppColors.brown[1],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryKitchen,
    iconName: AppAssets.kitchen,
    iconColor: AppColors.brown[0],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryCakeSweets,
    iconName: AppAssets.wholeCake,
    iconColor: AppColors.pink[1],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryWaterBill,
    iconName: AppAssets.waterBill,
    iconColor: AppColors.lightBlue[2],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryPhoneBill,
    iconName: AppAssets.phone,
    iconColor: AppColors.yellow[3],
    categoryType: TransactionType.expense,
  ),

  Category.create(
    title: l10n.categoryHouseRent,
    iconName: AppAssets.rentHouse,
    iconColor: AppColors.brown[3],
    categoryType: TransactionType.expense,
  ),

  // ------------------ INCOME CATEGORIES ------------------
  Category.create(
    title: l10n.categoryFreelancing,
    iconName: AppAssets.businessFinance2,
    iconColor: AppColors.aqua[1],
    categoryType: TransactionType.income,
  ),

  Category.create(
    title: l10n.categoryBusiness,
    iconName: AppAssets.businessFinance2,
    iconColor: AppColors.brightGreen[0],
    categoryType: TransactionType.income,
  ),

  Category.create(
    title: l10n.categoryInvestment,
    iconName: AppAssets.businessFinance3,
    iconColor: AppColors.yellow[0],
    categoryType: TransactionType.income,
  ),
  Category.create(
    title: l10n.categorySalary,
    iconName: AppAssets.shakingHands,
    iconColor: AppColors.limeGreen[0],
    categoryType: TransactionType.income,
  ),
];
