package com.firewise.awareness

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.rounded.Logout
import androidx.compose.material.icons.rounded.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.PasswordVisualTransformation
import androidx.compose.ui.text.input.VisualTransformation
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.security.crypto.EncryptedSharedPreferences
import androidx.security.crypto.MasterKey
import com.firewise.awareness.data.*
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val db = FirewiseDatabase.get(this).dao()
        val masterKey = MasterKey.Builder(this).setKeyScheme(MasterKey.KeyScheme.AES256_GCM).build()
        val securePrefs = EncryptedSharedPreferences.create(
            this,
            "firewise_secure_session",
            masterKey,
            EncryptedSharedPreferences.PrefKeyEncryptionScheme.AES256_SIV,
            EncryptedSharedPreferences.PrefValueEncryptionScheme.AES256_GCM
        )

        setContent {
            var isDark by remember { mutableStateOf(false) }
            val scheme = if (isDark) {
                darkColorScheme(primary = FireRed, secondary = SafetyBlue, background = Color(0xFF0B0D11), surface = Color(0xFF151922))
            } else {
                lightColorScheme(primary = FireRed, secondary = SafetyBlue, background = Color(0xFFF4F6F9), surface = Color.White)
            }

            MaterialTheme(colorScheme = scheme) {
                FirewiseRoot(
                    dao = db,
                    isDark = isDark,
                    onToggleDark = { isDark = !isDark },
                    getSavedUserId = { securePrefs.getString("user_id", null) },
                    saveUserId = { id -> securePrefs.edit().apply { if (id == null) remove("user_id") else putString("user_id", id) }.apply() }
                )
            }
        }
    }
}

