import 'package:equatable/equatable.dart';

import 'localized_text.dart';

/// One choice inside a [StyleGroup], e.g. "Band collar".
class StyleOption extends Equatable {
  const new(this.key, this.name);

  final String key;
  final LocalizedText name;

  @override
  List<Object?> get props => [key, name];
}

/// A design decision for a garment, e.g. collar or sleeve style.
class StyleGroup extends Equatable {
  const new(this.key, this.name, this.options);

  final String key;
  final LocalizedText name;
  final List<StyleOption> options;

  StyleOption? option(String? key) =>
      options.where((o) => o.key == key).firstOrNull;

  @override
  List<Object?> get props => [key, name, options];
}

/// The built-in design library. Garments reference groups by key.
abstract final class StyleGroups {
  static const collar = StyleGroup(
    'collar',
    LocalizedText('Collar', ur: 'کالر', ar: 'الياقة', hi: 'कॉलर'),
    [
      StyleOption('ban', LocalizedText('Ban / Band', ur: 'بین')),
      StyleOption('shirt', LocalizedText('Shirt collar', ur: 'شرٹ کالر')),
      StyleOption('round_ban', LocalizedText('Round ban', ur: 'گول بین')),
      StyleOption('mandarin', LocalizedText('Mandarin', ur: 'چائنیز کالر')),
      StyleOption('spread', LocalizedText('Spread', ur: 'اسپریڈ')),
      StyleOption('button_down', LocalizedText('Button-down', ur: 'بٹن ڈاؤن')),
      StyleOption('wing', LocalizedText('Wing', ur: 'ونگ')),
      StyleOption('no_collar', LocalizedText('No collar', ur: 'بغیر کالر')),
    ],
  );

  static const neckline = StyleGroup(
    'neckline',
    LocalizedText(
      'Neckline',
      ur: 'گلے کا ڈیزائن',
      ar: 'خط العنق',
      hi: 'गला डिज़ाइन',
    ),
    [
      StyleOption('round', LocalizedText('Round', ur: 'گول')),
      StyleOption('v_neck', LocalizedText('V-neck', ur: 'وی گلا')),
      StyleOption('boat', LocalizedText('Boat', ur: 'بوٹ نیک')),
      StyleOption('square', LocalizedText('Square', ur: 'چوکور')),
      StyleOption('sweetheart', LocalizedText('Sweetheart', ur: 'سویٹ ہارٹ')),
      StyleOption('high', LocalizedText('High neck', ur: 'اونچا گلا')),
      StyleOption('keyhole', LocalizedText('Keyhole', ur: 'کی ہول')),
      StyleOption('angrakha', LocalizedText('Angrakha', ur: 'انگرکھا')),
    ],
  );

  static const sleeve = StyleGroup(
    'sleeve',
    LocalizedText('Sleeves', ur: 'آستین', ar: 'الأكمام', hi: 'आस्तीन'),
    [
      StyleOption('full', LocalizedText('Full', ur: 'پوری')),
      StyleOption(
        'three_quarter',
        LocalizedText('Three-quarter', ur: 'تین چوتھائی'),
      ),
      StyleOption('half', LocalizedText('Half', ur: 'آدھی')),
      StyleOption('cap', LocalizedText('Cap', ur: 'کیپ')),
      StyleOption('sleeveless', LocalizedText('Sleeveless', ur: 'بغیر آستین')),
      StyleOption('bell', LocalizedText('Bell', ur: 'بیل')),
      StyleOption('puff', LocalizedText('Puff', ur: 'پف')),
      StyleOption('bishop', LocalizedText('Bishop', ur: 'بشپ')),
    ],
  );

  static const cuff = StyleGroup(
    'cuff',
    LocalizedText('Cuff', ur: 'کف', ar: 'الكُم', hi: 'कफ'),
    [
      StyleOption('plain', LocalizedText('Plain / Open', ur: 'سادہ')),
      StyleOption('round', LocalizedText('Round cuff', ur: 'گول کف')),
      StyleOption('square', LocalizedText('Square cuff', ur: 'چوکور کف')),
      StyleOption('french', LocalizedText('French (cufflink)', ur: 'فرنچ کف')),
      StyleOption('button', LocalizedText('Button cuff', ur: 'بٹن کف')),
    ],
  );

