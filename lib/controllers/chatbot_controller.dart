import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/cf_engine.dart';
import '../services/knowledge_service.dart';
import '../services/gemini_chat_service.dart';

enum ChatStep {
  greeting,
  inputGejala,
  klarifikasi,
  konfirmasi,
  inputConfidence,
  hasil,
}

class ChatbotController extends ChangeNotifier {
  // Singleton instance
  static final ChatbotController _instance = ChatbotController._internal();

  factory ChatbotController() {
    return _instance;
  }

  ChatbotController._internal() {
    _initChat();
  }

  final CFEngine _cfEngine = CFEngine();
  final GeminiChatService _geminiService = GeminiChatService();

  List<ChatMessage> messages = [];
  ChatStep currentStep = ChatStep.greeting;

  Map<String, double> selectedSymptoms = {};
  List<String> detectedSymptomIds = [];
  int currentConfidenceIndex = 0;

  DiagnosisResult? finalResult;
  bool hasNavigatedToResult = false;
  bool isCalculating = false;
  bool isTyping = false;

  void _initChat() {
    messages.add(
      ChatMessage(
        text:
            'Halo, saya Pakar Verdant, asisten AI khusus tanaman padi. Saya dapat membantu seputar budidaya, perawatan, gejala, penyakit, maupun diagnosis awal tanaman padi.\n\nApa yang ingin Anda tanyakan?',
        isUser: false,
        timestamp: DateTime.now(),
      ),
    );
    currentStep = ChatStep.inputGejala;
  }

  void resetChat() {
    messages.clear();
    selectedSymptoms.clear();
    detectedSymptomIds.clear();
    currentConfidenceIndex = 0;
    finalResult = null;
    hasNavigatedToResult = false;
    isCalculating = false;
    isTyping = false;
    currentStep = ChatStep.greeting;
    _initChat();
    notifyListeners();
  }

  void handleUserMessage(String text) {
    if (text.trim().isEmpty || isTyping) return;

    messages.add(
      ChatMessage(text: text, isUser: true, timestamp: DateTime.now()),
    );
    notifyListeners();

    _processInput(text);
  }

  void _processInput(String input) {
    switch (currentStep) {
      case ChatStep.inputGejala:
      case ChatStep.hasil:
        _handleNewMessageAfterDiagnosis(input);
        break;
      case ChatStep.klarifikasi:
        _handleKlarifikasi(input);
        break;
      case ChatStep.konfirmasi:
        _handleKonfirmasi(input);
        break;
      case ChatStep.inputConfidence:
        _handleInputConfidence(input);
        break;
      default:
        break;
    }
  }

  String _normalizeInput(String input) {
    String normalized = input.toLowerCase();

    // Hapus tanda baca sederhana
    normalized = normalized.replaceAll(RegExp(r'[^\w\s]'), ' ');

    // Rapikan spasi ganda
    normalized = normalized.replaceAll(RegExp(r'\s+'), ' ').trim();

    // Normalisasi kata informal ringan / variasi penulisan umum
    normalized = normalized.replaceAll('daunnya', 'daun');
    normalized = normalized.replaceAll('batangnya', 'batang');
    normalized = normalized.replaceAll('gabahnya', 'gabah');
    normalized = normalized.replaceAll('malainya', 'malai');
    normalized = normalized.replaceAll('tanamannya', 'tanaman');
    normalized = normalized.replaceAll('pendek2', 'pendek pendek');
    normalized = normalized.replaceAll('kecil2', 'kecil kecil');
    normalized = normalized.replaceAll('orange', 'oranye');
    normalized = normalized.replaceAll('yg', 'yang');
    normalized = normalized.replaceAll('klo', 'kalau');
    normalized = normalized.replaceAll('kalo', 'kalau');

    // Hapus frasa percakapan umum
    final conversationalPhrases = [
      'kenapa padi saya',
      'kok padi saya',
      'sepertinya padi saya',
      'padi saya',
      'tanaman saya',
      'sawah saya',
      'ada gejala',
    ];

    for (var phrase in conversationalPhrases) {
      normalized = normalized.replaceAll(phrase, ' ');
    }

    // Rapatkan spasi ganda lagi dan trim
    normalized = normalized.replaceAll(RegExp(r'\s+'), ' ').trim();

    return normalized;
  }

