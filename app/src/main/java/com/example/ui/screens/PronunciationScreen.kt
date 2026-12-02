package com.example.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.Mic
import androidx.compose.material.icons.filled.VolumeUp
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.example.ui.theme.*
import com.example.viewmodel.ScreenState
import com.example.viewmodel.SpaViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun PronunciationScreen(viewModel: SpaViewModel) {
    var isRecording by remember { mutableStateOf(false) }
    var scoreResult by remember { mutableStateOf<String?>(null) }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("مدرب النطق بالذكاء الاصطناعي") },
                navigationIcon = {
                    IconButton(onClick = { viewModel.navigateTo(ScreenState.StudentHome) }) {
                        Icon(Icons.Default.ArrowBack, contentDescription = "رجوع")
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.surface)
            )
        }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .background(MaterialTheme.colorScheme.background)
                .padding(innerPadding)
                .padding(24.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.SpaceBetween
        ) {
            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(16.dp),
                modifier = Modifier.fillMaxWidth()
            ) {
                Card(
                    shape = RoundedCornerShape(20.dp),
                    colors = CardDefaults.cardColors(containerColor = DeepBlue),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Column(
                        modifier = Modifier.padding(24.dp),
                        horizontalAlignment = Alignment.CenterHorizontally,
                        verticalArrangement = Arrangement.spacedBy(12.dp)
                    ) {
                        Text("العبارة المطلوب نطقها:", style = MaterialTheme.typography.bodyMedium, color = AcademicGold)
                        Text("“Artificial Intelligence is shaping our future.”", style = MaterialTheme.typography.titleMedium, color = SurfaceLight, fontWeight = FontWeight.Bold, textAlign = TextAlign.Center)
                        IconButton(onClick = { /* Play audio */ }) {
                            Icon(Icons.Default.VolumeUp, contentDescription = "استماع النطق الصحيح", tint = LightBlue, modifier = Modifier.size(32.dp))
                        }
                    }
                }

                if (scoreResult != null) {
                    Card(
                        shape = RoundedCornerShape(16.dp),
                        colors = CardDefaults.cardColors(containerColor = SuccessGreen.copy(alpha = 0.15f)),
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Column(modifier = Modifier.padding(16.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                            Text("نتيجة تقييم النطق", fontWeight = FontWeight.Bold, color = SuccessGreen)
                            Spacer(modifier = Modifier.height(4.dp))
                            Text(scoreResult!!, textAlign = TextAlign.Center)
                        }
                    }
                }
            }

            // Record Button
            Column(
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                Text(
                    text = if (isRecording) "جاري التسجيل... انقر للإيقاف" else "اضغط للتسجيل الصوتي",
                    style = MaterialTheme.typography.bodyMedium,
                    color = if (isRecording) MaterialTheme.colorScheme.error else TextMuted
                )

                FloatingActionButton(
                    onClick = {
                        isRecording = !isRecording
                        if (!isRecording) {
                            scoreResult = "النتيجة: 92/100 ممتاز! مخارج الحروف سليمة ونبرة الصوت صحيحة."
                        }
                    },
                    containerColor = if (isRecording) MaterialTheme.colorScheme.error else LightBlue,
                    shape = CircleShape,
                    modifier = Modifier.size(80.dp)
                ) {
                    Icon(
                        imageVector = Icons.Default.Mic,
                        contentDescription = "تسجيل الصوت",
                        tint = SurfaceLight,
                        modifier = Modifier.size(36.dp)
                    )
                }
            }
        }
    }
}
