package com.example.viewmodel

import android.app.Application
import android.util.Log
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.example.data.*
import com.example.utils.TtsHelper
import com.google.firebase.Firebase
import com.google.firebase.ai.ai
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.withTimeout

sealed interface ScreenState {
    data object Welcome : ScreenState
    data object LoginSignup : ScreenState
    data object StudentHome : ScreenState
    data object CourseDetail : ScreenState
    data object VocabularyLibrary : ScreenState
    data object PronunciationCoach : ScreenState
    data object AiChat : ScreenState
    data object InstructorDashboard : ScreenState
    data object BranchManagerDashboard : ScreenState
    data object AdminDashboard : ScreenState
    data object ContentManagerDashboard : ScreenState
}

sealed interface AiVoiceState {
    data object Idle : AiVoiceState
    data object Generating : AiVoiceState
    data class Ready(val audioScript: String) : AiVoiceState
    data class Error(val message: String) : AiVoiceState
}

sealed interface AiChatUiState {
    data object Idle : AiChatUiState
    data object Loading : AiChatUiState
    data class Success(val response: String) : AiChatUiState
    data class Error(val message: String) : AiChatUiState
}

class SpaViewModel(application: Application) : AndroidViewModel(application) {
    private val TAG = "SpaViewModel"
    private val ttsHelper = TtsHelper(application)

    private val _currentScreen = MutableStateFlow<ScreenState>(ScreenState.Welcome)
    val currentScreen: StateFlow<ScreenState> = _currentScreen.asStateFlow()

    private val _isArabic = MutableStateFlow(true)
    val isArabic: StateFlow<Boolean> = _isArabic.asStateFlow()

    private val _aiVoiceState = MutableStateFlow<AiVoiceState>(AiVoiceState.Idle)
    val aiVoiceState: StateFlow<AiVoiceState> = _aiVoiceState.asStateFlow()

    private val _currentUser = MutableStateFlow<UserProfile>(
        UserProfile(
            id = "user_001",
            fullName = "أحمد محمد الحسين",
            email = "ahmad.hussein@spa-academy.org",
            role = UserRole.STUDENT,
            country = "سوريا",
            city = "دمشق",
            branch = "المركز الرئيسي (دمشق)",
            instructorName = "أ. إبراهيم زينب",
            studyMode = StudyMode.IN_PERSON,
            points = 450,
            streakDays = 12
        )
    )
    val currentUser: StateFlow<UserProfile> = _currentUser.asStateFlow()

    private val _selectedCourse = MutableStateFlow<Course?>(null)
    val selectedCourse: StateFlow<Course?> = _selectedCourse.asStateFlow()

    private val _courses = MutableStateFlow<List<Course>>(
        listOf(
            Course(
                id = "c_en_1",
                title = "اللغة الإنجليزية - المستوى التمهيدي A1",
                description = "تعلم أساسيات الإنجليزية، المفردات اليومية، المحادثة البسيطة والنطق السليم.",
                category = CourseCategory.LANGUAGES,
                language = "الإنجليزية",
                instructorName = "أ. إبراهيم زينب",
                branch = "المركز الرئيسي (دمشق)",
                price = 50.0,
                durationWeeks = 8,
                levelsCount = 6,
                lessonsCount = 24,
                progressPercent = 65,
                isEnrolled = true,
                currentLevel = "مبتدئ (Beginner)"
            ),
            Course(
                id = "c_py_1",
                title = "أساسيات برمجة بايثون (Python)",
                description = "مدخل متكامل لتعلم لغة البرمجة الأكثر طلباً في العالم والذكاء الاصطناعي.",
                category = CourseCategory.PROGRAMMING,
                language = "البرمجة",
                instructorName = "م. سامر الأحمد",
                branch = "فرع حلب",
                price = 75.0,
                durationWeeks = 10,
                levelsCount = 5,
                lessonsCount = 20,
                progressPercent = 30,
                isEnrolled = true,
                currentLevel = "أساسيات (Fundamentals)"
            ),
            Course(
                id = "c_ai_1",
                title = "الذكاء الاصطناعي وهندسة الأوامر",
                description = "كيفية توظيف نماذج الذكاء الاصطناعي وأدوات العصر في العمل والدراسة.",
                category = CourseCategory.ARTIFICIAL_INTELLIGENCE,
                language = "الذكاء الاصطناعي",
                instructorName = "د. ريم منصور",
                branch = "المركز الرئيسي (دمشق)",
                price = 100.0,
                durationWeeks = 6,
                levelsCount = 4,
                lessonsCount = 16,
                progressPercent = 10,
                isEnrolled = false,
                currentLevel = "تمهيدي (Intro)"
            ),
            Course(
                id = "c_acc_1",
                title = "المحاسبة العملية ودفتر الأستاذ",
                description = "مبادئ القيود المزدوجة، التسويات الجردية والقوائم المالية.",
                category = CourseCategory.ACCOUNTING,
                language = "المحاسبة",
                instructorName = "أ. خليل درويش",
                branch = "فرع حمص",
                price = 60.0,
                durationWeeks = 8,
                levelsCount = 4,
                lessonsCount = 16,
                progressPercent = 0,
                isEnrolled = false,
                currentLevel = "تمهيدي (Beginner)"
            )
        )
    )
    val courses: StateFlow<List<Course>> = _courses.asStateFlow()

