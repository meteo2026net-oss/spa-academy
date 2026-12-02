package com.example.ui.screens

import androidx.compose.foundation.background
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
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.example.ui.theme.*
import com.example.viewmodel.AiChatUiState
import com.example.viewmodel.ScreenState
import com.example.viewmodel.SpaViewModel

data class ChatMessage(val text: String, val isUser: Boolean)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AiChatScreen(viewModel: SpaViewModel) {
    var inputMessage by remember { mutableStateOf("") }
    val messages = remember { mutableStateListOf(
        ChatMessage("أهلاً بك! أنا مساعد SPA الذكي المدعوم بنماذج Gemini. كيف يمكنني مساعدتك في لغات العالم أو البرمجة أو الذكاء الاصطناعي اليوم؟", false)
    ) }
    val aiState by viewModel.aiChatState.collectAsState()

    LaunchedEffect(aiState) {
        when (val state = aiState) {
            is AiChatUiState.Success -> {
                messages.add(ChatMessage(state.response, false))
            }
            is AiChatUiState.Error -> {
                messages.add(ChatMessage(state.message, false))
            }
            else -> {}
        }
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = {
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        Box(
                            modifier = Modifier
                                .size(36.dp)
                                .clip(CircleShape)
                                .background(Brush.linearGradient(listOf(RoyalBlue, Lavender))),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(Icons.Default.SmartToy, contentDescription = null, tint = PureWhite, modifier = Modifier.size(20.dp))
                        }
                        Column {
                            Text("SPA AI Tutor", style = MaterialTheme.typography.titleSmall, fontWeight = FontWeight.Bold, color = NavyBlue)
                            Text("نشط وجاهز للمساعدة", style = MaterialTheme.typography.bodySmall, color = SuccessGreen)
                        }
                    }
                },
                navigationIcon = {
                    IconButton(onClick = { viewModel.navigateTo(ScreenState.StudentHome) }) {
                        Icon(Icons.Default.ArrowBack, contentDescription = "رجوع")
                    }
                },
                actions = {
                    IconButton(onClick = { viewModel.replayCurrentInstruction() }) {
                        Icon(Icons.Default.VolumeUp, contentDescription = "تعليمات صوتية", tint = RoyalBlue)
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = PureWhite)
            )
        },
        bottomBar = {
            Surface(
                tonalElevation = 8.dp,
                color = PureWhite,
                modifier = Modifier.fillMaxWidth()
            ) {
                Row(
                    modifier = Modifier.padding(14.dp).fillMaxWidth(),
                    verticalAlignment = Alignment.CenterVertically,
                    horizontalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    OutlinedTextField(
                        value = inputMessage,
                        onValueChange = { inputMessage = it },
                        placeholder = { Text("اسأل مساعد SPA الذكي...") },
                        modifier = Modifier.weight(1f),
                        shape = RoundedCornerShape(24.dp),
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedBorderColor = RoyalBlue,
                            unfocusedBorderColor = BorderColor
                        )
                    )
                    IconButton(
                        onClick = {
                            if (inputMessage.isNotBlank()) {
                                val userMsg = inputMessage
                                messages.add(ChatMessage(userMsg, true))
                                inputMessage = ""
                                viewModel.askAiTutor(userMsg)
                            }
                        },
                        modifier = Modifier
                            .background(Brush.linearGradient(listOf(RoyalBlue, SecondaryBlue)), CircleShape)
                            .size(50.dp)
                    ) {
                        Icon(Icons.Default.Send, contentDescription = "إرسال", tint = PureWhite)
                    }
                }
            }
        }
    ) { innerPadding ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .background(WarmWhite)
                .padding(innerPadding)
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            items(messages) { msg ->
                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = if (msg.isUser) Arrangement.End else Arrangement.Start
                ) {
                    Surface(
                        shape = RoundedCornerShape(20.dp),
                        color = if (msg.isUser) RoyalBlue else PureWhite,
                        shadowElevation = 2.dp,
                        modifier = Modifier.widthIn(max = 300.dp)
                    ) {
                        Text(
                            text = msg.text,
                            modifier = Modifier.padding(14.dp),
                            color = if (msg.isUser) PureWhite else MainText,
                            style = MaterialTheme.typography.bodyMedium
                        )
                    }
                }
            }
            if (aiState is AiChatUiState.Loading) {
                item {
                    Row(modifier = Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.Start) {
                        Surface(
                            shape = RoundedCornerShape(20.dp),
                            color = PureWhite,
                            shadowElevation = 1.dp
                        ) {
                            Row(
                                modifier = Modifier.padding(14.dp),
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                CircularProgressIndicator(modifier = Modifier.size(18.dp), color = RoyalBlue)
                                Text("المساعد يكتب الرد...", style = MaterialTheme.typography.bodySmall, color = SecondaryText)
                            }
                        }
                    }
                }
            }
        }
    }
}