  List<Map<String, String>> _buildConversationHistory() {
    if (messages.length <= 1) return [];

    // Only include messages BEFORE the current user message (which was just added at messages.last)
    final priorMessages = messages.sublist(0, messages.length - 1);

    // Limit to recent 10 messages for token control
    const int historyLimit = 10;
    final startIndex = priorMessages.length > historyLimit ? priorMessages.length - historyLimit : 0;
    final sliced = priorMessages.sublist(startIndex);

    List<Map<String, String>> historyList = [];
    for (var msg in sliced) {
      final content = msg.text.trim();
      if (content.isNotEmpty) {
        historyList.add({
          'role': msg.isUser ? 'user' : 'assistant',
          'content': content,
        });
      }
    }

    // Ensure first message in history starts with 'user' role for Gemini API compliance
    while (historyList.isNotEmpty && historyList.first['role'] != 'user') {
      historyList.removeAt(0);
    }

    return historyList;
  }

  void _handleNewMessageAfterDiagnosis(String input) {
    // Reset temporary states
    selectedSymptoms.clear();
    detectedSymptomIds.clear();
    currentConfidenceIndex = 0;
    isCalculating = false;
    hasNavigatedToResult = false;
    currentStep = ChatStep.inputGejala;
    
    _handleInputGejala(input);
  }

  Future<void> _handleInputGejala(String input) async {
    isTyping = true;
    final history = _buildConversationHistory();
    debugPrint('[CONVERSATION] history count = ${history.length}');
    debugPrint('[CHAT STATE] before send = $currentStep');
    notifyListeners();
    
    try {
      final response = await _geminiService.sendMessage(input, history: history);
      
      isTyping = false;
      debugPrint('[CHAT INTENT] = ${response.intent}');
      debugPrint('[CHAT DOMAIN] = ${response.inDomain ? "in_domain" : "out_of_domain"}');
      notifyListeners();

      if (!response.inDomain || response.intent == 'out_of_domain') {
        debugPrint('[CHAT GENERAL REPLY] = (Out of Domain) ${response.reply}');
        _addBotMessage(
          response.reply.isNotEmpty
              ? response.reply
              : 'Maaf, saya khusus membantu informasi mengenai tanaman padi. Jika Anda memiliki pertanyaan tentang budidaya, perawatan, gejala, atau penyakit padi, silakan tanyakan.',
        );
        debugPrint('[CHAT STATE] after response = $currentStep');
        return;
      }

      if (response.intent == 'greeting') {
        debugPrint('[CHAT GENERAL REPLY] = (Greeting) ${response.reply}');
        _addBotMessage(
          response.reply.isNotEmpty
              ? response.reply
              : 'Hallo! Saya Pakar Verdant, asisten khusus tanaman padi. Saya dapat membantu seputar budidaya, perawatan, gejala, penyakit, dan diagnosis awal tanaman padi. Ada yang ingin ditanyakan?',
        );
        debugPrint('[CHAT STATE] after response = $currentStep');
        return;
      }

      if (response.intent == 'conversation_control') {
        debugPrint('[CHAT GENERAL REPLY] = (Conversation Control) ${response.reply}');
        _addBotMessage(
          response.reply.isNotEmpty
              ? response.reply
              : 'Sama-sama! Ada hal lain seputar tanaman padi yang ingin Anda tanyakan?',
        );
        debugPrint('[CHAT STATE] after response = $currentStep');
        return;
      }

      if (response.intent == 'general_rice_question') {
        debugPrint('[CHAT GENERAL REPLY] = ${response.reply}');
        _addBotMessage(response.reply);
        debugPrint('[CHAT STATE] after response = $currentStep');
        return;
      }

      if (response.intent == 'diagnosis' && response.detectedSymptoms.isNotEmpty) {
        // Validate symptoms against runtime knowledge base
        List<String> validDetected = [];
        final kbData = await KnowledgeService().loadKnowledgeBase();
        final validCodes = kbData.symptoms.map((s) => s.id).toSet();

        for (var sym in response.detectedSymptoms) {
          final symCode = sym['code'];
          if (symCode != null && validCodes.contains(symCode)) {
            validDetected.add(symCode);
          }
        }

        if (validDetected.isNotEmpty) {
          debugPrint('[CHAT DIAGNOSIS] = detected ${validDetected.join(", ")}');
          _processDetectedSymptoms(validDetected);
          debugPrint('[CHAT STATE] after response = $currentStep');
          return;
        }
      }
      
      // If Gemini returned diagnosis intent but no valid symptoms were detected, fallback
      _fallbackToKeywordMatching(input);
      debugPrint('[CHAT STATE] after response = $currentStep');
    } catch (e) {
      isTyping = false;
      notifyListeners();
      
      debugPrint('[GEMINI CHAT] Error: $e');
      _addBotMessage('Layanan AI sedang tidak tersedia atau sibuk. Saya akan menggunakan mode pakar standar.');
      
      _fallbackToKeywordMatching(input);
      debugPrint('[CHAT STATE] after response = $currentStep');
    }
  }

