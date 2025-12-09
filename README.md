# 🎨 AI Mermaid Diagram Generator

Generate beautiful diagrams from text using local AI! No internet required, no API keys needed.

## ✨ Features

- 🤖 **Local AI Model**: Uses Qwen2.5-7B-Instruct (runs on your computer)
- 🎨 **Beautiful UI**: Modern, responsive interface
- 📊 **Multiple Diagram Types**: Flowcharts, sequence diagrams, class diagrams, and more
- 📥 **Export**: Download as PNG or SVG
- 📋 **Copy Code**: Easy clipboard integration
- ⚡ **Fast**: Frontend rendering with Mermaid.js
- 🔒 **Private**: Everything runs locally

## 🛠️ Tech Stack

**Backend:**
- Python 3.12 + Flask
- llama-cpp-python (for AI model)
- Local Qwen2.5-7B model

**Frontend:**
- React 18 + Vite
- TailwindCSS + Lucide Icons
- Mermaid.js (diagram rendering)
- Axios (HTTP client)

## 🚀 Quick Start

### Prerequisites
- Python 3.10+
- Node.js 18+
- 8GB RAM minimum

### Installation

1. **Install Backend Dependencies**:
```bash
cd backend
pip install -r requirements.txt
```

2. **Install Frontend Dependencies**:
```bash
cd frontend
npm install
```

3. **Download AI Model** (if not already downloaded):
   - Download Qwen2.5-7B-Instruct-Q4_K_M.gguf
   - Place in `models/` folder

## 🎯 Running the App

### Option 1: Smart Launcher (Recommended) ⭐

**Double-click** `RUN.vbs`

- ✅ Auto-checks prerequisites (Python, Node.js, AI model)
- ✅ Auto-installs missing requirements
- ✅ Starts backend + frontend in background
- ✅ Opens browser automatically
- ✅ Shows progress with colored output

**To stop:** Double-click `STOP.vbs`

### Option 2: Quick Silent Start

**Double-click** `START.vbs` (assumes requirements already installed)

### Option 3: Manual Start

**Terminal 1 - Backend:**
```bash
cd backend
python app.py
```

**Terminal 2 - Frontend:**
```bash
cd frontend
npm run dev
```

**Then open:** http://localhost:3333

## 📖 Usage

1. **Enter Description**: Type what diagram you want in the input box
2. **Generate**: Click "Generate Diagram" button
3. **View**: See the Mermaid code and rendered diagram
4. **Export**: Download as PNG or SVG

### Example Prompts

- "Create a flowchart for a user login process"
- "Draw a sequence diagram for an API request-response cycle"
- "Make a class diagram for an e-commerce system"
- "Create a login page with email and password validation"

## ⚙️ Configuration

- **Backend Port**: 5555 (change in `backend/app.py`)
- **Frontend Port**: 3333 (change in `frontend/vite.config.js`)
- **AI Model**: Located in `models/Qwen2.5-7B-Instruct-Q4_K_M.gguf`

## 📦 Creating Secure Package

Want to share or backup your project?

**Double-click** `PACKAGE_SECURE.bat`

This will:
- ✅ Create a compressed ZIP file
- ✅ Include all necessary files
- ✅ Exclude node_modules (saves space)
- ✅ Add instructions for recipients
- ✅ Show encryption options

The package includes everything needed to run the app on another computer!

## 📁 Project Structure

```
pppjjdiagram/
├── RUN.vbs                # ⭐ Smart launcher (auto-setup)
├── START.vbs              # 🚀 Quick start (silent)
├── STOP.vbs               # 🛑 Stop all servers
├── LAUNCH.bat             # 🔧 Smart launcher script (CMD)
├── PACKAGE_SECURE.bat     # 📦 Create secure package (CMD)
├── backend/
│   ├── app.py             # Flask API server
│   └── requirements.txt   # Python packages
├── frontend/
│   ├── src/
│   │   └── App.jsx        # React UI
│   ├── package.json       # Node packages
│   └── vite.config.js     # Dev server config
├── models/
│   └── Qwen2.5-7B-Instruct-Q4_K_M.gguf  # AI model
└── README.md              # This file
```

## 🔧 Troubleshooting

**Backend won't start:**
- Ensure Python 3.10+ installed
- Check `models/` folder has the GGUF file
- Try running manually: `cd backend && python app.py`

**Frontend won't start:**
- Ensure Node.js 18+ installed
- Delete `node_modules` and run `npm install` again
- Try manual start: `cd frontend && npm run dev`

**Diagram syntax errors:**
- AI might generate invalid code occasionally
- Copy the code and fix manually
- Try regenerating with a clearer prompt

**Can't download PNG:**
- Ensure diagram is generated first
- Check browser console for errors
- SVG download should always work

## 📝 License

MIT License - Feel free to use and modify!

## 🙏 Credits

- **AI Model**: Qwen2.5-7B-Instruct by Alibaba Cloud
- **Diagram Library**: Mermaid.js
- **Icons**: Lucide React
