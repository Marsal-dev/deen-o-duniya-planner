import '../models/azkar_models.dart';

/// Azkar service for morning, evening, and sleep supplications
class AzkarService {
  /// Get morning azkar (أذكار الصباح)
  static List<AzkarItem> getMorningAzkar() {
    return [
      // 1. آية الكرسي
      AzkarItem(
        id: 'morning_1',
        category: AzkarCategory.morning,
        arabic: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ ۗ مَنْ ذَا الَّذِي يَشْفَعُ عِندَهُ إِلَّا بِإِذْنِهِ ۚ يَعْلَمُ مَا بَيْنَ أَيْدِيهِمْ وَمَا خَلْفَهُمْ ۖ وَلَا يُحِيطُونَ بِشَيْءٍ مِّنْ عِلْمِهِ إِلَّا بِمَا شَاءَ ۚ وَسِعَ كُرْسِيُّهُ السَّمَاوَاتِ وَالْأَرْضَ ۖ وَلَا يَئُودُهُ حِفْظُهُمَا ۚ وَهُوَ الْعَلِيُّ الْعَظِيمُ',
        urdu: 'اللہ ہی وہ ذات ہے جس کے سوا کوئی معبود نہیں، وہ حی اور قیوم ہے، اسے نہ اونگھ آتی ہے نہ نیند، جو کچھ آسمانوں میں ہے اور جو کچھ زمین میں ہے سب اسی کا ہے، کون ہے جو اس کی اجازت کے بغیر اس کے پاس شفعت کر سکے؟ وہ ان کے آگے اور ان کے پیچھے کا سب کچھ جانتا ہے، اور بندے اس کے علم میں سے کسی چیز پر مشتمل نہیں ہوسکتے، سوا اس کے جو وہ چاہے، اس کا کرسی آسمانوں اور زمین پر وسیع ہے، اور ان دونوں کی حفاظت اس پر بھاری نہیں، اور وہ بہت بلند، بڑا ہے۔',
        transliteration: 'Allahu la ilaha illa huwa al-hayyu al-qayyum...',
        translation: 'Allah - there is no deity except Him, the Ever-Living, the Sustainer of existence...',
        count: 1,
        reference: 'Surah Al-Baqarah 2:255',
        audioUrl: 'assets/sounds/azkar/ayatul_kursi.mp3',
        benefits: 'Protection from all harm, entry to Paradise',
      ),

      // 2. آخر آیات سورۃ بقرہ
      AzkarItem(
        id: 'morning_2',
        category: AzkarCategory.morning,
        arabic: 'آمَنَ الرَّسُولُ بِمَا أُنزِلَ إِلَيْهِ مِن رَّبِّهِ وَالْمُؤْمِنُونَ ۚ كُلٌّ آمَنَ بِاللَّهِ وَمَلَائِكَتِهِ وَكُتُبِهِ وَرُسُلِهِ لَا نُفَرِّقُ بَيْنَ أَحَدٍ مِّن رُّسُلِهِ ۚ وَقَالُوا سَمِعْنَا وَأَطَعْنَا ۖ غُفْرَانَكَ رَبَّنَا وَإِلَيْكَ الْمَصِيرُ',
        urdu: 'رہبر نے ایمان لایا اس چیز پر جو اس کی طرف از رب نازل ہوا اور مؤمنين نے بھی، سب نے اللہ پر، اس کے فرشتوں پر، اس کی کتابوں پر، اس کے رسولوں پر ایمان لایا، ہم ان کے رسولوں میں سے کسی میں تفریق نہیں کرتے، اور انہوں نے کہا: ہم نے سنا اور اطاعت کی، ہمارے پروردگار! تیری مغفرت چاہیے، اور تیری ہی طرف لوٹنا ہے۔',
        transliteration: 'Amanar rasulu bima unzila ilayhi min rabbihi...',
        translation: 'The Messenger has believed in what was revealed to him from his Lord, and [so have] the believers...',
        count: 1,
        reference: 'Surah Al-Baqarah 2:285-286',
        audioUrl: 'assets/sounds/azkar/last_two_baqarah.mp3',
        benefits: 'Suffices for the night, protection from evil',
      ),

      // 3. سورۃ الاخلاص، falaq، الناس (3 times)
      AzkarItem(
        id: 'morning_3',
        category: AzkarCategory.morning,
        arabic: 'قُلْ هُوَ اللَّهُ أَحَدٌ، اللَّهُ الصَّمَدُ، لَمْ يَلِدْ وَلَمْ يُولَدْ، وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
        urdu: 'کہو: وہ اللہ ایک ہے، اللہ بے نیاز ہے، نہ اس نے کوئی جنم دیا اور نہ وہ کسی سے پیدا ہوا، اور نہ اس کا کوئی ہم مرتبہ ہے۔',
        transliteration: 'Qul huwa Allahu ahad, Allahu as-samad...',
        translation: 'Say: He is Allah, the One, Allah the Eternal Refuge...',
        count: 3,
        reference: 'Surah Al-Ikhlas 112:1-4',
        audioUrl: 'assets/sounds/azkar/qul_huwa_allahu_ahad.mp3',
        benefits: 'Equivalent to 1/3 of Quran',
      ),

      AzkarItem(
        id: 'morning_4',
        category: AzkarCategory.morning,
        arabic: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ، مِن شَرِّ مَا خَلَقَ، وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ، وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ، وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
        urdu: 'کہو: میں پناہ مانگتا ہوں صبح کے رب کی، اس کی شر سے جو اس نے پیدا کیا، اور رات کے شر سے جب وہ ڈھل جائے، اور جادو کرنے والی عورتیں کی شر سے جو گانٹھوں میں دم کرتی ہیں، اور حسد کرنے والے کی شر سے جب وہ حسد کرے۔',
        transliteration: 'Qul a\'udhu bi rabbil-falaq, min sharri ma khalaq...',
        translation: 'Say: I seek refuge in the Lord of daybreak, from the evil of what He created...',
        count: 3,
        reference: 'Surah Al-Falaq 113:1-5',
        audioUrl: 'assets/sounds/azkar/qul_audhu_bi_rabbil_falaq.mp3',
        benefits: 'Protection from magic, envy, and all evil',
      ),

      AzkarItem(
        id: 'morning_5',
        category: AzkarCategory.morning,
        arabic: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ، مَلِكِ النَّاسِ، إِلَهِ النَّاسِ، مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ، الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ، مِنَ الْجِنَّةِ وَالنَّاسِ',
        urdu: 'کہو: میں پناہ مانگتا ہوں انسانوں کے رب کی، انسانوں کے بادشاہ کی، انسانوں کے معبود کی، وسوسہ ڈالنے والے خفیہ کی شر سے، جو انسانوں کے دلوں میں وسوسہ ڈالتا ہے، جنات اور انسانوں میں سے۔',
        transliteration: 'Qul a\'udhu bi rabbin-nas, malikin-nas, ilahin-nas...',
        translation: 'Say: I seek refuge in the Lord of mankind, the King of mankind, the God of mankind...',
        count: 3,
        reference: 'Surah An-Nas 114:1-6',
        audioUrl: 'assets/sounds/azkar/qul_audhu_bi_rabbin_nas.mp3',
        benefits: 'Protection from whisperings of Shaytan',
      ),

      // 4. سيد الاستغفار
      AzkarItem(
        id: 'morning_6',
        category: AzkarCategory.morning,
        arabic: 'اللَّهُمَّ أَنتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِن شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَيَّ، وَأَبُوءُ بِذَنبِي، فَاغْفِرْ لِي فَإِنَّهُ لَا يَغْفِرُ الذُّنُوبَ إِلَّا أَنتَ',
        urdu: 'اے اللہ! تو میرا رب ہے، تیری العبادت کے سوا کوئی معبود نہیں، تو نے مجھے پیدا کیا اور میں تera بندہ ہوں، اور میں تere عہد اور وعدے پر قائم رہوں گا جتنا میری استطاعت ہو، میں تيري پناہ مانگتا ہوں میری بدی کی شر سے، میں تيري نعمت کا اعتراف کرتا ہوں جو مجھ پر ہے، اور میں اپنا گناہ مانتا ہوں، پس مجھے بخش دے، کیونکہ گناہیں باختے تو ہی سکتے ہو۔',
        transliteration: 'Allahumma anta rabbi la ilaha illa anta...',
        translation: 'O Allah, You are my Lord, there is no deity except You...',
        count: 1,
        reference: 'Sahih al-Bukhari 6306',
        audioUrl: 'assets/sounds/azkar/sayyid_istighfar.mp3',
        benefits: 'Best form of seeking forgiveness, Paradise if dies that day',
      ),

      // 5. الصباح والمساء (General morning dua)
      AzkarItem(
        id: 'morning_7',
        category: AzkarCategory.morning,
        arabic: 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ، لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ، رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذَا الْيَوْمِ وَخَيْرَ مَا بَعْدَهُ، وَأَعُوذُ بِكَ مِن شَرِّ مَا فِي هَذَا الْيَوْمِ وَشَرِّ مَا بَعْدَهُ',
        urdu: 'ہم صبح کو پہنچ گئے اور صبح کی بادشاہی اللہ کی ہے، اور تعریف اللہ کے لیے ہے، اللہ کے سوا کوئی معبود نہیں، وہ واحد ہے، اس کا کوئی شریک نہیں، بادشاہی اسی کی ہے، تعریف بھی اسی کے لیے ہے، اور وہ ہر چیز پر قادر ہے، پروردگار! مجھے اس دن کی بھلائی اور اس کے بعد کی بھلائی دے، اور میں تیری پناہ مانگتا ہوں اس دن کی شر اور اس کے بعد کی شر سے۔',
        transliteration: 'Asbahna wa asbahal-mulku lillah...',
        translation: 'We have reached the morning and the dominion belongs to Allah...',
        count: 1,
        reference: 'Sahih Muslim 2723',
        audioUrl: 'assets/sounds/azkar/asbahna.mp3',
        benefits: 'Protection throughout the day',
      ),

      // 6. بسم الله التوكّل
      AzkarItem(
        id: 'morning_8',
        category: AzkarCategory.morning,
        arabic: 'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
        urdu: 'اللہ کے نام پر، میں اللہ پر بھروسہ کرتا ہوں، اور نہی حول ہے نہ قوت، اللہ کے سوا۔',
        transliteration: 'Bismillah, tawakkaltu \'ala Allah, wa la hawla wa la quwwata illa billah',
        translation: 'In the name of Allah, I put my trust in Allah, and there is no power except by Allah',
        count: 1,
        reference: 'Sunan Abi Dawud 5095',
        audioUrl: 'assets/sounds/azkar/bismillah_tawakkaltu.mp3',
        benefits: 'Suffices for all matters, protection from Shaytan',
      ),
    ];
  }