  void _fallbackToKeywordMatching(String input) {
    final lower = _normalizeInput(input);

    // Fallback recognition for greeting (don't treat "halo" as a symptom!)
    if (lower == 'halo' ||
        lower == 'hai' ||
        lower == 'assalamualaikum' ||
        lower == 'pagi' ||
        lower == 'siang' ||
        lower == 'sore' ||
        lower == 'malam' ||
        lower.startsWith('halo') ||
        lower.startsWith('hai')) {
      _addBotMessage(
        'Halo! Saya Pakar Verdant dalam mode pakar standar. Dalam mode ini, saya dapat membantu diagnosis awal penyakit tanaman padi berdasarkan gejala yang Anda alami.',
      );
      return;
    }

    // Fallback recognition for social / conversation control
    if (lower.contains('terima kasih') ||
        lower.contains('makasih') ||
        lower == 'oke' ||
        lower == 'ok' ||
        lower == 'siap' ||
        lower == 'baik' ||
        lower.contains('siapa kamu') ||
        lower.contains('bisa bantu apa')) {
      _addBotMessage(
        'Sama-sama! Dalam mode pakar standar saat ini, silakan jelaskan gejala tanaman padi Anda (seperti kondisi daun, batang, leher malai, atau bulir gabah) untuk memulai diagnosis.',
      );
      return;
    }

    List<String> detected = detectSymptoms(input);

    if (detected.isNotEmpty) {
      _processDetectedSymptoms(detected);
      return;
    }

    if (_checkAmbiguousKeywords(input)) {
      return;
    }

    if (detectedSymptomIds.isEmpty) {
      _addBotMessage(
        'Mode AI sedang tidak tersedia, dan mode pakar standar hanya dapat memproses diagnosis berbasis gejala. Silakan deskripsikan kondisi fisik tanaman padi Anda (misal: bagian daun, batang, leher malai, atau bulir gabah).',
      );
    } else {
      _processDetectedSymptoms([]);
    }
  }

