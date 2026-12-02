package com.example.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.PlayArrow
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.example.ui.theme.*
import com.example.viewmodel.ScreenState
import com.example.viewmodel.SpaViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun CourseDetailScreen(viewModel: SpaViewModel) {
    val course by viewModel.selectedCourse.collectAsState()

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(course?.title ?: "تفاصيل الدورة") },
                navigationIcon = {
                    IconButton(onClick = { viewModel.navigateTo(ScreenState.StudentHome) }) {
                        Icon(Icons.Default.ArrowBack, contentDescription = "رجوع")
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.surface)
            )
        }
    ) { innerPadding ->
        if (course == null) {
            Box(modifier = Modifier.fillMaxSize().padding(innerPadding), contentAlignment = Alignment.Center) {
                Text("لم يتم اختيار دورة.")
            }
        } else {
            LazyColumn(
                modifier = Modifier
                    .fillMaxSize()
                    .background(MaterialTheme.colorScheme.background)
                    .padding(innerPadding)
                    .padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(16.dp)
            ) {
                item {
                    Card(
                        shape = RoundedCornerShape(16.dp),
                        colors = CardDefaults.cardColors(containerColor = DeepBlue),
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Column(modifier = Modifier.padding(20.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            Text(course!!.title, style = MaterialTheme.typography.titleMedium, color = SurfaceLight, fontWeight = FontWeight.Bold)
                            Text(course!!.description, style = MaterialTheme.typography.bodyMedium, color = TextLight)
                            Spacer(modifier = Modifier.height(8.dp))
                            Text("المدرب: ${course!!.instructorName}", style = MaterialTheme.typography.bodySmall, color = AcademicGold)
                            Text("الفرع: ${course!!.branch}", style = MaterialTheme.typography.bodySmall, color = TextMuted)
                        }
                    }
                }

                item {
                    Text("دروس المستوى الحالي (${course!!.currentLevel})", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                }

                // Sample lesson items
                items(5) { index ->
                    Card(
                        shape = RoundedCornerShape(12.dp),
                        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
                        modifier = Modifier.fillMaxWidth()
                    ) {
                        Row(
                            modifier = Modifier.padding(16.dp).fillMaxWidth(),
                            horizontalArrangement = Arrangement.SpaceBetween,
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                                Icon(
                                    imageVector = if (index < 2) Icons.Default.CheckCircle else Icons.Default.PlayArrow,
                                    contentDescription = null,
                                    tint = if (index < 2) SuccessGreen else LightBlue
                                )
                                Column {
                                    Text("الدرس رقم ${index + 1}: المفاهيم والتطبيق", fontWeight = FontWeight.Bold)
                                    Text("المدة: 30 دقيقة • ملف صوتي وملف تدريب", style = MaterialTheme.typography.bodySmall, color = TextMuted)
                                }
                            }
                            IconButton(onClick = { /* Play lesson */ }) {
                                Icon(Icons.Default.PlayArrow, contentDescription = "تشغيل الدرس", tint = LightBlue)
                            }
                        }
                    }
                }
            }
        }
    }
}
