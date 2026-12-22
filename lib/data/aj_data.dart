/// Content for the "আজ শুক্রবার" gap features (v23). Short, sourced,
/// offline. Articles summarise well-known teachings with references;
/// no invented hadith numbers.
class AjItem {
  final String id;
  final String titleBn;
  final String titleEn;
  final String detailBn;
  final String detailEn;
  const AjItem(
    this.id,
    this.titleBn,
    this.titleEn,
    this.detailBn,
    this.detailEn,
  );
}

const fridaySunnah = <AjItem>[
  AjItem(
    'ghusl',
    'গোসল করা',
    'Take a bath (ghusl)',
    'জুম্মার দিন গোসল করা সুন্নত।',
    'Bathing on Friday is a sunnah.',
  ),
  AjItem(
    'miswak',
    'মিসওয়াক করা',
    'Use miswak',
    'মুখ পরিষ্কার রাখা সুন্নত।',
    'Cleaning the mouth is a sunnah.',
  ),
  AjItem(
    'clean_clothes',
    'পরিষ্কার পোশাক ও সুগন্ধি',
    'Clean clothes & perfume',
    'ভালো পোশাক পরা ও সুগন্ধি ব্যবহার।',
    'Wear good clothes and perfume.',
  ),
  AjItem(
    'kahf',
    'সূরা কাহফ পড়া',
    'Read Surah Al-Kahf',
    'শুক্রবার সূরা কাহফ পড়ার ফজিলত আছে।',
    'Reading Al-Kahf on Friday is virtuous.',
  ),
  AjItem(
    'durood',
    'বেশি বেশি দরুদ পড়া',
    'Send much durood',
    'জুম্মার দিন দরুদ বেশি পড়তে বলা হয়েছে।',
    'Send abundant blessings on Friday.',
  ),
  AjItem(
    'early_mosque',
    'আগেভাগে মসজিদে যাওয়া',
    'Go early to the mosque',
    'খুতবার আগে মসজিদে পৌঁছানো।',
    'Arrive before the khutbah.',
  ),
  AjItem(
    'listen_khutbah',
    'মনোযোগ দিয়ে খুতবা শোনা',
    'Listen to the khutbah',
    'খুতবার সময় চুপ করে শোনা।',
    'Listen silently during khutbah.',
  ),
  AjItem(
    'dua_asr',
    'আসরের পর দোয়া করা',
    'Dua after Asr',
    'দোয়া কবুলের সময় খোঁজা।',
    'Seek the hour of accepted dua.',
  ),
  AjItem(
    'nails',
    'নখ কাটা',
    'Trim nails',
    'পরিচ্ছন্নতার সুন্নত আমল।',
    'A sunnah of cleanliness.',
  ),
  AjItem(
    'sadaqah',
    'সদকা করা',
    'Give sadaqah',
    'সামর্থ্য অনুযায়ী দান করা।',
    'Give charity as able.',
  ),
];

const duroodCollection = <AjItem>[
  AjItem(
    'durood_ibrahim',
    'দরুদে ইব্রাহিম',
    'Durood-e-Ibrahim',
    'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ وَعَلَى آلِ مُحَمَّدٍ كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ إِنَّكَ حَمِيدٌ مَجِيدٌ',
    'Allahumma salli ala Muhammad wa ala aali Muhammad, kama sallaita ala Ibrahim wa ala aali Ibrahim, innaka hamidum majid.',
  ),
  AjItem(
    'durood_short',
    'সংক্ষিপ্ত দরুদ',
    'Short durood',
    'صَلَّى اللَّهُ عَلَيْهِ وَسَلَّمَ',
    'Sallallahu alaihi wa sallam.',
  ),
  AjItem(
    'durood_salam',
    'সালাম',
    'Salam',
    'السَّلَامُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ',
    'As-salamu alaika ayyuhan-nabiyyu wa rahmatullahi wa barakatuh.',
  ),
];

const goodDeeds = <AjItem>[
  AjItem('fajr_jamaat', 'ফজর জামাতে পড়া', 'Fajr in congregation', '', ''),
  AjItem('quran_read', 'কুরআন পড়া', 'Read Quran', '', ''),
  AjItem('morning_azkar', 'সকালের আজকার', 'Morning azkar', '', ''),
  AjItem('evening_azkar', 'সন্ধ্যার আজকার', 'Evening azkar', '', ''),
  AjItem('sadaqah', 'সদকা', 'Sadaqah', '', ''),
  AjItem('parents', 'বাবা-মায়ের খোঁজ নেওয়া', 'Care for parents', '', ''),
  AjItem('help', 'কাউকে সাহায্য করা', 'Help someone', '', ''),
  AjItem('istighfar', 'ইস্তেগফার', 'Istighfar', '', ''),
];

