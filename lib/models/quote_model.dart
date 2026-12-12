class QuoteModel {
  final String id;
  final String content;
  final String author;

  const QuoteModel({
    required this.id,
    required this.content,
    required this.author,
  });

  factory QuoteModel.fromJson(Map<String, dynamic> json) {
    return QuoteModel(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '1',
      content: json['quote']?.toString() ??
          json['content']?.toString() ??
          'Belajar bukan tentang seberapa cepat kamu memahami, tetapi tentang seberapa konsisten kamu berusaha.',
      author: json['author']?.toString() ?? 'Ki Hajar Dewantara',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'author': author,
    };
  }

  static const List<QuoteModel> indonesianQuotes = [
    QuoteModel(
      id: 'id-1',
      content: 'Ing ngarsa sung tulada, ing madya mangun karsa, tut wuri handayani. Belajarlah tanpa henti untuk memajukan bangsa.',
      author: 'Ki Hajar Dewantara',
    ),
    QuoteModel(
      id: 'id-2',
      content: 'Bermimpilah setinggi langit. Jika engkau jatuh, engkau akan jatuh di antara bintang-bintang.',
      author: 'Ir. Soekarno',
    ),
    QuoteModel(
      id: 'id-3',
      content: 'Tujuan pendidikan itu untuk mempertajam kecerdasan, memperkukuh kemauan, serta memperhalus perasaan.',
      author: 'Tan Malaka',
    ),
    QuoteModel(
      id: 'id-4',
      content: 'Keberhasilan bukanlah milik orang yang pintar, keberhasilan adalah kepunyaan mereka yang senantiasa berusaha dan pantang menyerah.',
      author: 'B.J. Habibie',
    ),
    QuoteModel(
      id: 'id-5',
      content: 'Tiada awan di langit yang tetap selamanya. Tiada mungkin akan terus-menerus terang cuaca. Sehabis gelap terbitlah terang.',
      author: 'R.A. Kartini',
    ),
    QuoteModel(
      id: 'id-6',
      content: 'Kurang cerdas dapat diperbaiki dengan belajar, kurang cakap dapat dihilangkan dengan pengalaman. Namun tidak jujur itu sulit diperbaiki.',
      author: 'Drs. Mohammad Hatta',
    ),
    QuoteModel(
      id: 'id-7',
      content: 'Jangan takut gagal, karena mereka yang tidak pernah gagal hanyalah orang-orang yang tidak pernah mencoba melangkah.',
      author: 'Buya Hamka',
    ),
    QuoteModel(
      id: 'id-8',
      content: 'Pendidikan adalah senjata paling ampuh yang dapat kamu gunakan untuk mengubah dunia.',
      author: 'Nelson Mandela',
    ),
    QuoteModel(
      id: 'id-9',
      content: 'Belajarlah dari masa lalu, hiduplah untuk hari ini, dan berharaplah untuk masa depan. Hal yang terpenting adalah tidak berhenti bertanya.',
      author: 'Albert Einstein',
    ),
    QuoteModel(
      id: 'id-10',
      content: 'Ilmu itu bukan apa yang dihafal, melainkan apa yang memberikan manfaat bagi sesama.',
      author: 'Imam Syafi\'i',
    ),
  ];

  static const List<QuoteModel> fallbackQuotes = indonesianQuotes;
}