  bool _checkAmbiguousKeywords(String input) {
    String lower = _normalizeInput(input);

    if (lower.contains('kuning') || lower.contains('menguning')) {
      _addBotMessageWithOptions(
        'Saya mendeteksi gejala daun menguning. Bagian mana yang paling sesuai?',
        const [
          'Pinggir atau ujung daun menguning dan mengering',
          'Daun muda berubah kuning kemerahan/oranye',
          'Daun menguning disertai lendir/cairan kuning',
          'Tidak sesuai, tulis ulang',
        ],
      );
      currentStep = ChatStep.klarifikasi;
      return true;
    }

    if (lower.contains('bercak')) {
      _addBotMessageWithOptions(
        'Bercak yang terlihat lebih mirip yang mana?',
        const [
          'Bercak memanjang seperti belah ketupat atau mata',
          'Bercak kecil bulat/oval seperti biji wijen',
          'Tidak sesuai, tulis ulang',
        ],
      );
      currentStep = ChatStep.klarifikasi;
      return true;
    }

    if (lower.contains('busuk') || lower.contains('membusuk')) {
      _addBotMessageWithOptions(
        'Bagian tanaman mana yang terlihat membusuk?',
        const [
          'Leher malai atau tangkai malai menghitam/membusuk',
          'Pangkal batang atau pelepah bawah dekat air membusuk',
          'Tidak sesuai, tulis ulang',
        ],
      );
      currentStep = ChatStep.klarifikasi;
      return true;
    }

    if (lower.contains('kering') || lower.contains('mengering')) {
      _addBotMessageWithOptions(
        'Kondisi daun kering yang terlihat lebih sesuai yang mana?',
        const [
          'Ujung atau pinggir daun menguning lalu mengering',
          'Daun kering semua dan tampak kusam',
          'Tidak sesuai, tulis ulang',
        ],
      );
      currentStep = ChatStep.klarifikasi;
      return true;
    }

    return false;
  }

  void _handleKlarifikasi(String input) {
    String text = input.toLowerCase();

    if (text.contains('pinggir') ||
        (text.contains('ujung') && text.contains('kuning'))) {
      _processDetectedSymptoms(['G04']);
    } else if (text.contains('kuning kemerahan') || text.contains('oranye')) {
      _processDetectedSymptoms(['G07']);
    } else if (text.contains('lendir') || text.contains('cairan')) {
      _processDetectedSymptoms(['G05']);
    } else if (text.contains('belah ketupat') || text.contains('mata')) {
      _processDetectedSymptoms(['G01']);
    } else if (text.contains('biji wijen') || text.contains('oval')) {
      _processDetectedSymptoms(['G09']);
    } else if (text.contains('leher malai') || text.contains('tangkai')) {
      _processDetectedSymptoms(['G02']);
    } else if (text.contains('pangkal batang') || text.contains('pelepah')) {
      _processDetectedSymptoms(['G11']);
    } else if (text.contains('kusam') || text.contains('kering semua')) {
      _processDetectedSymptoms(['G10']);
    } else if (text.contains('tidak sesuai') || text.contains('tulis ulang')) {
      detectedSymptomIds.clear();
      selectedSymptoms.clear();
      _addBotMessage(
        'Silakan deskripsikan kembali gejala tanaman Anda dari awal.',
      );
      currentStep = ChatStep.inputGejala;
    } else {
      _addBotMessage('Silakan pilih salah satu opsi di atas.');
    }
  }

  void _processDetectedSymptoms(List<String> detected) {
    for (var id in detected) {
      if (!detectedSymptomIds.contains(id)) {
        detectedSymptomIds.add(id);
      }
    }

    if (detectedSymptomIds.isEmpty) {
      _addBotMessage(
        'Maaf, saya belum dapat mengenali gejala tersebut. Coba jelaskan lebih spesifik, misalnya bagian daun, batang, malai, gabah, atau kondisi pertumbuhan tanaman.',
      );
      currentStep = ChatStep.inputGejala;
      return;
    }

    selectedSymptoms.clear();
    currentConfidenceIndex = 0;

    List<String> names = detectedSymptomIds
        .map((id) => _getSymptomName(id))
        .toList();
    String symptomNames = names.join('\n- ');

    _addBotMessageWithOptions(
      'Saya mendeteksi gejala berikut:\n- $symptomNames\n\nApakah benar?',
      const ['Ya, benar', 'Tambah gejala', 'Tulis ulang'],
    );
    debugPrint('[CHAT UX] confirmation rendered');
    currentStep = ChatStep.konfirmasi;
  }