  /// Get evening azkar (أذكار المساء)
  static List<AzkarItem> getEveningAzkar() {
    return [
      // 1. آية الكرسي
      AzkarItem(
        id: 'evening_1',
        category: AzkarCategory.evening,
        arabic: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ...',
        urdu: 'اللہ ہی وہ ذات ہے جس کے سوا کوئی معبود نہیں، وہ حی اور قیوم ہے...',
        transliteration: 'Allahu la ilaha illa huwa al-hayyu al-qayyum...',
        translation: 'Allah - there is no deity except Him, the Ever-Living, the Sustainer...',
        count: 1,
        reference: 'Surah Al-Baqarah 2:255',
        audioUrl: 'assets/sounds/azkar/ayatul_kursi.mp3',
        benefits: 'Protection until morning',
      ),

      // 2. آخر آیات سورۃ بقرہ
      AzkarItem(
        id: 'evening_2',
        category: AzkarCategory.evening,
        arabic: 'آمَنَ الرَّسُولُ بِمَا أُنزِلَ إِلَيْهِ مِن رَّبِّهِ...',
        urdu: 'رہبر نے ایمان لایا اس چیز پر جو اس کی طرف از رب نازل ہوا...',
        transliteration: 'Amanar rasulu bima unzila ilayhi min rabbihi...',
        translation: 'The Messenger has believed in what was revealed to him...',
        count: 1,
        reference: 'Surah Al-Baqarah 2:285-286',
        audioUrl: 'assets/sounds/azkar/last_two_baqarah.mp3',
        benefits: 'Suffices for the night',
      ),

      // 3. سورۃ الاخلاص، falaq، الناس (3 times)
      AzkarItem(
        id: 'evening_3',
        category: AzkarCategory.evening,
        arabic: 'قُلْ هُوَ اللَّهُ أَحَدٌ...',
        urdu: 'کہو: وہ اللہ ایک ہے...',
        transliteration: 'Qul huwa Allahu ahad...',
        translation: 'Say: He is Allah, the One...',
        count: 3,
        reference: 'Surah Al-Ikhlas 112:1-4',
        audioUrl: 'assets/sounds/azkar/qul_huwa_allahu_ahad.mp3',
        benefits: 'Protection from all evil',
      ),

      AzkarItem(
        id: 'evening_4',
        category: AzkarCategory.evening,
        arabic: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ...',
        urdu: 'کہو: میں پناہ مانگتا ہوں صبح کے رب کی...',
        transliteration: 'Qul a\'udhu bi rabbil-falaq...',
        translation: 'Say: I seek refuge in the Lord of daybreak...',
        count: 3,
        reference: 'Surah Al-Falaq 113:1-5',
        audioUrl: 'assets/sounds/azkar/qul_audhu_bi_rabbil_falaq.mp3',
        benefits: 'Protection from magic and envy',
      ),

      AzkarItem(
        id: 'evening_5',
        category: AzkarCategory.evening,
        arabic: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ...',
        urdu: 'کہو: میں پناہ مانگتا ہوں انسانوں کے رب کی...',
        transliteration: 'Qul a\'udhu bi rabbin-nas...',
        translation: 'Say: I seek refuge in the Lord of mankind...',
        count: 3,
        reference: 'Surah An-Nas 114:1-6',
        audioUrl: 'assets/sounds/azkar/qul_audhu_bi_rabbin_nas.mp3',
        benefits: 'Protection from whisperings',
      ),

      // 4. سيد الاستغفار
      AzkarItem(
        id: 'evening_6',
        category: AzkarCategory.evening,
        arabic: 'اللَّهُمَّ أَنتَ رَبِّي لَا إِلَٰهَ إِلَّا أَنتَ...',
        urdu: 'اے اللہ! تو میرا رب ہے، تیری العبادت کے سوا کوئی معبود نہیں...',
        transliteration: 'Allahumma anta rabbi la ilaha illa anta...',
        translation: 'O Allah, You are my Lord, there is no deity except You...',
        count: 1,
        reference: 'Sahih al-Bukhari 6306',
        audioUrl: 'assets/sounds/azkar/sayyid_istighfar.mp3',
        benefits: 'Paradise if dies that night',
      ),

      // 5. المساء (General evening dua)
      AzkarItem(
        id: 'evening_7',
        category: AzkarCategory.evening,
        arabic: 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ، وَالْحَمْدُ لِلَّهِ...',
        urdu: 'ہم شام کو پہنچ گئے اور شام کی بادشاہی اللہ کی ہے، اور تعریف اللہ کے لیے ہے...',
        transliteration: 'Amsayna wa amsal-mulku lillah...',
        translation: 'We have reached the evening and the dominion belongs to Allah...',
        count: 1,
        reference: 'Sahih Muslim 2723',
        audioUrl: 'assets/sounds/azkar/amsayna.mp3',
        benefits: 'Protection throughout the night',
      ),

      // 6. بسم الله التوكّل
      AzkarItem(
        id: 'evening_8',
        category: AzkarCategory.evening,
        arabic: 'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ، وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
        urdu: 'اللہ کے نام پر، میں اللہ پر بھروسہ کرتا ہوں...',
        transliteration: 'Bismillah, tawakkaltu \'ala Allah...',
        translation: 'In the name of Allah, I put my trust in Allah...',
        count: 1,
        reference: 'Sunan Abi Dawud 5095',
        audioUrl: 'assets/sounds/azkar/bismillah_tawakkaltu.mp3',
        benefits: 'Suffices for all matters',
      ),
    ];
  }

