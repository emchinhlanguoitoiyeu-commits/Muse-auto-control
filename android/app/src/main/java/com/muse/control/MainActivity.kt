package com.muse.control

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject
import java.net.HttpURLConnection
import java.net.URL

data class Agent(val id: String, val name: String, val role: String, val status: String)
data class TaskItem(val id: String, val title: String, val assignedTo: String, val status: String)

private val seedAgents = listOf(
    Agent("MUSE-CEO", "Muse CEO", "CEO / Điều phối", "CONFIGURED"),
    Agent("MUSE-02", "Muse 02", "Script / Kịch bản", "CONFIGURED"),
    Agent("MUSE-03", "Muse 03", "Storyboard / Phân cảnh", "CONFIGURED"),
    Agent("MUSE-04", "Muse 04", "Prompt / Chuẩn hóa prompt", "CONFIGURED"),
    Agent("MUSE-05", "Muse 05", "Production A", "CONFIGURED"),
    Agent("MUSE-06", "Muse 06", "Production B", "CONFIGURED"),
    Agent("MUSE-07", "Muse 07", "QC / Kiểm tra chất lượng", "CONFIGURED"),
    Agent("MUSE-08", "Muse 08", "Post-production / Hậu kỳ", "CONFIGURED")
)

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent { MuseControlApp() }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun MuseControlApp() {
    var tab by remember { mutableStateOf(0) }
    var apiUrl by remember { mutableStateOf("http://10.0.2.2:8000") }
    var apiKey by remember { mutableStateOf("") }
    var connected by remember { mutableStateOf(false) }
    var message by remember { mutableStateOf("Chế độ demo — chưa kết nối backend") }
    var agents by remember { mutableStateOf(seedAgents) }
    var tasks by remember { mutableStateOf(listOf<TaskItem>()) }
    var showCreate by remember { mutableStateOf(false) }
    var newTask by remember { mutableStateOf("") }
    var selectedWorker by remember { mutableStateOf("MUSE-02") }
    val scope = rememberCoroutineScope()

    suspend fun refresh() {
        try {
            val health = withContext(Dispatchers.IO) { Api.get(apiUrl, apiKey, "/health") }
            val agentJson = withContext(Dispatchers.IO) { Api.get(apiUrl, apiKey, "/api/v1/agents") }
            val taskJson = withContext(Dispatchers.IO) { Api.get(apiUrl, apiKey, "/api/v1/tasks") }
            val a = JSONArray(agentJson)
            agents = (0 until a.length()).map { i ->
                val o = a.getJSONObject(i)
                Agent(o.getString("id"), o.getString("name"), o.getString("role"), o.optString("status", "UNKNOWN"))
            }
            val t = JSONArray(taskJson)
            tasks = (0 until t.length()).map { i ->
                val o = t.getJSONObject(i)
                TaskItem(o.getString("id"), o.getString("title"), o.optString("assigned_to", "MUSE-CEO"), o.getString("status"))
            }
            connected = true
            message = "Đã kết nối backend: ${JSONObject(health).optString("status", "ok")}"
        } catch (e: Exception) {
            connected = false
            message = "Chưa kết nối: ${e.message ?: "Lỗi mạng"}"
        }
    }

    suspend fun createTask() {
        val title = newTask.trim()
        if (title.isEmpty()) return
        try {
            val body = JSONObject().put("title", title)
                .put("assigned_to", selectedWorker)
                .put("priority", "NORMAL")
                .put("status", "QUEUED")
            withContext(Dispatchers.IO) { Api.post(apiUrl, apiKey, "/api/v1/tasks", body) }
            newTask = ""
            showCreate = false
            refresh()
        } catch (e: Exception) {
            message = "Không tạo được task: ${e.message}"
        }
    }

    MaterialTheme {
        Scaffold(
            topBar = {
                TopAppBar(
                    title = {
                        Column {
                            Text("MUSE AI CONTROL", fontWeight = FontWeight.Bold)
                            Text("8-agent studio command center", style = MaterialTheme.typography.labelSmall)
                        }
                    },
                    actions = {
                        Text(
                            if (connected) "ONLINE" else "DEMO",
                            color = if (connected) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.tertiary,
                            modifier = Modifier.padding(end = 16.dp),
                            fontWeight = FontWeight.Bold
                        )
                    }
                )
            },
            bottomBar = {
                NavigationBar {
                    NavigationBarItem(selected = tab == 0, onClick = { tab = 0 }, icon = { Text("⌂") }, label = { Text("Tổng quan") })
                    NavigationBarItem(selected = tab == 1, onClick = { tab = 1 }, icon = { Text("◎") }, label = { Text("Agents") })
                    NavigationBarItem(selected = tab == 2, onClick = { tab = 2 }, icon = { Text("☷") }, label = { Text("Tasks") })
                    NavigationBarItem(selected = tab == 3, onClick = { tab = 3 }, icon = { Text("⚙") }, label = { Text("Kết nối") })
                }
            },
            floatingActionButton = {
                if (tab == 2) FloatingActionButton(onClick = { showCreate = true }) { Text("+") }
            }
        ) { padding ->
            when (tab) {
                0 -> DashboardScreen(
                    modifier = Modifier.padding(padding),
                    agents = agents,
                    tasks = tasks,
                    message = message,
                    onRefresh = { scope.launch { refresh() } }
                )
                1 -> AgentsScreen(Modifier.padding(padding), agents)
                2 -> TasksScreen(Modifier.padding(padding), tasks)
                else -> ConnectionScreen(
                    Modifier.padding(padding), apiUrl, { apiUrl = it }, apiKey, { apiKey = it },
                    message, { scope.launch { refresh() } }
                )
            }
        }

        if (showCreate) {
            AlertDialog(
                onDismissRequest = { showCreate = false },
                title = { Text("Tạo nhiệm vụ") },
                text = {
                    Column(verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        OutlinedTextField(value = newTask, onValueChange = { newTask = it }, label = { Text("Tên nhiệm vụ") })
                        Text("Giao cho")
                        var expanded by remember { mutableStateOf(false) }
                        ExposedDropdownMenuBox(expanded = expanded, onExpandedChange = { expanded = !expanded }) {
                            OutlinedTextField(
                                value = selectedWorker, onValueChange = {}, readOnly = true,
                                modifier = Modifier.menuAnchor(),
                                label = { Text("Worker") }
                            )
                            ExposedDropdownMenu(expanded = expanded, onDismissRequest = { expanded = false }) {
                                agents.filter { it.id != "MUSE-CEO" }.forEach { a ->
                                    DropdownMenuItem(text = { Text("${a.id} — ${a.role}") }, onClick = {
                                        selectedWorker = a.id; expanded = false
                                    })
                                }
                            }
                        }
                    }
                },
                confirmButton = { TextButton(onClick = { scope.launch { createTask() } }) { Text("Tạo") } },
                dismissButton = { TextButton(onClick = { showCreate = false }) { Text("Hủy") } }
            )
        }
    }
}

