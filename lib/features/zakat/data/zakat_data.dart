class ZakatInfo {
  final String title;
  final String content;
  final String icon;
  final String? subcategory;

  const ZakatInfo({
    required this.title,
    required this.content,
    required this.icon,
    this.subcategory,
  });
}

class ZakatData {
  static const String differenceTitle = 'الفرق بين الزكاة والصدقة';
  static const String differenceContent = '''
الزكاة:
• فرض من فروض الإسلام (الركن الثالث).
• لها نصاب محدد ومقدار معلوم (مثل 2.5% من المال).
• لها وقت محدد لإخراجها (حولان الحول أو وقت الحصاد).
• لها مصارف محددة ذكرها الله في القرآن (8 مصارف).
• يمنع الله إخراجها لغير المستحقين.

الصدقة:
• تطوع وليست فرضاً (مستحبة).
• لا نصاب لها ولا مقدار محدد (القليل والكثير مقبول).
• لا وقت محدد لها (تجوز في أي وقت).
• تجوز لأي شخص (فقير، غني، قريب، حيوان، حتى الابتسامة).
• أوسع نطاقاً وتشمل المال، الجهد، الوقت، والكلمة الطيبة.
''';

  static const List<ZakatInfo> zakatTypes = [
    // زكاة المال
    ZakatInfo(
      title: 'زكاة المال (النقود)',
      content: 'تجب في النقود (الذهب، الفضة، العملات) إذا بلغت النصاب (85 جرام ذهب أو 595 جرام فضة) وحال عليها الحول. المقدار: 2.5%.',
      icon: '💰',
      subcategory: 'للمال',
    ),
    ZakatInfo(
      title: 'زكاة الذهب والفضة',
      content: 'الذهب: النصاب 85 جرام، الفضة: النصاب 595 جرام. يُخرج 2.5% من القيمة إذا حال عليها الحول.',
      icon: '🥇',
      subcategory: 'للمال',
    ),
    ZakatInfo(
      title: 'زكاة عروض التجارة',
      content: 'تجب في البضائع المعدة للبيع. تُقوّم مع الأرباح عند الحول وتُخرج 2.5% من القيمة الإجمالية.',
      icon: '🏪',
      subcategory: 'للمال',
    ),
    ZakatInfo(
      title: 'زكاة الأسهم والسندات',
      content: 'تُزكّى الأسهم حسب نوع النشاط. أسهم الشركات التجارية: 2.5% من القيمة السوقية. الأسهم المنتجة (عقارات، مصانع): زكاة الأرباح فقط.',
      icon: '',
      subcategory: 'للمال',
    ),
    
    // زكاة الفطر
    ZakatInfo(
      title: 'زكاة الفطر عن النفس',
      content: 'تجب على كل مسلم (صغير/كبير، ذكر/أنثى) قبل صلاة العيد. المقدار: صاع (حوالي 2.5-3 كجم) من قوت البلد.',
      icon: '🌾',
      subcategory: 'للشخص',
    ),
    ZakatInfo(
      title: 'زكاة الفطر عن الزوجة',
      content: 'تجب على الزوج أن يخرج زكاة الفطر عن زوجته، ويجوز للزوجة أن تخرج عن نفسها بإذن زوجها.',
      icon: '‍👩‍',
      subcategory: 'للشخص',
    ),
    ZakatInfo(
      title: 'زكاة الفطر عن الأولاد',
      content: 'تجب على الأب إخراج زكاة الفطر عن أولاده القاصرين. أما البالغون فيخرجون عن أنفسهم.',
      icon: '👶',
      subcategory: 'للشخص',
    ),
    ZakatInfo(
      title: 'زكاة الفطر عن الخادم',
      content: 'اختلف العلماء: فمنهم من أوجبها على من يمونه، ومنهم من قال يخرجها الخادم عن نفسه.',
      icon: '🤵',
      subcategory: 'للشخص',
    ),
    
    // زكاة الزروع
    ZakatInfo(
      title: 'زكاة الزروع والثمار',
      content: 'تجب في الحبوب والثمار (القمح، الشعير، الأرز، التمور) إذا بلغت 5 أوسق (653 كجم). 10% إن سقيت بالمطر، 5% إن سقيت بكلفة.',
      icon: '',
      subcategory: 'للأرض',
    ),
    ZakatInfo(
      title: 'زكاة العسل',
      content: 'اختلف العلماء فيها. والراجح: لا زكاة فيه عند بعض العلماء، وقيل: 10% إذا بلغ النصاب.',
      icon: '',
      subcategory: 'للأرض',
    ),
    
    // زكاة الأنعام
    ZakatInfo(
      title: 'زكاة الإبل',
      content: 'النصاب: 5 إبل فأكثر. من 5-9: شاة، من 10-14: شاتان، من 15-19: 3 شياه، من 20-24: 4 شياه، من 25-35: بنت مخاض...',
      icon: '',
      subcategory: 'للأنعام',
    ),
    ZakatInfo(
      title: 'زكاة البقر',
      content: 'النصاب: 30 بقرة فأكثر. من 30-39: تبيع، من 40-59: مسنة، من 60-69: تبيعان...',
      icon: '🐄',
      subcategory: 'للأنعام',
    ),
    ZakatInfo(
      title: 'زكاة الغنم',
      content: 'النصاب: 40 شاة فأكثر. من 40-120: شاة، من 121-200: شاتان، من 201-300: 3 شياه، ومن 301: في كل مائة شاة.',
      icon: '🐑',
      subcategory: 'للأنعام',
    ),
    
    // زكاة المعادن
    ZakatInfo(
      title: 'زكاة الركاز (الكنوز)',
      content: 'ما وُجد من كنز مدفون من عهد الجاهلية، يُخرج خمسه (20%) فوراً دون اشتراط النصاب أو الحول.',
      icon: '⛏️',
      subcategory: 'للمعادن',
    ),
    ZakatInfo(
      title: 'زكاة المعادن',
      content: 'ما يُستخرج من باطن الأرض (الذهب، الفضة، النفط، الغاز). يُخرج 2.5% من صافي الربح.',
      icon: '💎',
      subcategory: 'للمعادن',
    ),
    
    // زكاة الديون
    ZakatInfo(
      title: 'زكاة الدين على الغير',
      content: 'إن كان الدين مرجوّ الأداء (مضمون) يُزكّى كل عام. وإن كان غير مرجوّ (مماطل) يُزكّى عند القبض لسنة واحدة.',
      icon: '💳',
      subcategory: 'للديون',
    ),
    ZakatInfo(
      title: 'زكاة الدين على النفس',
      content: 'يُخصم الدين من المال قبل حساب الزكاة. فإن بقي المال أقل من النصاب، لا زكاة فيه.',
      icon: '📉',
      subcategory: 'للديون',
    ),
    
    // زكاة المرأة
    ZakatInfo(
      title: 'زكاة مال المرأة',
      content: 'المرأة تخرج زكاة مالها بنفسها، ولا يجب على زوجها إخراج زكاة مالها إلا بإذنها أو إذا وكّلته.',
      icon: '👩',
      subcategory: 'للشخص',
    ),
    ZakatInfo(
      title: 'زكاة الحلي',
      content: 'الذهب والفضة المُعدّ للزينة: اختلف العلماء. الراجح: يجب فيه الزكاة إذا بلغ النصاب.',
      icon: '💍',
      subcategory: 'للمال',
    ),
    
    // زكاة المتوفى
    ZakatInfo(
      title: 'زكاة المتوفى (الواجبة)',
      content: 'إذا توفي وعليه زكاة، تُخرج من تركته قبل تقسيم الميراث. فإن لم تُخرج، يأثم الورثة وعليهم إخراجها.',
      icon: '🕋',
      subcategory: 'للمتوفى',
    ),
    ZakatInfo(
      title: 'إخراج الزكاة عن المتوفى',
      content: 'يجوز للورثة إخراج زكاة المتوفى من ماله قبل القسمة، ويجوز لهم التبرع بإخراجها من مالهم.',
      icon: '🤲',
      subcategory: 'للمتوفى',
    ),
    ZakatInfo(
      title: 'زكاة الفطر عن المتوفى',
      content: 'لا تجب زكاة الفطر عن المتوفى الذي مات قبل غروب شمس يوم العيد. فإن مات بعد الغروب، تُخرج عنه.',
      icon: '🌅',
      subcategory: 'للمتوفى',
    ),
  ];

