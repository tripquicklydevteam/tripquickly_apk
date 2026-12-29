/// A country with its calling code, for mobile numbers.
class Country {
  /// Without the number of digits, any length a phone number can have is
  /// accepted.
  const Country(this.iso, this.name, this.code, [this._min, this._max]);

  /// Two capital letters, such as IN.
  final String iso;
  final String name;

  /// The calling code without the plus sign.
  final String code;
  final int? _min;
  final int? _max;

  /// How many digits a mobile number has after the code. With the code there
  /// are 8 to 15, as the server checks too.
  int get minDigits => _min ?? 8 - code.length;
  int get maxDigits => _max ?? 15 - code.length;

  String get dialCode => '+$code';

  /// The flag emoji, which is the two letters written as flag letters.
  String get flag => String.fromCharCodes([
    for (final letter in iso.codeUnits) 0x1F1E6 + letter - 0x41,
  ]);

  /// Whether a 0 at the start is part of the number, and not only for calls
  /// inside the country.
  bool get keepsZero => const {'IT', 'SM', 'CI', 'CG', 'BJ'}.contains(iso);

  /// Whether [digits] can be a mobile number here.
  bool accepts(String digits) => switch (code) {
    '91' => RegExp(r'^[6-9]\d{9}$').hasMatch(digits),
    '1' => RegExp(r'^[2-9]\d{2}[2-9]\d{6}$').hasMatch(digits),
    _ =>
      RegExp(r'^\d+$').hasMatch(digits) &&
          digits.length >= minDigits &&
          digits.length <= maxDigits,
  };

  static const india = Country('IN', 'India', '91', 10, 10);

  /// Shown first when choosing.
  static final popular = [
    for (final iso in const [
      'IN', 'AE', 'US', 'GB', 'SG', 'AU', 'CA', 'NP', 'BD', //
    ])
      all.firstWhere((country) => country.iso == iso),
  ];

