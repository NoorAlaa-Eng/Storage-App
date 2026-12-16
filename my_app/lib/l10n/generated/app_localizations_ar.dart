// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'ستورهاوس';

  @override
  String get appTagline => 'كل شيء في مكانه.';

  @override
  String get loginWelcomeBack => 'مرحباً بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول لاستعراض مخزنك.';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get usernameHint => 'أدخل اسم المستخدم';

  @override
  String get usernameRequired => 'أدخل اسم المستخدم';

  @override
  String get password => 'كلمة المرور';

  @override
  String get passwordHint => 'أدخل كلمة المرور';

  @override
  String get passwordRequired => 'أدخل كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get wrongPassword => 'كلمة المرور غير صحيحة.';

  @override
  String get demoAccess => 'وصول تجريبي';

  @override
  String demoHint(String password) {
    return 'استخدم أي اسم مستخدم وكلمة المرور $password. ستبقى مسجلاً للدخول.';
  }

  @override
  String get accountMenu => 'قائمة الحساب';

  @override
  String get activityLog => 'سجل النشاط';

  @override
  String get manageUsers => 'إدارة المستخدمين';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get logOut => 'تسجيل الخروج';

  @override
  String get addItemTooltip => 'إضافة عنصر';

  @override
  String get settingsSubtitle => 'خصّص مساحة العمل والإعدادات الافتراضية.';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsTheme => 'السمة';

  @override
  String get themeSystem => 'تلقائي';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get languageSystem => 'لغة الجهاز';

  @override
  String get languageEnglish => 'الإنجليزية';

  @override
  String get languageArabic => 'العربية';

  @override
  String get settingsDefaults => 'إعدادات المخزون الافتراضية';

  @override
  String get settingsLowStock => 'حد المخزون المنخفض الافتراضي';

  @override
  String get settingsLowStockHint =>
      'مستوى إعادة الطلب المقترح للعناصر الجديدة.';

  @override
  String get settingsExpiryWindow => 'نافذة تنبيه انتهاء الصلاحية (أيام)';

  @override
  String get settingsExpiryWindowHint =>
      'تُستخدم لتنبيهات قرب الانتهاء وصفحة الصلاحية.';

  @override
  String get settingsDefaultUnit => 'وحدة القياس الافتراضية';

  @override
  String get settingsSaved => 'تم حفظ الإعدادات';

  @override
  String get settingsSaveError => 'تعذر حفظ الإعدادات.';

  @override
  String get sessionLoadError => 'تعذر تحميل جلستك المحفوظة.';

  @override
  String get tryAgain => 'إعادة المحاولة';

  @override
  String get navOverview => 'نظرة عامة';

  @override
  String get navStorage => 'المخزون';

  @override
  String get navLocations => 'المواقع';

  @override
  String get navMovements => 'الحركات';

  @override
  String get navCounts => 'الجرد';

  @override
  String get navReports => 'التقارير';

  @override
  String get overviewTitle => 'لوحة تحكم المستودع';

  @override
  String get overviewSubtitle => 'عرض حي للمخزون والقيمة والنشاط.';

  @override
  String get metricItems => 'العناصر';

  @override
  String get metricTotalUnits => 'إجمالي الوحدات';

  @override
  String get metricStockValue => 'قيمة المخزون';

  @override
  String get metricLowStock => 'مخزون منخفض';

  @override
  String get metricExpiringSoon => 'قارب على الانتهاء';

  @override
  String get metricTodayIn => 'الوارد اليوم';

  @override
  String get metricTodayOut => 'الصادر اليوم';

  @override
  String get reviewExpiryAlerts => 'مراجعة تنبيهات الصلاحية';

  @override
  String get lowStockHeading => 'مخزون منخفض';

  @override
  String lowStockItemCount(int count) {
    return '$count عنصر';
  }

  @override
  String lowStockSubtitle(int stock, String unit, int min) {
    return 'متبقي $stock $unit · إعادة الطلب عند $min';
  }

  @override
  String get receive => 'استلام';

  @override
  String get recentlyAdded => 'أُضيفت مؤخراً';

  @override
  String get seeAll => 'عرض الكل';

  @override
  String get byCategory => 'حسب الفئة';

  @override
  String get byCategoryEmpty => 'ستظهر الفئات عند إضافة العناصر.';

  @override
  String get byLocation => 'حسب الموقع';

  @override
  String get byLocationEmpty => 'ستظهر مواقع المخزون عند استلام المخزون.';

  @override
  String categoryChip(String category, int count) {
    return '$category · $count';
  }

  @override
  String locationChip(String location, int quantity) {
    return '$location · $quantity وحدة';
  }

  @override
  String get recentMovements => 'آخر الحركات';

  @override
  String get recentMovementsEmpty =>
      'سيظهر نشاط المخزون هنا عند تسجيل الحركات.';

  @override
  String get storageTitle => 'داخل مخزنك';

  @override
  String get storageSubtitle => 'تصفّح عناصرك وحدّث بياناتها.';

  @override
  String get searchItems => 'البحث في العناصر';

  @override
  String get searchItemsHint => 'ابحث بالاسم أو الفئة أو الموقع أو الملاحظات';

  @override
  String get clearSearch => 'مسح البحث';

  @override
  String get allItems => 'كل العناصر';

  @override
  String itemCount(int count) {
    return '$count عنصر';
  }

  @override
  String get sortItems => 'ترتيب العناصر';

  @override
  String get sortNewest => 'الأحدث';

  @override
  String get sortName => 'الاسم أ–ي';

  @override
  String get sortQuantity => 'الكمية';

  @override
  String get itemLowStock => 'مخزون منخفض';

  @override
  String deleteItemTitle(String name) {
    return 'حذف $name؟';
  }

  @override
  String get deleteItemMessage => 'يمكنك التراجع من الرسالة التالية.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String editItemTooltip(String name) {
    return 'تعديل $name';
  }

  @override
  String get tapForDetails => 'اضغط لعرض التفاصيل.';

  @override
  String get tapForDetailsSwipe => 'اضغط للتفاصيل. اسحب يساراً للحذف.';

  @override
  String itemSemantics(
    String name,
    int stock,
    String unit,
    String category,
    String location,
  ) {
    return 'العنصر $name، المخزون الحالي $stock $unit، الفئة $category، الموقع $location.';
  }

  @override
  String get emptyNoMatchTitle => 'لا توجد عناصر مطابقة';

  @override
  String get emptyNoMatchBody => 'جرّب اسماً أو فئة أو موقعاً آخر.';

  @override
  String get emptyNoItemsTitle => 'لا يوجد شيء في المخزن بعد';

  @override
  String get emptyNoItemsBody => 'أضف أول عنصر لبدء التتبع.';

  @override
  String get emptyAddFirstItem => 'أضف أول عنصر';

  @override
  String get unitPiece => 'قطعة';

  @override
  String get unitBox => 'صندوق';

  @override
  String get unitCarton => 'كرتون';

  @override
  String get unitPallet => 'منصة';

  @override
  String get unitKilogram => 'كيلوغرام (كغ)';

  @override
  String get unitLiter => 'لتر';

  @override
  String get movementOpeningBalance => 'رصيد افتتاحي';

  @override
  String get movementIn => 'وارد';

  @override
  String get movementOut => 'صادر';

  @override
  String get movementTransfer => 'تحويل';

  @override
  String get movementAdjustment => 'تسوية';

  @override
  String get levelWarehouse => 'مستودع';

  @override
  String get levelZone => 'منطقة';

  @override
  String get levelAisle => 'ممر';

  @override
  String get levelShelf => 'رف';

  @override
  String get levelBin => 'حاوية';

  @override
  String get roleAdmin => 'مسؤول';

  @override
  String get roleManager => 'مدير';

  @override
  String get roleStorekeeper => 'أمين مخزن';

  @override
  String get roleViewer => 'مشاهد';

  @override
  String get categoryGeneral => 'عام';

  @override
  String get categoryElectronics => 'إلكترونيات';

  @override
  String get categoryFurniture => 'أثاث';

  @override
  String get categoryTools => 'أدوات';

  @override
  String get categoryClothing => 'ملابس';

  @override
  String get categoryDocuments => 'مستندات';

  @override
  String get categoryOther => 'أخرى';

  @override
  String get categoryAll => 'الكل';

  @override
  String get partySupplier => 'مورد';

  @override
  String get partyCustomer => 'عميل';

  @override
  String get reportsTitle => 'التقارير';

  @override
  String get reportsSubtitle =>
      'راجع المخزون الحالي وقيمة المخزون وحركات المخزون وتقارير الصلاحية.';

  @override
  String get reportLabel => 'التقرير';

  @override
  String get reportNoOut => 'بلا صادر خلال';

  @override
  String get reportExpiryWindow => 'نافذة الصلاحية';

  @override
  String get exportExcel => 'تصدير Excel';

  @override
  String get exportPdf => 'تصدير PDF';

  @override
  String reportRows(int count) {
    return '$count صف';
  }

  @override
  String get reportEmpty => 'لا توجد سجلات مطابقة لهذا التقرير.';

  @override
  String daysCount(int days) {
    return '$days يوماً';
  }

  @override
  String get reportStockByItem => 'المخزون الحالي حسب العنصر';

  @override
  String get reportStockByLocation => 'المخزون الحالي حسب الموقع';

  @override
  String get reportStockValue => 'قيمة المخزون حسب الفئة';

  @override
  String get reportMovements => 'الحركات حسب الفترة الزمنية';

  @override
  String get reportSlowMoving => 'المخزون بطيء الحركة والراكد';

  @override
  String get reportLowStock => 'المخزون المنخفض';

  @override
  String get reportExpiring => 'المخزون القارب على الانتهاء';

  @override
  String get shareUnavailable => 'مشاركة الملفات غير متاحة على هذا الجهاز.';

  @override
  String get shareFailed => 'تعذرت مشاركة التقرير.';

  @override
  String get shareUnsupported => 'مشاركة الملفات غير مدعومة على هذا الجهاز.';

  @override
  String get expiryTitle => 'الصلاحية والدفعات';

  @override
  String get expiryChangeWindow => 'تغيير نافذة الصلاحية';

  @override
  String expiryNextDays(int days) {
    return 'خلال $days يوماً';
  }

  @override
  String expiringSoonTab(int count) {
    return 'قارب على الانتهاء ($count)';
  }

  @override
  String expiredTab(int count) {
    return 'منتهي الصلاحية ($count)';
  }

  @override
  String noBatchesExpiring(int days) {
    return 'لا توجد دفعات تنتهي خلال $days يوماً.';
  }

  @override
  String get noExpiredBatches => 'لا توجد دفعات منتهية الصلاحية.';

  @override
  String get unknownItem => 'عنصر غير معروف';

  @override
  String get expiredLabel => 'منتهي';

  @override
  String get expiresLabel => 'ينتهي';

  @override
  String expiryBatchSubtitle(
    String batch,
    int quantity,
    String unit,
    String location,
    String status,
    String date,
  ) {
    return '$batch · $quantity $unit\n$location · $status $date';
  }

  @override
  String get roleCannotEditInventory => 'صلاحيتك لا تسمح بتعديل عناصر المخزون.';

  @override
  String itemAddedToStorage(String name) {
    return 'تمت إضافة $name إلى المخزن';
  }

  @override
  String itemUpdated(String name) {
    return 'تم تحديث $name';
  }

  @override
  String get barcodeMultipleMatches =>
      'هناك أكثر من عنصر مطابق للباركود. تحقق من باركودات العناصر.';

  @override
  String get unknownBarcode => 'باركود غير معروف';

  @override
  String unknownBarcodePrompt(String code) {
    return 'لا يوجد عنصر مطابق لـ \"$code\". هل تريد إنشاء عنصر بهذا الباركود؟';
  }

  @override
  String get createItem => 'إنشاء عنصر';

  @override
  String barcodeFoundPrompt(String sku) {
    return 'تم العثور على باركود العنصر $sku. اختر ما تريد فعله.';
  }

  @override
  String get viewItem => 'عرض العنصر';

  @override
  String get issue => 'صرف';

  @override
  String get movementRecorded => 'تم تسجيل الحركة.';

  @override
  String get roleCannotRecordMovements =>
      'صلاحيتك لا تسمح بتسجيل حركات المخزون.';

  @override
  String get roleCannotManageContacts =>
      'صلاحيتك لا تسمح بإدارة سجلات الموردين والعملاء.';

  @override
  String get onlyAdminCanManageRoles =>
      'المسؤول فقط يمكنه إدارة أدوار المستخدمين.';

  @override
  String get roleCannotChangeStock => 'صلاحيتك لا تسمح بتغيير المخزون.';

  @override
  String get roleCannotManageLocations => 'صلاحيتك لا تسمح بإدارة المواقع.';

  @override
  String get invalidLocation => 'موقع غير صالح.';

  @override
  String get roleCannotArchiveItems => 'صلاحيتك لا تسمح بأرشفة عناصر المخزون.';

  @override
  String itemDeleted(String name) {
    return 'تم حذف $name';
  }

  @override
  String get undo => 'تراجع';

  @override
  String itemRestored(String name) {
    return 'تمت استعادة $name';
  }

  @override
  String get storageLoadError => 'تعذر تحميل المخزن.';

  @override
  String get storageLoadErrorBody =>
      'تعذر فتح عناصرك. تحقق من المخزن وحاول مرة أخرى.';

  @override
  String get alertErrorFallback => 'تعذر عرض تنبيه مخزون محلي.';

  @override
  String get photoTake => 'التقاط صورة';

  @override
  String get photoGallery => 'الاختيار من المعرض';

  @override
  String get photoCameraUnavailable => 'الكاميرا غير متاحة على هذا الجهاز.';

  @override
  String get photoGalleryFailed => 'تعذر فتح معرض الصور.';

  @override
  String get photoUnsupported => 'اختيار الصور غير مدعوم على هذه المنصة.';

  @override
  String get addItemTitle => 'إضافة عنصر';

  @override
  String get addItemSubtitle => 'سجّل بيانات العنصر ومخزونه الافتتاحي.';

  @override
  String get editItemTitle => 'تعديل العنصر';

  @override
  String get editItemSubtitle =>
      'حدّث بيانات العنصر. تُسجّل تغييرات المخزون بشكل منفصل.';

  @override
  String fieldRequired(String label) {
    return '$label مطلوب';
  }

  @override
  String fieldInvalidPrice(String label) {
    return 'أدخل $label صالحاً بقيمة 0 أو أكثر';
  }

  @override
  String fieldInvalidInteger(String label) {
    return 'أدخل عدداً صحيحاً بقيمة 0 أو أكثر لـ $label';
  }

  @override
  String get itemNameLabel => 'اسم العنصر';

  @override
  String get skuLabel => 'رمز SKU';

  @override
  String get skuHelper => 'اتركه فارغاً لتوليد رمز SKU فريد.';

  @override
  String get skuInvalid => 'استخدم 3–32 حرفاً أو رقماً أو نقطة أو شرطة';

  @override
  String get barcodeOptional => 'الباركود (اختياري)';

  @override
  String get scanBarcode => 'مسح الباركود';

  @override
  String get categoryLabel => 'الفئة';

  @override
  String get unitLabel => 'الوحدة';

  @override
  String get baseUnitLabel => 'الوحدة الأساسية';

  @override
  String get conversionLabel => 'عدد الوحدات الأساسية لكل وحدة مختارة';

  @override
  String get conversionHelper => 'مثال: 1 كرتون = 24 قطعة.';

  @override
  String get conversionInvalid => 'أدخل معامل تحويل أكبر من 0';

  @override
  String get costPriceLabel => 'سعر التكلفة';

  @override
  String get sellingPriceLabel => 'سعر البيع';

  @override
  String get costPriceField => 'سعر التكلفة';

  @override
  String get sellingPriceField => 'سعر البيع';

  @override
  String openingStockLabel(String unit) {
    return 'المخزون الافتتاحي ($unit)';
  }

  @override
  String get openingStockHelper => 'يُسجّل كحركة مخزون برصيد افتتاحي.';

  @override
  String get openingStockField => 'المخزون الافتتاحي';

  @override
  String get minStockLabel =>
      'الحد الأدنى للمخزون / مستوى إعادة الطلب (اختياري)';

  @override
  String get minStockField => 'الحد الأدنى للمخزون';

  @override
  String get preferredBinLabel => 'الحاوية المفضلة للمخزون الجديد';

  @override
  String get preferredBinHelper =>
      'يمكن تخزين المخزون في عدة حاويات؛ يُخصّص المخزون الافتتاحي لهذه الحاوية.';

  @override
  String get chooseBinError => 'اختر حاوية';

  @override
  String get selectLocation => 'اختر موقعاً';

  @override
  String get choose => 'اختيار';

  @override
  String get notesOptional => 'ملاحظات (اختياري)';

  @override
  String get addPhoto => 'إضافة صورة';

  @override
  String get changePhoto => 'تغيير الصورة';

  @override
  String get removePhoto => 'إزالة الصورة';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get saveItem => 'حفظ العنصر';

  @override
  String get inventoryLabel => 'المخزون';

  @override
  String get archivedItem => 'عنصر مؤرشف';

  @override
  String itemCountOne(int count) {
    return '$count عنصر';
  }

  @override
  String get chartMovements14d => 'الحركات · آخر 14 يوماً';

  @override
  String get chartNoMovements => 'لا توجد حركات وارد أو صادر في هذه الفترة.';

  @override
  String get chartStockValueTitle => 'قيمة المخزون حسب الفئة';

  @override
  String get chartStockValueEmpty => 'ستظهر قيمة المخزون عند استلام العناصر.';

  @override
  String itemCardSubtitle(String category, String location) {
    return '$category  ·  $location';
  }

  @override
  String get itemNotFound => 'هذا العنصر لم يعد موجوداً في المخزن.';

  @override
  String get backToStorage => 'العودة إلى المخزن';

  @override
  String get itemLoadError => 'تعذر تحميل هذا العنصر.';

  @override
  String get itemDetailsTitle => 'تفاصيل العنصر';

  @override
  String get currentStock => 'المخزون الحالي';

  @override
  String reorderAt(int min) {
    return 'أعد الطلب عندما يصل المخزون إلى $min أو أقل';
  }

  @override
  String get addStockAtLocation => 'إضافة مخزون في موقع';

  @override
  String get stockByLocation => 'المخزون حسب الموقع';

  @override
  String get noStockMovementsForItem => 'لم تُسجّل أي حركات مخزون لهذا العنصر.';

  @override
  String get recordMovement => 'تسجيل حركة';

  @override
  String get transfer => 'تحويل';

  @override
  String get adjust => 'تسوية';

  @override
  String get movementHistory => 'سجل الحركات';

  @override
  String get noMovementsForItem => 'لا توجد حركات مسجلة لهذا العنصر بعد.';

  @override
  String get barcodeLabel => 'الباركود';

  @override
  String get itemLabel => 'العنصر';

  @override
  String get itemLabelSubtitle => 'أنشئ ملصق QR وباركود لهذا العنصر.';

  @override
  String get unitOfMeasureLabel => 'وحدة القياس';

  @override
  String get unitConversionLabel => 'تحويل الوحدة';

  @override
  String unitConversionValue(String unit, String factor, String baseUnit) {
    return '1 $unit = $factor $baseUnit';
  }

  @override
  String get currentStockValue => 'قيمة المخزون الحالية';

  @override
  String get notesLabel => 'ملاحظات';

  @override
  String decreaseStockAt(String path) {
    return 'تقليل المخزون في $path';
  }

  @override
  String increaseStockAt(String path) {
    return 'زيادة المخزون في $path';
  }

  @override
  String movementRef(String value) {
    return 'المرجع: $value';
  }

  @override
  String movementParty(String value) {
    return 'الطرف: $value';
  }

  @override
  String movementBatch(String value) {
    return 'الدفعة: $value';
  }

  @override
  String movementExpiry(String date) {
    return 'الصلاحية: $date';
  }

  @override
  String movementQtyMoved(int quantity) {
    return 'تم نقل $quantity';
  }

  @override
  String get shareLabelPdf => 'مشاركة ملصق PDF';

  @override
  String get printLabel => 'طباعة الملصق';

  @override
  String labelActionFailed(String message) {
    return 'تعذر إكمال إجراء الملصق: $message';
  }

  @override
  String get addStock => 'إضافة مخزون';

  @override
  String get quantityToAdd => 'الكمية المطلوب إضافتها';

  @override
  String get quantityGreaterThanZero => 'أدخل عدداً صحيحاً أكبر من صفر';

  @override
  String get locationPickerTitle => 'اختر حاوية';

  @override
  String get searchLocations => 'البحث في المواقع';

  @override
  String get searchLocationsHint => 'ابحث في أي جزء من مسار الموقع';

  @override
  String get clearLocationSearch => 'مسح البحث عن المواقع';

  @override
  String get noMatchingBins => 'لا توجد حاويات مطابقة.';

  @override
  String useLocation(String path) {
    return 'استخدم $path';
  }

  @override
  String get noLocationsHint =>
      'أنشئ مستودعاً ومناطقه وممراته ورفوفه وحاوياته أولاً.';

  @override
  String get activityLogLoadError => 'تعذر تحميل سجل النشاط.';

  @override
  String get activityLogEmpty => 'لم يُسجّل أي نشاط بعد.';

  @override
  String get scanItemBarcode => 'مسح باركود العنصر';

  @override
  String get enterBarcodeManually => 'إدخال الباركود يدوياً';

  @override
  String get cameraUnavailableMessage =>
      'الكاميرا غير متاحة. يمكنك إدخال الباركود بدلاً منها.';

  @override
  String get enterBarcode => 'أدخل الباركود';

  @override
  String get placeBarcodeInFrame => 'ضع الباركود داخل الإطار.';

  @override
  String get barcodeOrSku => 'الباركود أو رمز SKU';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get enterBarcodeOrSku => 'أدخل باركوداً أو رمز SKU.';

  @override
  String get userRolesTitle => 'أدوار المستخدمين';

  @override
  String get addLocalUser => 'إضافة مستخدم محلي';

  @override
  String get localUsersHint =>
      'كل المستخدمين التجريبيين المحليين يسجلون الدخول بكلمة المرور 123. إعداد الأدوار هذا للاختبار المحلي وليس للأمان الإنتاجي.';

  @override
  String couldNotLoadUsers(String error) {
    return 'تعذر تحميل المستخدمين: $error';
  }

  @override
  String userRoleYou(String role) {
    return '$role · أنت';
  }

  @override
  String savedUserRole(String username, String role) {
    return 'تم حفظ $username بدور $role.';
  }

  @override
  String get invalidUser => 'مستخدم غير صالح.';

  @override
  String get roleLabel => 'الدور';

  @override
  String get saveUser => 'حفظ المستخدم';

  @override
  String get warehouseLocationsTitle => 'مواقع المستودع';

  @override
  String get warehouseLocationsSubtitle =>
      'نظّم المخزون عبر المستودعات والمناطق والممرات والرفوف والحاويات.';

  @override
  String get addWarehouse => 'إضافة مستودع';

  @override
  String get archivedFilter => 'المؤرشفة';

  @override
  String get archivedTag => 'مؤرشف';

  @override
  String get noWarehousesYet =>
      'لا توجد مستودعات بعد. أضف مستودعاً لبدء بناء شجرة المواقع.';

  @override
  String get noActiveWarehouses => 'لا توجد مستودعات نشطة. أضف مستودعاً للبدء.';

  @override
  String addLocationLevel(String level) {
    return 'إضافة $level';
  }

  @override
  String editLocationLevel(String level) {
    return 'تعديل $level';
  }

  @override
  String archiveLocationTitle(String name) {
    return 'أرشفة $name؟';
  }

  @override
  String get archiveLocationMessage =>
      'تُخفى المواقع المؤرشفة من منتقي المواقع. يمكنك استعادتها لاحقاً.';

  @override
  String get archiveAction => 'أرشفة';

  @override
  String get editAction => 'تعديل';

  @override
  String get restoreAction => 'استعادة';

  @override
  String get locationNameLabel => 'الاسم';

  @override
  String get locationNameRequired => 'أدخل اسم الموقع';

  @override
  String get saveAction => 'حفظ';

  @override
  String get locationActionsTooltip => 'إجراءات الموقع';

  @override
  String get noChildLocations => 'لا توجد مواقع فرعية';

  @override
  String get stockMovementsTitle => 'حركات المخزون';

  @override
  String get stockMovementsSubtitle => 'سجّل كل تغيير في المخزون وراجع سجله.';

  @override
  String get adjustmentLabel => 'تسوية';

  @override
  String get suppliersCustomers => 'الموردون والعملاء';

  @override
  String get filtersTitle => 'عوامل التصفية';

  @override
  String filtersActive(String filters) {
    return 'عوامل التصفية · $filters';
  }

  @override
  String get filterMovementType => 'نوع الحركة';

  @override
  String get allTypes => 'كل الأنواع';

  @override
  String get allLocations => 'كل المواقع';

  @override
  String get dateRange => 'الفترة الزمنية';

  @override
  String get clearFilters => 'مسح عوامل التصفية';

  @override
  String get historyHeading => 'السجل';

  @override
  String get refreshMovements => 'تحديث الحركات';

  @override
  String get noStockMovementsYet => 'لا توجد حركات مخزون بعد';

  @override
  String get noMovementsMatchFilters => 'لا توجد حركات مطابقة لعوامل التصفية';

  @override
  String get noStockMovementsBody =>
      'استلم أو اصرف أو حوّل أو سوِّ المخزون لبناء سجلك.';

  @override
  String get noMovementsMatchBody => 'جرّب تغيير عوامل التصفية أو مسحها.';

  @override
  String get locationLabel => 'الموقع';

  @override
  String get dateLabel => 'التاريخ';

  @override
  String get archivedSuffix => ' (مؤرشف)';

  @override
  String addParty(String type) {
    return 'إضافة $type';
  }

  @override
  String editParty(String type) {
    return 'تعديل $type';
  }

  @override
  String get suppliersPlural => 'الموردون';

  @override
  String get customersPlural => 'العملاء';

  @override
  String get activeFilter => 'النشط';

  @override
  String noArchivedParty(String type) {
    return 'لا توجد سجلات $type مؤرشفة';
  }

  @override
  String noPartyYet(String type) {
    return 'لا توجد سجلات $type بعد';
  }

  @override
  String get partyAddContactHint => 'أضف جهة اتصال لربطها بحركات المخزون.';

  @override
  String editPartyTooltip(String name) {
    return 'تعديل $name';
  }

  @override
  String restorePartyTooltip(String name) {
    return 'استعادة $name';
  }

  @override
  String archivePartyTooltip(String name) {
    return 'أرشفة $name';
  }

  @override
  String get partiesLoadError => 'تعذر تحميل الموردين والعملاء.';

  @override
  String get noContactDetails => 'لا توجد بيانات اتصال';

  @override
  String archivePartyTitle(String name) {
    return 'أرشفة $name؟';
  }

  @override
  String get archivePartyMessage =>
      'ستحتفظ الحركات السابقة ببيانات الاتصال المحفوظة.';

  @override
  String get partyName => 'الاسم';

  @override
  String get partyNameRequired => 'أدخل اسماً.';

  @override
  String get partyPhone => 'الهاتف';

  @override
  String get partyEmail => 'البريد الإلكتروني';

  @override
  String get partyEmailInvalid => 'أدخل عنوان بريد إلكتروني صالحاً.';

  @override
  String get partyAddress => 'العنوان';

  @override
  String get partyNotes => 'ملاحظات';

  @override
  String get saveContact => 'حفظ جهة الاتصال';

  @override
  String get stockCountsTitle => 'جرد المخزون';

  @override
  String get stockCountsSubtitle =>
      'اجرد مستودعاً أو أي موقع. تأكيد الجرد يسجّل حركات تسوية للفروقات.';

  @override
  String get startStockCount => 'بدء جرد المخزون';

  @override
  String get countHistory => 'سجل الجرد';

  @override
  String get noStockCountsYet => 'لا توجد عمليات جرد بعد. ابدأ جرداً للبدء.';

  @override
  String get entireWarehouse => 'المستودع بالكامل';

  @override
  String get archivedLocation => 'موقع مؤرشف';

  @override
  String countProgress(int completed, int total) {
    return '$completed/$total تم جرده';
  }

  @override
  String itemsCounted(int completed, int total) {
    return '$completed/$total عنصر تم جرده';
  }

  @override
  String get countCompleted => 'مكتمل';

  @override
  String get countInProgress => 'قيد التنفيذ';

  @override
  String get createActiveBinBeforeCounting => 'أنشئ حاوية نشطة قبل الجرد.';

  @override
  String get countScope => 'نطاق الجرد';

  @override
  String get startAction => 'بدء';

  @override
  String get completedStockCount => 'جرد مخزون مكتمل';

  @override
  String get stockCountTitle => 'جرد المخزون';

  @override
  String get addItemBin => 'إضافة عنصر / حاوية';

  @override
  String get scanItem => 'مسح عنصر';

  @override
  String get noStockInScope =>
      'لا يوجد مخزون مسجل حالياً في هذا النطاق. أضف عنصراً وحاوية لجرد المخزون الموجود.';

  @override
  String get saveProgress => 'حفظ التقدم';

  @override
  String get confirmCount => 'تأكيد الجرد';

  @override
  String systemQuantity(int quantity) {
    return 'كمية النظام: $quantity';
  }

  @override
  String get countedQuantity => 'الكمية المجرودة';

  @override
  String get enterPhysicalCount => 'أدخل الجرد الفعلي';

  @override
  String get notCountedYet => 'لم يُجرد بعد';

  @override
  String differenceLabel(String value) {
    return 'الفرق: $value';
  }

  @override
  String get addActiveItemAndBin => 'أضف عنصراً وحاوية نشطة قبل الجرد.';

  @override
  String get noActiveItemMatchesBarcode =>
      'لا يوجد عنصر نشط مطابق لهذا الباركود.';

  @override
  String get stockCountProgressSaved => 'تم حفظ تقدم الجرد.';

  @override
  String get enterCountedQuantityForAll =>
      'أدخل الكمية المجرودة لكل عنصر أولاً.';

  @override
  String get confirmStockCountTitle => 'تأكيد جرد المخزون؟';

  @override
  String get confirmStockCountMessage =>
      'ستُسجّل الفروقات كحركات تصحيح جرد. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get keepCounting => 'متابعة الجرد';

  @override
  String get confirmAction => 'تأكيد';

  @override
  String get enterWholeZeroOrGreater => 'أدخل عدداً صحيحاً صفراً أو أكبر.';

  @override
  String get addItemToCount => 'إضافة عنصر للجرد';

  @override
  String get binLabel => 'حاوية';

  @override
  String get addAction => 'إضافة';

  @override
  String get chooseScannedItemBin => 'اختر حاوية العنصر الممسوح';

  @override
  String get recordStockMovement => 'تسجيل حركة مخزون';

  @override
  String get addActiveItemBeforeRecording =>
      'أضف عنصراً نشطاً قبل تسجيل المخزون.';

  @override
  String get createActiveBinBeforeRecording =>
      'أنشئ حاوية نشطة قبل تسجيل المخزون.';

  @override
  String get chooseItem => 'اختر عنصراً.';

  @override
  String get adjustmentDirection => 'اتجاه التسوية';

  @override
  String get removeStock => 'إزالة مخزون';

  @override
  String get fromLocation => 'من الموقع';

  @override
  String get toLocation => 'إلى الموقع';

  @override
  String get quantityLabel => 'الكمية';

  @override
  String get quantityGreaterThanZeroError => 'أدخل كمية أكبر من صفر.';

  @override
  String get reasonLabel => 'السبب';

  @override
  String get chooseReason => 'اختر سبباً.';

  @override
  String get enterReason => 'أدخل سبباً.';

  @override
  String get referenceOptional => 'رقم المرجع (اختياري)';

  @override
  String get batchLotOptional => 'رقم الدفعة / اللوت (اختياري)';

  @override
  String get addExpiryDateOptional => 'إضافة تاريخ الصلاحية (اختياري)';

  @override
  String expiryDateValue(String date) {
    return 'تاريخ الصلاحية: $date';
  }

  @override
  String get noteOptional => 'ملاحظة (اختياري)';

  @override
  String get savingLabel => 'جارٍ الحفظ…';

  @override
  String get saveMovement => 'حفظ الحركة';

  @override
  String chooseField(String label) {
    return 'اختر $label.';
  }

  @override
  String partyTypeOptional(String type) {
    return '$type (اختياري)';
  }

  @override
  String get addContactsFromMovements => 'أضف جهات الاتصال من تبويب الحركات.';

  @override
  String get noneOption => 'بدون';

  @override
  String get noStockBatchesAvailable =>
      'لا توجد دفعات مخزون متاحة في الموقع المحدد.';

  @override
  String get batchToUse => 'الدفعة المستخدمة';

  @override
  String get batchSuggestionHelper => 'مقترحة بترتيب FEFO ثم FIFO.';

  @override
  String get noExpiry => 'بلا صلاحية';

  @override
  String expiryShort(String date) {
    return 'ينتهي $date';
  }

  @override
  String batchOptionLabel(String batch, int quantity, String expiry) {
    return '$batch · $quantity · $expiry';
  }

  @override
  String get checkMovementDetails => 'تحقق من تفاصيل الحركة.';

  @override
  String get adjustDamaged => 'تالف';

  @override
  String get adjustExpired => 'منتهي الصلاحية';

  @override
  String get adjustLost => 'مفقود';

  @override
  String get adjustFound => 'موجود';

  @override
  String get adjustCountCorrection => 'تصحيح جرد';

  @override
  String get colCostPerUnit => 'التكلفة لكل وحدة';

  @override
  String get colStockValue => 'قيمة المخزون';

  @override
  String get colItemCount => 'عدد العناصر';

  @override
  String get colTotalUnits => 'إجمالي الوحدات';

  @override
  String get colType => 'النوع';

  @override
  String get colReference => 'المرجع';

  @override
  String get colCreatedBy => 'أنشأه';

  @override
  String get colLastOut => 'آخر صادر';

  @override
  String get colDaysSinceOut => 'الأيام منذ آخر صادر';

  @override
  String get colReorderLevel => 'مستوى إعادة الطلب';

  @override
  String get colShortage => 'النقص';

  @override
  String get colLocations => 'المواقع';

  @override
  String get colBatchLot => 'الدفعة / اللوت';

  @override
  String get colExpiryDate => 'تاريخ الصلاحية';

  @override
  String get colDaysRemaining => 'الأيام المتبقية';
}
