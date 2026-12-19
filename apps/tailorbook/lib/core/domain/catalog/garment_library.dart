import 'package:equatable/equatable.dart';

import 'localized_text.dart';

/// Shelves of the garment library.
enum GarmentCategory {
  pakistani,
  indian,
  arabic,
  formal,
  westernMen,
  westernWomen,
  african,
  bridal,
  kids,
  uniform,
  sportswear,
  alteration,
  custom,
}

/// Who a garment is usually made for. Filters the library.
enum Audience { men, women, kids, unisex }

/// A kind of garment the shop makes, with the measurements it needs and
/// the design choices it offers.
class GarmentType extends Equatable {
  const new({
    required this.key,
    required this.name,
    required this.category,
    required this.audience,
    required this.fieldKeys,
    this.styleKeys = const [],
    this.isCustom = false,
  });

  /// Stable id stored with measurements and orders.
  final String key;
  final LocalizedText name;
  final GarmentCategory category;
  final Audience audience;

  /// Measurement field keys, in the order a tailor takes them.
  final List<String> fieldKeys;

  /// Style group keys offered when ordering.
  final List<String> styleKeys;

  /// Made by the user in the garment library.
  final bool isCustom;

  GarmentType copyWith({
    LocalizedText? name,
    GarmentCategory? category,
    Audience? audience,
    List<String>? fieldKeys,
    List<String>? styleKeys,
  }) => GarmentType(
    key: key,
    name: name ?? this.name,
    category: category ?? this.category,
    audience: audience ?? this.audience,
    fieldKeys: fieldKeys ?? this.fieldKeys,
    styleKeys: styleKeys ?? this.styleKeys,
    isCustom: isCustom,
  );

  @override
  List<Object?> get props => [
    key,
    name,
    category,
    audience,
    fieldKeys,
    styleKeys,
    isCustom,
  ];
}

// Measurement sets reused by several garments.
const _kameez = [
  'neck', 'shoulder', 'chest', 'waist', 'hip', 'armhole', 'sleeve_length', //
  'bicep', 'wrist', 'shirt_length', 'daman',
];
const _shirt = [
  'neck', 'shoulder', 'chest', 'waist', 'hip', 'armhole', 'sleeve_length', //
  'bicep', 'wrist', 'shirt_length', 'cross_back',
];
const _jacket = [
  'shoulder', 'chest', 'waist', 'hip', 'armhole', 'sleeve_length', 'bicep', //
  'wrist', 'jacket_length', 'cross_back', 'cross_front',
];
const _trouser = [
  'waist', 'hip', 'trouser_length', 'inseam', 'thigh', 'knee', 'calf', //
  'bottom', 'front_rise', 'back_rise',
];
const _shalwar = [
  'waist',
  'hip',
  'trouser_length',
  'shalwar_ghair',
  'asan',
  'bottom',
];
const _ladiesTop = [
  'shoulder', 'bust', 'under_bust', 'upper_waist', 'waist', 'hip', 'armhole', //
  'sleeve_length', 'bicep', 'wrist', 'front_neck_depth', 'back_neck_depth', //
  'shirt_length', 'daman',
];
const _gown = [
  'shoulder', 'bust', 'under_bust', 'waist', 'hip', 'armhole', //
  'sleeve_length', 'bicep', 'front_neck_depth', 'back_neck_depth', //
  'shoulder_to_bust', 'full_length',
];
const _robe = [
  'neck', 'shoulder', 'chest', 'waist', 'hip', 'armhole', 'sleeve_length', //
  'bicep', 'wrist', 'full_length', 'daman',
];

const _kameezStyle = [
  'collar',
  'placket',
  'sleeve',
  'cuff',
  'pocket',
  'daman',
  'embroidery',
];
const _ladiesStyle = ['neckline', 'sleeve', 'daman', 'embroidery', 'lining'];
const _shirtStyle = ['collar', 'cuff', 'pocket', 'placket', 'sleeve'];
const _suitStyle = ['lapel', 'buttons', 'vent', 'pocket', 'lining'];
const _trouserStyleKeys = ['trouser_style', 'trouser_fit', 'pocket'];