  /// By name, after India.
  static const all = [
    india,
    Country('AF', 'Afghanistan', '93', 9, 9),
    Country('AL', 'Albania', '355'),
    Country('DZ', 'Algeria', '213', 9, 9),
    Country('AS', 'American Samoa', '1', 10, 10),
    Country('AD', 'Andorra', '376'),
    Country('AO', 'Angola', '244', 9, 9),
    Country('AI', 'Anguilla', '1', 10, 10),
    Country('AG', 'Antigua and Barbuda', '1', 10, 10),
    Country('AR', 'Argentina', '54', 10, 11),
    Country('AM', 'Armenia', '374', 8, 8),
    Country('AW', 'Aruba', '297', 7, 7),
    Country('AU', 'Australia', '61', 9, 9),
    Country('AT', 'Austria', '43'),
    Country('AZ', 'Azerbaijan', '994', 9, 9),
    Country('BS', 'Bahamas', '1', 10, 10),
    Country('BH', 'Bahrain', '973', 8, 8),
    Country('BD', 'Bangladesh', '880', 10, 10),
    Country('BB', 'Barbados', '1', 10, 10),
    Country('BY', 'Belarus', '375', 9, 9),
    Country('BE', 'Belgium', '32', 9, 9),
    Country('BZ', 'Belize', '501', 7, 7),
    Country('BJ', 'Benin', '229'),
    Country('BM', 'Bermuda', '1', 10, 10),
    Country('BT', 'Bhutan', '975', 8, 8),
    Country('BO', 'Bolivia', '591', 8, 8),
    Country('BA', 'Bosnia and Herzegovina', '387'),
    Country('BW', 'Botswana', '267', 8, 8),
    Country('BR', 'Brazil', '55', 10, 11),
    Country('VG', 'British Virgin Islands', '1', 10, 10),
    Country('BN', 'Brunei', '673', 7, 7),
    Country('BG', 'Bulgaria', '359'),
    Country('BF', 'Burkina Faso', '226', 8, 8),
    Country('BI', 'Burundi', '257', 8, 8),
    Country('KH', 'Cambodia', '855', 8, 9),
    Country('CM', 'Cameroon', '237', 9, 9),
    Country('CA', 'Canada', '1', 10, 10),
    Country('CV', 'Cape Verde', '238', 7, 7),
    Country('KY', 'Cayman Islands', '1', 10, 10),
    Country('CF', 'Central African Republic', '236', 8, 8),
    Country('TD', 'Chad', '235', 8, 8),
    Country('CL', 'Chile', '56', 9, 9),
    Country('CN', 'China', '86', 11, 11),
    Country('CO', 'Colombia', '57', 10, 10),
    Country('KM', 'Comoros', '269', 7, 7),
    Country('CG', 'Congo', '242'),
    Country('CD', 'Congo (DR)', '243', 9, 9),
    Country('CK', 'Cook Islands', '682'),
    Country('CR', 'Costa Rica', '506', 8, 8),
    Country('HR', 'Croatia', '385'),
    Country('CU', 'Cuba', '53', 8, 8),
    Country('CW', 'Curacao', '599'),
    Country('CY', 'Cyprus', '357', 8, 8),
    Country('CZ', 'Czech Republic', '420', 9, 9),
    Country('DK', 'Denmark', '45', 8, 8),
    Country('DJ', 'Djibouti', '253', 8, 8),
    Country('DM', 'Dominica', '1', 10, 10),
    Country('DO', 'Dominican Republic', '1', 10, 10),
    Country('EC', 'Ecuador', '593', 9, 9),
    Country('EG', 'Egypt', '20', 10, 10),
    Country('SV', 'El Salvador', '503', 8, 8),
    Country('GQ', 'Equatorial Guinea', '240', 9, 9),
    Country('ER', 'Eritrea', '291', 7, 7),
    Country('EE', 'Estonia', '372'),
    Country('SZ', 'Eswatini', '268', 8, 8),
    Country('ET', 'Ethiopia', '251', 9, 9),
    Country('FK', 'Falkland Islands', '500'),
    Country('FO', 'Faroe Islands', '298'),
    Country('FJ', 'Fiji', '679', 7, 7),
    Country('FI', 'Finland', '358'),
    Country('FR', 'France', '33', 9, 9),
    Country('GF', 'French Guiana', '594', 9, 9),
    Country('PF', 'French Polynesia', '689'),
    Country('GA', 'Gabon', '241'),
    Country('GM', 'Gambia', '220', 7, 7),
    Country('GE', 'Georgia', '995', 9, 9),
    Country('DE', 'Germany', '49', 10, 11),
    Country('GH', 'Ghana', '233', 9, 9),
    Country('GI', 'Gibraltar', '350', 8, 8),
    Country('GR', 'Greece', '30', 10, 10),
    Country('GL', 'Greenland', '299'),
    Country('GD', 'Grenada', '1', 10, 10),
    Country('GP', 'Guadeloupe', '590', 9, 9),
    Country('GU', 'Guam', '1', 10, 10),
    Country('GT', 'Guatemala', '502', 8, 8),
    Country('GN', 'Guinea', '224', 9, 9),
    Country('GW', 'Guinea-Bissau', '245'),
    Country('GY', 'Guyana', '592', 7, 7),
    Country('HT', 'Haiti', '509', 8, 8),
    Country('HN', 'Honduras', '504', 8, 8),
    Country('HK', 'Hong Kong', '852', 8, 8),
    Country('HU', 'Hungary', '36', 9, 9),
    Country('IS', 'Iceland', '354'),
    Country('ID', 'Indonesia', '62', 9, 12),
    Country('IR', 'Iran', '98', 10, 10),
    Country('IQ', 'Iraq', '964', 10, 10),
    Country('IE', 'Ireland', '353', 9, 9),
    Country('IL', 'Israel', '972', 9, 9),
    Country('IT', 'Italy', '39', 9, 10),
    Country('CI', 'Ivory Coast', '225', 10, 10),
    Country('JM', 'Jamaica', '1', 10, 10),
    Country('JP', 'Japan', '81', 10, 10),
    Country('JO', 'Jordan', '962', 9, 9),
    Country('KZ', 'Kazakhstan', '7', 10, 10),
    Country('KE', 'Kenya', '254', 9, 9),
    Country('KI', 'Kiribati', '686'),
    Country('XK', 'Kosovo', '383'),
    Country('KW', 'Kuwait', '965', 8, 8),
    Country('KG', 'Kyrgyzstan', '996', 9, 9),
    Country('LA', 'Laos', '856'),
    Country('LV', 'Latvia', '371', 8, 8),
    Country('LB', 'Lebanon', '961', 7, 8),
    Country('LS', 'Lesotho', '266', 8, 8),
    Country('LR', 'Liberia', '231'),
    Country('LY', 'Libya', '218', 9, 9),
    Country('LI', 'Liechtenstein', '423'),
    Country('LT', 'Lithuania', '370', 8, 8),
    Country('LU', 'Luxembourg', '352'),
    Country('MO', 'Macau', '853', 8, 8),
    Country('MG', 'Madagascar', '261', 9, 9),
    Country('MW', 'Malawi', '265', 9, 9),
    Country('MY', 'Malaysia', '60', 9, 10),
    Country('MV', 'Maldives', '960', 7, 7),
    Country('ML', 'Mali', '223', 8, 8),
    Country('MT', 'Malta', '356', 8, 8),
    Country('MH', 'Marshall Islands', '692'),
    Country('MQ', 'Martinique', '596', 9, 9),
    Country('MR', 'Mauritania', '222', 8, 8),
    Country('MU', 'Mauritius', '230', 8, 8),
    Country('MX', 'Mexico', '52', 10, 10),
    Country('FM', 'Micronesia', '691'),
    Country('MD', 'Moldova', '373', 8, 8),
    Country('MC', 'Monaco', '377'),
    Country('MN', 'Mongolia', '976', 8, 8),
    Country('ME', 'Montenegro', '382'),
    Country('MS', 'Montserrat', '1', 10, 10),
    Country('MA', 'Morocco', '212', 9, 9),
    Country('MZ', 'Mozambique', '258', 9, 9),
    Country('MM', 'Myanmar', '95', 8, 10),
    Country('NA', 'Namibia', '264'),
    Country('NR', 'Nauru', '674'),
    Country('NP', 'Nepal', '977', 10, 10),
    Country('NL', 'Netherlands', '31', 9, 9),
    Country('NC', 'New Caledonia', '687'),
    Country('NZ', 'New Zealand', '64', 8, 10),
    Country('NI', 'Nicaragua', '505', 8, 8),
    Country('NE', 'Niger', '227', 8, 8),
    Country('NG', 'Nigeria', '234', 10, 10),
    Country('KP', 'North Korea', '850'),
    Country('MK', 'North Macedonia', '389', 8, 8),
    Country('NO', 'Norway', '47', 8, 8),
    Country('OM', 'Oman', '968', 8, 8),
    Country('PK', 'Pakistan', '92', 10, 10),
    Country('PW', 'Palau', '680'),
    Country('PS', 'Palestine', '970', 9, 9),
    Country('PA', 'Panama', '507'),
    Country('PG', 'Papua New Guinea', '675'),
    Country('PY', 'Paraguay', '595', 9, 9),
    Country('PE', 'Peru', '51', 9, 9),
    Country('PH', 'Philippines', '63', 10, 10),
    Country('PL', 'Poland', '48', 9, 9),
    Country('PT', 'Portugal', '351', 9, 9),
    Country('PR', 'Puerto Rico', '1', 10, 10),
    Country('QA', 'Qatar', '974', 8, 8),
    Country('RE', 'Reunion', '262', 9, 9),
    Country('RO', 'Romania', '40', 9, 9),
    Country('RU', 'Russia', '7', 10, 10),
    Country('RW', 'Rwanda', '250', 9, 9),
    Country('KN', 'Saint Kitts and Nevis', '1', 10, 10),
    Country('LC', 'Saint Lucia', '1', 10, 10),
    Country('VC', 'Saint Vincent and the Grenadines', '1', 10, 10),
    Country('WS', 'Samoa', '685'),
    Country('SM', 'San Marino', '378'),
    Country('ST', 'Sao Tome and Principe', '239', 7, 7),
    Country('SA', 'Saudi Arabia', '966', 9, 9),
    Country('SN', 'Senegal', '221', 9, 9),
    Country('RS', 'Serbia', '381'),
    Country('SC', 'Seychelles', '248', 7, 7),
    Country('SL', 'Sierra Leone', '232', 8, 8),
    Country('SG', 'Singapore', '65', 8, 8),
    Country('SK', 'Slovakia', '421', 9, 9),
    Country('SI', 'Slovenia', '386', 8, 8),
    Country('SB', 'Solomon Islands', '677'),
    Country('SO', 'Somalia', '252'),
    Country('ZA', 'South Africa', '27', 9, 9),
    Country('KR', 'South Korea', '82', 9, 10),
    Country('SS', 'South Sudan', '211', 9, 9),
    Country('ES', 'Spain', '34', 9, 9),
    Country('LK', 'Sri Lanka', '94', 9, 9),
    Country('SD', 'Sudan', '249', 9, 9),
    Country('SR', 'Suriname', '597'),
    Country('SE', 'Sweden', '46'),
    Country('CH', 'Switzerland', '41', 9, 9),
    Country('SY', 'Syria', '963', 9, 9),
    Country('TW', 'Taiwan', '886', 9, 9),
    Country('TJ', 'Tajikistan', '992', 9, 9),
    Country('TZ', 'Tanzania', '255', 9, 9),
    Country('TH', 'Thailand', '66', 9, 9),
    Country('TL', 'Timor-Leste', '670'),
    Country('TG', 'Togo', '228', 8, 8),
    Country('TO', 'Tonga', '676'),
    Country('TT', 'Trinidad and Tobago', '1', 10, 10),
    Country('TN', 'Tunisia', '216', 8, 8),
    Country('TR', 'Turkey', '90', 10, 10),
    Country('TM', 'Turkmenistan', '993', 8, 8),
    Country('TC', 'Turks and Caicos Islands', '1', 10, 10),
    Country('TV', 'Tuvalu', '688'),
    Country('UG', 'Uganda', '256', 9, 9),
    Country('UA', 'Ukraine', '380', 9, 9),
    Country('AE', 'United Arab Emirates (UAE)', '971', 9, 9),
    Country('GB', 'United Kingdom (UK)', '44', 10, 10),
    Country('US', 'United States (USA)', '1', 10, 10),
    Country('UY', 'Uruguay', '598', 8, 8),
    Country('UZ', 'Uzbekistan', '998', 9, 9),
    Country('VU', 'Vanuatu', '678'),
    Country('VE', 'Venezuela', '58', 10, 10),
    Country('VN', 'Vietnam', '84', 9, 9),
    Country('YE', 'Yemen', '967', 9, 9),
    Country('ZM', 'Zambia', '260', 9, 9),
    Country('ZW', 'Zimbabwe', '263', 9, 9),
  ];
}

/// A mobile number as the app keeps it and sends it to the server: 10 digits
/// for India, and "+971501234567" for other countries.
abstract final class PhoneNumber {
  static String join(Country country, String digits) =>
      digits.isEmpty || country == Country.india
      ? digits
      : '${country.dialCode}$digits';

  /// Countries that share a code, such as the USA and Canada, can't be told
  /// apart, so the popular one is given.
  static (Country, String) split(String phone) {
    if (!phone.startsWith('+')) return (Country.india, phone);
    final digits = phone.substring(1);
    // No code is the start of another one.
    for (final country in [...Country.popular, ...Country.all]) {
      if (digits.startsWith(country.code)) {
        return (country, digits.substring(country.code.length));
      }
    }
    return (Country.india, digits);
  }

  /// "+91 98765 43210", or an empty text without a number.
  static String display(String phone) {
    if (phone.isEmpty) return '';
    final (country, digits) = split(phone);
    final spaced = digits.length == 10
        ? '${digits.substring(0, 5)} ${digits.substring(5)}'
        : digits;
    return '${country.dialCode} $spaced';
  }
}