  /// Get sleep azkar (أذكار النوم)
  static List<AzkarItem> getSleepAzkar() {
    return [
      // 1. آية الكرسي
      AzkarItem(
        id: 'sleep_1',
        category: AzkarCategory.sleep,
        arabic: 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ...',
        urdu: 'اللہ ہی وہ ذات ہے جس کے سوا کوئی معبود نہیں...',
        transliteration: 'Allahu la ilaha illa huwa al-hayyu al-qayyum...',
        translation: 'Allah - there is no deity except Him, the Ever-Living...',
        count: 1,
        reference: 'Surah Al-Baqarah 2:255',
        audioUrl: 'assets/sounds/azkar/ayatul_kursi.mp3',
        benefits: 'Angel guards you all night, no Shaytan comes near',
      ),

      // 2. آخر آیات سورۃ بقرہ
      AzkarItem(
        id: 'sleep_2',
        category: AzkarCategory.sleep,
        arabic: 'آمَنَ الرَّسُولُ بِمَا أُنزِلَ إِلَيْهِ مِن رَّبِّهِ...',
        urdu: 'رہبر نے ایمان لایا اس چیز پر جو اس کی طرف از رب نازل ہوا...',
        transliteration: 'Amanar rasulu bima unzila ilayhi min rabbihi...',
        translation: 'The Messenger has believed in what was revealed to him...',
        count: 1,
        reference: 'Surah Al-Baqarah 2:285-286',
        audioUrl: 'assets/sounds/azkar/last_two_baqarah.mp3',
        benefits: 'Suffices for the night',
      ),

      // 3. سورۃ الاخلاص، falaq، الناس (3 times) - blow into hands and wipe body
      AzkarItem(
        id: 'sleep_3',
        category: AzkarCategory.sleep,
        arabic: 'قُلْ هُوَ اللَّهُ أَحَدٌ... (ثلاث مرات، ثم ينفث في يديه ويمسح جسده)',
        urdu: 'کہو: وہ اللہ ایک ہے... (تین بار پڑھیں، پھر ہاتھوں پر دم کریں اور جسم پر پھیر لیں)',
        transliteration: 'Qul huwa Allahu ahad... (3 times, blow into hands, wipe body)',
        translation: 'Say: He is Allah, the One... (3 times, blow into hands, wipe body)',
        count: 3,
        reference: 'Surah Al-Ikhlas 112, Al-Falaq 113, An-Nas 114',
        audioUrl: 'assets/sounds/azkar/three_quls.mp3',
        benefits: 'Complete protection, Sunnah of Prophet ﷺ',
      ),

      // 4. النوم على الطهارة
      AzkarItem(
        id: 'sleep_4',
        category: AzkarCategory.sleep,
        arabic: 'اللَّهُمَّ بِاسْمِكَ أَمُوتُ وَأَحْيَا',
        urdu: 'اے اللہ! تیری نام پر مرتا ہوں اور تیری نام پر جیتا ہوں۔',
        transliteration: 'Allahumma bismika amutu wa ahya',
        translation: 'O Allah, in Your name I die and I live',
        count: 1,
        reference: 'Sahih al-Bukhari 6324',
        audioUrl: 'assets/sounds/azkar/bismika_amutu.mp3',
        benefits: 'Sleep on fitrah, angel makes dua for you',
      ),

      // 5. يدعو بما جاء في الحديث
      AzkarItem(
        id: 'sleep_5',
        category: AzkarCategory.sleep,
        arabic: 'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ',
        urdu: 'اے اللہ! مجھے تیری عذاب سے بچا لیں جس دن تو اپنے بندوں کو اٹھاے گا۔',
        transliteration: 'Allahumma qini \'adhabaka yawma tab\'athu \'ibadak',
        translation: 'O Allah, protect me from Your punishment on the Day You resurrect Your servants',
        count: 1,
        reference: 'Sunan Abi Dawud 5045',
        audioUrl: 'assets/sounds/azkar/qini_adhabak.mp3',
        benefits: 'Protection from Hellfire',
      ),

      // 6. آخر آیات سورۃ ہشربن
      AzkarItem(
        id: 'sleep_6',
        category: AzkarCategory.sleep,
        arabic: 'سُبْحَانَ رَبِّكَ رَبِّ الْعِزَّةِ عَمَّا يَصِفُونَ، وَسَلَامٌ عَلَى الْمُرْسَلِينَ، وَالْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
        urdu: 'تیرا رب، عزت کا رب، پاک ہے اس چیز سے جو یہ بیان کرتے ہیں، اور سلام ہو مرسلوں پر، اور تعریف اللہ کے لیے ہے، جہانوں کے رب کی۔',
        transliteration: 'Subhana rabbika rabbil-izzati \'amma yasifun...',
        translation: 'Exalted is your Lord, the Lord of might, above what they describe...',
        count: 1,
        reference: 'Surah As-Saffat 37:180-182',
        audioUrl: 'assets/sounds/azkar/subhana_rabbika.mp3',
        benefits: 'Great reward, angels pray for you',
      ),
    ];
  }

