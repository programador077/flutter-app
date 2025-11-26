class Currency {
  final String code;
  final String name;
  final String symbol;
  final String locale;

  const Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.locale,
  });

  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'name': name,
      'symbol': symbol,
      'locale': locale,
    };
  }

  factory Currency.fromMap(Map<String, dynamic> map) {
    return Currency(
      code: map['code'] as String,
      name: map['name'] as String,
      symbol: map['symbol'] as String,
      locale: map['locale'] as String,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Currency &&
          runtimeType == other.runtimeType &&
          code == other.code;

  @override
  int get hashCode => code.hashCode;
}

class Currencies {
  static const Currency usd = Currency(
    code: 'USD',
    name: 'US Dollar',
    symbol: '\$',
    locale: 'en_US',
  );

  static const Currency ars = Currency(
    code: 'ARS',
    name: 'Peso Argentino',
    symbol: '\$',
    locale: 'es_AR',
  );

  static const Currency eur = Currency(
    code: 'EUR',
    name: 'Euro',
    symbol: '€',
    locale: 'de_DE',
  );

  static const Currency gbp = Currency(
    code: 'GBP',
    name: 'British Pound',
    symbol: '£',
    locale: 'en_GB',
  );

  static const Currency jpy = Currency(
    code: 'JPY',
    name: 'Japanese Yen',
    symbol: '¥',
    locale: 'ja_JP',
  );

  static const Currency cny = Currency(
    code: 'CNY',
    name: 'Chinese Yuan',
    symbol: '¥',
    locale: 'zh_CN',
  );

  static const Currency cad = Currency(
    code: 'CAD',
    name: 'Canadian Dollar',
    symbol: 'C\$',
    locale: 'en_CA',
  );

  static const Currency aud = Currency(
    code: 'AUD',
    name: 'Australian Dollar',
    symbol: 'A\$',
    locale: 'en_AU',
  );

  static const Currency chf = Currency(
    code: 'CHF',
    name: 'Swiss Franc',
    symbol: 'CHF',
    locale: 'de_CH',
  );

  static const Currency brl = Currency(
    code: 'BRL',
    name: 'Brazilian Real',
    symbol: 'R\$',
    locale: 'pt_BR',
  );

  static const Currency mxn = Currency(
    code: 'MXN',
    name: 'Mexican Peso',
    symbol: 'MX\$',
    locale: 'es_MX',
  );

  static const Currency inr = Currency(
    code: 'INR',
    name: 'Indian Rupee',
    symbol: '₹',
    locale: 'en_IN',
  );

  static const Currency rub = Currency(
    code: 'RUB',
    name: 'Russian Ruble',
    symbol: '₽',
    locale: 'ru_RU',
  );

  static const Currency krw = Currency(
    code: 'KRW',
    name: 'South Korean Won',
    symbol: '₩',
    locale: 'ko_KR',
  );

  static const Currency clp = Currency(
    code: 'CLP',
    name: 'Chilean Peso',
    symbol: '\$',
    locale: 'es_CL',
  );

  static const Currency cop = Currency(
    code: 'COP',
    name: 'Colombian Peso',
    symbol: '\$',
    locale: 'es_CO',
  );

  static const Currency pen = Currency(
    code: 'PEN',
    name: 'Peruvian Sol',
    symbol: 'S/',
    locale: 'es_PE',
  );

  static const Currency uyu = Currency(
    code: 'UYU',
    name: 'Uruguayan Peso',
    symbol: '\$U',
    locale: 'es_UY',
  );

  static const Currency try_ = Currency(
    code: 'TRY',
    name: 'Turkish Lira',
    symbol: '₺',
    locale: 'tr_TR',
  );

  static const Currency zar = Currency(
    code: 'ZAR',
    name: 'South African Rand',
    symbol: 'R',
    locale: 'en_ZA',
  );

  static const Currency nzd = Currency(
    code: 'NZD',
    name: 'New Zealand Dollar',
    symbol: 'NZ\$',
    locale: 'en_NZ',
  );

  static const Currency sek = Currency(
    code: 'SEK',
    name: 'Swedish Krona',
    symbol: 'kr',
    locale: 'sv_SE',
  );

  static const Currency nok = Currency(
    code: 'NOK',
    name: 'Norwegian Krone',
    symbol: 'kr',
    locale: 'nb_NO',
  );

  static const Currency dkk = Currency(
    code: 'DKK',
    name: 'Danish Krone',
    symbol: 'kr',
    locale: 'da_DK',
  );

  static const Currency pln = Currency(
    code: 'PLN',
    name: 'Polish Zloty',
    symbol: 'zł',
    locale: 'pl_PL',
  );

  static const Currency thb = Currency(
    code: 'THB',
    name: 'Thai Baht',
    symbol: '฿',
    locale: 'th_TH',
  );

  static const Currency idr = Currency(
    code: 'IDR',
    name: 'Indonesian Rupiah',
    symbol: 'Rp',
    locale: 'id_ID',
  );

  static const Currency myr = Currency(
    code: 'MYR',
    name: 'Malaysian Ringgit',
    symbol: 'RM',
    locale: 'ms_MY',
  );

  static const Currency php = Currency(
    code: 'PHP',
    name: 'Philippine Peso',
    symbol: '₱',
    locale: 'en_PH',
  );

  static const Currency sgd = Currency(
    code: 'SGD',
    name: 'Singapore Dollar',
    symbol: 'S\$',
    locale: 'en_SG',
  );

  static const Currency hkd = Currency(
    code: 'HKD',
    name: 'Hong Kong Dollar',
    symbol: 'HK\$',
    locale: 'zh_HK',
  );

  static const Currency ils = Currency(
    code: 'ILS',
    name: 'Israeli Shekel',
    symbol: '₪',
    locale: 'he_IL',
  );

  static const Currency aed = Currency(
    code: 'AED',
    name: 'UAE Dirham',
    symbol: 'د.إ',
    locale: 'ar_AE',
  );

  static const Currency sar = Currency(
    code: 'SAR',
    name: 'Saudi Riyal',
    symbol: '﷼',
    locale: 'ar_SA',
  );

  // Lista de todas las monedas disponibles
  static const List<Currency> all = [
    ars, // Peso Argentino primero
    usd,
    eur,
    gbp,
    jpy,
    cny,
    cad,
    aud,
    chf,
    brl,
    mxn,
    inr,
    rub,
    krw,
    clp,
    cop,
    pen,
    uyu,
    try_,
    zar,
    nzd,
    sek,
    nok,
    dkk,
    pln,
    thb,
    idr,
    myr,
    php,
    sgd,
    hkd,
    ils,
    aed,
    sar,
  ];

  // Obtener moneda por código
  static Currency fromCode(String code) {
    return all.firstWhere(
      (currency) => currency.code == code,
      orElse: () => usd, // Default a USD si no se encuentra
    );
  }

  // Agrupar por región para mejor UX
  static const Map<String, List<Currency>> byRegion = {
    'Americas': [usd, ars, brl, mxn, cad, clp, cop, pen, uyu],
    'Europe': [eur, gbp, chf, sek, nok, dkk, pln, rub, try_],
    'Asia': [jpy, cny, inr, krw, thb, idr, myr, php, sgd, hkd, ils],
    'Middle East': [aed, sar],
    'Oceania': [aud, nzd],
    'Africa': [zar],
  };
}
