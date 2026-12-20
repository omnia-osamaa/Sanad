import 'package:flutter/material.dart';

/// Lightweight bilingual strings (English & Arabic) with zero code generation.
class AppStrings {
  const AppStrings(this.isAr);

  final bool isAr;

  static AppStrings of(BuildContext context) {
    final code = Localizations.maybeLocaleOf(context)?.languageCode;
    return AppStrings(code == 'ar');
  }

  // Brand & common
  String get appName => isAr ? 'سند' : 'Sanad';
  String get cancel => isAr ? 'إلغاء' : 'Cancel';
  String get delete => isAr ? 'حذف' : 'Delete';
  String get remove => isAr ? 'إزالة' : 'Remove';
  String get edit => isAr ? 'تعديل' : 'Edit';
  String get close => isAr ? 'إغلاق' : 'Close';
  String get tryAgain => isAr ? 'حاول مرة أخرى' : 'Try again';
  String get settings => isAr ? 'الإعدادات' : 'Settings';

  // Home
  String greeting(int hour) {
    if (isAr) {
      if (hour < 12) return 'صباح الخير';
      if (hour < 18) return 'مساء الخير';
      return 'مساء النور';
    }
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String dateLabel(DateTime now) {
    if (isAr) {
      const weekdays = [
        'الإثنين',
        'الثلاثاء',
        'الأربعاء',
        'الخميس',
        'الجمعة',
        'السبت',
        'الأحد',
      ];
      const months = [
        'يناير',
        'فبراير',
        'مارس',
        'أبريل',
        'مايو',
        'يونيو',
        'يوليو',
        'أغسطس',
        'سبتمبر',
        'أكتوبر',
        'نوفمبر',
        'ديسمبر',
      ];
      return '${weekdays[now.weekday - 1]}، ${now.day} ${months[now.month - 1]}';
    }
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month - 1]}';
  }

  String get howCanIHelp => isAr ? 'كيف أساعدك اليوم؟' : 'How can I help you today?';
  String get sos => isAr ? 'طوارئ' : 'SOS';
  String get sosHint => isAr
      ? 'زر الطوارئ. اضغط للاتصال أو إرسال موقعك.'
      : 'Emergency SOS button. Tap to call or send your location.';

  String get readToMe => isAr ? 'اقرأ لي' : 'Read to Me';
  String get readToMeSub => isAr ? 'صوّر واستمع' : 'Scan & listen';
  String get magnifier => isAr ? 'المكبّر' : 'Magnifier';
  String get magnifierSub => isAr ? 'تكبير وإضاءة' : 'Zoom & filters';
  String get myMedicines => isAr ? 'أدويتي' : 'My Medicines';
  String get addReminders => isAr ? 'أضف تذكيرات' : 'Add reminders';
  String dosesCount(int taken, int total) =>
      isAr ? '$taken/$total جرعات' : '$taken/$total doses';

  String get noRemindersYet => isAr ? 'لا توجد تذكيرات بعد' : 'No reminders yet';
  String get addFirstMedicineHint => isAr
      ? 'اضغط لإضافة أول دواء يومي'
      : 'Tap to add your first daily medicine';
  String get allDosesTaken =>
      isAr ? 'تم أخذ كل الجرعات اليوم!' : 'All doses taken today!';
  String completedOf(int taken, int total) =>
      isAr ? 'تم إكمال $taken من $total' : '$taken of $total completed';
  String nextMedicine(String name) => isAr ? 'التالي: $name' : 'Next: $name';
  String nextSub(String time, int taken, int total) =>
      isAr ? '$time • تم $taken/$total' : '$time • $taken/$total taken';
  String lowStockSuffix(int count) =>
      isAr ? ' • $count أوشك على النفاد' : ' • $count low stock';

  String callFamilyLabel(int count, String? primaryName) {
    if (count > 1) return isAr ? 'العائلة ($count)' : 'Family ($count)';
    if (primaryName != null) {
      return isAr ? 'اتصل بـ $primaryName' : 'Call $primaryName';
    }
    return isAr ? 'اتصل بالعائلة' : 'Call Family';
  }

  String callFamilySub(int count) {
    if (count == 0) return isAr ? 'اضغط للإعداد' : 'Tap to set up';
    if (count > 1) return isAr ? 'اختر من تتصل به' : 'Pick who to call';
    return isAr ? 'اتصال بضغطة واحدة' : 'One-tap call';
  }

  String get couldNotOpenPhone =>
      isAr ? 'تعذّر فتح تطبيق الهاتف.' : 'Could not open the phone app.';

  // Settings
  String get language => isAr ? 'اللغة' : 'Language';
  String get familyContactsMenu =>
      isAr ? 'جهات اتصال العائلة والطوارئ' : 'Family & Emergency Contacts';
  String get familyContactsMenuSub => isAr
      ? 'إدارة أرقام الاتصال السريع والطوارئ'
      : 'Manage one-tap calling and SOS numbers';
  String get textSize => isAr ? 'حجم الخط' : 'Text size';
  String get sizeNormal => isAr ? 'عادي' : 'Normal';
  String get sizeLarge => isAr ? 'كبير' : 'Large';
  String get sizeHuge => isAr ? 'كبير جدًا' : 'Huge';
  String get highContrastMode => isAr ? 'وضع التباين العالي' : 'High contrast mode';
  String get highContrastSub => isAr
      ? 'خط أصفر وأبيض ساطع على خلفية سوداء'
      : 'Bright yellow & white text on pure black';
  String get speakButtons => isAr ? 'نطق أسماء الأزرار' : 'Speak button names';
  String get speakButtonsSub => isAr
      ? 'اضغط مطوّلًا على أي زر لسماع اسمه'
      : 'Long press a home button to hear its name';
  String get speakEnabledAnnouncement => isAr
      ? 'تم تفعيل نطق أسماء الأزرار'
      : 'Speak button names turned on';
  String get loadDemoData => isAr ? 'تعبئة بيانات تجريبية' : 'Load demo data';
  String get loadDemoDataSub => isAr
      ? '3 أدوية واقعية (التزام 95%) و3 جهات اتصال للتجربة أو التصوير'
      : '3 realistic medicines (95% adherence) & 3 contacts for preview';
  String get loadDemoConfirmQ =>
      isAr ? 'استبدال البيانات الحالية ببيانات تجريبية؟' : 'Replace current data with demo data?';
  String get loadDemoConfirmBtn => isAr ? 'تعبئة' : 'Load';
  String get demoDataLoaded => isAr
      ? 'تمت تعبئة البيانات التجريبية بنجاح!'
      : 'Demo data loaded!';

  // Contacts & SOS
  String get familyContactsTitle => isAr ? 'جهات الاتصال' : 'Family Contacts';
  String get addContact => isAr ? 'إضافة جهة اتصال' : 'Add contact';
  String get editContact => isAr ? 'تعديل جهة الاتصال' : 'Edit Contact';
  String get addFirstContact =>
      isAr ? 'إضافة أول جهة اتصال' : 'Add first contact';
  String get noContactsYet =>
      isAr ? 'لا توجد جهات اتصال بعد' : 'No family contacts yet';
  String get noContactsSub => isAr
      ? 'أضف الابن أو الابنة أو الدكتور أو الصيدلية للاتصال السريع وتنبيهات الطوارئ.'
      : 'Add your son, daughter, doctor, or pharmacy for one-tap calling and SOS alerts.';
  String get removeContactQ => isAr ? 'إزالة جهة الاتصال؟' : 'Remove contact?';
  String get setMainSos =>
      isAr ? 'تعيين كجهة الطوارئ الرئيسية' : 'Set as main SOS contact';
  String get mainSosContact =>
      isAr ? 'جهة الطوارئ الرئيسية' : 'Main SOS contact';
  String get mainSosSub => isAr
      ? 'يتم الاتصال بها وإرسال الموقع لها أولًا'
      : 'Called & alerted first in emergencies';
  String callPerson(String name) => isAr ? 'اتصل بـ $name' : 'Call $name';
  String get addPhoto => isAr ? 'اضغط لإضافة صورة' : 'Tap to add photo';
  String get changePhoto => isAr ? 'تغيير الصورة' : 'Change photo';
  String get nameHint => isAr ? 'الاسم (مثال: أحمد)' : 'Name (e.g. Ahmed)';
  String get phoneLabel => isAr ? 'رقم الهاتف' : 'Phone number';
  String get roleLabel => isAr ? 'صلة القرابة (اختياري)' : 'Role (optional)';
  String get saveContact => isAr ? 'حفظ جهة الاتصال' : 'Save contact';
  String get enterNameErr => isAr ? 'يرجى إدخال الاسم.' : 'Please enter a name.';
  String get enterValidPhoneErr =>
      isAr ? 'يرجى إدخال رقم هاتف صحيح.' : 'Please enter a valid phone number.';
  List<String> get relations => isAr
      ? const ['ابن', 'ابنة', 'دكتور', 'صيدلية', 'جار']
      : const ['Son', 'Daughter', 'Doctor', 'Pharmacy', 'Neighbor'];

  String get emergencySos => isAr ? 'طوارئ SOS' : 'Emergency SOS';
  String get sosNoContact => isAr
      ? 'أضف جهة اتصال أولًا لإرسال تنبيه الطوارئ.'
      : 'Add a family contact first to send an emergency alert.';
  String sosSubtitle(String name, String number) => isAr
      ? 'إرسال تنبيه إلى $name ($number) مع موقعك الحالي.'
      : 'Alert $name ($number) with your live GPS location.';
  String get gettingLocation =>
      isAr ? 'جاري تحديد موقعك...' : 'Getting your GPS location...';
  String get locationReady =>
      isAr ? 'تم تجهيز الرسالة مع موقعك!' : 'Ready to send with your location!';
  String get locationUnavailable =>
      isAr ? 'تم فتح الرسالة (الـ GPS غير متاح).' : 'Opened message (GPS unavailable).';
  String couldNotOpenApp(bool whatsapp) {
    if (isAr) {
      return whatsapp ? 'تعذّر فتح واتساب.' : 'تعذّر فتح تطبيق الرسائل.';
    }
    return 'Could not open ${whatsapp ? 'WhatsApp' : 'Messages'}.';
  }

  String callNow(String name) => isAr ? 'اتصل بـ $name الآن' : 'Call $name Now';
  String get sendSmsLocation =>
      isAr ? 'إرسال رسالة SMS مع الموقع' : 'Send SMS + Location';
  String get sendWhatsAppLocation =>
      isAr ? 'إرسال واتساب مع الموقع' : 'Send WhatsApp + Location';

  // Reader
  String get pointAndListen => isAr ? 'صوّر واستمع' : 'Point & Listen';
  String get readerIdleText => isAr
      ? 'صوّر علبة دواء أو فاتورة أو خطاب وسأقرأه لك بصوت واضح.'
      : 'Take a photo of a medicine box, a bill, or a letter and I will read it out loud clearly.';
  String get readerTip => isAr
      ? 'أفضل نتيجة مع إضاءة جيدة ونص إنجليزي مطبوع'
      : 'Best results with bright light and English text';
  String get readingPhoto =>
      isAr ? 'جاري قراءة الصورة...' : 'Reading your photo...';
  String get holdOn => isAr ? 'انتظر لحظة من فضلك' : 'Please hold on a moment';
  String get noTextFoundTitle => isAr ? 'لم يتم العثور على نص' : 'No text found';
  String get noTextFoundMsg => isAr
      ? 'لم أجد أي نص. حاول مرة أخرى بإضاءة أوضح مع تثبيت الهاتف.'
      : 'I could not find any text. Please try again with more light and hold the phone steady.';
  String get couldNotReadTitle =>
      isAr ? 'تعذّرت قراءة الصورة' : 'Could not read photo';
  String get couldNotReadMsg => isAr
      ? 'حدث خطأ ما. يرجى تصوير صورة أخرى.'
      : 'Something went wrong. Please try taking another photo.';
  String get readingAloud => isAr ? 'جاري القراءة' : 'Reading aloud';
  String get scannedText => isAr ? 'النص المقروء' : 'Scanned text';
  String get stopSpeaking => isAr ? 'إيقاف القراءة' : 'Stop speaking';
  String get stop => isAr ? 'إيقاف' : 'Stop';
  String get replay => isAr ? 'إعادة' : 'Replay';
  String get slow => isAr ? 'بطيء' : 'Slow';
  String get normal => isAr ? 'عادي' : 'Normal';
  String get takePhoto => isAr ? 'التقاط صورة' : 'Take a photo';
  String get choosePhoto => isAr ? 'اختيار صورة' : 'Choose a photo';

  // Magnifier
  String get modeNormal => isAr ? 'عادي' : 'Normal';
  String get modeContrast => isAr ? 'تباين' : 'Contrast';
  String get modeYellow => isAr ? 'أصفر' : 'Yellow';
  String get modeInvert => isAr ? 'عاكس' : 'Invert';
  String get paused => isAr ? 'متوقف' : 'PAUSED';
  String get light => isAr ? 'الإضاءة' : 'Light';
  String get freeze => isAr ? 'تجميد' : 'Freeze';
  String get resume => isAr ? 'استئناف' : 'Resume';
  String get readThis => isAr ? 'اقرأ هذا' : 'Read this';
  String get opening => isAr ? 'جاري الفتح' : 'Opening';
  String get noCameraFound =>
      isAr ? 'لا توجد كاميرا على هذا الهاتف.' : 'No camera found on this phone.';
  String get cameraPermissionNeeded => isAr
      ? 'يجب السماح بصلاحية الكاميرا من الإعدادات.'
      : 'Camera permission is needed. Please allow it in Settings.';
  String get couldNotOpenCamera =>
      isAr ? 'تعذّر فتح الكاميرا.' : 'Could not open the camera.';
  String get flashUnavailable => isAr
      ? 'الفلاش غير متاح على هذا الجهاز.'
      : 'Flashlight is not available on this device.';
  String get couldNotCapture => isAr
      ? 'تعذّر التقاط الصورة للقراءة.'
      : 'Could not capture image to read.';
  String get zoomIn => isAr ? 'تكبير' : 'Zoom in';
  String get zoomOut => isAr ? 'تصغير' : 'Zoom out';

  // Medicines
  String get noMedicinesYet => isAr ? 'لا توجد أدوية بعد' : 'No medicines yet';
  String get noMedicinesSub => isAr
      ? 'أضف تذكيرات يومية بمواعيد متعددة وعدد الحبات وصورة العلبة ورسالة صوتية من العائلة.'
      : 'Add daily reminders with multiple times, pill counts, box photos, and family voice messages.';
  String get addMedicine => isAr ? 'إضافة دواء' : 'Add medicine';
  String get editMedicine => isAr ? 'تعديل الدواء' : 'Edit Medicine';
  String get todayDoses => isAr ? 'جرعات اليوم' : "Today's doses";
  String get tapToViewLog => isAr
      ? 'اضغط لعرض سجل 7 أيام ومشاركة التقرير'
      : 'Tap to view 7-day log & share report';
  String get allTakenToday =>
      isAr ? 'تم أخذ كل الجرعات اليوم' : 'All taken today';
  String get markAll => isAr ? 'تأشير الكل' : 'Mark all';
  String get iTookIt => isAr ? 'أخذته' : 'I took it';
  String get playMessage => isAr ? 'تشغيل الرسالة' : 'Play message';
  String get couldNotPlayMsg =>
      isAr ? 'تعذّر تشغيل الرسالة.' : 'Could not play the message.';
  String snoozeScheduled(String name) => isAr
      ? 'سيتم تذكيرك مرة أخرى بعد 15 دقيقة بدواء $name.'
      : 'Will remind again in 15 min for $name.';
  String get snooze15m => isAr ? '15 د' : '15m';
  String get deleteMedicineQ =>
      isAr ? 'حذف هذا الدواء؟' : 'Delete this medicine?';
  String lowStockLeft(int n) =>
      isAr ? 'قارب على النفاد: باقي $n' : 'Low stock: $n left';
  String pillsLeft(int n) => isAr ? 'باقي $n حبة' : '$n pills left';
  String leftBadge(int n) => isAr ? 'باقي $n' : '$n left';

  // Add/Edit Medicine
  String get medicineDetails => isAr ? 'تفاصيل الدواء' : 'Medicine details';
  String get medicineName => isAr ? 'اسم الدواء' : 'Medicine name';
  String get noteHint =>
      isAr ? 'ملاحظة (مثال: بعد الإفطار)' : 'Note (e.g. after breakfast)';
  String get pillsRemainingOpt =>
      isAr ? 'عدد الحبات المتبقية (اختياري)' : 'Pills remaining (optional)';
  String get pillsHint =>
      isAr ? 'ينبّهك عند تبقي 5 حبات أو أقل' : 'Warns when 5 or fewer are left';
  String dailyTimes(int n) => isAr ? 'المواعيد اليومية ($n)' : 'Daily times ($n)';
  String get addAnotherTime => isAr ? 'إضافة موعد آخر' : 'Add another time';
  String get photoOfBox => isAr ? 'صورة علبة الدواء' : 'Photo of the box';
  String get takePhotoBox => isAr ? 'تصوير علبة الدواء' : 'Take photo of box';
  String get retakePhoto => isAr ? 'إعادة التصوير' : 'Retake photo';
  String get voiceFromFamily =>
      isAr ? 'رسالة صوتية من العائلة' : 'Voice message from family';
  String get voiceHint => isAr
      ? 'سجّل رسالة دافئة مثل: "يا بابا، خد حباية الضغط دلوقتي."'
      : 'Record a warm reminder, like "Dad, take your blood pressure pill."';
  String get recording => isAr ? 'جاري التسجيل...' : 'Recording...';
  String get stopRecording => isAr ? 'إيقاف التسجيل' : 'Stop recording';
  String get recordMessage => isAr ? 'تسجيل رسالة' : 'Record a message';
  String get recordAgain => isAr ? 'إعادة التسجيل' : 'Record again';
  String get saveMedicine => isAr ? 'حفظ الدواء' : 'Save medicine';
  String get saveChanges => isAr ? 'حفظ التعديلات' : 'Save changes';
  String get enterMedNameErr =>
      isAr ? 'يرجى إدخال اسم الدواء.' : 'Please enter the medicine name.';
  String get enterValidPillsErr =>
      isAr ? 'يرجى إدخال عدد حبات صحيح.' : 'Please enter a valid number of pills.';
  String get micPermissionNeeded => isAr
      ? 'يجب السماح بصلاحية الميكروفون.'
      : 'Microphone permission is needed.';
  String get couldNotRecord =>
      isAr ? 'تعذّر تسجيل الرسالة.' : 'Could not record the message.';
  String get couldNotTakePhoto =>
      isAr ? 'تعذّر التقاط الصورة.' : 'Could not take the photo.';
  String get couldNotSaveMed =>
      isAr ? 'تعذّر حفظ الدواء.' : 'Could not save the medicine.';

  // Weekly log
  String get weeklyLog => isAr ? 'السجل الأسبوعي' : 'Weekly Log';
  String get last7Days => isAr ? 'الالتزام خلال آخر 7 أيام' : 'Last 7 days adherence';
  String dosesOfTotal(int taken, int total) =>
      isAr ? 'تم أخذ $taken من $total جرعة' : '$taken of $total doses taken';
  String get shareReport => isAr
      ? 'مشاركة التقرير مع العائلة / الدكتور'
      : 'Share report with family / doctor';
  String get weeklyEmpty => isAr
      ? 'أضف أدوية لبدء متابعة السجل الأسبوعي.'
      : 'Add medicines to start tracking weekly history.';
  List<String> get shortWeekdays => isAr
      ? const ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح']
      : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
}