  /// Get after-prayer azkar (أذكار بعد الصلاة)
  static List<AzkarItem> getAfterPrayerAzkar() {
    return [
      AzkarItem(
        id: 'after_prayer_1',
        category: AzkarCategory.afterPrayer,
        arabic: 'أَسْتَغْفِرُ اللَّهَ (ثلاث مرات)',
        urdu: 'میں اللہ سے مغفرت مانگتا ہوں (تین بار)',
        transliteration: 'Astaghfirullah (3 times)',
        translation: 'I seek forgiveness from Allah (3 times)',
        count: 3,
        reference: 'Sahih Muslim 591',
        audioUrl: 'assets/sounds/azkar/astaghfirullah.mp3',
        benefits: 'Forgiveness of sins',
      ),
      AzkarItem(
        id: 'after_prayer_2',
        category: AzkarCategory.afterPrayer,
        arabic: 'اللَّهُمَّ أَنتَ السَّلَامُ وَمِنكَ السَّلَامُ، تَبَارَكْتَ يَا ذَا الْجَلَالِ وَالْإِكْرَامِ',
        urdu: 'اے اللہ! تو سلامت دےنے والا ہے، اور تیری طرف سے سلامتی ہے، تبارک تیری ذات، اے جلال اورکرم والے!대한',
        transliteration: 'Allahumma antas-salam wa minkas-salam...',
        translation: 'O Allah, You are Peace and from You comes peace...',
        count: 1,
        reference: 'Sahih Muslim 591',
        audioUrl: 'assets/sounds/azkar/antassalam.mp3',
        benefits: 'Great reward',
      ),
      AzkarItem(
        id: 'after_prayer_3',
        category: AzkarCategory.afterPrayer,
        arabic: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
        urdu: 'اللہ کے سوا کوئی معبود نہیں، وہ واحد ہے، اس کا کوئی شریک نہیں، بادشاہی اسی کی، تعریف بھی اسی کی، اور وہ ہر چیز پر قادر ہے۔',
        transliteration: 'La ilaha illa Allah wahdahu la sharika lah...',
        translation: 'There is no deity except Allah alone, He has no partner...',
        count: 1,
        reference: 'Sahih Muslim 594',
        audioUrl: 'assets/sounds/azkar/la_ilaha_illallah.mp3',
        benefits: 'Forgiveness equal to foam of sea',
      ),
      AzkarItem(
        id: 'after_prayer_4',
        category: AzkarCategory.afterPrayer,
        arabic: 'سُبْحَانَ اللَّهِ (33)، الْحَمْدُ لِلَّهِ (33)، اللَّهُ أَكْبَرُ (34)',
        urdu: 'سبحان اللہ (33)، الحمدللہ (33)، اللہ اکبر (34) -یں',
        transliteration: 'Subhan Allah (33), Alhamdulillah (33), Allahu Akbar (34)',
        translation: 'Glory to Allah (33), Praise to Allah (33), Allah is Greatest (34)',
        count: 100,
        reference: 'Sahih Muslim 596',
        audioUrl: 'assets/sounds/azkar/tasbih_fatima.mp3',
        benefits: 'Best dhikr after prayer (Tasbih Fatima)',
      ),
    ];
  }

