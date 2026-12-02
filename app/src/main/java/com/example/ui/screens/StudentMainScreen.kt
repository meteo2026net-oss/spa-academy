package com.example.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.example.ui.theme.*
import com.example.viewmodel.ScreenState
import com.example.viewmodel.SpaViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun StudentMainScreen(viewModel: SpaViewModel) {
    var selectedTab by remember { mutableStateOf(0) }
    val user by viewModel.currentUser.collectAsState()
    val courses by viewModel.courses.collectAsState()

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        Box(
                            modifier = Modifier
                                .size(42.dp)
                                .clip(CircleShape)
                                .background(RoyalBlue),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(Icons.Default.Person, contentDescription = null, tint = PureWhite)
                        }
                        Column {
                            Text(user.fullName, style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.Bold, color = MainText)
                            Text("فرع: ${user.branch}", style = MaterialTheme.typography.bodySmall, color = SecondaryText)
                        }
                    }
                },
                actions = {
                    IconButton(
                        onClick = { viewModel.replayCurrentInstruction() },
                        modifier = Modifier.background(Lavender.copy(alpha = 0.15f), CircleShape).size(40.dp)
                    ) {
                        Icon(Icons.Default.VolumeUp, contentDescription = "إرشادات صوتية", tint = RoyalBlue)
                    }
                    Spacer(modifier = Modifier.width(4.dp))
                    IconButton(
                        onClick = { viewModel.navigateTo(ScreenState.Welcome) },
                        modifier = Modifier.background(DangerRed.copy(alpha = 0.15f), CircleShape).size(40.dp)
                    ) {
                        Icon(Icons.Default.Logout, contentDescription = "خروج", tint = DangerRed)
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = PureWhite)
            )
        },
        bottomBar = {
            NavigationBar(containerColor = PureWhite, tonalElevation = 8.dp) {
                NavigationBarItem(
                    icon = { Icon(Icons.Default.Home, contentDescription = null) },
                    label = { Text("الرئيسية") },
                    selected = selectedTab == 0,
                    onClick = { selectedTab = 0 }
                )
                NavigationBarItem(
                    icon = { Icon(Icons.Default.School, contentDescription = null) },
                    label = { Text("دوراتي") },
                    selected = selectedTab == 1,
                    onClick = { selectedTab = 1 }
                )
                NavigationBarItem(
                    icon = { Icon(Icons.Default.AutoStories, contentDescription = null) },
                    label = { Text("المفردات") },
                    selected = false,
                    onClick = { viewModel.navigateTo(ScreenState.VocabularyLibrary) }
                )
                NavigationBarItem(
                    icon = { Icon(Icons.Default.SmartToy, contentDescription = null) },
                    label = { Text("المساعد") },
                    selected = false,
                    onClick = { viewModel.navigateTo(ScreenState.AiChat) }
                )
                NavigationBarItem(
                    icon = { Icon(Icons.Default.Mic, contentDescription = null) },
                    label = { Text("النطق") },
                    selected = false,
                    onClick = { viewModel.navigateTo(ScreenState.PronunciationCoach) }
                )
            }
        }
    ) { innerPadding ->
        Box(modifier = Modifier.padding(innerPadding)) {
            when (selectedTab) {
                0 -> StudentHomeTab(viewModel, user, courses, onNavigateToCourses = { selectedTab = 1 })
                1 -> StudentCoursesTab(viewModel, courses)
            }
        }
    }
}

@Composable
fun StudentHomeTab(viewModel: SpaViewModel, user: com.example.data.UserProfile, courses: List<com.example.data.Course>, onNavigateToCourses: () -> Unit) {
    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .background(WarmWhite)
            .padding(18.dp),
        verticalArrangement = Arrangement.spacedBy(18.dp)
    ) {
        // Hero Greeting Banner inspired by the design mockup
        item {
            Card(
                shape = RoundedCornerShape(22.dp),
                colors = CardDefaults.cardColors(containerColor = PureWhite),
                elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .background(
                            Brush.linearGradient(
                                colors = listOf(Lavender.copy(alpha = 0.18f), SkyBlue.copy(alpha = 0.15f))
                            )
                        )
                        .padding(22.dp)
                ) {
                    Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Text(
                            text = "أهلاً بك، اسألني ما تحتاج إليه",
                            style = MaterialTheme.typography.headlineSmall,
                            color = NavyBlue,
                            fontWeight = FontWeight.Bold
                        )
                        Text(
                            text = "منصة سوريين إيجابيين بالمطلق التعليمية الذكية",
                            style = MaterialTheme.typography.bodyMedium,
                            color = SecondaryText
                        )
                        Spacer(modifier = Modifier.height(4.dp))
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            ChipItem("مساعد ذكي", Icons.Default.SmartToy)
                            ChipItem("تدريب نطق", Icons.Default.Mic)
                            ChipItem("مكتبة بصرية", Icons.Default.Image)
                        }
                    }
                }
            }
        }

        // Quick Actions Row
        item {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                ModernQuickCard(
                    title = "مساعد SPA الذكي",
                    subtitle = "تحدث وتعلم مع Gemini",
                    icon = Icons.Default.SmartToy,
                    gradientColors = listOf(RoyalBlue, SkyBlue),
                    modifier = Modifier.weight(1f)
                ) {
                    viewModel.navigateTo(ScreenState.AiChat)
                }
                ModernQuickCard(
                    title = "مصحح النطق",
                    subtitle = "تدرب على أصوات اللغات",
                    icon = Icons.Default.Mic,
                    gradientColors = listOf(SuccessGreen, Color(0xFF10B981)),
                    modifier = Modifier.weight(1f)
                ) {
                    viewModel.navigateTo(ScreenState.PronunciationCoach)
                }
            }
        }

        // Current Progress Banner
        item {
            Card(
                shape = RoundedCornerShape(20.dp),
                colors = CardDefaults.cardColors(containerColor = PureWhite),
                elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                Column(modifier = Modifier.padding(20.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                        Text("متابعة الدورة الحالية", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold, color = NavyBlue)
                        Surface(
                            shape = RoundedCornerShape(8.dp),
                            color = SoftGold.copy(alpha = 0.2f)
                        ) {
                            Text("المستوى A1", style = MaterialTheme.typography.bodySmall, color = Color(0xFFB45309), modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp), fontWeight = FontWeight.Bold)
                        }
                    }
                    Text("اللغة الإنجليزية - المستوى التمهيدي", style = MaterialTheme.typography.bodyMedium, color = SecondaryText)
                    LinearProgressIndicator(
                        progress = { 0.65f },
                        modifier = Modifier.fillMaxWidth().height(8.dp).clip(RoundedCornerShape(4.dp)),
                        color = RoyalBlue,
                        trackColor = BorderColor
                    )
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                        Text("تم إكمال 65%", style = MaterialTheme.typography.bodySmall, color = SecondaryText)
                        Text("الدرس التالي: المحادثة اليومية", style = MaterialTheme.typography.bodySmall, fontWeight = FontWeight.Bold, color = RoyalBlue)
                    }
                }
            }
        }

        // Enrolled Courses Header
        item {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text("دوراتي النشطة", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold, color = NavyBlue)
                TextButton(onClick = onNavigateToCourses) {
                    Text("عرض الكل", color = RoyalBlue)
                }
            }
        }

        items(courses.filter { it.isEnrolled }) { course ->
            ModernCourseCard(course = course) {
                viewModel.selectCourse(course)
            }
        }
    }
}

