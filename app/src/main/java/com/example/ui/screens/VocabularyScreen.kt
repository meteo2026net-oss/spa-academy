package com.example.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.Translate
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
fun VocabularyScreen(viewModel: SpaViewModel) {
    val concepts by viewModel.vocabularyConcepts.collectAsState()

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("مكتبة المفردات وإتقان الكلمات") },
                navigationIcon = {
                    IconButton(onClick = { viewModel.navigateTo(ScreenState.StudentHome) }) {
                        Icon(Icons.Default.ArrowBack, contentDescription = "رجوع")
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
                    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text("المكتبة البصرية العالمية للمفاهيم", style = MaterialTheme.typography.titleMedium, color = SurfaceLight, fontWeight = FontWeight.Bold)
                        Text("الصورة الموحدة للمفهوم تستخدم عبر جميع اللغات العالمية دون تكرار. لا يمكنك الانتقال لكلمات جديدة قبل إتقان الكلمة الحالية.", style = MaterialTheme.typography.bodySmall, color = TextLight)
                    }
                }
            }

            items(concepts) { concept ->
                Card(
                    shape = RoundedCornerShape(16.dp),
                    colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Column(modifier = Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                            Text(concept.conceptNameAr, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                            Surface(
                                shape = RoundedCornerShape(8.dp),
                                color = if (concept.masteryStatus.contains("متقنة")) SuccessGreen.copy(alpha = 0.15f) else AcademicGold.copy(alpha = 0.15f)
                            ) {
                                Text(
                                    text = concept.masteryStatus,
                                    style = MaterialTheme.typography.bodySmall,
                                    color = if (concept.masteryStatus.contains("متقنة")) SuccessGreen else AcademicGold,
                                    modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp)
                                )
                            }
                        }

                        Text("التصنيف: ${concept.category}", style = MaterialTheme.typography.bodySmall, color = TextMuted)
                        Spacer(modifier = Modifier.height(4.dp))

                        Text("الترجمات بلغات العالم:", style = MaterialTheme.typography.bodySmall, fontWeight = FontWeight.Bold)
                        Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            concept.translations.forEach { (lang, translation) ->
                                Surface(
                                    shape = RoundedCornerShape(6.dp),
                                    color = LightBlue.copy(alpha = 0.1f)
                                ) {
                                    Text("$lang: $translation", style = MaterialTheme.typography.bodySmall, modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp))
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
