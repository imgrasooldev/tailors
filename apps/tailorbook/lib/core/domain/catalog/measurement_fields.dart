import 'package:equatable/equatable.dart';

import 'localized_text.dart';

/// Where on the body a measurement is taken. Drives grouping in the editor
/// and the highlight on the body diagram.
enum BodyRegion { neck, torso, arm, waist, leg, length, other }

/// One measurement a tailor can take, e.g. "Chest" or "Shalwar bottom".
class MeasurementField extends Equatable {
  const new(this.key, this.name, this.region, {this.hint});

  /// Stable id stored in the database. Never rename a key once shipped.
  final String key;
  final LocalizedText name;
  final BodyRegion region;

  /// How to take it, shown under the field.
  final LocalizedText? hint;

  /// Custom fields made by the user start with this prefix.
  static const customPrefix = 'custom.';
  bool get isCustom => key.startsWith(customPrefix);

  @override
  List<Object?> get props => [key, name, region, hint];
}

/// Every built-in measurement field. Garments pick theirs from this list by
/// key; users can add custom fields on top.
abstract final class MeasurementFields {
  static const neck = MeasurementField(
    'neck',
    LocalizedText('Neck / Collar', ur: 'گلا / کالر', ar: 'الرقبة', hi: 'गला'),
    BodyRegion.neck,
    hint: LocalizedText('Around the base of the neck, one finger loose'),
  );
  static const shoulder = MeasurementField(
    'shoulder',
    LocalizedText('Shoulder', ur: 'تیرا', ar: 'الكتف', hi: 'कंधा'),
    BodyRegion.torso,
    hint: LocalizedText('Shoulder tip to shoulder tip across the back'),
  );
  static const chest = MeasurementField(
    'chest',
    LocalizedText('Chest', ur: 'چھاتی', ar: 'الصدر', hi: 'छाती'),
    BodyRegion.torso,
    hint: LocalizedText('Fullest part of the chest, under the arms'),
  );
  static const bust = MeasurementField(
    'bust',
    LocalizedText('Bust', ur: 'سینہ', ar: 'الصدر', hi: 'बस्ट'),
    BodyRegion.torso,
    hint: LocalizedText('Fullest part of the bust'),
  );
  static const underBust = MeasurementField(
    'under_bust',
    LocalizedText('Under bust', ur: 'سینے کے نیچے', ar: 'تحت الصدر'),
    BodyRegion.torso,
  );
  static const upperWaist = MeasurementField(
    'upper_waist',
    LocalizedText('Upper waist', ur: 'اوپری کمر', ar: 'الخصر العلوي'),
    BodyRegion.waist,
  );
  static const waist = MeasurementField(
    'waist',
    LocalizedText('Waist', ur: 'کمر', ar: 'الخصر', hi: 'कमर'),
    BodyRegion.waist,
    hint: LocalizedText('Natural waistline, above the navel'),
  );
  static const belly = MeasurementField(
    'belly',
    LocalizedText('Belly / Stomach', ur: 'پیٹ', ar: 'البطن', hi: 'पेट'),
    BodyRegion.waist,
  );
  static const hip = MeasurementField(
    'hip',
    LocalizedText('Hip / Seat', ur: 'ہپ / گھیر', ar: 'الورك', hi: 'हिप'),
    BodyRegion.waist,
    hint: LocalizedText('Fullest part of the seat'),
  );
  static const armhole = MeasurementField(
    'armhole',
    LocalizedText(
      'Armhole',
      ur: 'بغل / آرم ہول',
      ar: 'فتحة الإبط',
      hi: 'आर्महोल',
    ),
    BodyRegion.arm,
  );
  static const sleeveLength = MeasurementField(
    'sleeve_length',
    LocalizedText(
      'Sleeve length',
      ur: 'آستین لمبائی',
      ar: 'طول الكم',
      hi: 'आस्तीन',
    ),
    BodyRegion.arm,
    hint: LocalizedText('Shoulder point to wrist'),
  );
  static const bicep = MeasurementField(
    'bicep',
    LocalizedText('Bicep / Mori', ur: 'ڈولہ', ar: 'العضد', hi: 'बाजू'),
    BodyRegion.arm,
  );
  static const elbow = MeasurementField(
    'elbow',
    LocalizedText('Elbow', ur: 'کہنی', ar: 'الكوع', hi: 'कोहनी'),
    BodyRegion.arm,
  );
  static const wrist = MeasurementField(
    'wrist',
    LocalizedText('Wrist / Cuff', ur: 'کف / کلائی', ar: 'المعصم', hi: 'कलाई'),
    BodyRegion.arm,
  );
  static const shirtLength = MeasurementField(
    'shirt_length',
    LocalizedText('Length', ur: 'لمبائی', ar: 'الطول', hi: 'लंबाई'),
    BodyRegion.length,
    hint: LocalizedText('Shoulder high point to the hem'),
  );
  static const frontLength = MeasurementField(
    'front_length',
    LocalizedText('Front length', ur: 'اگلی لمبائی', ar: 'الطول الأمامي'),
    BodyRegion.length,
  );
  static const backLength = MeasurementField(
    'back_length',
    LocalizedText('Back length', ur: 'پچھلی لمبائی', ar: 'الطول الخلفي'),
    BodyRegion.length,
  );
  static const fullLength = MeasurementField(
    'full_length',
    LocalizedText(
      'Full length',
      ur: 'پوری لمبائی',
      ar: 'الطول الكامل',
      hi: 'पूरी लंबाई',
    ),
    BodyRegion.length,
    hint: LocalizedText('Shoulder to floor (or desired hem)'),
  );
  static const daman = MeasurementField(
    'daman',
    LocalizedText(
      'Daman / Hem width',
      ur: 'دامن / گھیرا',
      ar: 'عرض الذيل',
      hi: 'घेरा',
    ),
    BodyRegion.length,
  );
  static const frontNeckDepth = MeasurementField(
    'front_neck_depth',
    LocalizedText(
      'Front neck depth',
      ur: 'آگے گلے کی گہرائی',
      ar: 'عمق الرقبة الأمامي',
    ),
    BodyRegion.neck,
  );
  static const backNeckDepth = MeasurementField(
    'back_neck_depth',
    LocalizedText(
      'Back neck depth',
      ur: 'پیچھے گلے کی گہرائی',
      ar: 'عمق الرقبة الخلفي',
    ),
    BodyRegion.neck,
  );
  static const shoulderToBust = MeasurementField(
    'shoulder_to_bust',
    LocalizedText('Shoulder to bust point', ur: 'تیرا سے سینہ'),
    BodyRegion.torso,
  );
  static const blouseLength = MeasurementField(
    'blouse_length',
    LocalizedText('Blouse length', ur: 'بلاؤز لمبائی', hi: 'ब्लाउज़ लंबाई'),
    BodyRegion.length,
  );
  // Lower body
  static const trouserLength = MeasurementField(
    'trouser_length',
    LocalizedText(
      'Trouser / Shalwar length',
      ur: 'شلوار / پاجامہ لمبائی',
      ar: 'طول البنطال',
      hi: 'पैंट लंबाई',
    ),
    BodyRegion.leg,
    hint: LocalizedText('Waist to ankle (outseam)'),
  );
  static const inseam = MeasurementField(
    'inseam',
    LocalizedText(
      'Inseam',
      ur: 'اندرونی لمبائی',
      ar: 'الدرزة الداخلية',
      hi: 'इनसीम',
    ),
    BodyRegion.leg,
  );
  static const thigh = MeasurementField(
    'thigh',
    LocalizedText('Thigh', ur: 'ران', ar: 'الفخذ', hi: 'जांघ'),
    BodyRegion.leg,
  );
  static const knee = MeasurementField(
    'knee',
    LocalizedText('Knee', ur: 'گھٹنا', ar: 'الركبة', hi: 'घुटना'),
    BodyRegion.leg,
  );
  static const calf = MeasurementField(
    'calf',
    LocalizedText('Calf', ur: 'پنڈلی', ar: 'بطة الساق', hi: 'पिंडली'),
    BodyRegion.leg,
  );
  static const bottom = MeasurementField(
    'bottom',
    LocalizedText(
      'Bottom / Pancha',
      ur: 'پائنچہ',
      ar: 'فتحة الساق',
      hi: 'मोहरी',
    ),
    BodyRegion.leg,
  );
  static const frontRise = MeasurementField(
    'front_rise',
    LocalizedText('Front rise', ur: 'آگے کا رائز', ar: 'الارتفاع الأمامي'),
    BodyRegion.leg,
  );
  static const backRise = MeasurementField(
    'back_rise',
    LocalizedText('Back rise', ur: 'پیچھے کا رائز', ar: 'الارتفاع الخلفي'),
    BodyRegion.leg,
  );
  static const shalwarGhair = MeasurementField(
    'shalwar_ghair',
    LocalizedText('Shalwar ghair (width)', ur: 'شلوار گھیر'),
    BodyRegion.leg,
  );
  static const asan = MeasurementField(
    'asan',
    LocalizedText('Asan / Crotch', ur: 'آسن'),
    BodyRegion.leg,
  );
  static const skirtLength = MeasurementField(
    'skirt_length',
    LocalizedText(
      'Skirt / Lehenga length',
      ur: 'لہنگا / اسکرٹ لمبائی',
      hi: 'लहंगा लंबाई',
    ),
    BodyRegion.leg,
  );
  static const jacketLength = MeasurementField(
    'jacket_length',
    LocalizedText('Jacket / Coat length', ur: 'کوٹ لمبائی', ar: 'طول السترة'),
    BodyRegion.length,
  );
  static const crossBack = MeasurementField(
    'cross_back',
    LocalizedText('Cross back', ur: 'پیچھے چوڑائی', ar: 'عرض الظهر'),
    BodyRegion.torso,
  );
  static const crossFront = MeasurementField(
    'cross_front',
    LocalizedText('Cross front', ur: 'آگے چوڑائی', ar: 'عرض الأمام'),
    BodyRegion.torso,
  );
  static const head = MeasurementField(
    'head',
    LocalizedText('Head', ur: 'سر', ar: 'الرأس'),
    BodyRegion.other,
  );
  static const height = MeasurementField(
    'height',
    LocalizedText('Height', ur: 'قد', ar: 'الطول الكلي', hi: 'ऊंचाई'),
    BodyRegion.other,
  );

  static const List<MeasurementField> all = [
    neck,
    frontNeckDepth,
    backNeckDepth,
    shoulder,
    crossBack,
    crossFront,
    chest,
    bust,
    underBust,
    shoulderToBust,
    upperWaist,
    waist,
    belly,
    hip,
    armhole,
    sleeveLength,
    bicep,
    elbow,
    wrist,
    shirtLength,
    frontLength,
    backLength,
    blouseLength,
    jacketLength,
    fullLength,
    daman,
    trouserLength,
    inseam,
    thigh,
    knee,
    calf,
    bottom,
    frontRise,
    backRise,
    shalwarGhair,
    asan,
    skirtLength,
    head,
    height,
  ];

  static final Map<String, MeasurementField> byKey = {
    for (final field in all) field.key: field,
  };
}