@Composable
private fun DashboardScreen(
    modifier: Modifier,
    agents: List<Agent>,
    tasks: List<TaskItem>,
    message: String,
    onRefresh: () -> Unit
) {
    Column(modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(16.dp), verticalArrangement = Arrangement.spacedBy(14.dp)) {
        Text("Bảng điều khiển", style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
        Text(message, style = MaterialTheme.typography.bodySmall)
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            MetricCard("Agents", "${agents.size}", Modifier.weight(1f))
            MetricCard("Tasks", "${tasks.size}", Modifier.weight(1f))
            MetricCard("Đang chạy", "${tasks.count { it.status == "RUNNING" }}", Modifier.weight(1f))
        }
        Card {
            Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
                Text("CEO CONTROL CENTER", fontWeight = FontWeight.Bold)
                Text("Muse CEO phân công và theo dõi 7 worker. Worker không tự giao việc hoặc tự duyệt.")
                Text("Muse connector: NOT_AVAILABLE nếu chưa có tích hợp chính thức.", style = MaterialTheme.typography.bodySmall)
                Button(onClick = onRefresh, modifier = Modifier.fillMaxWidth()) { Text("Đồng bộ backend") }
            }
        }
        Text("Quy trình", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
        listOf("01  Kịch bản", "02  Storyboard", "03  Prompt", "04  Sản xuất A/B", "05  QC 3 vòng", "06  Hậu kỳ & xuất MP4").forEach {
            ListItem(headlineContent = { Text(it) })
        }
    }
}