@Composable
private fun FirewiseRoot(
    dao: FirewiseDao,
    isDark: Boolean,
    onToggleDark: () -> Unit,
    getSavedUserId: () -> String?,
    saveUserId: (String?) -> Unit
) {
    val scope = rememberCoroutineScope()
    var currentUser by remember { mutableStateOf<UserEntity?>(null) }
    var initialized by remember { mutableStateOf(false) }
    var tab by remember { mutableIntStateOf(0) }
    var guideSub by remember { mutableIntStateOf(0) }
    var prepareSub by remember { mutableIntStateOf(0) }
    var showAbout by remember { mutableStateOf(false) }

    var progress by remember { mutableStateOf<List<ProgressItemEntity>>(emptyList()) }
    var attempts by remember { mutableStateOf<List<QuizAttemptEntity>>(emptyList()) }

    suspend fun loadUserData(userId: String) {
        withContext(Dispatchers.IO) {
            var list = dao.getProgress(userId)
            if (list.isEmpty()) {
                FireCatalog.defaultLifeSafety.forEach { (k, pair) ->
                    dao.upsertProgress(ProgressItemEntity(userId, k, "life_safety", pair.first, pair.second, k.endsWith("1")))
                }
                FireCatalog.defaultGoBag.forEach { (k, pair) ->
                    dao.upsertProgress(ProgressItemEntity(userId, k, "go_bag", pair.first, pair.second, k == "w1" || k == "l1"))
                }
                list = dao.getProgress(userId)
            }
            val quiz = dao.getQuizAttempts(userId)
            progress = list
            attempts = quiz
        }
    }

    LaunchedEffect(Unit) {
        val uid = getSavedUserId()
        if (uid != null) {
            val u = withContext(Dispatchers.IO) { dao.getUserById(uid) }
            if (u != null) {
                currentUser = u
                loadUserData(u.id)
            }
        }
        initialized = true
    }

    if (!initialized) {
        Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { CircularProgressIndicator(color = FireRed) }
        return
    }

    if (currentUser == null) {
        AuthScreen(
            dao = dao,
            onAuthenticated = { user ->
                currentUser = user
                saveUserId(user.id)
                scope.launch { loadUserData(user.id) }
            }
        )
        return
    }

    val user = currentUser!!
    val lifeItems = progress.filter { it.group == "life_safety" }
    val bagItems = progress.filter { it.group == "go_bag" }
    val passDone = progress.filter { it.group == "pass" && it.checked }.mapNotNull { it.itemKey.removePrefix("pass_").toIntOrNull() }.toSet()

    if (showAbout) {
        AlertDialog(
            onDismissRequest = { showAbout = false },
            title = { Text("About Firewise Awareness", fontWeight = FontWeight.Bold) },
            text = {
                Text("Version 1.0.0 — Offline-first fire extinguisher safety and emergency preparedness app.\n\nData is stored locally in Room SQLite with PBKDF2-HMAC-SHA256 password hashing and Android Keystore session encryption.\n\nIn India, call 112 (Emergency) or 101 (Fire Service).")
            },
            confirmButton = { TextButton(onClick = { showAbout = false }) { Text("Close") } }
        )
    }

    Scaffold(
        bottomBar = {
            NavigationBar(containerColor = MaterialTheme.colorScheme.surface) {
                NavigationBarItem(selected = tab == 0, onClick = { tab = 0 }, icon = { Icon(Icons.Rounded.Home, null) }, label = { Text("Home") })
                NavigationBarItem(selected = tab == 1, onClick = { tab = 1 }, icon = { Icon(Icons.Rounded.LocalFireDepartment, null) }, label = { Text("Guide") })
                NavigationBarItem(selected = tab == 2, onClick = { tab = 2 }, icon = { Icon(Icons.Rounded.Checklist, null) }, label = { Text("Prepare") })
                NavigationBarItem(selected = tab == 3, onClick = { tab = 3 }, icon = { Icon(Icons.Rounded.Call, null) }, label = { Text("SOS") })
            }
        }
    ) { pad ->
        Box(Modifier.padding(pad).fillMaxSize()) {
            when (tab) {
                0 -> HomeScreen(
                    userName = user.fullName.substringBefore(" "),
                    lifeDone = lifeItems.count { it.checked },
                    lifeTotal = lifeItems.size.coerceAtLeast(1),
                    passDone = passDone.size,
                    isDark = isDark,
                    onToggleDark = onToggleDark,
                    onLogout = { saveUserId(null); currentUser = null },
                    onOpenGuide = { guideSub = it; tab = 1 },
                    onOpenPrepare = { prepareSub = it; tab = 2 },
                    onOpenSos = { tab = 3 },
                    onOpenAbout = { showAbout = true }
                )
                1 -> GuideScreen(
                    subTab = guideSub,
                    onSubTab = { guideSub = it },
                    passDone = passDone,
                    onTogglePass = { order ->
                        val next = !passDone.contains(order)
                        scope.launch(Dispatchers.IO) {
                            dao.upsertProgress(ProgressItemEntity(user.id, "pass_$order", "pass", "PASS", "Step $order", next))
                            progress = dao.getProgress(user.id)
                        }
                    }
                )
                2 -> PrepareScreen(
                    subTab = prepareSub,
                    onSubTab = { prepareSub = it },
                    lifeItems = lifeItems,
                    bagItems = bagItems,
                    attempts = attempts,
                    onToggleItem = { item ->
                        scope.launch(Dispatchers.IO) {
                            dao.upsertProgress(item.copy(checked = !item.checked))
                            progress = dao.getProgress(user.id)
                        }
                    },
                    onSaveQuiz = { score, total ->
                        scope.launch(Dispatchers.IO) {
                            dao.insertQuizAttempt(QuizAttemptEntity(SecurityHelper.newId("qa"), user.id, score, total, "Fire Safety Quiz", System.currentTimeMillis()))
                            attempts = dao.getQuizAttempts(user.id)
                        }
                    }
                )
                else -> SosScreen()
            }
        }
    }
}

