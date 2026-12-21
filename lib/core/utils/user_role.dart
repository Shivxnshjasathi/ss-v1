/// Stable role keys stored in `users/{uid}.role`.
///
/// Older accounts stored the localized label (English or Hindi), so every read
/// goes through [normalize].
class UserRole {
  UserRole._();

  static const String consumerBuyer = 'consumerBuyer';
  static const String builderAgent = 'builderAgent';
  static const String constructionPartner = 'constructionPartner';
  static const String legalAdvisor = 'legalAdvisor';
  static const String materialVendor = 'materialVendor';
  static const String loanExpert = 'loanExpert';
  static const String packersMovers = 'packersMovers';

  static const List<String> all = [
    consumerBuyer,
    builderAgent,
    constructionPartner,
    legalAdvisor,
    materialVendor,
    loanExpert,
    packersMovers,
  ];

  static const Map<String, String> _legacyLabels = {
    'consumer / buyer': consumerBuyer,
    'उपभोक्ता / खरीदार': consumerBuyer,
    'builder / agent': builderAgent,
    'बिल्डर / एजेंट': builderAgent,
    'construction partner': constructionPartner,
    'निर्माण भागीदार': constructionPartner,
    'legal advisor': legalAdvisor,
    'कानूनी सलाहकार': legalAdvisor,
    'material vendor': materialVendor,
    'सामग्री विक्रेता': materialVendor,
    'loan / emi expert': loanExpert,
    'लोन / ईएमआई विशेषज्ञ': loanExpert,
    'packers & movers partner': packersMovers,
    'पैकर्स एंड मूवर्स पार्टनर': packersMovers,
  };

  /// Maps a stored role (key or legacy label) to its stable key.
  static String normalize(String? role) {
    if (role == null || role.trim().isEmpty) return consumerBuyer;
    final trimmed = role.trim();
    for (final key in all) {
      if (key.toLowerCase() == trimmed.toLowerCase()) return key;
    }
    return _legacyLabels[trimmed.toLowerCase()] ?? consumerBuyer;
  }

  static bool isProvider(String? role) => normalize(role) != consumerBuyer;
}
