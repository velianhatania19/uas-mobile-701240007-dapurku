import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/recipe_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  // Daftar 30 resep bawaan (5 resep per kategori) untuk SQLite baru & mode Web
  static final List<RecipeModel> _initialRecipes = [
    // === SARAPAN (5) ===
    RecipeModel(
      title: 'Nasi Goreng Kampung Spesial',
      category: 'Sarapan',
      prepTime: 20,
      servings: 2,
      ingredients:
          '- 2 piring nasi putih dingin\n'
          '- 2 butir telur ayam\n'
          '- 3 siung bawang merah\n'
          '- 2 siung bawang putih\n'
          '- 2 sdm kecap manis\n'
          '- 1 sdt terasi bakar\n'
          '- 1/2 sdt garam dan kaldu bubuk',
      steps:
          '1. Haluskan bawang merah, bawang putih, dan terasi.\n'
          '2. Tumis bumbu halus hingga harum, lalu masukkan telur dan buat orak-arik.\n'
          '3. Masukkan nasi putih, aduk rata dengan api sedang.\n'
          '4. Tambahkan kecap manis, garam, dan kaldu bubuk. Masak hingga matang dan sajikan hangat.',
      isFavorite: true,
      createdAt: '2026-12-10',
    ),
    RecipeModel(
      title: 'Bubur Ayam Kuah Kuning Komplit',
      category: 'Sarapan',
      prepTime: 35,
      servings: 4,
      ingredients:
          '- 200 gr beras cuci bersih\n'
          '- 1500 ml air kaldu ayam\n'
          '- 250 gr dada ayam rebus suwir\n'
          '- 2 lembar daun salam\n'
          '- 2 siung bawang putih halus\n'
          '- 2 cm kunyit untuk kuah kuning\n'
          '- 2 sdm bawang goreng dan cakwe secukupnya',
      steps:
          '1. Rebus beras bersama air kaldu dan daun salam sambil sesekali diaduk hingga menjadi bubur lembut.\n'
          '2. Tumis bawang putih dan kunyit halus, lalu masukkan sisa kaldu untuk membuat kuah kuning.\n'
          '3. Tuang bubur ke mangkuk, siram kuah kuning, lalu beri ayam suwir, cakwe, dan bawang goreng.',
      isFavorite: false,
      createdAt: '2026-12-10',
    ),
    RecipeModel(
      title: 'Roti Bakar Telur Keju Lumer',
      category: 'Sarapan',
      prepTime: 10,
      servings: 2,
      ingredients:
          '- 4 lembar roti tawar tebal\n'
          '- 2 butir telur ayam\n'
          '- 2 lembar keju cheddar\n'
          '- 2 sdm margarin\n'
          '- 1 batang daun bawang iris\n'
          '- 1/4 sdt lada dan garam',
      steps:
          '1. Kocok telur bersama daun bawang, garam, dan lada.\n'
          '2. Panaskan margarin di teflon, tuang telur lalu letakkan 2 lembar roti di atasnya.\n'
          '3. Balik saat telur matang, beri keju dan lipat dengan lembar roti lainnya.\n'
          '4. Panggang kedua sisi hingga kecokelatan renyah dan keju meleleh.',
      isFavorite: true,
      createdAt: '2026-12-10',
    ),
    RecipeModel(
      title: 'Lontong Sayur Labu Siam Gurih',
      category: 'Sarapan',
      prepTime: 40,
      servings: 4,
      ingredients:
          '- 4 buah lontong siap pakai\n'
          '- 300 gr labu siam potong korek api\n'
          '- 500 ml santan encer\n'
          '- 200 ml santan kental\n'
          '- 4 siung bawang merah\n'
          '- 3 buah cabai merah keriting\n'
          '- 2 lembar daun salam dan 1 batang serai',
      steps:
          '1. Haluskan bawang merah dan cabai, lalu tumis bersama daun salam dan serai hingga wangi.\n'
          '2. Tuang santan encer dan masukkan labu siam, masak hingga setengah empuk.\n'
          '3. Tuang santan kental, bumbui garam dan gula, aduk perlahan agar santan tidak pecah.\n'
          '4. Sajikan hangat di atas potongan lontong dengan telur rebus.',
      isFavorite: false,
      createdAt: '2026-12-10',
    ),
    RecipeModel(
      title: 'Omelet Sayur Sosis Praktis',
      category: 'Sarapan',
      prepTime: 12,
      servings: 2,
      ingredients:
          '- 3 butir telur ayam\n'
          '- 2 buah sosis sapi iris tipis\n'
          '- 50 gr wortel parut halus\n'
          '- 1 batang daun bawang iris\n'
          '- 2 sdm susu cair\n'
          '- 1 sdm mentega dan 1/2 sdt garam',
      steps:
          '1. Kocok telur dengan susu cair, garam, dan merica hingga berbusa.\n'
          '2. Masukkan sosis, wortel, dan daun bawang, aduk merata.\n'
          '3. Lelehkan mentega di wajan antilengket dengan api kecil.\n'
          '4. Tuang adonan, masak hingga bagian bawah kecokelatan, lipat dua dan sajikan.',
      isFavorite: false,
      createdAt: '2026-12-10',
    ),

    // === MAKAN SIANG (5) ===
    RecipeModel(
      title: 'Soto Ayam Lamongan Kuah Kuning',
      category: 'Makan Siang',
      prepTime: 45,
      servings: 4,
      ingredients:
          '- 500 gr daging ayam kampung\n'
          '- 1500 ml air\n'
          '- 4 siung bawang putih\n'
          '- 6 siung bawang merah\n'
          '- 3 cm kunyit bakar\n'
          '- 2 batang serai memarkan\n'
          '- 3 lembar daun jeruk\n'
          '- 100 gr soun seduh dan kol iris',
      steps:
          '1. Rebus ayam hingga empuk, lalu suwir dagingnya dan sisihkan kaldunya.\n'
          '2. Haluskan bawang merah, bawang putih, dan kunyit, lalu tumis bersama serai dan daun jeruk.\n'
          '3. Masukkan tumisan bumbu ke dalam kaldu ayam dan masak hingga mendidih harum.\n'
          '4. Tata soun, kol, dan ayam suwir di mangkuk, lalu siram kuah soto panas.',
      isFavorite: true,
      createdAt: '2026-12-11',
    ),
    RecipeModel(
      title: 'Ayam Bakar Madu Kecap Teflon',
      category: 'Makan Siang',
      prepTime: 40,
      servings: 4,
      ingredients:
          '- 500 gr paha ayam bersihkan\n'
          '- 3 sdm kecap manis\n'
          '- 2 sdm madu murni\n'
          '- 4 siung bawang putih halus\n'
          '- 1 sdt ketumbar bubuk\n'
          '- 200 ml air kelapa\n'
          '- 1 sdm air jeruk nipis',
      steps:
          '1. Ungkep ayam bersama bawang putih, ketumbar, air kelapa, dan sebagian kecap hingga bumbu meresap.\n'
          '2. Campurkan sisa bumbu ungkep dengan madu dan kecap manis sebagai olesan.\n'
          '3. Panggang ayam di teflon sambil diolesi bumbu madu bolak-balik hingga berkaramel harum.',
      isFavorite: true,
      createdAt: '2026-12-11',
    ),
    RecipeModel(
      title: 'Gado-Gado Siram Bumbu Kacang',
      category: 'Makan Siang',
      prepTime: 25,
      servings: 3,
      ingredients:
          '- 150 gr kacang tanah goreng\n'
          '- 100 gr kangkung dan tauge rebus\n'
          '- 100 gr kol dan kacang panjang rebus\n'
          '- 2 buah tahu goreng potong dadu\n'
          '- 2 butir telur rebus\n'
          '- 40 gr gula merah dan 2 siung bawang putih\n'
          '- 150 ml air hangat dan 1 sdm air asam jawa',
      steps:
          '1. Haluskan kacang goreng, bawang putih, cabai, dan gula merah.\n'
          '2. Masak bumbu kacang dengan air hangat dan air asam hingga mengental berminyak.\n'
          '3. Tata sayuran rebus, tahu, dan telur di piring.\n'
          '4. Siram saus kacang dan tambahkan kerupuk serta emping.',
      isFavorite: false,
      createdAt: '2026-12-11',
    ),
    RecipeModel(
      title: 'Ikan Nila Goreng Sambal Mangga',
      category: 'Makan Siang',
      prepTime: 30,
      servings: 2,
      ingredients:
          '- 2 ekor ikan nila bersihkan\n'
          '- 1 buah mangga muda serut memanjang\n'
          '- 5 buah cabai rawit merah\n'
          '- 3 siung bawang merah\n'
          '- 1 sdt terasi bakar\n'
          '- 2 siung bawang putih dan 1 cm kunyit untuk marinasi\n'
          '- 1/2 sdt garam',
      steps:
          '1. Lumuri ikan dengan bumbu halus bawang putih, kunyit, dan garam selama 15 menit.\n'
          '2. Goreng ikan dalam minyak panas hingga garing keemasan.\n'
          '3. Ulek cabai, bawang merah, terasi, gula, dan garam, lalu aduk dengan serutan mangga muda.\n'
          '4. Sajikan ikan goreng bersama sambal mangga segar.',
      isFavorite: false,
      createdAt: '2026-12-11',
    ),
    RecipeModel(
      title: 'Sayur Asem Jakarta Segar',
      category: 'Makan Siang',
      prepTime: 25,
      servings: 4,
      ingredients:
          '- 100 gr labu siam potong dadu\n'
          '- 1 buah jagung manis potong 4\n'
          '- 100 gr kacang panjang potong\n'
          '- 50 gr daun melinjo dan buah melinjo\n'
          '- 2 sdm asam jawa larutkan\n'
          '- 5 siung bawang merah dan 3 buah cabai merah\n'
          '- 1500 ml air dan 1 sdm gula merah',
      steps:
          '1. Didihkan air bersama jagung manis, melinjo, dan bumbu halus bawang merah serta cabai.\n'
          '2. Masukkan labu siam dan kacang panjang.\n'
          '3. Tuang air asam jawa, gula merah, garam, dan daun melinjo.\n'
          '4. Masak hingga semua sayuran matang namun tetap segar.',
      isFavorite: false,
      createdAt: '2026-12-11',
    ),

    // === MAKAN MALAM (5) ===
    RecipeModel(
      title: 'Rendang Daging Sapi Empuk',
      category: 'Makan Malam',
      prepTime: 90,
      servings: 6,
      ingredients:
          '- 500 gr daging sapi potong kotak\n'
          '- 500 ml santan kental\n'
          '- 500 ml santan encer\n'
          '- 8 siung bawang merah\n'
          '- 5 siung bawang putih\n'
          '- 6 buah cabai merah besar\n'
          '- 3 cm lengkuas, 2 batang serai, 3 lembar daun jeruk, 1 lembar daun kunyit',
      steps:
          '1. Haluskan bawang merah, bawang putih, cabai, dan jahe.\n'
          '2. Masak santan encer bersama bumbu halus, serai, lengkuas, dan dedaunan hingga mendidih.\n'
          '3. Masukkan daging sapi, masak hingga santan menyusut dan daging empuk.\n'
          '4. Tuang santan kental, aduk terus dengan api kecil hingga bumbu mengental gelap berminyak.',
      isFavorite: true,
      createdAt: '2026-12-12',
    ),
    RecipeModel(
      title: 'Capcay Kuah Kental Udang Bakso',
      category: 'Makan Malam',
      prepTime: 20,
      servings: 3,
      ingredients:
          '- 150 gr udang kupas\n'
          '- 5 butir bakso sapi iris\n'
          '- 100 gr kembang kol dan brokoli\n'
          '- 1 buah wortel iris serong\n'
          '- 100 gr sawi putih potong\n'
          '- 3 siung bawang putih cincang\n'
          '- 2 sdm saus tiram dan 1 sdm maizena larutkan',
      steps:
          '1. Tumis bawang putih hingga harum, masukkan udang dan bakso hingga berubah warna.\n'
          '2. Masukkan wortel, kembang kol, dan sedikit air, masak sebentar.\n'
          '3. Tambahkan brokoli, sawi putih, saus tiram, garam, dan merica.\n'
          '4. Tuang larutan maizena, aduk hingga kuah mengental bening dan angkat.',
      isFavorite: false,
      createdAt: '2026-12-12',
    ),
    RecipeModel(
      title: 'Sup Iga Sapi Bening Rempah',
      category: 'Makan Malam',
      prepTime: 60,
      servings: 4,
      ingredients:
          '- 500 gr iga sapi potong\n'
          '- 1500 ml air\n'
          '- 2 buah wortel dan 2 buah kentang potong\n'
          '- 4 siung bawang putih memarkan\n'
          '- 3 butir kapulaga dan 2 bunga lawang\n'
          '- 1/2 sdt pala bubuk\n'
          '- 2 batang daun bawang dan seledri',
      steps:
          '1. Rebus iga sapi sebentar, buang air rebusan pertama, lalu rebus ulang dengan air bersih hingga empuk.\n'
          '2. Tumis bawang putih dan rempah kering, masukkan ke dalam panci kaldu iga.\n'
          '3. Masukkan wortel dan kentang, masak hingga lunak.\n'
          '4. Bumbui garam dan merica, lalu taburi daun bawang, seledri, dan bawang goreng.',
      isFavorite: false,
      createdAt: '2026-12-12',
    ),
    RecipeModel(
      title: 'Tumis Kangkung Terasi Bawang Putih',
      category: 'Makan Malam',
      prepTime: 10,
      servings: 2,
      ingredients:
          '- 2 ikat kangkung siangi\n'
          '- 4 siung bawang putih iris tipis\n'
          '- 4 siung bawang merah iris\n'
          '- 3 buah cabai merah iris serong\n'
          '- 1/2 sdt terasi goreng\n'
          '- 1 sdm saus tiram dan 50 ml air',
      steps:
          '1. Panaskan sedikit minyak dengan api besar, tumis bawang merah, bawang putih, dan cabai hingga wangi.\n'
          '2. Masukkan terasi, aduk hingga larut.\n'
          '3. Masukkan kangkung, saus tiram, garam, dan air, aduk cepat selama 2 menit agar tetap hijau renyah.',
      isFavorite: false,
      createdAt: '2026-12-12',
    ),
    RecipeModel(
      title: 'Nasi Telur Pontianak Bawang Crispy',
      category: 'Makan Malam',
      prepTime: 12,
      servings: 1,
      ingredients:
          '- 1 piring nasi putih hangat\n'
          '- 2 butir telur ayam\n'
          '- 3 siung bawang putih cincang kasar\n'
          '- 1 sdm kecap asin\n'
          '- 1 sdm kecap manis\n'
          '- 1/2 sdt minyak wijen\n'
          '- 2 sdm minyak goreng',
      steps:
          '1. Goreng bawang putih cincang hingga kuning keemasan, angkat dan sisihkan.\n'
          '2. Goreng telur mata sapi setengah matang di minyak bekas bawang.\n'
          '3. Siram campuran kecap asin, kecap manis, dan minyak wijen di atas wajan panas sebentar.\n'
          '4. Sajikan telur di atas nasi hangat dengan siraman kuah kecap dan bawang putih goreng.',
      isFavorite: true,
      createdAt: '2026-12-12',
    ),

    // === CAMILAN (5) ===
    RecipeModel(
      title: 'Pisang Goreng Krispi Madu',
      category: 'Camilan',
      prepTime: 15,
      servings: 3,
      ingredients:
          '- 6 buah pisang kepok matang\n'
          '- 120 gr tepung terigu\n'
          '- 30 gr tepung beras\n'
          '- 2 sdm madu murni\n'
          '- 150 ml air es\n'
          '- 1/4 sdt garam',
      steps:
          '1. Campurkan tepung terigu, tepung beras, garam, madu, dan air es hingga adonan kental.\n'
          '2. Belah pisang kepok membentuk kipas.\n'
          '3. Celupkan pisang ke dalam adonan tepung.\n'
          '4. Goreng dalam minyak panas hingga keemasan dan renyah.',
      isFavorite: false,
      createdAt: '2026-12-12',
    ),
    RecipeModel(
      title: 'Bakwan Jagung Manis Renyah',
      category: 'Camilan',
      prepTime: 20,
      servings: 4,
      ingredients:
          '- 2 buah jagung manis pipil\n'
          '- 100 gr tepung terigu\n'
          '- 2 sdm tepung beras\n'
          '- 1 batang daun bawang dan seledri iris\n'
          '- 3 siung bawang putih halus\n'
          '- 1 butir telur ayam\n'
          '- 100 ml air dan 1/2 sdt ketumbar',
      steps:
          '1. Ulek kasar sebagian jagung manis agar adonan lebih manis dan menyatu.\n'
          '2. Campurkan jagung, tepung terigu, tepung beras, telur, bumbu halus, daun bawang, dan air.\n'
          '3. Ambil 1 sendok makan adonan lalu goreng pipih di pinggiran wajan.\n'
          '4. Goreng hingga kering keemasan dan tiriskan.',
      isFavorite: false,
      createdAt: '2026-12-12',
    ),
    RecipeModel(
      title: 'Cireng Bumbu Rujak Pedas Manis',
      category: 'Camilan',
      prepTime: 25,
      servings: 4,
      ingredients:
          '- 200 gr tepung tapioka\n'
          '- 200 ml air mendidih\n'
          '- 3 siung bawang putih parut\n'
          '- 1 batang daun bawang iris halus\n'
          '- 80 gr gula merah untuk sambal rujak\n'
          '- 4 buah cabai rawit dan 1 sdm air asam jawa',
      steps:
          '1. Campur 50 gr tapioka dengan bawang putih, garam, daun bawang, dan air di panci, masak hingga jadi biang bening.\n'
          '2. Tuang biang ke sisa tapioka kering, aduk asal tercampur membentuk adonan kasar.\n'
          '3. Pipihkan adonan lalu goreng dalam minyak sedang hingga mengembang renyah.\n'
          '4. Ulek cabai, gula merah, garam, dan air asam jawa untuk cocolan rujak.',
      isFavorite: true,
      createdAt: '2026-12-12',
    ),
    RecipeModel(
      title: 'Tahu Crispy Cabai Garam',
      category: 'Camilan',
      prepTime: 18,
      servings: 3,
      ingredients:
          '- 6 buah tahu putih potong dadu\n'
          '- 80 gr tepung maizena\n'
          '- 5 siung bawang putih cincang halus\n'
          '- 5 buah cabai rawit merah iris\n'
          '- 2 batang daun bawang iris\n'
          '- 1/2 sdt kaldu jamur dan merica',
      steps:
          '1. Balurkan potongan tahu ke dalam tepung maizena berbumbu garam hingga rata.\n'
          '2. Goreng tahu hingga kering renyah, angkat dan tiriskan.\n'
          '3. Tumis bawang putih dan cabai rawit tanpa banyak minyak hingga garing wangi.\n'
          '4. Masukkan tahu goreng, daun bawang, dan kaldu jamur, aduk cepat lalu sajikan.',
      isFavorite: false,
      createdAt: '2026-12-12',
    ),
    RecipeModel(
      title: 'Martabak Telur Mini Kulit Lumpia',
      category: 'Camilan',
      prepTime: 18,
      servings: 5,
      ingredients:
          '- 10 lembar kulit lumpia\n'
          '- 3 butir telur bebek atau ayam\n'
          '- 100 gr daging cincang tumis\n'
          '- 3 batang daun bawang iris tipis\n'
          '- 1/2 sdt bubuk kari\n'
          '- 1/2 sdt garam dan lada',
      steps:
          '1. Kocok telur bersama daging cincang, daun bawang, bubuk kari, garam, dan lada.\n'
          '2. Letakkan kulit lumpia di teflon datar beroles minyak, tuang 2 sdm adonan isian di tengahnya.\n'
          '3. Lipat sisi kulit lumpia menyerupai amplop persegi.\n'
          '4. Goreng dengan api kecil sambil dibolak-balik hingga renyah keemasan.',
      isFavorite: false,
      createdAt: '2026-12-12',
    ),

    // === MINUMAN (5) ===
    RecipeModel(
      title: 'Es Teh Tarik Kayu Manis',
      category: 'Minuman',
      prepTime: 10,
      servings: 2,
      ingredients:
          '- 2 kantong teh hitam pekat\n'
          '- 250 ml air panas\n'
          '- 100 ml susu evaporasi\n'
          '- 3 sdm susu kental manis\n'
          '- 1 batang kecil kayu manis\n'
          '- 1 gelas es batu',
      steps:
          '1. Seduh teh hitam dan kayu manis dalam air panas selama 5 menit.\n'
          '2. Campurkan susu evaporasi dan susu kental manis ke dalam teh.\n'
          '3. Tarik teh dari satu gelas ke gelas lain hingga berbusa lembut.\n'
          '4. Tuang ke gelas berisi es batu dan sajikan dingin.',
      isFavorite: false,
      createdAt: '2026-12-13',
    ),
    RecipeModel(
      title: 'Wedang Jahe Gula Aren Hangat',
      category: 'Minuman',
      prepTime: 15,
      servings: 2,
      ingredients:
          '- 60 gr jahe emprit bakar memarkan\n'
          '- 2 batang serai memarkan\n'
          '- 60 gr gula aren sisir halus\n'
          '- 2 lembar daun pandan\n'
          '- 600 ml air',
      steps:
          '1. Rebus air bersama jahe bakar, serai, dan daun pandan selama 10 menit hingga aromanya keluar.\n'
          '2. Masukkan gula aren, aduk hingga larut sempurna.\n'
          '3. Saring ke dalam cangkir dan nikmati selagi hangat.',
      isFavorite: false,
      createdAt: '2026-12-13',
    ),
    RecipeModel(
      title: 'Es Kopi Susu Gula Aren Rumahan',
      category: 'Minuman',
      prepTime: 8,
      servings: 1,
      ingredients:
          '- 2 sdt kopi hitam instan atau espresso 50 ml\n'
          '- 120 ml susu cair full cream\n'
          '- 2 sdm sirup gula aren cair\n'
          '- 1 gelas es batu secukupnya',
      steps:
          '1. Seduh kopi dengan 50 ml air panas lalu biarkan sedikit hangat.\n'
          '2. Tuang sirup gula aren ke dasar gelas, tambahkan es batu hingga penuh.\n'
          '3. Tuang susu cair full cream perlahan.\n'
          '4. Akhiri dengan menuangkan kopi di atasnya agar terbentuk gradasi cantik.',
      isFavorite: true,
      createdAt: '2026-12-13',
    ),
    RecipeModel(
      title: 'Es Timun Serut Selasih Jeruk Nipis',
      category: 'Minuman',
      prepTime: 10,
      servings: 3,
      ingredients:
          '- 2 buah timun buang bijinya dan serut\n'
          '- 1 sdm biji selasih rendam air hangat\n'
          '- 2 buah jeruk nipis peras airnya\n'
          '- 4 sdm sirup melon atau gula cair\n'
          '- 400 ml air dingin dan es batu',
      steps:
          '1. Campurkan serutan timun, air jeruk nipis, dan sirup melon dalam wadah.\n'
          '2. Tambahkan air dingin dan biji selasih yang sudah mengembang.\n'
          '3. Aduk rata, tambahkan es batu dan irisan jeruk nipis, lalu sajikan.',
      isFavorite: false,
      createdAt: '2026-12-13',
    ),
    RecipeModel(
      title: 'Smoothie Mangga Yogurt Segar',
      category: 'Minuman',
      prepTime: 8,
      servings: 2,
      ingredients:
          '- 250 gr daging buah mangga harum manis beku\n'
          '- 150 ml yogurt plain\n'
          '- 100 ml susu cair dingin\n'
          '- 2 sdm madu murni',
      steps:
          '1. Masukkan mangga beku, yogurt, susu cair, dan madu ke dalam blender.\n'
          '2. Haluskan hingga teksturnya lembut mengental.\n'
          '3. Tuang ke gelas saji dan beri potongan mangga segar sebagai topping.',
      isFavorite: false,
      createdAt: '2026-12-13',
    ),

    // === KUE & DESSERT (5) ===
    RecipeModel(
      title: 'Puding Cokelat Saus Vla Vanila',
      category: 'Kue & Dessert',
      prepTime: 30,
      servings: 6,
      ingredients:
          '- 1 bungkus agar-agar cokelat\n'
          '- 700 ml susu cair full cream\n'
          '- 80 gr gula pasir\n'
          '- 50 gr dark cooking chocolate\n'
          '- 200 ml susu cair untuk vla\n'
          '- 1 sdm tepung maizena dan 1/2 sdt vanila',
      steps:
          '1. Masak agar-agar, susu cair, gula, dan cokelat batang sambil diaduk hingga mendidih.\n'
          '2. Tuang ke cetakan dan dinginkan hingga mengeras.\n'
          '3. Untuk vla, panaskan susu, vanila, dan larutan maizena hingga mengental.\n'
          '4. Sajikan puding dingin dengan siraman saus vla vanila.',
      isFavorite: true,
      createdAt: '2026-12-14',
    ),
    RecipeModel(
      title: 'Klepon Ketan Isi Gula Merah',
      category: 'Kue & Dessert',
      prepTime: 35,
      servings: 6,
      ingredients:
          '- 200 gr tepung ketan putih\n'
          '- 2 sdm tepung beras\n'
          '- 175 ml air pandan hangat\n'
          '- 100 gr gula merah sisir halus\n'
          '- 150 gr kelapa parut kukus dengan 1/4 sdt garam',
      steps:
          '1. Uleni tepung ketan, tepung beras, dan air pandan hangat hingga bisa dipulung.\n'
          '2. Ambil sedikit adonan, pipihkan, isi gula merah sisir, lalu bulatkan rapat.\n'
          '3. Rebus bulatan klepon dalam air mendidih hingga mengapung matang.\n'
          '4. Tiriskan dan gulingkan di atas kelapa parut kukus.',
      isFavorite: false,
      createdAt: '2026-12-14',
    ),
    RecipeModel(
      title: 'Bolu Pisang Kukus Tanpa Mixer',
      category: 'Kue & Dessert',
      prepTime: 40,
      servings: 6,
      ingredients:
          '- 3 buah pisang ambon matang lumatkan\n'
          '- 150 gr tepung terigu\n'
          '- 100 gr gula pasir\n'
          '- 2 butir telur ayam\n'
          '- 80 ml minyak goreng\n'
          '- 1 sdt soda kue dan 1/2 sdt vanili',
      steps:
          '1. Kocok telur, gula, dan vanili dengan garpu atau whisk hingga gula larut.\n'
          '2. Masukkan pisang lumat, lalu ayak tepung terigu dan soda kue sambil diaduk rata.\n'
          '3. Tuang minyak goreng dan aduk balik hingga licin.\n'
          '4. Kukus dalam loyang oles margarin selama 30 menit dengan tutup dibungkus serbet.',
      isFavorite: false,
      createdAt: '2026-12-14',
    ),
    RecipeModel(
      title: 'Dadar Gulung Unti Kelapa Pandan',
      category: 'Kue & Dessert',
      prepTime: 40,
      servings: 6,
      ingredients:
          '- 150 gr tepung terigu\n'
          '- 350 ml santan cair pandan\n'
          '- 1 butir telur ayam\n'
          '- 150 gr kelapa parut setengah tua untuk unti\n'
          '- 100 gr gula merah dan 1 lembar daun pandan',
      steps:
          '1. Masak kelapa parut, gula merah, sedikit air, dan pandan hingga agak kering sebagai unti.\n'
          '2. Campurkan terigu, telur, garam, dan santan pandan hingga menjadi adonan kulit halus.\n'
          '3. Dadar tipis adonan di teflon antilengket.\n'
          '4. Isi dengan unti kelapa, lalu lipat dan gulung rapi.',
      isFavorite: false,
      createdAt: '2026-12-14',
    ),
    RecipeModel(
      title: 'Mango Sticky Rice Thailand Sederhana',
      category: 'Kue & Dessert',
      prepTime: 35,
      servings: 3,
      ingredients:
          '- 200 gr beras ketan rendam 2 jam\n'
          '- 200 ml santan kental\n'
          '- 3 sdm gula pasir\n'
          '- 1/2 sdt garam\n'
          '- 1 buah mangga manis potong dadu\n'
          '- 1 sdt wijen sangrai untuk taburan',
      steps:
          '1. Kukus beras ketan selama 20 menit hingga matang empuk.\n'
          '2. Masak separuh santan dengan gula dan garam hingga mendidih, lalu aduk dengan ketan panas.\n'
          '3. Masak sisa santan dengan sedikit maizena untuk saus siram.\n'
          '4. Sajikan ketan gurih bersama potongan mangga, saus santan, dan taburan wijen.',
      isFavorite: true,
      createdAt: '2026-12-14',
    ),
  ];

  // Penyimpanan sementara di memori khusus untuk Flutter Web (kIsWeb)
  final List<RecipeModel> _webRecipes = [];
  int _nextWebId = 1;
  bool _webSeeded = false;

  DatabaseHelper._init();

  void _ensureWebSeeded() {
    if (_webSeeded) return;
    _webSeeded = true;

    for (final recipe in _initialRecipes) {
      _webRecipes.add(recipe.copyWith(id: _nextWebId++));
    }
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('dapurku.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 4,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE recipes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        prep_time INTEGER NOT NULL,
        servings INTEGER NOT NULL,
        ingredients TEXT NOT NULL,
        steps TEXT NOT NULL,
        is_favorite INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        image_path TEXT
      )
    ''');
    await _seedMissingInitialRecipes(db);
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 4) {
      final columns = await db.rawQuery('PRAGMA table_info(recipes)');
      final hasImagePath = columns.any((c) => c['name'] == 'image_path');
      if (!hasImagePath) {
        await db.execute('ALTER TABLE recipes ADD COLUMN image_path TEXT');
      }
    }
    if (oldVersion < 3) {
      await _seedMissingInitialRecipes(db);
    }
  }

  Future<void> _seedMissingInitialRecipes(Database db) async {
    final existingRows = await db.query('recipes', columns: ['title']);
    final existingTitles = existingRows
        .map((row) => (row['title'] as String).toLowerCase())
        .toSet();

    final batch = db.batch();
    for (final recipe in _initialRecipes) {
      if (!existingTitles.contains(recipe.title.toLowerCase())) {
        final data = recipe.toMap()..remove('id');
        batch.insert('recipes', data);
      }
    }
    await batch.commit(noResult: true);
  }

  // CREATE: Tambah resep baru
  Future<int> insertRecipe(RecipeModel recipe) async {
    if (kIsWeb) {
      _ensureWebSeeded();
      final newId = _nextWebId++;
      _webRecipes.add(recipe.copyWith(id: newId));
      return newId;
    }

    final db = await instance.database;
    return await db.insert('recipes', recipe.toMap());
  }

  // READ: Ambil semua resep (urutkan dari terbaru)
  Future<List<RecipeModel>> getAllRecipes() async {
    if (kIsWeb) {
      _ensureWebSeeded();
      final sorted = List<RecipeModel>.from(_webRecipes)
        ..sort((a, b) => (b.id ?? 0).compareTo(a.id ?? 0));
      return sorted;
    }

    final db = await instance.database;
    final result = await db.query('recipes', orderBy: 'id DESC');
    return result.map((map) => RecipeModel.fromMap(map)).toList();
  }

  // UPDATE: Perbarui data resep
  Future<int> updateRecipe(RecipeModel recipe) async {
    if (kIsWeb) {
      _ensureWebSeeded();
      final index = _webRecipes.indexWhere((item) => item.id == recipe.id);
      if (index == -1) return 0;
      _webRecipes[index] = recipe;
      return 1;
    }

    final db = await instance.database;
    return await db.update(
      'recipes',
      recipe.toMap(),
      where: 'id = ?',
      whereArgs: [recipe.id],
    );
  }

  // DELETE: Hapus resep berdasarkan ID
  Future<int> deleteRecipe(int id) async {
    if (kIsWeb) {
      _ensureWebSeeded();
      final beforeCount = _webRecipes.length;
      _webRecipes.removeWhere((item) => item.id == id);
      return beforeCount - _webRecipes.length;
    }

    final db = await instance.database;
    return await db.delete('recipes', where: 'id = ?', whereArgs: [id]);
  }
}
