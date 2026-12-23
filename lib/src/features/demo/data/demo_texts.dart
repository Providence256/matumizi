/// The demo data's own words (account names, notes, people), in the
/// app's language. Not UI texts: they stand for what a user would type, so
/// they live here and not in the .arb files.
class DemoTexts {
  const DemoTexts._(this._fr);

  /// French or English: the two languages of the app.
  factory DemoTexts.of(String languageCode) =>
      DemoTexts._(languageCode == 'fr');

  final bool _fr;

  String _t(String fr, String en) => _fr ? fr : en;

  String get cash => _t('Espèces', 'Cash');
  String get mobileMoney => 'Mobile money';
  String get bank => _t('Banque', 'Bank');
  String get savings => _t('Épargne', 'Savings');

  String get salary => _t('Salaire', 'Salary');
  String get website => _t('Site web pour un client', 'Website for a client');
  String get market => _t('Marché', 'Market');
  String get lunch => _t('Déjeuner', 'Lunch');
  String get airtime => _t('Crédit et internet', 'Airtime and data');
  String get supermarket => _t('Supermarché', 'Supermarket');
  String get waterBill => _t("Facture d'eau", 'Water bill');
  String get pharmacy => _t('Pharmacie', 'Pharmacy');
  String get schoolFees => _t('Frais scolaires', 'School fees');
  String get cinema => _t('Cinéma', 'Cinema');
  String get rent => _t('Loyer', 'Rent');
  String get tv => _t('Abonnement TV', 'TV subscription');
  String get topUp => _t('Recharge mobile money', 'Mobile money top-up');

  String get groceriesBudget => _t('Courses du mois', 'Monthly groceries');
  String get phoneGoal => _t('Nouveau téléphone', 'New phone');
  String get lentNote => _t('Frais de transport', 'Travel costs');
  String get borrowedNote => _t('Achat du frigo', 'Fridge purchase');
  String get electricity => _t("Payer l'électricité", 'Pay the electricity');
  String get electricityNote => _t('Avant le 25', 'Before the 25th');
  String get savingsReminder => _t('Mettre de côté', 'Put money aside');
  String get savingsReminderNote =>
      _t('Pour le nouveau téléphone', 'For the new phone');
}
