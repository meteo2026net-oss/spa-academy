package com.example.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.example.ui.theme.*
import com.example.viewmodel.ScreenState
import com.example.viewmodel.SpaViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun InstructorDashboardScreen(viewModel: SpaViewModel) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("لوحة تحكم المدرب - أ. إبراهيم زينب") },
                actions = {
                    IconButton(onClick = { viewModel.navigateTo(ScreenState.Welcome) }) {
                        Icon(Icons.Default.Logout, contentDescription = "خروج", tint = MaterialTheme.colorScheme.error)
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.surface)
            )
        }
    ) { innerPadding ->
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
                        Text("مؤسسة سوريين إيجابيين بالمطلق", style = MaterialTheme.typography.bodyMedium, color = AcademicGold)
                        Text("إدارة الطلاب ومتابعة الحضور والتقييمات", style = MaterialTheme.typography.titleMedium, color = SurfaceLight, fontWeight = FontWeight.Bold)
                    }
                }
            }

            item {
                Text("الطلاب التابعون للمدرب", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
            }

            items(3) { index ->
                Card(
                    shape = RoundedCornerShape(14.dp),
                    colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                        Text("الطالب: أحمد محمد الحسين", fontWeight = FontWeight.Bold)
                        Text("الدورة: اللغة الإنجليزية - المستوى التمهيدي", style = MaterialTheme.typography.bodySmall, color = TextMuted)
                        Text("نسبة الحضور: 95% • الكلمات المتقنة: 48 كلمة", style = MaterialTheme.typography.bodySmall, color = SuccessGreen)
                    }
                }
            }
        }
    }
}