  static const List<ZakatInfo> sadaqahTypes = [
    // الصدقات المالية
    ZakatInfo(
      title: 'الصدقة المالية',
      content: 'بذل المال للفقراء والمساكين، ودعم المشاريع الخيرية، وكفالة الأيتام، وإطعام الطعام.',
      icon: '💵',
      subcategory: 'مالية',
    ),
    ZakatInfo(
      title: 'الصدقة عن الحي',
      content: 'تجوز الصدقة عن الشخص الحي، وينتفع بها ويدعو له المتصدق عليه.',
      icon: '',
      subcategory: 'عن الغير',
    ),
    ZakatInfo(
      title: 'الصدقة عن المتوفى',
      content: 'تصل الصدقة إلى المتوفى وينتفع بها. قال : "إذا مات الإنسان انقطع عمله إلا من ثلاثة: صدقة جارية..."',
      icon: '🕊️',
      subcategory: 'عن المتوفى',
    ),
    ZakatInfo(
      title: 'الصدقة عن الوالدين',
      content: 'من أفضل الصدقات: الصدقة عن الوالدين المتوفيين، فإنها تصل إليهم وينتفعان بها.',
      icon: '👨‍👩👧‍👦',
      subcategory: 'عن المتوفى',
    ),
    
    // الصدقة الجارية
    ZakatInfo(
      title: 'الصدقة الجارية (وقف)',
      content: 'عمل يستمر نفعه بعد الموت: بناء مسجد، بئر ماء، مدرسة، مستشفى، طباعة كتب.',
      icon: '♾️',
      subcategory: 'جارية',
    ),
    ZakatInfo(
      title: 'وقف القرآن',
      content: 'طباعة المصاحف وتوزيعها، أو وقف مصحف في المسجد، من أعظم الصدقات الجارية.',
      icon: '',
      subcategory: 'جارية',
    ),
    ZakatInfo(
      title: 'وقف العلم النافع',
      content: 'تأليف كتاب، تدريس علم، فتح قناة تعليمية، أو أي علم ينتفع به الناس.',
      icon: '📚',
      subcategory: 'جارية',
    ),
    ZakatInfo(
      title: 'زراعة الأشجار',
      content: 'قال : "ما من مسلم يغرس غرساً أو يزرع زرعاً فيأكل منه طير أو إنسان أو بهيمة إلا كان له به صدقة".',
      icon: '🌳',
      subcategory: 'جارية',
    ),
    
    // صدقات الجسد
    ZakatInfo(
      title: 'صدقة الجسد (العمل)',
      content: 'المساعدة في حمل الأغراض، إزالة الأذى عن الطريق، التطوع في الأعمال الخيرية.',
      icon: '🤝',
      subcategory: 'بدنية',
    ),
    ZakatInfo(
      title: 'صدقة الكلمة',
      content: 'قال ﷺ: "الكلمة الطيبة صدقة". الأمر بالمعروف، النهي عن المنكر، النصيحة.',
      icon: '💬',
      subcategory: 'بدنية',
    ),
    ZakatInfo(
      title: 'صدقة الوجه (التبسم)',
      content: 'قال ﷺ: "تبسمك في وجه أخيك صدقة". البشاشة والوجه الطلق صدقة.',
      icon: '😊',
      subcategory: 'بدنية',
    ),
    ZakatInfo(
      title: 'صدقة المشي',
      content: 'المشي إلى الصلاة، زيارة المريض، حضور مجالس العلم، كلها صدقات.',
      icon: '🚶',
      subcategory: 'بدنية',
    ),
    
    // الكفارات وال fidelities
    ZakatInfo(
      title: 'كفارة اليمين',
      content: 'من حلف يميناً وحنث، فعليه كفارة: إطعام 10 مساكين، أو كسوتهم، أو تحرير رقبة، فإن لم يجد فصيام 3 أيام.',
      icon: '🤐',
      subcategory: 'كفارات',
    ),
    ZakatInfo(
      title: 'كفارة الظهار',
      content: 'من ظاهر من زوجته (قال لها: أنت عليّ كظهر أمي)، فعليه: عتق رقبة، فإن لم يجد فصيام شهرين متتابعين.',
      icon: '🙏',
      subcategory: 'كفارات',
    ),
    ZakatInfo(
      title: 'كفارة القتل الخطأ',
      content: 'عتق رقبة مؤمنة، فإن لم يجد فصيام شهرين متتابعين، مع الدية لأهل المقتول.',
      icon: '⚖️',
      subcategory: 'كفارات',
    ),
    ZakatInfo(
      title: 'فدية الصيام',
      content: 'من عجز عن الصيام لكبر أو مرض لا يُرجى برؤه، يطعم عن كل يوم مسكيناً.',
      icon: '️',
      subcategory: 'كفارات',
    ),
    ZakatInfo(
      title: 'فدية الحج',
      content: 'من أحصر أو مرض في الحج، عليه الفدية: ذبح شاة، أو صيام 3 أيام، أو إطعام 6 مساكين.',
      icon: '🕋',
      subcategory: 'كفارات',
    ),
    
    // صدقات متنوعة
    ZakatInfo(
      title: 'صدقة السر',
      content: 'قال تعالى: "وإن تُخفوها وتؤتوها الفقراء فهو خير لكم". الصدقة الخفية أفضل من العلنية.',
      icon: '',
      subcategory: 'متنوعة',
    ),
    ZakatInfo(
      title: 'صدقة العلانية',
      content: 'تجوز إذا كان فيها مصلحة (كالتشجيع على الصدقة)، لكن الإخفاء أفضل.',
      icon: '☀️',
      subcategory: 'متنوعة',
    ),
    ZakatInfo(
      title: 'صدقة المريض',
      content: 'المريض تصح صدقته، وتقبل منه، وينتفع بها وإن كان على فراش المرض.',
      icon: '',
      subcategory: 'متنوعة',
    ),
    ZakatInfo(
      title: 'صدقة الطفل',
      content: 'تصح صدقة الطفل المميز بإذن وليه، وينتفع بها.',
      icon: '🧒',
      subcategory: 'متنوعة',
    ),
  ];

