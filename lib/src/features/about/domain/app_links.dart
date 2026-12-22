/// Public addresses of Matumizi: the website (website/ in this repository,
/// served by Firebase Hosting) and the support email.
///
/// Change [site] to https://matumizi.app once the domain points to the
/// hosting, and [supportEmail] to support@matumizi.app.
abstract final class AppLinks {
  static const site = 'https://expense-tracker-96bbb.web.app';
  static const supportEmail = 'softrafiki@gmail.com';

  /// Publisher shown in the About screen and the licences page.
  static const publisher = 'Rafiki Software';

  /// The privacy policy, in French for French speakers, English otherwise.
  static Uri privacy(String languageCode) => Uri.parse(
    languageCode == 'fr' ? '$site/confidentialite/' : '$site/en/privacy/',
  );

  /// The terms of use, in French for French speakers, English otherwise.
  static Uri terms(String languageCode) =>
      Uri.parse(languageCode == 'fr' ? '$site/conditions/' : '$site/en/terms/');

  /// A new email to support. Spaces in [subject] are written %20: some mail
  /// apps would show the "+" of a query string.
  static Uri supportMail(String subject) => Uri(
    scheme: 'mailto',
    path: supportEmail,
    query: 'subject=${Uri.encodeComponent(subject)}',
  );

  /// Where the exchange rates come from. Its terms ask apps to credit it
  /// with a link.
  static final ratesSource = Uri.parse('https://www.exchangerate-api.com');
}
