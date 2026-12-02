package com.example

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Surface
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Modifier
import com.example.ui.screens.*
import com.example.ui.theme.SpaAcademyTheme
import com.example.utils.configureAppCheck
import com.example.viewmodel.ScreenState
import com.example.viewmodel.SpaViewModel

class MainActivity : ComponentActivity() {
    private val viewModel: SpaViewModel by viewModels()

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Initialize Firebase App Check & FirebaseApp before UI or ViewModels
        configureAppCheck(this, intent)

        enableEdgeToEdge()
        setContent {
            SpaAcademyTheme {
                Surface(modifier = Modifier.fillMaxSize()) {
                    val currentScreen by viewModel.currentScreen.collectAsState()

                    when (currentScreen) {
                        ScreenState.Welcome -> WelcomeScreen(viewModel)
                        ScreenState.LoginSignup -> LoginSignupScreen(viewModel)
                        ScreenState.StudentHome -> StudentMainScreen(viewModel)
                        ScreenState.CourseDetail -> CourseDetailScreen(viewModel)
                        ScreenState.VocabularyLibrary -> VocabularyScreen(viewModel)
                        ScreenState.PronunciationCoach -> PronunciationScreen(viewModel)
                        ScreenState.AiChat -> AiChatScreen(viewModel)
                        ScreenState.InstructorDashboard -> InstructorDashboardScreen(viewModel)
                        ScreenState.BranchManagerDashboard -> BranchManagerScreen(viewModel)
                        ScreenState.AdminDashboard -> AdminDashboardScreen(viewModel)
                        ScreenState.ContentManagerDashboard -> ContentManagerScreen(viewModel)
                        else -> WelcomeScreen(viewModel)
                    }
                }
            }
        }
    }
}