class Article {
  final String id;
  final String categoryBn;
  final String categoryEn;
  final String titleBn;
  final String titleEn;
  final String bodyBn;
  final String bodyEn;
  final String source;
  const Article(
    this.id,
    this.categoryBn,
    this.categoryEn,
    this.titleBn,
    this.titleEn,
    this.bodyBn,
    this.bodyEn,
    this.source,
  );
}

const articles = <Article>[
  Article(
    'jummah',
    'জুম্মা',
    'Jummah',
    'জুম্মার দিনের ফজিলত',
    'Virtues of Friday',
    'জুম্মা সপ্তাহের শ্রেষ্ঠ দিন। এদিন গোসল, পরিষ্কার পোশাক, সূরা কাহফ, বেশি দরুদ ও দোয়ার প্রতি যত্ন নেওয়া সুন্নত। আসরের পর দোয়া কবুলের একটি সময় আছে বলে হাদিসে এসেছে।',
    'Friday is the best day of the week. Bathing, clean clothes, Surah Al-Kahf, abundant durood and dua are sunnah; there is an hour after Asr when dua is accepted.',
    'সহীহ মুসলিম; সূরা আল-জুমুআ ৬২:৯',
  ),
  Article(
    'kahf',
    'কুরআন',
    'Quran',
    'সূরা কাহফ কেন পড়ব',
    'Why read Surah Al-Kahf',
    'সূরা কাহফে ঈমান, সম্পদ, জ্ঞান ও ক্ষমতার পরীক্ষার শিক্ষা আছে। শুক্রবার এটি পড়ার ফজিলতের কথা হাদিসে এসেছে।',
    'Al-Kahf teaches lessons of trials of faith, wealth, knowledge and power. Reading it on Friday is virtuous.',
    'সহীহ মুসলিম; সূরা আল-কাহফ ১৮',
  ),
  Article(
    'salah',
    'নামাজ',
    'Salah',
    'নামাজে মনোযোগ আনার উপায়',
    'Focus in prayer',
    'অজু যত্নে করা, অর্থ বুঝে পড়া, তাড়াহুড়া না করা এবং মৃত্যুর কথা স্মরণ করা খুশু বাড়ায়। নামাজ ঈমানদারের মিরাজ।',
    'Careful wudu, understanding the words, praying calmly and remembering death increase khushu.',
    'সূরা আল-মুমিনুন ২৩:১-২',
  ),
  Article(
    'durood',
    'দরুদ',
    'Durood',
    'দরুদের ফজিলত',
    'Virtues of durood',
    'আল্লাহ ও ফেরেশতারা নবী ﷺ-এর উপর দরুদ পাঠ করেন; ঈমানদারদেরও দরুদ ও সালাম পাঠ করতে বলা হয়েছে। একবার দরুদে আল্লাহ দশটি রহমত দেন বলে হাদিসে এসেছে।',
    'Allah and His angels send blessings on the Prophet ﷺ; believers are commanded to do the same. One durood brings ten mercies.',
    'সূরা আল-আহযাব ৩৩:৫৬; সহীহ মুসলিম',
  ),
  Article(
    'parents',
    'আখলাক',
    'Character',
    'বাবা-মায়ের হক',
    'Rights of parents',
    'বাবা-মায়ের সাথে উত্তম আচরণ, নরম কথা ও তাদের জন্য দোয়া করা কুরআনের নির্দেশ। তাদের সন্তুষ্টিতে আল্লাহর সন্তুষ্টি।',
    'Kind speech and dua for parents are commanded in the Quran; Allah’s pleasure lies in their pleasure.',
    'সূরা আল-ইসরা ১৭:২৩-২৪',
  ),
  Article(
    'sadaqah',
    'আখলাক',
    'Character',
    'সদকার বরকত',
    'Blessings of sadaqah',
    'সদকা সম্পদ কমায় না, বরং বরকত আনে ও বিপদ দূর করে। হাসিমুখে কথা বলাও সদকা।',
    'Sadaqah does not decrease wealth; it brings blessing and removes hardship. Even a smile is sadaqah.',
    'সহীহ মুসলিম; সহীহ বুখারী',
  ),
  Article(
    'istighfar',
    'জিকির',
    'Dhikr',
    'ইস্তেগফারের শক্তি',
    'Power of istighfar',
    'বেশি ইস্তেগফারে আল্লাহ রিজিক, বৃষ্টি ও সন্তান-সম্পদে বরকতের ওয়াদা করেছেন সূরা নূহে।',
    'Frequent istighfar brings provision and blessing, as promised in Surah Nuh.',
    'সূরা নূহ ৭১:১০-১২',
  ),
  Article(
    'fasting',
    'রোজা',
    'Fasting',
    'সোম ও বৃহস্পতিবারের রোজা',
    'Monday & Thursday fasts',
    'নবী ﷺ সোম ও বৃহস্পতিবার রোজা রাখতে পছন্দ করতেন, কারণ এদিন আমল আল্লাহর কাছে পেশ করা হয়।',
    'The Prophet ﷺ liked fasting Mondays and Thursdays, when deeds are presented to Allah.',
    'তিরমিযী',
  ),
];

