/// English YOLO labels → Arabic display (keep in sync with Django `SKIN_LABEL_AR`).
const Map<String, String> skinClassNameAr = {
  'Normal Skin': 'بشرة طبيعية',
  'Acne': 'حب الشباب',
  'Rosacea': 'الوردية',
  'Hemangioma': 'ورم وعائي',
  'Tungiasis': 'داء الرمل',
  'Impetigo': 'قوباء',
  'Molluscum': 'الحلأ المعدي',
  'Lupus': 'الذئبة الجلدية',
  'Lichen Planus': 'الحزاز المسطح',
  'Psoriasis': 'الصدفية',
  'Nevi': 'وحمة',
  'Basal Cell Carcinoma': 'سرطان الخلايا القاعدية',
  'Melasma': 'الكلف',
  'Vitiligo': 'البهاق',
  'Herpes': 'الهربس',
  'Alopecia': 'تساقط الشعر / الثعلبة',
  'Contact Dermatitis': 'التهاب الجلد التماسي',
  'Tinea': 'الفطريات السطحية / السعفة',
  'Seborrheic Keratosis': 'الكيراتوز الدهني',
  'Atopic Dermatitis': 'التهاب الجلد التأتبي',
  'No detection': 'لا يوجد اكتشاف',
};

/// Localized primary class title for history cards.
String localizedSkinClassName(String? englishLabel, {required bool isArabic}) {
  if (englishLabel == null || englishLabel.isEmpty) return '';
  if (isArabic) {
    return skinClassNameAr[englishLabel] ?? englishLabel;
  }
  return englishLabel;
}