  void _handleKonfirmasi(String input) {
    String text = input.toLowerCase();
    if (text == 'ya, benar' || text == 'ya' || text.contains('benar')) {
      currentStep = ChatStep.inputConfidence;
      _askNextConfidence();
    } else if (text == 'tambah gejala' || text.contains('tambah')) {
      _addBotMessage('Silakan tuliskan gejala tambahan yang terlihat.');
      currentStep = ChatStep.inputGejala;
    } else if (text == 'tulis ulang' || text.contains('ulang')) {
      detectedSymptomIds.clear();
      selectedSymptoms.clear();
      _addBotMessage(
        'Silakan deskripsikan kembali gejala tanaman Anda dari awal.',
      );
      currentStep = ChatStep.inputGejala;
    } else {
      _addBotMessage('Silakan pilih salah satu opsi di atas.');
    }
  }

  void _askNextConfidence() {
    if (currentConfidenceIndex < detectedSymptomIds.length) {
      String sympId = detectedSymptomIds[currentConfidenceIndex];
      String sympName = _getSymptomName(sympId);

      _addBotMessageWithOptions(
        'Seberapa yakin Anda dengan gejala **$sympName**?',
        const ['Tidak Tahu', 'Sedikit Yakin', 'Cukup Yakin', 'Yakin'],
      );
    } else {
      _calculateResult();
    }
  }

  void _handleInputConfidence(String input) {
    String lower = input.toLowerCase();
    double? confidence;

    if (lower.contains('tidak tahu')) {
      confidence = 0.2;
    } else if (lower.contains('sedikit yakin')) {
      confidence = 0.4;
    } else if (lower.contains('cukup yakin')) {
      confidence = 0.6;
    } else if (lower.contains('yakin')) {
      confidence = 0.8;
    } else {
      String cleanInput = input.replaceAll(RegExp(r'[^0-9]'), '');
      if (cleanInput.isNotEmpty) {
        int? value = int.tryParse(cleanInput);
        if (value != null && value >= 1 && value <= 100) {
          confidence = value / 100.0;
        }
      }
    }

    if (confidence == null) {
      _addBotMessage('Mohon pilih salah satu opsi tingkat keyakinan.');
      return;
    }

    String sympId = detectedSymptomIds[currentConfidenceIndex];
    selectedSymptoms[sympId] = confidence;

    currentConfidenceIndex++;
    _askNextConfidence();
  }

  void _calculateResult() async {
    if (isCalculating) return;
    isCalculating = true;

    try {
      final kbData = await KnowledgeService().loadKnowledgeBase();

      debugPrint('[CF CHATBOT] = Running CFEngine with symptoms: $selectedSymptoms');
      finalResult = _cfEngine.calculateWithKnowledgeBase(
        userSymptoms: selectedSymptoms,
        diseases: kbData.diseases,
        rules: kbData.rules,
      );

      if (finalResult != null) {
        _addBotMessage(
          'Data gejala sudah lengkap. Saya akan memproses dan mengarahkan Anda ke halaman hasil diagnosa...',
        );
        currentStep = ChatStep.hasil;
        hasNavigatedToResult = false;
        notifyListeners();
      } else {
        _addBotMessage(
          'Maaf, dari gejala yang diberikan, saya tidak dapat mendiagnosa penyakitnya secara pasti. Silakan coba deskripsi yang lain.',
        );
        detectedSymptomIds.clear();
        selectedSymptoms.clear();
        currentStep = ChatStep.inputGejala;
      }
    } catch (e) {
      _addBotMessage(
        'Maaf, gagal memuat basis pengetahuan dari server. Silakan periksa koneksi internet Anda dan coba lagi.',
      );
      currentStep = ChatStep.inputGejala;
    } finally {
      isCalculating = false;
      notifyListeners();
    }
  }