  static List<ZakatInfo> getZakatByCategory(String category) {
    return zakatTypes.where((z) => z.subcategory == category).toList();
  }

  static List<ZakatInfo> getSadaqahByCategory(String category) {
    return sadaqahTypes.where((s) => s.subcategory == category).toList();
  }

  static List<String> getZakatCategories() {
    return zakatTypes.map((z) => z.subcategory!).toSet().toList();
  }

  static List<String> getSadaqahCategories() {
    return sadaqahTypes.map((s) => s.subcategory!).toSet().toList();
  }
}

/// Seeded defaults for the admin-editable `zakat` collection.
List<Map<String, String>> zakatDefaultMaps() {
  final items = <Map<String, String>>[
    <String, String>{
      'id': 'zakat_difference',
      'kind': 'difference',
      'title': ZakatData.differenceTitle,
      'content': ZakatData.differenceContent,
      'icon': '⚖️',
      'subcategory': '',
    },
  ];
  for (var i = 0; i < ZakatData.zakatTypes.length; i++) {
    final z = ZakatData.zakatTypes[i];
    items.add({
      'id': 'zakat_$i',
      'kind': 'zakat',
      'title': z.title,
      'content': z.content,
      'icon': z.icon,
      'subcategory': z.subcategory ?? '',
    });
  }
  for (var i = 0; i < ZakatData.sadaqahTypes.length; i++) {
    final s = ZakatData.sadaqahTypes[i];
    items.add({
      'id': 'sadaqah_$i',
      'kind': 'sadaqah',
      'title': s.title,
      'content': s.content,
      'icon': s.icon,
      'subcategory': s.subcategory ?? '',
    });
  }
  return items;
}