@Composable
fun StudentCoursesTab(viewModel: SpaViewModel, courses: List<com.example.data.Course>) {
    LazyColumn(
        modifier = Modifier
            .fillMaxSize()
            .background(WarmWhite)
            .padding(18.dp),
        verticalArrangement = Arrangement.spacedBy(16.dp)
    ) {
        item {
            Text("مكتبة التخصصات والدورات التدريبية", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold, color = NavyBlue)
        }
        items(courses) { course ->
            ModernCourseCard(course = course) {
                viewModel.selectCourse(course)
            }
        }
    }
}

@Composable
fun ChipItem(text: String, icon: androidx.compose.ui.graphics.vector.ImageVector) {
    Surface(
        shape = RoundedCornerShape(16.dp),
        color = PureWhite,
        shadowElevation = 1.dp
    ) {
        Row(
            modifier = Modifier.padding(horizontal = 10.dp, vertical = 6.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(4.dp)
        ) {
            Icon(icon, contentDescription = null, tint = RoyalBlue, modifier = Modifier.size(16.dp))
            Text(text, style = MaterialTheme.typography.bodySmall, color = MainText, fontWeight = FontWeight.Medium)
        }
    }
}

@Composable
fun ModernQuickCard(title: String, subtitle: String, icon: androidx.compose.ui.graphics.vector.ImageVector, gradientColors: List<Color>, modifier: Modifier = Modifier, onClick: () -> Unit) {
    Card(
        shape = RoundedCornerShape(20.dp),
        colors = CardDefaults.cardColors(containerColor = PureWhite),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
        modifier = modifier.clickable(onClick = onClick)
    ) {
        Box(
            modifier = Modifier
                .fillMaxWidth()
                .background(Brush.linearGradient(colors = gradientColors.map { it.copy(alpha = 0.12f) }))
                .padding(16.dp)
        ) {
            Column(verticalArrangement = Arrangement.spacedBy(10.dp)) {
                Box(
                    modifier = Modifier
                        .size(40.dp)
                        .clip(CircleShape)
                        .background(gradientColors.first()),
                    contentAlignment = Alignment.Center
                ) {
                    Icon(icon, contentDescription = null, tint = PureWhite, modifier = Modifier.size(20.dp))
                }
                Text(title, style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.Bold, color = NavyBlue)
                Text(subtitle, style = MaterialTheme.typography.bodySmall, color = SecondaryText, maxLines = 1)
            }
        }
    }
}

@Composable
fun ModernCourseCard(course: com.example.data.Course, onClick: () -> Unit) {
    Card(
        shape = RoundedCornerShape(18.dp),
        colors = CardDefaults.cardColors(containerColor = PureWhite),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
    ) {
        Column(modifier = Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Text(course.title, style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.Bold, color = NavyBlue, modifier = Modifier.weight(1f))
                Surface(
                    shape = RoundedCornerShape(8.dp),
                    color = RoyalBlue.copy(alpha = 0.12f)
                ) {
                    Text(course.language, style = MaterialTheme.typography.bodySmall, color = RoyalBlue, modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp), fontWeight = FontWeight.SemiBold)
                }
            }
            Text(course.description, style = MaterialTheme.typography.bodyMedium, color = SecondaryText, maxLines = 2)
            Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                Text("المدرب: ${course.instructorName}", style = MaterialTheme.typography.bodySmall, color = SecondaryText)
                Text("${course.progressPercent}% مكتمل", style = MaterialTheme.typography.bodySmall, fontWeight = FontWeight.Bold, color = SuccessGreen)
            }
            LinearProgressIndicator(
                progress = { course.progressPercent / 100f },
                modifier = Modifier.fillMaxWidth().height(6.dp).clip(RoundedCornerShape(3.dp)),
                color = SuccessGreen,
                trackColor = BorderColor
            )
        }
    }
}