  static const placket = StyleGroup(
    'placket',
    LocalizedText('Front placket', ur: 'پٹی', ar: 'الفتحة الأمامية'),
    [
      StyleOption('simple', LocalizedText('Simple', ur: 'سادہ پٹی')),
      StyleOption('hidden', LocalizedText('Hidden buttons', ur: 'چھپے بٹن')),
      StyleOption('fancy', LocalizedText('Fancy', ur: 'فینسی پٹی')),
      StyleOption('side', LocalizedText('Side opening', ur: 'سائیڈ پٹی')),
    ],
  );

  static const pocket = StyleGroup(
    'pocket',
    LocalizedText('Pockets', ur: 'جیب', ar: 'الجيوب', hi: 'जेब'),
    [
      StyleOption('none', LocalizedText('No pocket', ur: 'کوئی جیب نہیں')),
      StyleOption('front_one', LocalizedText('One front', ur: 'ایک سامنے')),
      StyleOption('front_two', LocalizedText('Two front', ur: 'دو سامنے')),
      StyleOption('side_one', LocalizedText('One side', ur: 'ایک سائیڈ')),
      StyleOption('side_two', LocalizedText('Two side', ur: 'دو سائیڈ')),
      StyleOption(
        'front_side',
        LocalizedText('Front + side', ur: 'سامنے + سائیڈ'),
      ),
      StyleOption('flap', LocalizedText('Flap', ur: 'فلیپ')),
      StyleOption('welt', LocalizedText('Welt / Jetted', ur: 'ویلٹ')),
    ],
  );

  static const daman = StyleGroup(
    'daman',
    LocalizedText('Daman / Hem', ur: 'دامن', ar: 'الذيل'),
    [
      StyleOption('round', LocalizedText('Round', ur: 'گول')),
      StyleOption('straight', LocalizedText('Straight', ur: 'سیدھا')),
      StyleOption('side_slit', LocalizedText('Side slits', ur: 'چاک')),
      StyleOption('a_line', LocalizedText('A-line', ur: 'اے لائن')),
      StyleOption('kalidar', LocalizedText('Kalidar', ur: 'کلیوں والا')),
    ],
  );

  static const shalwarStyle = StyleGroup(
    'shalwar_style',
    LocalizedText('Shalwar style', ur: 'شلوار ڈیزائن'),
    [
      StyleOption('simple', LocalizedText('Simple shalwar', ur: 'سادہ شلوار')),
      StyleOption('patiala', LocalizedText('Patiala', ur: 'پٹیالہ')),
      StyleOption('dhoti', LocalizedText('Dhoti', ur: 'دھوتی')),
      StyleOption('trouser', LocalizedText('Trouser style', ur: 'ٹراؤزر')),
      StyleOption('churidar', LocalizedText('Churidar', ur: 'چوڑی دار')),
      StyleOption('tulip', LocalizedText('Tulip', ur: 'ٹیولپ')),
    ],
  );

  static const trouserStyle = StyleGroup(
    'trouser_style',
    LocalizedText('Trouser front', ur: 'پینٹ ڈیزائن', ar: 'نمط البنطال'),
    [
      StyleOption('flat', LocalizedText('Flat front', ur: 'سادہ')),
      StyleOption(
        'single_pleat',
        LocalizedText('Single pleat', ur: 'ایک پلیٹ'),
      ),
      StyleOption('double_pleat', LocalizedText('Double pleat', ur: 'دو پلیٹ')),
      StyleOption('elastic', LocalizedText('Elastic waist', ur: 'الاسٹک')),
    ],
  );