@Composable
private fun AuthScreen(dao: FirewiseDao, onAuthenticated: (UserEntity) -> Unit) {
    val scope = rememberCoroutineScope()
    var isRegister by remember { mutableStateOf(false) }
    var name by remember { mutableStateOf("") }
    var email by remember { mutableStateOf("") }
    var password by remember { mutableStateOf("") }
    var confirm by remember { mutableStateOf("") }
    var showPw by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf<String?>(null) }

    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState())) {
        Column(
            modifier = Modifier.fillMaxWidth().background(JetBlack, RoundedCornerShape(bottomStart = 30.dp, bottomEnd = 30.dp)).padding(top = 56.dp, bottom = 32.dp),
            horizontalAlignment = Alignment.CenterHorizontally
        ) {
            Surface(color = FireRed, shape = RoundedCornerShape(18.dp), modifier = Modifier.size(64.dp)) {
                Box(contentAlignment = Alignment.Center) {
                    Icon(Icons.Rounded.LocalFireDepartment, null, tint = Color.White, modifier = Modifier.size(36.dp))
                }
            }
            Spacer(Modifier.height(12.dp))
            Text("Firewise Awareness", color = Color.White, fontSize = 22.sp, fontWeight = FontWeight.ExtraBold)
            Text(if (isRegister) "Create your offline safety account" else "Sign in to continue learning", color = Color.LightGray, fontSize = 13.sp)
        }

        Card(Modifier.padding(18.dp).fillMaxWidth(), shape = RoundedCornerShape(18.dp)) {
            Column(Modifier.padding(18.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Button(onClick = { isRegister = false; error = null }, modifier = Modifier.weight(1f), colors = ButtonDefaults.buttonColors(containerColor = if (!isRegister) SafetyBlue else Color.DarkGray)) { Text("Sign In") }
                    Button(onClick = { isRegister = true; error = null }, modifier = Modifier.weight(1f), colors = ButtonDefaults.buttonColors(containerColor = if (isRegister) SafetyBlue else Color.DarkGray)) { Text("Register") }
                }

                if (error != null) Text(error!!, color = FireRed, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)

                if (isRegister) OutlinedTextField(value = name, onValueChange = { name = it }, label = { Text("Full Name") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(value = email, onValueChange = { email = it }, label = { Text("Email Address") }, modifier = Modifier.fillMaxWidth(), singleLine = true)
                OutlinedTextField(
                    value = password, onValueChange = { password = it }, label = { Text("Password (6+ chars)") },
                    modifier = Modifier.fillMaxWidth(), singleLine = true,
                    visualTransformation = if (showPw) VisualTransformation.None else PasswordVisualTransformation(),
                    trailingIcon = { IconButton(onClick = { showPw = !showPw }) { Icon(if (showPw) Icons.Rounded.VisibilityOff else Icons.Rounded.Visibility, null) } }
                )
                if (isRegister) OutlinedTextField(
                    value = confirm, onValueChange = { confirm = it }, label = { Text("Confirm Password") },
                    modifier = Modifier.fillMaxWidth(), singleLine = true,
                    visualTransformation = if (showPw) VisualTransformation.None else PasswordVisualTransformation()
                )

                Button(
                    modifier = Modifier.fillMaxWidth().height(48.dp),
                    colors = ButtonDefaults.buttonColors(containerColor = if (isRegister) SafetyBlue else FireRed),
                    onClick = {
                        val e = email.trim().lowercase()
                        if (!e.contains("@") || !e.contains(".")) { error = "Enter a valid email address."; return@Button }
                        if (password.length < 6) { error = "Password must be at least 6 characters."; return@Button }
                        scope.launch {
                            val result = withContext(Dispatchers.IO) {
                                val existing = dao.getUserByEmail(e)
                                if (isRegister) {
                                    if (name.trim().length < 2) return@withContext "Enter your full name."
                                    if (password != confirm) return@withContext "Passwords do not match."
                                    if (existing != null) return@withContext "Email already registered."
                                    val salt = SecurityHelper.generateSaltHex()
                                    val hash = SecurityHelper.hashPasswordHex(password, salt)
                                    val u = UserEntity(SecurityHelper.newId("u"), name.trim(), e, hash, salt, SecurityHelper.ITERATIONS, System.currentTimeMillis())
                                    dao.insertUser(u)
                                    u
                                } else {
                                    if (existing == null) return@withContext "No account found. Switch to Register."
                                    val cand = SecurityHelper.hashPasswordHex(password, existing.salt, existing.hashIterations)
                                    if (!SecurityHelper.constantTimeEquals(cand, existing.passwordHash)) return@withContext "Incorrect password."
                                    existing
                                }
                            }
                            if (result is UserEntity) onAuthenticated(result) else error = result as String
                        }
                    }
                ) { Text(if (isRegister) "Create Account" else "Sign In", fontWeight = FontWeight.Bold) }
            }
        }
        Text("Stored locally in Room SQLite • PBKDF2-HMAC-SHA256", fontSize = 12.sp, color = Color.Gray, modifier = Modifier.align(Alignment.CenterHorizontally).padding(bottom = 24.dp))
    }
}

@Composable
private fun HomeScreen(
    userName: String,
    lifeDone: Int,
    lifeTotal: Int,
    passDone: Int,
    isDark: Boolean,
    onToggleDark: () -> Unit,
    onLogout: () -> Unit,
    onOpenGuide: (Int) -> Unit,
    onOpenPrepare: (Int) -> Unit,
    onOpenSos: () -> Unit,
    onOpenAbout: () -> Unit
) {
    val pct = ((lifeDone.toFloat() / lifeTotal) * 55f + (passDone / 4f) * 45f).toInt().coerceIn(0, 100)
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState())) {
        Column(Modifier.fillMaxWidth().background(JetBlack, RoundedCornerShape(bottomStart = 28.dp, bottomEnd = 28.dp)).padding(20.dp)) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Surface(color = FireRed, shape = RoundedCornerShape(12.dp), modifier = Modifier.size(40.dp)) {
                    Box(contentAlignment = Alignment.Center) { Icon(Icons.Rounded.LocalFireDepartment, null, tint = Color.White) }
                }
                Spacer(Modifier.width(10.dp))
                Column(Modifier.weight(1f)) {
                    Text("Firewise", color = Color.White, fontWeight = FontWeight.ExtraBold, fontSize = 17.sp)
                    Text("Hi, $userName", color = Color.LightGray, fontSize = 12.sp)
                }
                IconButton(onClick = onToggleDark) { Icon(if (isDark) Icons.Rounded.LightMode else Icons.Rounded.DarkMode, null, tint = Color.White) }
                Button(onClick = onOpenSos, colors = ButtonDefaults.buttonColors(containerColor = FireRed), contentPadding = PaddingValues(horizontal = 12.dp, vertical = 6.dp)) {
                    Text("SOS 112", fontSize = 12.sp, fontWeight = FontWeight.Bold)
                }
                IconButton(onClick = onLogout) { Icon(Icons.AutoMirrored.Rounded.Logout, null, tint = Color.White) }
            }
            Spacer(Modifier.height(14.dp))
            Surface(color = Color.White.copy(alpha = 0.08f), shape = RoundedCornerShape(16.dp), modifier = Modifier.fillMaxWidth()) {
                Row(Modifier.padding(16.dp), verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text("Safety Readiness", color = Color.LightGray, fontSize = 12.sp)
                        Text("$pct% Ready", color = Color.White, fontSize = 24.sp, fontWeight = FontWeight.ExtraBold)
                        Text("$lifeDone/$lifeTotal checks • $passDone/4 P.A.S.S.", color = Color(0xFF90CAF9), fontSize = 12.sp)
                    }
                    CircularProgressIndicator(progress = { pct / 100f }, modifier = Modifier.size(56.dp), color = Color(0xFF42A5F5), trackColor = Color.White.copy(alpha = 0.2f), strokeWidth = 6.dp)
                }
            }
        }

        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                StatChip("6–8 ft", "Spray Dist.", FireRed, Modifier.weight(1f))
                StatChip("1× / mo", "Inspection", SafetyBlue, Modifier.weight(1f))
                StatChip("2 Exits", "Keep Clear", JetBlack, Modifier.weight(1f))
            }

            HubCard("Fire Safety", "Exits, alarms, routes & extinguisher checks • $lifeDone/$lifeTotal", JetBlack, Icons.Rounded.VerifiedUser) { onOpenPrepare(0) }
            HubCard("Extinguisher Guide", "Classes A, B, C, D, Electrical & P.A.S.S. trainer", FireRed, Icons.Rounded.LocalFireDepartment) { onOpenGuide(0) }

            Surface(color = SafetyBlue, shape = RoundedCornerShape(18.dp), modifier = Modifier.fillMaxWidth().clickable { onOpenSos() }) {
                Column(Modifier.padding(16.dp)) {
                    Text("EMERGENCY TIPS • INDIA 112", color = Color.White, fontWeight = FontWeight.ExtraBold, fontSize = 12.sp)
                    Spacer(Modifier.height(4.dp))
                    Text("Keep a clear exit behind you before fighting a small fire. If flames grow taller than you, evacuate and call 112.", color = Color.White, fontSize = 13.sp)
                }
            }

            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                Card(Modifier.weight(1f).clickable { onOpenPrepare(2) }, shape = RoundedCornerShape(18.dp)) {
                    Column(Modifier.padding(14.dp)) {
                        Icon(Icons.Rounded.Quiz, null, tint = SafetyBlue)
                        Spacer(Modifier.height(6.dp))
                        Text("Safety Quiz", fontWeight = FontWeight.Bold)
                        Text("Fire safety drills", fontSize = 12.sp, color = Color.Gray)
                    }
                }
                Card(Modifier.weight(1f).clickable { onOpenAbout() }, shape = RoundedCornerShape(18.dp)) {
                    Column(Modifier.padding(14.dp)) {
                        Icon(Icons.Rounded.Info, null, tint = FireRed)
                        Spacer(Modifier.height(6.dp))
                        Text("About Us", fontWeight = FontWeight.Bold)
                        Text("Mission & info", fontSize = 12.sp, color = Color.Gray)
                    }
                }
            }
        }
    }
}