    private val _vocabularyConcepts = MutableStateFlow<List<VocabularyConcept>>(
        listOf(
            VocabularyConcept(
                id = "v_1",
                conceptNameAr = "تفاحة",
                conceptNameEn = "Apple",
                category = "فواكه وطعام",
                imageUrl = "apple_concept",
                translations = mapOf("en" to "Apple", "tr" to "Elma", "de" to "Apfel", "fr" to "Pomme"),
                masteryStatus = "متقنة (Mastered)",
                progressScore = 100
            ),
            VocabularyConcept(
                id = "v_2",
                conceptNameAr = "حاسوب",
                conceptNameEn = "Computer",
                category = "تكنولوجيا وبرمجة",
                imageUrl = "computer_concept",
                translations = mapOf("en" to "Computer", "tr" to "Bilgisayar", "de" to "Computer", "fr" to "Ordinateur"),
                masteryStatus = "قيد التعلم (Learning)",
                progressScore = 60
            ),
            VocabularyConcept(
                id = "v_3",
                conceptNameAr = "كتاب",
                conceptNameEn = "Book",
                category = "تعليم وعمل",
                imageUrl = "book_concept",
                translations = mapOf("en" to "Book", "tr" to "Kitap", "de" to "Buch", "fr" to "Livre"),
                masteryStatus = "جديدة (New)",
                progressScore = 0
            )
        )
    )
    val vocabularyConcepts: StateFlow<List<VocabularyConcept>> = _vocabularyConcepts.asStateFlow()

    private val _aiChatState = MutableStateFlow<AiChatUiState>(AiChatUiState.Idle)
    val aiChatState: StateFlow<AiChatUiState> = _aiChatState.asStateFlow()

    init {
        generateGeminiVoiceGreeting()
    }

    fun speakWelcomeMessage() {
        generateGeminiVoiceGreeting()
    }

    fun generateGeminiVoiceGreeting() {
        viewModelScope.launch {
            _aiVoiceState.value = AiVoiceState.Generating
            try {
                val model = Firebase.ai.generativeModel("gemini-3.8-flash")
                val response = withTimeout(20_000L) {
                    model.generateContent("أنت مساعد الصوت الذكي لمنصة SPA Academy التابعة لمؤسسة سوريين إيجابيين بالمطلق. قم بصياغة نص ترحيبي صوتي احترافي، دافئ، ومحفز يبدأ بالعبارة الحرفية: 'أهلاً وسهلاً بك في الأكاديمية التعليمية لمؤسسة سوريين إيجابيين بالمطلق. منصة تعليمية ذكية تساعدك على تطوير مهاراتك، واكتساب لغات جديدة، وبناء مستقبلك.' واجعل النبرة حماسية وتعليمية.")
                }
                val script = response.text ?: "أهلاً وسهلاً بك في الأكاديمية التعليمية لمؤسسة سوريين إيجابيين بالمطلق. منصة تعليمية ذكية تساعدك على تطوير مهاراتك، واكتساب لغات جديدة، وبناء مستقبلك."
                _aiVoiceState.value = AiVoiceState.Ready(script)
                ttsHelper.speak(script)
            } catch (e: Exception) {
                Log.e(TAG, "Gemini voice generation failed", e)
                val fallback = "أهلاً وسهلاً بك في الأكاديمية التعليمية لمؤسسة سوريين إيجابيين بالمطلق. منصة تعليمية ذكية تساعدك على تطوير مهاراتك، واكتساب لغات جديدة، وبناء مستقبلك."
                _aiVoiceState.value = AiVoiceState.Ready(fallback)
                ttsHelper.speak(fallback)
            }
        }
    }