  static const trouserFit = StyleGroup(
    'trouser_fit',
    LocalizedText('Leg fit', ur: 'پینٹ فٹنگ', ar: 'قصة الساق'),
    [
      StyleOption('skinny', LocalizedText('Skinny', ur: 'اسکنی')),
      StyleOption('slim', LocalizedText('Slim', ur: 'سلم')),
      StyleOption('straight', LocalizedText('Straight', ur: 'سیدھی')),
      StyleOption('bootcut', LocalizedText('Bootcut', ur: 'بوٹ کٹ')),
      StyleOption('wide', LocalizedText('Wide', ur: 'کھلی')),
    ],
  );

  static const lapel = StyleGroup(
    'lapel',
    LocalizedText('Lapel', ur: 'لیپل', ar: 'طية الصدر'),
    [
      StyleOption('notch', LocalizedText('Notch', ur: 'نوچ')),
      StyleOption('peak', LocalizedText('Peak', ur: 'پیک')),
      StyleOption('shawl', LocalizedText('Shawl', ur: 'شال')),
    ],
  );

  static const buttons = StyleGroup(
    'buttons',
    LocalizedText('Buttons', ur: 'بٹن', ar: 'الأزرار', hi: 'बटन'),
    [
      StyleOption('one', LocalizedText('Single button', ur: 'ایک بٹن')),
      StyleOption('two', LocalizedText('Two buttons', ur: 'دو بٹن')),
      StyleOption('three', LocalizedText('Three buttons', ur: 'تین بٹن')),
      StyleOption(
        'double_breasted',
        LocalizedText('Double-breasted', ur: 'ڈبل بریسٹ'),
      ),
      StyleOption('fabric', LocalizedText('Fabric covered', ur: 'کپڑے والے')),
      StyleOption('metal', LocalizedText('Metal / Fancy', ur: 'فینسی')),
    ],
  );

  static const vent = StyleGroup(
    'vent',
    LocalizedText('Back vent', ur: 'پیچھے چاک', ar: 'الفتحة الخلفية'),
    [
      StyleOption('none', LocalizedText('No vent', ur: 'بغیر چاک')),
      StyleOption('center', LocalizedText('Center vent', ur: 'درمیانی چاک')),
      StyleOption('side', LocalizedText('Side vents', ur: 'سائیڈ چاک')),
    ],
  );

  static const embroidery = StyleGroup(
    'embroidery',
    LocalizedText(
      'Embroidery / Work',
      ur: 'کڑھائی',
      ar: 'التطريز',
      hi: 'कढ़ाई',
    ),
    [
      StyleOption('none', LocalizedText('None', ur: 'کوئی نہیں')),
      StyleOption('thread', LocalizedText('Thread work', ur: 'دھاگے کا کام')),
      StyleOption('zari', LocalizedText('Zari / Tilla', ur: 'زری / تلہ')),
      StyleOption('sequins', LocalizedText('Sequins', ur: 'ستارے')),
      StyleOption('mirror', LocalizedText('Mirror work', ur: 'شیشے کا کام')),
      StyleOption('lace', LocalizedText('Lace', ur: 'لیس')),
      StyleOption(
        'hand',
        LocalizedText('Hand embroidery', ur: 'ہاتھ کی کڑھائی'),
      ),
    ],
  );

  static const lining = StyleGroup(
    'lining',
    LocalizedText('Lining', ur: 'استر', ar: 'البطانة', hi: 'अस्तर'),
    [
      StyleOption('none', LocalizedText('No lining', ur: 'بغیر استر')),
      StyleOption('half', LocalizedText('Half lining', ur: 'آدھا استر')),
      StyleOption('full', LocalizedText('Full lining', ur: 'پورا استر')),
    ],
  );

  static const List<StyleGroup> all = [
    collar,
    neckline,
    placket,
    sleeve,
    cuff,
    pocket,
    daman,
    buttons,
    lapel,
    vent,
    lining,
    shalwarStyle,
    trouserStyle,
    trouserFit,
    embroidery,
  ];

  static final Map<String, StyleGroup> byKey = {
    for (final group in all) group.key: group,
  };
}