/// Every garment that ships with the app. Users can add their own and
/// hide the ones they never make.
abstract final class GarmentLibrary {
  static const List<GarmentType> builtIn = [
    // ── Pakistani
    GarmentType(
      key: 'shalwar_kameez',
      name: LocalizedText(
        'Shalwar Kameez',
        ur: 'شلوار قمیض',
        ar: 'شلوار قميص',
        hi: 'सलवार कमीज़',
      ),
      category: GarmentCategory.pakistani,
      audience: Audience.men,
      fieldKeys: [
        ..._kameez,
        'trouser_length',
        'shalwar_ghair',
        'asan',
        'bottom',
      ],
      styleKeys: [..._kameezStyle, 'shalwar_style'],
    ),
    GarmentType(
      key: 'kameez',
      name: LocalizedText('Kameez', ur: 'قمیض', hi: 'कमीज़'),
      category: GarmentCategory.pakistani,
      audience: Audience.men,
      fieldKeys: _kameez,
      styleKeys: _kameezStyle,
    ),
    GarmentType(
      key: 'shalwar',
      name: LocalizedText('Shalwar', ur: 'شلوار', hi: 'सलवार'),
      category: GarmentCategory.pakistani,
      audience: Audience.unisex,
      fieldKeys: _shalwar,
      styleKeys: ['shalwar_style', 'pocket'],
    ),
    GarmentType(
      key: 'kurta_pajama',
      name: LocalizedText(
        'Kurta Pajama',
        ur: 'کرتا پاجامہ',
        hi: 'कुर्ता पजामा',
      ),
      category: GarmentCategory.pakistani,
      audience: Audience.men,
      fieldKeys: [..._kameez, 'trouser_length', 'bottom'],
      styleKeys: _kameezStyle,
    ),
    GarmentType(
      key: 'waistcoat',
      name: LocalizedText(
        'Waistcoat',
        ur: 'واسکٹ',
        ar: 'صديري',
        hi: 'वेस्टकोट',
      ),
      category: GarmentCategory.pakistani,
      audience: Audience.men,
      fieldKeys: ['neck', 'shoulder', 'chest', 'waist', 'hip', 'shirt_length'],
      styleKeys: ['collar', 'buttons', 'pocket', 'lining'],
    ),
    GarmentType(
      key: 'sherwani',
      name: LocalizedText('Sherwani', ur: 'شیروانی', hi: 'शेरवानी'),
      category: GarmentCategory.pakistani,
      audience: Audience.men,
      fieldKeys: [..._robe, 'cross_back'],
      styleKeys: ['collar', 'buttons', 'sleeve', 'embroidery', 'lining'],
    ),
    GarmentType(
      key: 'ladies_suit',
      name: LocalizedText(
        'Ladies Shalwar Kameez',
        ur: 'لیڈیز سوٹ',
        hi: 'लेडीज़ सूट',
      ),
      category: GarmentCategory.pakistani,
      audience: Audience.women,
      fieldKeys: [..._ladiesTop, 'trouser_length', 'bottom'],
      styleKeys: [..._ladiesStyle, 'shalwar_style'],
    ),
    GarmentType(
      key: 'frock_kurti',
      name: LocalizedText('Kurti / Frock', ur: 'کرتی / فراک', hi: 'कुर्ती'),
      category: GarmentCategory.pakistani,
      audience: Audience.women,
      fieldKeys: _ladiesTop,
      styleKeys: _ladiesStyle,
    ),
    GarmentType(
      key: 'gharara',
      name: LocalizedText(
        'Gharara / Sharara',
        ur: 'غرارہ / شرارہ',
        hi: 'गरारा',
      ),
      category: GarmentCategory.pakistani,
      audience: Audience.women,
      fieldKeys: ['waist', 'hip', 'trouser_length', 'knee', 'bottom'],
      styleKeys: ['embroidery', 'lining'],
    ),
    // ── Indian
    GarmentType(
      key: 'saree_blouse',
      name: LocalizedText(
        'Saree Blouse',
        ur: 'ساڑھی بلاؤز',
        hi: 'साड़ी ब्लाउज़',
      ),
      category: GarmentCategory.indian,
      audience: Audience.women,
      fieldKeys: [
        'shoulder', 'bust', 'under_bust', 'upper_waist', 'armhole', //
        'sleeve_length', 'bicep', 'front_neck_depth', 'back_neck_depth', //
        'shoulder_to_bust', 'blouse_length',
      ],
      styleKeys: ['neckline', 'sleeve', 'embroidery', 'lining'],
    ),
    GarmentType(
      key: 'lehenga_choli',
      name: LocalizedText('Lehenga Choli', ur: 'لہنگا چولی', hi: 'लहंगा चोली'),
      category: GarmentCategory.indian,
      audience: Audience.women,
      fieldKeys: [
        'shoulder', 'bust', 'under_bust', 'upper_waist', 'armhole', //
        'sleeve_length', 'front_neck_depth', 'back_neck_depth', //
        'blouse_length', 'waist', 'hip', 'skirt_length',
      ],
      styleKeys: ['neckline', 'sleeve', 'embroidery', 'lining'],
    ),
    GarmentType(
      key: 'salwar_suit',
      name: LocalizedText('Salwar Suit', ur: 'سلوار سوٹ', hi: 'सलवार सूट'),
      category: GarmentCategory.indian,
      audience: Audience.women,
      fieldKeys: [..._ladiesTop, 'trouser_length', 'bottom'],
      styleKeys: [..._ladiesStyle, 'shalwar_style'],
    ),
    GarmentType(
      key: 'anarkali',
      name: LocalizedText('Anarkali', ur: 'انارکلی', hi: 'अनारकली'),
      category: GarmentCategory.indian,
      audience: Audience.women,
      fieldKeys: [..._gown, 'daman'],
      styleKeys: _ladiesStyle,
    ),
    GarmentType(
      key: 'churidar',
      name: LocalizedText('Churidar', ur: 'چوڑی دار پاجامہ', hi: 'चूड़ीदार'),
      category: GarmentCategory.indian,
      audience: Audience.unisex,
      fieldKeys: [
        'waist',
        'hip',
        'trouser_length',
        'thigh',
        'knee',
        'calf',
        'bottom',
      ],
    ),
    GarmentType(
      key: 'nehru_jacket',
      name: LocalizedText('Nehru Jacket', ur: 'نہرو جیکٹ', hi: 'नेहरू जैकेट'),
      category: GarmentCategory.indian,
      audience: Audience.men,
      fieldKeys: ['neck', 'shoulder', 'chest', 'waist', 'hip', 'shirt_length'],
      styleKeys: ['buttons', 'pocket', 'lining'],
    ),
    // ── Arabic
    GarmentType(
      key: 'thobe',
      name: LocalizedText(
        'Thobe / Kandura',
        ur: 'توب / کندورہ',
        ar: 'ثوب / كندورة',
      ),
      category: GarmentCategory.arabic,
      audience: Audience.men,
      fieldKeys: _robe,
      styleKeys: ['collar', 'cuff', 'placket', 'pocket'],
    ),
    GarmentType(
      key: 'abaya',
      name: LocalizedText('Abaya', ur: 'عبایا', ar: 'عباية'),
      category: GarmentCategory.arabic,
      audience: Audience.women,
      fieldKeys: [
        'shoulder',
        'bust',
        'hip',
        'armhole',
        'sleeve_length',
        'wrist',
        'full_length',
      ],
      styleKeys: ['sleeve', 'embroidery'],
    ),
    GarmentType(
      key: 'jalabiya',
      name: LocalizedText('Jalabiya', ur: 'جلابیہ', ar: 'جلابية'),
      category: GarmentCategory.arabic,
      audience: Audience.unisex,
      fieldKeys: ['shoulder', 'chest', 'hip', 'sleeve_length', 'full_length'],
      styleKeys: ['neckline', 'sleeve', 'embroidery'],
    ),
    // ── Formal & office wear
    GarmentType(
      key: 'two_piece_suit',
      name: LocalizedText(
        'Two-piece Suit',
        ur: 'ٹو پیس سوٹ',
        ar: 'بدلة قطعتين',
      ),
      category: GarmentCategory.formal,
      audience: Audience.men,
      fieldKeys: [
        ..._jacket,
        'trouser_length',
        'inseam',
        'thigh',
        'knee',
        'bottom',
        'front_rise',
      ],
      styleKeys: [..._suitStyle, 'trouser_style'],
    ),
    GarmentType(
      key: 'three_piece_suit',
      name: LocalizedText(
        'Three-piece Suit',
        ur: 'تھری پیس سوٹ',
        ar: 'بدلة ثلاث قطع',
      ),
      category: GarmentCategory.formal,
      audience: Audience.men,
      fieldKeys: [
        ..._jacket, 'neck', 'shirt_length', 'trouser_length', 'inseam', //
        'thigh', 'knee', 'bottom', 'front_rise',
      ],
      styleKeys: [..._suitStyle, 'trouser_style'],
    ),
    GarmentType(
      key: 'blazer',
      name: LocalizedText('Blazer / Coat', ur: 'بلیزر / کوٹ', ar: 'بليزر'),
      category: GarmentCategory.formal,
      audience: Audience.men,
      fieldKeys: _jacket,
      styleKeys: _suitStyle,
    ),
    GarmentType(
      key: 'tuxedo',
      name: LocalizedText('Tuxedo', ur: 'ٹکسیڈو', ar: 'توكسيدو'),
      category: GarmentCategory.formal,
      audience: Audience.men,
      fieldKeys: [..._jacket, 'trouser_length', 'inseam', 'bottom'],
      styleKeys: _suitStyle,
    ),
    GarmentType(
      key: 'dress_shirt',
      name: LocalizedText('Formal Shirt', ur: 'فارمل شرٹ', ar: 'قميص رسمي'),
      category: GarmentCategory.formal,
      audience: Audience.men,
      fieldKeys: _shirt,
      styleKeys: _shirtStyle,
    ),
    GarmentType(
      key: 'dress_pant',
      name: LocalizedText('Dress Pant', ur: 'ڈریس پینٹ', ar: 'بنطال رسمي'),
      category: GarmentCategory.formal,
      audience: Audience.men,
      fieldKeys: _trouser,
      styleKeys: _trouserStyleKeys,
    ),
    GarmentType(
      key: 'ladies_blazer',
      name: LocalizedText('Ladies Blazer', ur: 'لیڈیز بلیزر'),
      category: GarmentCategory.formal,
      audience: Audience.women,
      fieldKeys: [
        'shoulder', 'bust', 'waist', 'hip', 'armhole', 'sleeve_length', //
        'bicep', 'jacket_length',
      ],
      styleKeys: _suitStyle,
    ),
    GarmentType(
      key: 'ladies_pant_suit',
      name: LocalizedText('Ladies Pant Suit', ur: 'لیڈیز پینٹ سوٹ'),
      category: GarmentCategory.formal,
      audience: Audience.women,
      fieldKeys: [
        'shoulder', 'bust', 'waist', 'hip', 'armhole', 'sleeve_length', //
        'jacket_length', 'trouser_length', 'inseam', 'bottom',
      ],
      styleKeys: [..._suitStyle, 'trouser_fit'],
    ),
    GarmentType(
      key: 'pencil_skirt',
      name: LocalizedText('Office Skirt', ur: 'آفس اسکرٹ'),
      category: GarmentCategory.formal,
      audience: Audience.women,
      fieldKeys: ['waist', 'hip', 'skirt_length'],
      styleKeys: ['lining'],
    ),
    // ── Western men (casual)
    GarmentType(
      key: 'casual_shirt',
      name: LocalizedText('Casual Shirt', ur: 'کیژول شرٹ', ar: 'قميص كاجوال'),
      category: GarmentCategory.westernMen,
      audience: Audience.men,
      fieldKeys: _shirt,
      styleKeys: _shirtStyle,
    ),
    GarmentType(
      key: 'trousers',
      name: LocalizedText(
        'Trousers / Chinos',
        ur: 'ٹراؤزر / چینو',
        ar: 'بنطال',
      ),
      category: GarmentCategory.westernMen,
      audience: Audience.unisex,
      fieldKeys: _trouser,
      styleKeys: _trouserStyleKeys,
    ),
    GarmentType(
      key: 'jeans',
      name: LocalizedText('Jeans', ur: 'جینز', ar: 'جينز'),
      category: GarmentCategory.westernMen,
      audience: Audience.unisex,
      fieldKeys: _trouser,
      styleKeys: ['trouser_fit'],
    ),
    GarmentType(
      key: 'shorts',
      name: LocalizedText('Shorts', ur: 'نیکر / شارٹس', ar: 'شورت'),
      category: GarmentCategory.westernMen,
      audience: Audience.unisex,
      fieldKeys: ['waist', 'hip', 'thigh', 'inseam', 'bottom'],
      styleKeys: ['pocket'],
    ),
    // ── Western women
    GarmentType(
      key: 'gown',
      name: LocalizedText('Gown', ur: 'گاؤن', ar: 'فستان سهرة'),
      category: GarmentCategory.westernWomen,
      audience: Audience.women,
      fieldKeys: _gown,
      styleKeys: ['neckline', 'sleeve', 'embroidery', 'lining'],
    ),
    GarmentType(
      key: 'dress',
      name: LocalizedText('Dress', ur: 'ڈریس', ar: 'فستان'),
      category: GarmentCategory.westernWomen,
      audience: Audience.women,
      fieldKeys: _gown,
      styleKeys: ['neckline', 'sleeve', 'lining'],
    ),
    GarmentType(
      key: 'blouse',
      name: LocalizedText('Blouse / Top', ur: 'بلاؤز / ٹاپ', ar: 'بلوزة'),
      category: GarmentCategory.westernWomen,
      audience: Audience.women,
      fieldKeys: [
        'shoulder', 'bust', 'waist', 'armhole', 'sleeve_length', 'bicep', //
        'wrist', 'shirt_length',
      ],
      styleKeys: ['neckline', 'collar', 'sleeve', 'cuff'],
    ),
    GarmentType(
      key: 'skirt',
      name: LocalizedText('Skirt', ur: 'اسکرٹ', ar: 'تنورة'),
      category: GarmentCategory.westernWomen,
      audience: Audience.women,
      fieldKeys: ['waist', 'hip', 'skirt_length'],
      styleKeys: ['lining'],
    ),
    GarmentType(
      key: 'jumpsuit',
      name: LocalizedText('Jumpsuit', ur: 'جمپ سوٹ', ar: 'جمبسوت'),
      category: GarmentCategory.westernWomen,
      audience: Audience.women,
      fieldKeys: [
        'shoulder', 'bust', 'waist', 'hip', 'armhole', 'sleeve_length', //
        'full_length', 'inseam', 'thigh', 'bottom',
      ],
      styleKeys: ['neckline', 'sleeve', 'trouser_fit'],
    ),
    // ── African
    GarmentType(
      key: 'kaftan',
      name: LocalizedText('Kaftan', ur: 'کفتان', ar: 'قفطان'),
      category: GarmentCategory.african,
      audience: Audience.unisex,
      fieldKeys: ['shoulder', 'chest', 'hip', 'sleeve_length', 'full_length'],
      styleKeys: ['neckline', 'sleeve', 'embroidery'],
    ),
    GarmentType(
      key: 'agbada',
      name: LocalizedText('Agbada', ur: 'اگبادا'),
      category: GarmentCategory.african,
      audience: Audience.men,
      fieldKeys: [..._robe, 'trouser_length', 'bottom'],
      styleKeys: ['neckline', 'embroidery'],
    ),
    GarmentType(
      key: 'dashiki',
      name: LocalizedText('Dashiki', ur: 'داشیکی'),
      category: GarmentCategory.african,
      audience: Audience.unisex,
      fieldKeys: ['shoulder', 'chest', 'sleeve_length', 'shirt_length'],
      styleKeys: ['neckline', 'sleeve', 'embroidery'],
    ),
    // ── Bridal
    GarmentType(
      key: 'bridal_lehenga',
      name: LocalizedText(
        'Bridal Lehenga',
        ur: 'برائیڈل لہنگا',
        hi: 'ब्राइडल लहंगा',
      ),
      category: GarmentCategory.bridal,
      audience: Audience.women,
      fieldKeys: [
        'shoulder', 'bust', 'under_bust', 'upper_waist', 'waist', 'hip', //
        'armhole', 'sleeve_length', 'front_neck_depth', 'back_neck_depth', //
        'blouse_length', 'skirt_length', 'height',
      ],
      styleKeys: ['neckline', 'sleeve', 'embroidery', 'lining'],
    ),
    GarmentType(
      key: 'bridal_maxi',
      name: LocalizedText('Bridal Maxi / Pishwas', ur: 'برائیڈل میکسی / پشواس'),
      category: GarmentCategory.bridal,
      audience: Audience.women,
      fieldKeys: [..._gown, 'daman', 'height'],
      styleKeys: ['neckline', 'sleeve', 'embroidery', 'lining'],
    ),
    GarmentType(
      key: 'wedding_gown',
      name: LocalizedText('Wedding Gown', ur: 'ویڈنگ گاؤن', ar: 'فستان زفاف'),
      category: GarmentCategory.bridal,
      audience: Audience.women,
      fieldKeys: [..._gown, 'height'],
      styleKeys: ['neckline', 'sleeve', 'embroidery', 'lining'],
    ),
    GarmentType(
      key: 'groom_sherwani',
      name: LocalizedText('Groom Sherwani', ur: 'دولہا شیروانی'),
      category: GarmentCategory.bridal,
      audience: Audience.men,
      fieldKeys: [..._robe, 'cross_back', 'trouser_length', 'bottom'],
      styleKeys: ['collar', 'buttons', 'embroidery', 'lining'],
    ),
    // ── Kids
    GarmentType(
      key: 'kids_frock',
      name: LocalizedText('Kids Frock', ur: 'بچوں کی فراک'),
      category: GarmentCategory.kids,
      audience: Audience.kids,
      fieldKeys: [
        'shoulder',
        'chest',
        'waist',
        'armhole',
        'sleeve_length',
        'full_length',
      ],
      styleKeys: ['neckline', 'sleeve'],
    ),
    GarmentType(
      key: 'kids_shalwar_kameez',
      name: LocalizedText('Kids Shalwar Kameez', ur: 'بچوں کا شلوار قمیض'),
      category: GarmentCategory.kids,
      audience: Audience.kids,
      fieldKeys: [
        'neck',
        'shoulder',
        'chest',
        'sleeve_length',
        'shirt_length',
        'trouser_length',
        'bottom',
      ],
      styleKeys: ['collar', 'sleeve'],
    ),
    GarmentType(
      key: 'school_uniform',
      name: LocalizedText('School Uniform', ur: 'اسکول یونیفارم'),
      category: GarmentCategory.kids,
      audience: Audience.kids,
      fieldKeys: [
        'neck',
        'shoulder',
        'chest',
        'waist',
        'sleeve_length',
        'shirt_length',
        'trouser_length',
        'bottom',
      ],
      styleKeys: ['collar', 'sleeve', 'pocket'],
    ),
    // ── Uniforms
    GarmentType(
      key: 'corporate_uniform',
      name: LocalizedText('Corporate Uniform', ur: 'کارپوریٹ یونیفارم'),
      category: GarmentCategory.uniform,
      audience: Audience.unisex,
      fieldKeys: [..._shirt, 'trouser_length', 'inseam', 'bottom'],
      styleKeys: _shirtStyle,
    ),
    GarmentType(
      key: 'medical_scrubs',
      name: LocalizedText('Medical Scrubs', ur: 'ہسپتال یونیفارم'),
      category: GarmentCategory.uniform,
      audience: Audience.unisex,
      fieldKeys: [
        'chest',
        'waist',
        'hip',
        'shirt_length',
        'trouser_length',
        'inseam',
      ],
      styleKeys: ['neckline', 'pocket'],
    ),
    GarmentType(
      key: 'industrial_coverall',
      name: LocalizedText('Coverall', ur: 'کورآل'),
      category: GarmentCategory.uniform,
      audience: Audience.unisex,
      fieldKeys: [
        'chest',
        'waist',
        'hip',
        'sleeve_length',
        'full_length',
        'inseam',
      ],
      styleKeys: ['pocket'],
    ),
    // ── Sportswear
    GarmentType(
      key: 'tracksuit',
      name: LocalizedText('Tracksuit', ur: 'ٹریک سوٹ', ar: 'بدلة رياضية'),
      category: GarmentCategory.sportswear,
      audience: Audience.unisex,
      fieldKeys: [
        'chest',
        'waist',
        'hip',
        'sleeve_length',
        'shirt_length',
        'trouser_length',
        'bottom',
      ],
      styleKeys: ['pocket'],
    ),
    GarmentType(
      key: 'jersey',
      name: LocalizedText('Jersey', ur: 'جرسی', ar: 'قميص رياضي'),
      category: GarmentCategory.sportswear,
      audience: Audience.unisex,
      fieldKeys: ['chest', 'shoulder', 'sleeve_length', 'shirt_length'],
      styleKeys: ['neckline', 'sleeve'],
    ),
    // ── Alterations
    GarmentType(
      key: 'alteration',
      name: LocalizedText(
        'Alteration / Repair',
        ur: 'آلٹریشن / مرمت',
        ar: 'تعديل / إصلاح',
      ),
      category: GarmentCategory.alteration,
      audience: Audience.unisex,
      fieldKeys: [
        'waist',
        'hip',
        'shirt_length',
        'sleeve_length',
        'trouser_length',
      ],
    ),
  ];

  static final Map<String, GarmentType> byKey = {
    for (final garment in builtIn) garment.key: garment,
  };
}