  /// Get general azkar (أذكار عامة)
  static List<AzkarItem> getGeneralAzkar() {
    return [
      AzkarItem(
        id: 'general_1',
        category: AzkarCategory.general,
        arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ، سُبْحَانَ اللَّهِ الْعَظِيمِ',
        urdu: 'سبحان اللہ وبحمده، سبحان اللہ العظیم',
        transliteration: 'Subhan Allahi wa bihamdihi, Subhan Allahil-\'azim',
        translation: 'Glory and praise to Allah, Glory to Allah the Magnificent',
        count: 100,
        reference: 'Sahih al-Bukhari 6406',
        audioUrl: 'assets/sounds/azkar/subhanallah_wabihamdihi.mp3',
        benefits: 'Wipes away sins like foam of sea, palm tree in Paradise',
      ),
      AzkarItem(
        id: 'general_2',
        category: AzkarCategory.general,
        arabic: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ، لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ، وَهُوَ عَلَى كُلِّ شَيْءٍ قَدِيرٌ',
        urdu: 'لَا إِلَٰهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ...',
        transliteration: 'La ilaha illa Allah wahdahu la sharika lah...',
        translation: 'There is no deity except Allah alone...',
        count: 100,
        reference: 'Sahih al-Bukhari 6403',
        audioUrl: 'assets/sounds/azkar/la_ilaha_illallah_100.mp3',
        benefits: '100 slaves freed, 100 good deeds, 100 sins erased, protection from Shaytan',
      ),
      AzkarItem(
        id: 'general_3',
        category: AzkarCategory.general,
        arabic: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ',
        urdu: 'اے اللہ! محمد ﷺ اور محمد ﷺ کے آل پر درود بفرما، جیسے آپ نے ابراہیم اور ابراہیم کے آل پر درود بھیجا، بے شک تو تعریف کے قابل اور بہت بڑا ہے۔',
        transliteration: 'Allahumma salli \'ala Muhammadin wa \'ala ali Muhammad...',
        translation: 'O Allah, send prayers upon Muhammad and the family of Muhammad...',
        count: 10,
        reference: 'Sahih al-Bukhari 3370',
        audioUrl: 'assets/sounds/azkar/sallallahu_alayhi.mp3',
        benefits: '10 prayers from Allah, 10 sins erased, 10 degrees raised',
      ),
      AzkarItem(
        id: 'general_4',
        category: AzkarCategory.general,
        arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
        urdu: 'نہی حول ہے نہ قوت، اللہ کے سوا',
        transliteration: 'La hawla wa la quwwata illa billah',
        translation: 'There is no power and no strength except by Allah',
        count: 100,
        reference: 'Sahih al-Bukhari 7386',
        audioUrl: 'assets/sounds/azkar/la_hawla.mp3',
        benefits: 'Treasure from Paradise, cures 99 illnesses including anxiety',
      ),
    ];
  }

  /// Get all azkar grouped by category
  static Map<AzkarCategory, List<AzkarItem>> getAllAzkar() {
    return {
      AzkarCategory.morning: getMorningAzkar(),
      AzkarCategory.evening: getEveningAzkar(),
      AzkarCategory.sleep: getSleepAzkar(),
      AzkarCategory.afterPrayer: getAfterPrayerAzkar(),
      AzkarCategory.general: getGeneralAzkar(),
    };
  }

  /// Get azkar for a specific category
  static List<AzkarItem> getAzkarByCategory(AzkarCategory category) {
    return getAllAzkar()[category] ?? [];
  }
}