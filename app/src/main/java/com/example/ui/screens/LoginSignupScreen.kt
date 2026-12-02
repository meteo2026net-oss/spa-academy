package com.example.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Person
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.unit.dp
import com.example.data.UserRole
import com.example.ui.theme.*
import com.example.viewmodel.ScreenState
import com.example.viewmodel.SpaViewModel

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun LoginSignupScreen(viewModel: SpaViewModel) {
    var isSignUp by remember { mutableStateOf(false) }
    var email by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var fullName by remember { mutableStateOf("") }
    var selectedRole by remember { mutableStateOf(UserRole.STUDENT) }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(if (isSignUp) "إنشاء حساب جديد" else "تسجيل الدخول") },
                navigationIcon = {
                    IconButton(onClick = { viewModel.navigateTo(ScreenState.Welcome) }) {
                        Icon(imageVector = Icons.Default.ArrowBack, contentDescription = "رجوع")
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.surface)
            )
        }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .verticalScroll(rememberScrollState())
                .padding(24.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(20.dp)
        ) {
            Text(
                text = "مؤسسة سوريين إيجابيين بالمطلق",
                style = MaterialTheme.typography.titleMedium,
                color = LightBlue,
                fontWeight = FontWeight.Bold
            )

            Card(
                modifier = Modifier.fillMaxWidth(),
                colors = CardDefaults.cardColors(
                    containerColor = MaterialTheme.colorScheme.tertiaryContainer
                ),
                shape = RoundedCornerShape(14.dp)
            ) {
                Column(
                    modifier = Modifier.padding(16.dp),
                    verticalArrangement = Arrangement.spacedBy(6.dp)
                ) {
                    Text(
                        text = "وضع المعاينة التجريبي",
                        style = MaterialTheme.typography.titleSmall,
                        fontWeight = FontWeight.Bold
                    )
                    Text(
                        text = "هذه الشاشة لا تتصل بخدمة مصادقة ولا تنشئ حساباً حقيقياً. اختيار الدور يفتح واجهة تجريبية فقط، ولا يمنح صلاحيات فعلية.",
                        style = MaterialTheme.typography.bodySmall
                    )
                }
            }

            Text(
                text = "اختر الواجهة التي تريد معاينتها:",
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.SemiBold,
                modifier = Modifier.align(Alignment.Start)
            )

            val roles = listOf(
                UserRole.STUDENT to "طالب (Student)",
                UserRole.INSTRUCTOR to "مدرب (Instructor)",
                UserRole.BRANCH_MANAGER to "مدير فرع (Branch Mgr)",
                UserRole.GENERAL_ADMIN to "الإدارة العامة (General Admin)",
                UserRole.CONTENT_MANAGER to "مدير المحتوى (Content Mgr)"
            )

            Column(verticalArrangement = Arrangement.spacedBy(8.dp), modifier = Modifier.fillMaxWidth()) {
                roles.forEach { (role, label) ->
                    Row(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { selectedRole = role }
                            .background(
                                if (selectedRole == role) LightBlue.copy(alpha = 0.15f) else MaterialTheme.colorScheme.surface,
                                RoundedCornerShape(12.dp)
                            )
                            .padding(12.dp),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        RadioButton(
                            selected = selectedRole == role,
                            onClick = { selectedRole = role }
                        )
                        Spacer(modifier = Modifier.width(8.dp))
                        Text(text = label, fontWeight = FontWeight.Medium)
                    }
                }
            }

            if (isSignUp) {
                OutlinedTextField(
                    value = fullName,
                    onValueChange = { fullName = it },
                    label = { Text("الاسم الكامل (للمعاينة فقط)") },
                    leadingIcon = { Icon(Icons.Default.Person, contentDescription = null) },
                    modifier = Modifier.fillMaxWidth(),
                    shape = RoundedCornerShape(12.dp),
                    singleLine = true
                )
            }

            OutlinedTextField(
                value = email,
                onValueChange = { email = it },
                label = { Text("البريد الإلكتروني (غير مُرسل)") },
                leadingIcon = { Icon(Icons.Default.Person, contentDescription = null) },
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(12.dp),
                singleLine = true
            )

            OutlinedTextField(
                value = password,
                onValueChange = { password = it },
                label = { Text("كلمة المرور (غير مُرسلة)") },
                leadingIcon = { Icon(Icons.Default.Lock, contentDescription = null) },
                visualTransformation = PasswordVisualTransformation(),
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(12.dp),
                singleLine = true
            )

            Button(
                onClick = {
                    viewModel.updateRole(selectedRole)
                    when (selectedRole) {
                        UserRole.STUDENT -> viewModel.navigateTo(ScreenState.StudentHome)
                        UserRole.INSTRUCTOR -> viewModel.navigateTo(ScreenState.InstructorDashboard)
                        UserRole.BRANCH_MANAGER -> viewModel.navigateTo(ScreenState.BranchManagerDashboard)
                        UserRole.GENERAL_ADMIN -> viewModel.navigateTo(ScreenState.AdminDashboard)
                        UserRole.CONTENT_MANAGER -> viewModel.navigateTo(ScreenState.ContentManagerDashboard)
                    }
                },
                modifier = Modifier
                    .fillMaxWidth()
                    .height(50.dp),
                shape = RoundedCornerShape(14.dp),
                colors = ButtonDefaults.buttonColors(containerColor = LightBlue)
            ) {
                Text(
                    text = "فتح واجهة المعاينة",
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    color = SurfaceLight
                )
            }

            TextButton(onClick = { isSignUp = !isSignUp }) {
                Text(
                    text = if (isSignUp) "العودة إلى شاشة الدخول التجريبية" else "معاينة نموذج إنشاء حساب",
                    color = LightBlue
                )
            }

            Spacer(modifier = Modifier.height(16.dp))
            Text(
                text = "المطور: إبراهيم زينب",
                style = MaterialTheme.typography.bodySmall,
                color = TextMuted
            )
        }
    }
}