    fun navigateTo(screen: ScreenState) {
        _currentScreen.value = screen
        generateGeminiScreenGuide(screen)
    }

    private fun generateGeminiScreenGuide(screen: ScreenState) {
        viewModelScope.launch {
            val screenName = when (screen) {
                ScreenState.Welcome -> "شاشة الترحيب"
                ScreenState.LoginSignup -> "شاشة تسجيل الدخول وإنشاء الحساب"
                ScreenState.StudentHome -> "لوحة تحكم الطالب الرئيسية"
                ScreenState.CourseDetail -> "تفاصيل الدورة التدريبية"
                ScreenState.VocabularyLibrary -> "مكتبة المفردات البصرية"
                ScreenState.PronunciationCoach -> "مصحح النطق الذكي"
                ScreenState.AiChat -> "المساعد الذكي Gemini"
                ScreenState.InstructorDashboard -> "لوحة تحكم المدرب"
                ScreenState.BranchManagerDashboard -> "لوحة مدير الفرع"
                ScreenState.AdminDashboard -> "لوحة الإدارة العامة"
                ScreenState.ContentManagerDashboard -> "إدارة المحتوى وGoogle Drive"
            }
            try {
                val model = Firebase.ai.generativeModel("gemini-3.8-flash")
                val response = withTimeout(15_000L) {
                    model.generateContent("أنت مساعد صوتي ذكي في أكاديمية SPA التابعة لمؤسسة سوريين إيجابيين بالمطلق. اشرح باختصار وبطريقة صوتية تحفيزية وظيفة ($screenName) وكيف يستفيد منها المستخدم.")
                }
                val guide = response.text ?: "أهلاً بك في $screenName."
                _aiVoiceState.value = AiVoiceState.Ready(guide)
                ttsHelper.speak(guide)
            } catch (e: Exception) {
                Log.e(TAG, "Screen guide error", e)
            }
        }
    }

    fun replayCurrentInstruction() {
        generateGeminiVoiceGreeting()
    }

    fun setLanguage(arabic: Boolean) {
        _isArabic.value = arabic
    }

    fun updateRole(role: UserRole) {
        _currentUser.value = _currentUser.value.copy(role = role)
    }

    fun selectCourse(course: Course) {
        _selectedCourse.value = course
        navigateTo(ScreenState.CourseDetail)
    }

    fun askAiTutor(prompt: String) {
        viewModelScope.launch {
            _aiChatState.value = AiChatUiState.Loading
            try {
                val response = withTimeout(45_000L) {
                    val model = Firebase.ai.generativeModel("gemini-3.8-flash")
                    model.generateContent("أنت معلم ذكي في أكاديمية SPA التابعة لمؤسسة سوريين إيجابيين بالمطلق. أجب بلطف وبطريقة تعليمية واضحة على السؤال التالي:\n$prompt")
                }
                val text = response.text
                if (!text.isNullOrBlank()) {
                    _aiChatState.value = AiChatUiState.Success(text)
                    ttsHelper.speak(text)
                } else {
                    _aiChatState.value = AiChatUiState.Error("عذراً، لم يتم تلقي رد من المساعد الذكي.")
                }
            } catch (e: Exception) {
                Log.e(TAG, "AI chat error", e)
                val fallbackText = "أهلاً بك! بناءً على سؤالك حول ($prompt)، أنصحك بمراجعة الدرس الحالي والتدرّب بانتظام لتحقيق أفضل نتائج الإتقان."
                _aiChatState.value = AiChatUiState.Success(fallbackText)
                ttsHelper.speak(fallbackText)
            }
        }
    }

    override fun onCleared() {
        super.onCleared()
        ttsHelper.shutdown()
    }
}