@Composable
private fun MetricCard(label: String, value: String, modifier: Modifier) {
    Card(modifier) {
        Column(Modifier.padding(12.dp)) {
            Text(value, style = MaterialTheme.typography.headlineMedium, fontWeight = FontWeight.Bold)
            Text(label, style = MaterialTheme.typography.labelMedium)
        }
    }
}

@Composable
private fun AgentsScreen(modifier: Modifier, agents: List<Agent>) {
    LazyColumn(modifier.fillMaxSize().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
        item { Text("Danh sách 8 Muse", style = MaterialTheme.typography.headlineSmall, modifier = Modifier.padding(8.dp)) }
        items(agents) { agent ->
            Card {
                ListItem(
                    headlineContent = { Text("${agent.name} · ${agent.id}", fontWeight = FontWeight.SemiBold) },
                    supportingContent = { Text(agent.role) },
                    trailingContent = { AssistChip(onClick = {}, label = { Text(agent.status) }) }
                )
            }
        }
    }
}

@Composable
private fun TasksScreen(modifier: Modifier, tasks: List<TaskItem>) {
    if (tasks.isEmpty()) {
        Box(modifier.fillMaxSize(), contentAlignment = Alignment.Center) {
            Text("Chưa có nhiệm vụ. Nhấn + để tạo task.")
        }
    } else {
        LazyColumn(modifier.fillMaxSize().padding(12.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            item { Text("Hàng đợi nhiệm vụ", style = MaterialTheme.typography.headlineSmall, modifier = Modifier.padding(8.dp)) }
            items(tasks) { task ->
                Card {
                    ListItem(
                        headlineContent = { Text(task.title, fontWeight = FontWeight.SemiBold) },
                        supportingContent = { Text("Giao: ${task.assignedTo} · ${task.id.take(8)}") },
                        trailingContent = { Text(task.status, style = MaterialTheme.typography.labelSmall) }
                    )
                }
            }
        }
    }
}

@Composable
private fun ConnectionScreen(
    modifier: Modifier, apiUrl: String, onUrl: (String) -> Unit,
    apiKey: String, onKey: (String) -> Unit, message: String, onConnect: () -> Unit
) {
    Column(modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
        Text("Kết nối Backend", style = MaterialTheme.typography.headlineSmall, fontWeight = FontWeight.Bold)
        OutlinedTextField(value = apiUrl, onValueChange = onUrl, label = { Text("API URL") }, modifier = Modifier.fillMaxWidth())
        OutlinedTextField(value = apiKey, onValueChange = onKey, label = { Text("API key (nếu đã bật)") }, modifier = Modifier.fillMaxWidth())
        Text("Emulator: http://10.0.2.2:8000\nĐiện thoại thật: http://IP-máy-tính:8000\nProduction: chỉ dùng HTTPS.", style = MaterialTheme.typography.bodySmall)
        Text(message, style = MaterialTheme.typography.bodySmall)
        Button(onClick = onConnect, modifier = Modifier.fillMaxWidth()) { Text("Connect & Sync") }
        Text("API key chỉ được giữ trong bộ nhớ ứng dụng, không lưu xuống thiết bị.", style = MaterialTheme.typography.labelSmall)
    }
}

private object Api {
    fun get(base: String, key: String, path: String): String = request(base, key, path, "GET", null)
    fun post(base: String, key: String, path: String, body: JSONObject): String = request(base, key, path, "POST", body)

    private fun request(base: String, key: String, path: String, method: String, body: JSONObject?): String {
        val url = URL(base.trimEnd('/') + path)
        val conn = (url.openConnection() as HttpURLConnection).apply {
            requestMethod = method
            connectTimeout = 7000
            readTimeout = 7000
            setRequestProperty("Accept", "application/json")
            if (key.isNotBlank()) setRequestProperty("X-API-Key", key)
            if (body != null) {
                doOutput = true
                setRequestProperty("Content-Type", "application/json")
            }
        }
        try {
            if (body != null) conn.outputStream.use { it.write(body.toString().toByteArray(Charsets.UTF_8)) }
            val code = conn.responseCode
            val stream = if (code in 200..299) conn.inputStream else conn.errorStream
            val response = stream?.bufferedReader()?.use { it.readText() } ?: ""
            if (code !in 200..299) throw IllegalStateException("HTTP $code: $response")
            return response
        } finally {
            conn.disconnect()
        }
    }
}
