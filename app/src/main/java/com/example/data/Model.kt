package com.example.data

enum class UserRole {
    STUDENT,
    INSTRUCTOR,
    BRANCH_MANAGER,
    GENERAL_ADMIN,
    CONTENT_MANAGER
}

enum class StudyMode {
    IN_PERSON,
    REMOTE_WITH_INSTRUCTOR,
    SELF_PACED,
    INTERNATIONAL
}

enum class CourseCategory {
    LANGUAGES,
    PROGRAMMING,
    ARTIFICIAL_INTELLIGENCE,
    PROGRAMMER_SKILLS,
    ACCOUNTING
}

data class UserProfile(
    val id: String,
    val fullName: String,
    val email: String,
    val role: UserRole,
    val country: String,
    val city: String,
    val branch: String,
    val instructorName: String?,
    val studyMode: StudyMode,
    val points: Int = 350,
    val streakDays: Int = 7
)

data class Course(
    val id: String,
    val title: String,
    val description: String,
    val category: CourseCategory,
    val language: String,
    val instructorName: String,
    val branch: String,
    val price: Double,
    val currency: String = "USD",
    val durationWeeks: Int,
    val levelsCount: Int,
    val lessonsCount: Int,
    val progressPercent: Int = 0,
    val isEnrolled: Boolean = false,
    val currentLevel: String = "تمهيدي (Beginner)"
)

data class Lesson(
    val id: String,
    val courseId: String,
    val levelName: String,
    val unitNumber: Int,
    val lessonNumber: Int,
    val title: String,
    val contentSummary: String,
    val audioTrack: String,
    val isCompleted: Boolean = false
)

data class VocabularyConcept(
    val id: String,
    val conceptNameAr: String,
    val conceptNameEn: String,
    val category: String,
    val imageUrl: String,
    val translations: Map<String, String>, // e.g. {"en": "Apple", "tr": "Elma", "de": "Apfel"}
    val masteryStatus: String = "جديدة (New)", // جديدة, قيد التعلم, متقنة
    val progressScore: Int = 0
)

data class AttendanceRecord(
    val id: String,
    val studentName: String,
    val date: String,
    val status: String, // حاضر, غياب, متأخر
    val notes: String
)

data class SubscriptionInfo(
    val id: String,
    val courseTitle: String,
    val studyMode: StudyMode,
    val startDate: String,
    val endDate: String,
    val status: String, // فعالة, منتهية, معلقة
    val pricePaid: Double
)

data class NotificationItem(
    val id: String,
    val title: String,
    val message: String,
    val date: String,
    val isRead: Boolean = false
)
