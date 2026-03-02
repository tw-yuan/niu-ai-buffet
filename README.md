# NIU AI Buffet 🍽️

將宜蘭大學 Moodle AI 包裝成 **OpenAI 相容 API**，讓你用任何支援 OpenAI 格式的工具（如 ChatBox、Open WebUI、Cursor 等）直接存取校內 AI。

## 功能

- **OpenAI 相容 API** — `/v1/chat/completions`，支援串流（stream）模式
- **自動辨識驗證碼** — 登入時以 OCR 自動處理驗證碼，無需手動輸入
- **Web 聊天介面** — 內建瀏覽器聊天頁面，登入即用
- **用量儀表板** — 即時查看全站請求次數與 token 用量
- **Session 快取** — 自動管理登入狀態，使用期間不需重複登入

## 快速開始

### Docker（推薦）

```bash
git clone https://github.com/tw-yuan/niu-ai-buffet.git
cd niu-ai-buffet
docker compose up -d --build
```

服務啟動於 `http://localhost:3000`。資料庫存放於 `./data/`，重新 build 不會遺失資料。

### 手動執行

需要 Node.js 20+。

```bash
npm install
npm start
```

## API 使用方式

### API Key 格式

```
sk-{學號}-{Base64(密碼)}
```

例如學號 `b1234567`、密碼 `mypassword`：

```bash
echo -n "mypassword" | base64
# bXlwYXNzd29yZA==
```

API Key 為 `sk-b1234567-bXlwYXNzd29yZA==`

### 呼叫範例

```bash
curl http://localhost:3000/v1/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer sk-b1234567-bXlwYXNzd29yZA==" \
  -d '{
    "model": "niu-llama-70b",
    "messages": [{"role": "user", "content": "你好"}]
  }'
```

### 串流模式

加上 `"stream": true` 即可啟用 SSE 串流回應。

### 在第三方工具中設定

| 設定項目 | 值 |
|---------|-----|
| API Base URL | `http://localhost:3000/v1` |
| API Key | `sk-{學號}-{Base64(密碼)}` |
| 模型 | `niu-llama-70b` |

## 端點一覽

| 方法 | 路徑 | 說明 |
|------|------|------|
| `GET` | `/` | Web 聊天介面 |
| `GET` | `/dashboard.html` | 用量儀表板 |
| `GET` | `/v1/models` | 可用模型清單 |
| `POST` | `/v1/chat/completions` | OpenAI 相容聊天 API |
| `GET` | `/api/stats` | 全站統計資料 |

## 技術架構

```
Browser / API Client
        │
        ▼
  Express Server (Node.js)
        │  自動登入 + OCR 驗證碼
        ▼
  Moodle (euni.niu.edu.tw)
        │
        ▼
   校內 LLM (Llama 70B)
```

- **Runtime** — Node.js 20
- **Web 框架** — Express 5
- **資料庫** — SQLite（better-sqlite3）
- **OCR** — Tesseract.js（辨識登入驗證碼）
- **圖像處理** — Sharp

## 注意事項

- 本工具僅供宜蘭大學在校師生使用
- API Key 中含有 Moodle 密碼（Base64 編碼），請勿外流
- 所有請求皆透過你的 Moodle 帳號發送，用量計入個人帳號