@Composable
private fun StatChip(value: String, label: String, color: Color, modifier: Modifier) {
    Card(modifier, shape = RoundedCornerShape(14.dp)) {
        Column(Modifier.padding(10.dp).fillMaxWidth(), horizontalAlignment = Alignment.CenterHorizontally) {
            Text(value, color = color, fontWeight = FontWeight.ExtraBold, fontSize = 14.sp)
            Text(label, fontSize = 11.sp, color = Color.Gray)
        }
    }
}

@Composable
private fun HubCard(title: String, subtitle: String, color: Color, icon: androidx.compose.ui.graphics.vector.ImageVector, onClick: () -> Unit) {
    Card(Modifier.fillMaxWidth().clickable(onClick = onClick), shape = RoundedCornerShape(18.dp)) {
        Row(Modifier.padding(14.dp), verticalAlignment = Alignment.CenterVertically) {
            Surface(color = color, shape = RoundedCornerShape(12.dp), modifier = Modifier.size(44.dp)) {
                Box(contentAlignment = Alignment.Center) { Icon(icon, null, tint = Color.White) }
            }
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                Text(title, fontWeight = FontWeight.Bold, fontSize = 14.sp)
                Text(subtitle, fontSize = 12.sp, color = Color.Gray)
            }
            Icon(Icons.Rounded.ChevronRight, null, tint = Color.Gray)
        }
    }
}