class QuizQuestion {
  final String qBn;
  final String qEn;
  final List<String> optionsBn;
  final List<String> optionsEn;
  final int answer;
  final String explainBn;
  final String explainEn;
  const QuizQuestion(
    this.qBn,
    this.qEn,
    this.optionsBn,
    this.optionsEn,
    this.answer,
    this.explainBn,
    this.explainEn,
  );
}

const quizQuestions = <QuizQuestion>[
  QuizQuestion(
    'কুরআনে মোট কয়টি সূরা আছে?',
    'How many surahs are in the Quran?',
    ['১১০', '১১৪', '১২০', '৯৯'],
    ['110', '114', '120', '99'],
    1,
    'কুরআনে ১১৪টি সূরা আছে।',
    'The Quran has 114 surahs.',
  ),
  QuizQuestion(
    'সূরা কাহফ কোন দিন পড়া সুন্নত?',
    'On which day is Al-Kahf read?',
    ['সোমবার', 'শুক্রবার', 'শনিবার', 'বুধবার'],
    ['Monday', 'Friday', 'Saturday', 'Wednesday'],
    1,
    'শুক্রবার সূরা কাহফ পড়ার ফজিলত আছে।',
    'Al-Kahf is read on Friday.',
  ),
  QuizQuestion(
    'ইসলামের প্রথম স্তম্ভ কোনটি?',
    'First pillar of Islam?',
    ['নামাজ', 'রোজা', 'কালিমা (শাহাদা)', 'হজ'],
    ['Salah', 'Fasting', 'Shahada', 'Hajj'],
    2,
    'শাহাদা ইসলামের প্রথম স্তম্ভ।',
    'Shahada is the first pillar.',
  ),
  QuizQuestion(
    'কোন সূরাকে কুরআনের হৃদয় বলা হয়?',
    'Heart of the Quran?',
    ['মূলক', 'ইয়াসীন', 'কাহফ', 'রহমান'],
    ['Mulk', 'Yasin', 'Kahf', 'Rahman'],
    1,
    'সূরা ইয়াসীনকে কুরআনের হৃদয় বলা হয়।',
    'Yasin is the heart of the Quran.',
  ),
  QuizQuestion(
    'আয়াতুল কুরসি কোন সূরায়?',
    'Ayatul Kursi is in which surah?',
    ['আলে ইমরান', 'বাকারা', 'নিসা', 'মায়িদা'],
    ['Aal-e-Imran', 'Baqarah', 'Nisa', 'Maidah'],
    1,
    'আয়াতুল কুরসি সূরা বাকারা ২:২৫৫।',
    'Ayatul Kursi is Baqarah 2:255.',
  ),
  QuizQuestion(
    'রমজান হিজরি বছরের কততম মাস?',
    'Ramadan is which Hijri month?',
    ['৭ম', '৮ম', '৯ম', '১০ম'],
    ['7th', '8th', '9th', '10th'],
    2,
    'রমজান ৯ম হিজরি মাস।',
    'Ramadan is the 9th month.',
  ),
  QuizQuestion(
    'জুম্মার নামাজ কোন ওয়াক্তের বদলে পড়া হয়?',
    'Jummah replaces which prayer?',
    ['ফজর', 'যুহর', 'আসর', 'মাগরিব'],
    ['Fajr', 'Dhuhr', 'Asr', 'Maghrib'],
    1,
    'জুম্মা যুহরের বদলে পড়া হয়।',
    'Jummah replaces Dhuhr.',
  ),
  QuizQuestion(
    'প্রথম ওহি কোন সূরার আয়াত?',
    'First revelation was from?',
    ['ফাতিহা', 'আলাক', 'মুদ্দাসসির', 'কদর'],
    ['Fatiha', 'Alaq', 'Muddaththir', 'Qadr'],
    1,
    'সূরা আলাকের প্রথম আয়াত প্রথম ওহি।',
    'First verses of Alaq.',
  ),
  QuizQuestion(
    'কিবলা কোন শহরের দিকে?',
    'Qibla faces which city?',
    ['মদিনা', 'জেরুজালেম', 'মক্কা', 'তায়েফ'],
    ['Madinah', 'Jerusalem', 'Makkah', 'Taif'],
    2,
    'কিবলা মক্কার কাবার দিকে।',
    'Qibla faces the Kaaba in Makkah.',
  ),
  QuizQuestion(
    'লাইলাতুল কদর কোন মাসে?',
    'Laylatul Qadr is in?',
    ['শাবান', 'রমজান', 'মুহররম', 'রজব'],
    ['Shaban', 'Ramadan', 'Muharram', 'Rajab'],
    1,
    'লাইলাতুল কদর রমজানে।',
    'Laylatul Qadr is in Ramadan.',
  ),
];