  void _addBotMessage(String text) {
    messages.add(
      ChatMessage(text: text, isUser: false, timestamp: DateTime.now()),
    );
    notifyListeners();
  }

  void _addBotMessageWithOptions(String text, List<String> options) {
    messages.add(
      ChatMessage(
        text: text,
        isUser: false,
        timestamp: DateTime.now(),
        options: options,
      ),
    );
    notifyListeners();
  }

  List<String> detectSymptoms(String input) {
    String lower = _normalizeInput(input);
    Set<String> detected = {};

    // G01 - Bercak belah ketupat
    if (lower.contains('bercak belah ketupat') ||
        lower.contains('bercak seperti mata') ||
        lower.contains('bercak bentuk mata') ||
        lower.contains('bercak memanjang') ||
        lower.contains('bercak lonjong panjang') ||
        lower.contains('bercak coklat panjang') ||
        lower.contains('daun ada bercak panjang') ||
        lower.contains('daun padi ada bercak seperti mata') ||
        lower.contains('bercak tengah abu pinggir coklat') ||
        lower.contains('noda panjang di daun') ||
        lower.contains('daun seperti ada luka memanjang') ||
        lower.contains('seperti mata pada daun')) {
      detected.add('G01');
    }

    // G02 - Leher malai hitam / patah leher
    if (lower.contains('leher malai hitam') ||
        lower.contains('leher malai patah') ||
        lower.contains('patah leher') ||
        lower.contains('tangkai malai hitam') ||
        lower.contains('tangkai padi menghitam') ||
        lower.contains('malai patah') ||
        lower.contains('malai gampang patah') ||
        lower.contains('ujung malai busuk') ||
        lower.contains('leher padi busuk') ||
        lower.contains('leher padi menghitam') ||
        lower.contains('malai turun karena leher patah') ||
        lower.contains('malai turun karena lehernya patah') ||
        lower.contains('tangkai malai membusuk') ||
        lower.contains('leher membusuk')) {
      detected.add('G02');
    }

    // G03 - Gabah hampa
    if (lower.contains('gabah hampa') ||
        lower.contains('gabah kosong') ||
        lower.contains('bulir kosong') ||
        lower.contains('padi tidak berisi') ||
        lower.contains('padi kosong') ||
        lower.contains('gabah tidak isi') ||
        lower.contains('gabah tidak berisi') ||
        lower.contains('bulir padi kosong') ||
        lower.contains('hasil padi kosong') ||
        lower.contains('malai banyak kosong') ||
        lower.contains('biji padi kopong') ||
        lower.contains('gabah kopong') ||
        lower.contains('kosong') ||
        lower.contains('kopong') ||
        lower.contains('hampa')) {
      detected.add('G03');
    }

    // G04 - Pinggir/ujung daun kuning mengering
    if (lower.contains('pinggir daun kuning') ||
        lower.contains('pinggiran daun kuning') ||
        lower.contains('ujung daun kuning') ||
        lower.contains('ujung daun kering') ||
        lower.contains('pinggir daun kering') ||
        lower.contains('daun mengering dari ujung') ||
        lower.contains('daun kering dari tepi') ||
        lower.contains('daun kuning dari pinggir') ||
        lower.contains('daun kuning dari ujung') ||
        lower.contains('tepi daun menguning') ||
        lower.contains('ujung daun seperti terbakar') ||
        lower.contains('daun kelihatan gosong di ujung') ||
        lower.contains('daun kering memanjang dari ujung') ||
        lower.contains('pinggir daun mengering')) {
      detected.add('G04');
    }

    // G05 - Lendir/cairan kuning
    if (lower.contains('lendir kuning') ||
        lower.contains('keluar lendir') ||
        lower.contains('daun berlendir') ||
        lower.contains('cairan kuning') ||
        lower.contains('potongan daun berlendir') ||
        lower.contains('daun keluar cairan') ||
        lower.contains('ada lendir bau') ||
        lower.contains('lendir bau') ||
        lower.contains('daun basah berlendir') ||
        lower.contains('keluar cairan kuning dari daun') ||
        lower.contains('kalau dipotong ada lendir') ||
        lower.contains('ada cairan lengket di daun')) {
      detected.add('G05');
    }

    // G06 - Tanaman kerdil
    bool matchesG06 = false;
    if (lower.contains('tanaman kerdil') ||
        lower.contains('padi kerdil') ||
        lower.contains('padi pendek') ||
        lower.contains('tanaman pendek') ||
        lower.contains('tumbuh pendek') ||
        lower.contains('tidak mau tinggi') ||
        lower.contains('pertumbuhan pendek') ||
        lower.contains('padi tidak tinggi') ||
        lower.contains('tanamannya kecil') ||
        lower.contains('tanaman kecil-kecil') ||
        lower.contains('padi tumbuhnya lambat dan pendek') ||
        lower.contains('anakan sedikit') ||
        lower.contains('kerdil') ||
        lower.contains('pendek')) {
      matchesG06 = true;
    } else if (lower.contains('kecil')) {
      if (!lower.contains('bercak') &&
          !lower.contains('bintik') &&
          !lower.contains('noda') &&
          !lower.contains('serangga') &&
          !lower.contains('hama') &&
          !lower.contains('kutu')) {
        matchesG06 = true;
      }
    }
    if (matchesG06) {
      detected.add('G06');
    }

    // G07 - Daun kuning kemerahan/oranye
    if (lower.contains('daun merah') ||
        lower.contains('daun oranye') ||
        lower.contains('daun kuning kemerahan') ||
        lower.contains('daun kuning merah') ||
        lower.contains('daun muda kuning') ||
        lower.contains('daun muda menguning') ||
        lower.contains('daun muda berubah warna') ||
        lower.contains('warna daun kemerahan') ||
        lower.contains('padi menguning kemerahan') ||
        lower.contains('daun agak jingga') ||
        lower.contains('daun jadi orange') ||
        lower.contains('daun berubah merah') ||
        lower.contains('daun pucuk kuning kemerahan')) {
      detected.add('G07');
    }

    // G08 - Wereng hijau
    if (lower.contains('wereng hijau') ||
        lower.contains('banyak wereng') ||
        lower.contains('ada wereng') ||
        lower.contains('serangga hijau') ||
        lower.contains('hama hijau') ||
        lower.contains('kutu hijau') ||
        lower.contains('banyak serangga kecil hijau') ||
        lower.contains('ada serangga di tanaman') ||
        lower.contains('banyak hama kecil') ||
        lower.contains('wereng nempel di padi') ||
        lower.contains('hama loncat-loncat kecil')) {
      detected.add('G08');
    }

    // G09 - Bercak coklat kecil seperti wijen
    if (lower.contains('bercak wijen') ||
        lower.contains('bercak kecil') ||
        lower.contains('bercak coklat kecil') ||
        lower.contains('bercak bulat coklat') ||
        lower.contains('bercak oval') ||
        lower.contains('bercak kecil bulat') ||
        lower.contains('bercak kecil oval') ||
        lower.contains('bercak seperti biji wijen') ||
        lower.contains('noda coklat kecil') ||
        lower.contains('titik coklat di daun') ||
        lower.contains('daun ada totol coklat') ||
        lower.contains('bintik coklat kecil') ||
        lower.contains('daun berbintik coklat')) {
      detected.add('G09');
    }

    // G10 - Daun kering/kusam
    if (lower.contains('daun kering semua') ||
        lower.contains('daun tampak kusam') ||
        lower.contains('daun kusam') ||
        lower.contains('tanaman kering') ||
        lower.contains('daun mati') ||
        lower.contains('daun terlihat mati') ||
        lower.contains('daun padi kering') ||
        lower.contains('daun mengering parah') ||
        lower.contains('daun coklat kering') ||
        lower.contains('tanaman terlihat kering') ||
        lower.contains('daun tidak segar') ||
        lower.contains('padi kelihatan layu kering')) {
      detected.add('G10');
    }

    // G11 - Pangkal batang/pelepah bawah busuk
    if (lower.contains('pangkal batang hitam') ||
        lower.contains('batang bawah busuk') ||
        lower.contains('pelepah busuk') ||
        lower.contains('pelepah bawah busuk') ||
        lower.contains('batang dekat air hitam') ||
        lower.contains('batang dekat air busuk') ||
        lower.contains('pangkal padi busuk') ||
        lower.contains('bawah batang membusuk') ||
        lower.contains('batang bawah menghitam') ||
        lower.contains('pelepah batang bawah hitam') ||
        lower.contains('batang dekat tanah busuk') ||
        lower.contains('pangkal tanaman lembek')) {
      detected.add('G11');
    }

    // G12 - Tanaman rebah/roboh
    if (lower.contains('tanaman rebah') ||
        lower.contains('padi rebah') ||
        lower.contains('tanaman roboh') ||
        lower.contains('mudah roboh') ||
        lower.contains('mudah rebah') ||
        lower.contains('roboh kena angin') ||
        lower.contains('roboh kena hujan') ||
        lower.contains('tanaman gampang roboh') ||
        lower.contains('padi gampang tumbang') ||
        lower.contains('tanaman tumbang') ||
        lower.contains('batang tidak kuat') ||
        lower.contains('padi ambruk') ||
        lower.contains('roboh') ||
        lower.contains('rebah') ||
        lower.contains('ambruk') ||
        lower.contains('tumbang')) {
      detected.add('G12');
    }

    // G13 - Pertumbuhan macet/lemah
    if (lower.contains('pertumbuhan macet') ||
        lower.contains('tumbuh lambat') ||
        lower.contains('pertumbuhan lambat') ||
        lower.contains('tanaman lemah') ||
        lower.contains('tanaman kurang sehat') ||
        lower.contains('padi kurang sehat') ||
        lower.contains('tanaman tidak normal') ||
        lower.contains('padi tidak subur') ||
        lower.contains('pertumbuhan tidak bagus') ||
        lower.contains('tanaman seperti sakit') ||
        lower.contains('padi susah tumbuh') ||
        lower.contains('pertumbuhan terhambat') ||
        lower.contains('padi tidak berkembang')) {
      detected.add('G13');
    }

    return detected.toList();
  }

  String _getSymptomName(String id) {
    switch (id) {
      case 'G01':
        return 'Bercak coklat di daun mirip belah ketupat';
      case 'G02':
        return 'Tangkai buah atau leher malai membusuk kehitaman';
      case 'G03':
        return 'Gabah banyak yang hampa atau tidak isi';
      case 'G04':
        return 'Pinggiran daun menguning dan mengering';
      case 'G05':
        return 'Keluar lendir bening kekuningan dari potongan daun';
      case 'G06':
        return 'Tanaman kerdil atau tidak mau tinggi';
      case 'G07':
        return 'Daun berubah warna jadi kuning kemerahan';
      case 'G08':
        return 'Banyak kutu hijau kecil atau Wereng Hijau';
      case 'G09':
        return 'Bercak coklat kecil bulat seperti biji wijen';
      case 'G10':
        return 'Daun kering semua dan tampak kusam';
      case 'G11':
        return 'Pelepah batang bawah dekat air hitam membusuk';
      case 'G12':
        return 'Tanaman sangat mudah roboh atau rebah';
      case 'G13':
        return 'Pertumbuhan macet dan kurang sehat';
      default:
        return 'Gejala tidak diketahui';
    }
  }
}