@Composable
private fun GuideScreen(subTab: Int, onSubTab: (Int) -> Unit, passDone: Set<Int>, onTogglePass: (Int) -> Unit) {
    var selectedCode by remember { mutableStateOf("A") }
    val selected = FireCatalog.fireClasses.first { it.code == selectedCode }
    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState())) {
        Column(Modifier.fillMaxWidth().background(JetBlack).padding(20.dp)) {
            Text("Extinguisher Guide", color = Color.White, fontWeight = FontWeight.ExtraBold, fontSize = 19.sp)
            Text("Classes A, B, C, D, Electrical & P.A.S.S.", color = Color.LightGray, fontSize = 12.sp)
        }
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                Button(onClick = { onSubTab(0) }, modifier = Modifier.weight(1f), colors = ButtonDefaults.buttonColors(containerColor = if (subTab == 0) SafetyBlue else Color.DarkGray)) { Text("Fire Classes") }
                Button(onClick = { onSubTab(1) }, modifier = Modifier.weight(1f), colors = ButtonDefaults.buttonColors(containerColor = if (subTab == 1) SafetyBlue else Color.DarkGray)) { Text("P.A.S.S. Steps") }
            }
            if (subTab == 0) {
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                    FireCatalog.fireClasses.forEach { fc ->
                        val active = fc.code == selectedCode
                        Surface(
                            modifier = Modifier.weight(1f).clickable { selectedCode = fc.code },
                            color = if (active) fc.color else MaterialTheme.colorScheme.surface,
                            shape = RoundedCornerShape(12.dp),
                            border = BorderStroke(1.dp, if (active) fc.color else Color.Gray.copy(alpha = 0.3f))
                        ) {
                            Text(fc.shortLabel, color = if (active) Color.White else MaterialTheme.colorScheme.onSurface, fontWeight = FontWeight.Bold, modifier = Modifier.padding(vertical = 12.dp).wrapContentWidth(Alignment.CenterHorizontally))
                        }
                    }
                }
                Card(shape = RoundedCornerShape(18.dp), modifier = Modifier.fillMaxWidth()) {
                    Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        Text(selected.title, fontWeight = FontWeight.ExtraBold, fontSize = 16.sp)
                        Text(selected.desc, fontSize = 13.sp, color = Color.Gray)
                        Text("Examples: ${selected.examples}", fontSize = 12.sp)
                        Text("Recommended: ${selected.recommended}", color = SafetyBlue, fontWeight = FontWeight.Bold, fontSize = 13.sp)
                        Text("Warning: ${selected.warning}", color = FireRed, fontWeight = FontWeight.Bold, fontSize = 13.sp)
                    }
                }
            } else {
                FireCatalog.passSteps.forEach { s ->
                    val done = passDone.contains(s.order)
                    Card(
                        Modifier.fillMaxWidth().clickable { onTogglePass(s.order) },
                        shape = RoundedCornerShape(16.dp),
                        border = if (done) BorderStroke(1.5.dp, SafetyBlue) else null
                    ) {
                        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Surface(color = if (done) SafetyBlue else FireRed, shape = RoundedCornerShape(10.dp), modifier = Modifier.size(36.dp)) {
                                    Box(contentAlignment = Alignment.Center) { Text(if (done) "✓" else s.letter, color = Color.White, fontWeight = FontWeight.ExtraBold) }
                                }
                                Spacer(Modifier.width(10.dp))
                                Text("${s.order + 1}. ${s.title}", fontWeight = FontWeight.Bold, fontSize = 14.sp)
                            }
                            Text(s.desc, fontSize = 12.sp, color = Color.Gray)
                            Text("Tip: ${s.tip}", color = SafetyBlue, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
                            Text("Warning: ${s.warn}", color = FireRed, fontSize = 12.sp, fontWeight = FontWeight.SemiBold)
                        }
                    }
                }
                Surface(color = FireRed, shape = RoundedCornerShape(16.dp), modifier = Modifier.fillMaxWidth()) {
                    Text(
                        "STOP & EVACUATE IMMEDIATELY IF: fire grows taller than you, thick smoke fills the room, your extinguisher runs empty, or you are unsure what is burning. Close the door & call 112 / 101.",
                        color = Color.White, fontSize = 12.sp, fontWeight = FontWeight.SemiBold, modifier = Modifier.padding(14.dp)
                    )
                }
            }
        }
    }
}

