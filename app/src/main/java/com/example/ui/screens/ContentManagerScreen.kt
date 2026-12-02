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
fun ContentManagerScreen(viewModel: SpaViewModel) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("إدارة المحتوى والمناهج - Google Drive & Supabase") },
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
                        Text("إدارة الكتب، ملفات PDF، التسجيلات الصوتية والمكتبة البصرية", style = MaterialTheme.typography.titleMedium, color = SurfaceLight, fontWeight = FontWeight.Bold)
                    }
                }
            }
        }
    }
}