@Composable
private fun PrepareScreen(
    subTab: Int,
    onSubTab: (Int) -> Unit,
    lifeItems: List<ProgressItemEntity>,
    bagItems: List<ProgressItemEntity>,
    attempts: List<QuizAttemptEntity>,
    onToggleItem: (ProgressItemEntity) -> Unit,
    onSaveQuiz: (Int, Int) -> Unit
) {
    var qIdx by remember { mutableIntStateOf(0) }
    var qScore by remember { mutableIntStateOf(0) }
    var picked by remember { mutableStateOf<Int?>(null) }
    var finished by remember { mutableStateOf(false) }

    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState())) {
        Column(Modifier.fillMaxWidth().background(JetBlack).padding(20.dp)) {
            Text("Prepare & Quiz", color = Color.White, fontWeight = FontWeight.ExtraBold, fontSize = 19.sp)
            Text("Checklists, Go-Bag & Room SQLite quiz history", color = Color.LightGray, fontSize = 12.sp)
        }
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                Button(onClick = { onSubTab(0) }, modifier = Modifier.weight(1f), colors = ButtonDefaults.buttonColors(containerColor = if (subTab == 0) SafetyBlue else Color.DarkGray)) { Text("Checklist", fontSize = 12.sp) }
                Button(onClick = { onSubTab(1) }, modifier = Modifier.weight(1f), colors = ButtonDefaults.buttonColors(containerColor = if (subTab == 1) SafetyBlue else Color.DarkGray)) { Text("Go-Bag", fontSize = 12.sp) }
                Button(onClick = { onSubTab(2) }, modifier = Modifier.weight(1f), colors = ButtonDefaults.buttonColors(containerColor = if (subTab == 2) SafetyBlue else Color.DarkGray)) { Text("Quiz", fontSize = 12.sp) }
            }
            when (subTab) {
                0 -> ChecklistView("LIFE SAFETY CHECKLIST", lifeItems, onToggleItem)
                1 -> ChecklistView("EMERGENCY GO-BAG", bagItems, onToggleItem)
                else -> {
                    val q = FireCatalog.quizQuestions[qIdx]
                    if (finished) {
                        Card(Modifier.fillMaxWidth(), shape = RoundedCornerShape(18.dp)) {
                            Column(Modifier.padding(20.dp), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(8.dp)) {
                                Text("Score: $qScore / ${FireCatalog.quizQuestions.size}", fontSize = 22.sp, fontWeight = FontWeight.ExtraBold)
                                Text("Saved securely to Room SQLite.", fontSize = 12.sp, color = Color.Gray)
                                Button(onClick = { qIdx = 0; qScore = 0; picked = null; finished = false }, colors = ButtonDefaults.buttonColors(containerColor = SafetyBlue)) { Text("Retake Quiz") }
                            }
                        }
                    } else {
                        Card(Modifier.fillMaxWidth(), shape = RoundedCornerShape(18.dp)) {
                            Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                                Text("${q.category} • Q${qIdx + 1}/${FireCatalog.quizQuestions.size}", fontSize = 12.sp, color = FireRed, fontWeight = FontWeight.Bold)
                                Text(q.question, fontSize = 15.sp, fontWeight = FontWeight.Bold)
                                q.options.forEachIndexed { idx, opt ->
                                    OutlinedButton(
                                        onClick = {
                                            if (picked == null) {
                                                picked = idx
                                                if (idx == q.correctIndex) qScore++
                                            }
                                        },
                                        modifier = Modifier.fillMaxWidth()
                                    ) { Text(opt) }
                                }
                                if (picked != null) {
                                    Text(q.explanation, fontSize = 12.sp, color = SafetyBlue)
                                    Button(
                                        modifier = Modifier.fillMaxWidth(),
                                        colors = ButtonDefaults.buttonColors(containerColor = SafetyBlue),
                                        onClick = {
                                            if (qIdx + 1 < FireCatalog.quizQuestions.size) { qIdx++; picked = null }
                                            else { onSaveQuiz(qScore, FireCatalog.quizQuestions.size); finished = true }
                                        }
                                    ) { Text(if (qIdx + 1 < FireCatalog.quizQuestions.size) "Next" else "Finish & Save Score") }
                                }
                            }
                        }
                    }
                    Card(Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
                        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                            Text("QUIZ HISTORY (${attempts.size} saved)", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = SafetyBlue)
                            attempts.take(5).forEach { a ->
                                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                                    Text(a.category, fontSize = 13.sp)
                                    Text("${a.score}/${a.total}", fontWeight = FontWeight.Bold, color = if (a.score * 2 >= a.total) SafetyBlue else FireRed)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun ChecklistView(title: String, items: List<ProgressItemEntity>, onToggle: (ProgressItemEntity) -> Unit) {
    val done = items.count { it.checked }
    Card(Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
        Column(Modifier.padding(14.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
                Text(title, fontSize = 12.sp, fontWeight = FontWeight.Bold, color = FireRed)
                Text("$done/${items.size}", fontSize = 12.sp, fontWeight = FontWeight.Bold, color = SafetyBlue)
            }
            LinearProgressIndicator(progress = { if (items.isEmpty()) 0f else done.toFloat() / items.size }, modifier = Modifier.fillMaxWidth(), color = SafetyBlue)
            items.forEach { item ->
                Row(Modifier.fillMaxWidth().clickable { onToggle(item) }.padding(vertical = 4.dp), verticalAlignment = Alignment.CenterVertically) {
                    Checkbox(checked = item.checked, onCheckedChange = { onToggle(item) }, colors = CheckboxDefaults.colors(checkedColor = SafetyBlue))
                    Column {
                        Text(item.category, fontSize = 11.sp, color = Color.Gray, fontWeight = FontWeight.Bold)
                        Text(item.label, fontSize = 13.sp, textDecoration = if (item.checked) TextDecoration.LineThrough else null)
                    }
                }
            }
        }
    }
}

@Composable
private fun SosScreen() {
    val context = LocalContext.current
    fun dial(num: String) {
        context.startActivity(Intent(Intent.ACTION_DIAL, Uri.parse("tel:$num")))
    }

    Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState())) {
        Column(Modifier.fillMaxWidth().background(FireRed).padding(20.dp)) {
            Text("Emergency SOS — India", color = Color.White, fontWeight = FontWeight.ExtraBold, fontSize = 19.sp)
            Text("Alert, Evacuate & Call 112 immediately", color = Color.White.copy(alpha = 0.85f), fontSize = 12.sp)
        }
        Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                Card(Modifier.weight(1f).clickable { dial("112") }, shape = RoundedCornerShape(16.dp), border = BorderStroke(1.dp, FireRed)) {
                    Column(Modifier.padding(14.dp)) {
                        Text("ALL EMERGENCY", color = FireRed, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                        Text("112", fontSize = 28.sp, fontWeight = FontWeight.ExtraBold)
                        Text("India National Line", fontSize = 11.sp, color = Color.Gray)
                    }
                }
                Card(Modifier.weight(1f).clickable { dial("101") }, shape = RoundedCornerShape(16.dp), border = BorderStroke(1.dp, SafetyBlue)) {
                    Column(Modifier.padding(14.dp)) {
                        Text("FIRE SERVICE", color = SafetyBlue, fontSize = 11.sp, fontWeight = FontWeight.Bold)
                        Text("101", fontSize = 28.sp, fontWeight = FontWeight.ExtraBold)
                        Text("Direct Fire Dept", fontSize = 11.sp, color = Color.Gray)
                    }
                }
            }
            Card(Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
                Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                    Text("When You Discover a Fire", fontWeight = FontWeight.Bold, fontSize = 15.sp)
                    Text("1. Raise the Alarm — Shout \"FIRE!\" & pull manual call point.", fontSize = 13.sp)
                    Text("2. Evacuate Safely — Use stairs only; stay low under smoke.", fontSize = 13.sp)
                    Text("3. Call 112 from Safety — Give address, floor & landmark.", fontSize = 13.sp)
                    Text("4. Gather & Account — Never re-enter until cleared.", fontSize = 13.sp)
                }
            }
            Surface(color = FireRed, shape = RoundedCornerShape(16.dp), modifier = Modifier.fillMaxWidth()) {
                Text("WHEN NOT TO EXTINGUISH: Fire taller than you, thick smoke, blocked exit, wrong extinguisher class, empty unit, or gas/chemical involvement.", color = Color.White, fontSize = 12.sp, fontWeight = FontWeight.SemiBold, modifier = Modifier.padding(14.dp))
            }
            Card(Modifier.fillMaxWidth(), shape = RoundedCornerShape(16.dp)) {
                Column(Modifier.padding(14.dp)) {
                    Text("WHY EVACUATION IS IMPORTANT", color = SafetyBlue, fontSize = 12.sp, fontWeight = FontWeight.Bold)
                    Spacer(Modifier.height(4.dp))
                    Text("Fire doubles in size within seconds, and toxic smoke is often more dangerous than flames. Belongings can be replaced — human life cannot.", fontSize = 12.sp, color = Color.Gray)
                }
            }
        }
    }
}
