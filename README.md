# Podcast Player Demo

A full-stack podcast player application demonstrating **Python backend** with **FastAPI + GraphQL** and **Flutter frontend** with **Riverpod state management**.

## 🚀 Features

- **Backend**: FastAPI with Strawberry GraphQL, SQLite database
- **Frontend**: Flutter with Riverpod for state management
- **Functionality**: View podcast episodes and mark them as played
- **Demo Mode**: Can run with mock data without backend
- **Cross-platform**: Desktop and mobile ready

## 📁 Project Structure

```
podcast_player/
├── android/                 # Android-specific files
├── ios/                     # iOS-specific files  
├── linux/                   # Linux desktop files
├── macos/                   # macOS desktop files
├── windows/                 # Windows desktop files
├── web/                     # Web platform files
├── test/                    # Flutter tests
├── backend/                 # Python FastAPI backend
│   ├── main.py              # FastAPI + GraphQL server
│   ├── requirements.txt     # Python dependencies
│   └── podcast_player.db    # SQLite database (auto-created)
├── lib/                     # Flutter source code
│   ├── main.dart            # App entry point
│   ├── models/
│   │   └── episode.dart     # Episode data model
│   ├── services/
│   │   └── api_service.dart # API communication
│   ├── providers/
│   │   └── episode_provider.dart # Riverpod state management
│   ├── widgets/
│   │   └── episode_card.dart # Episode UI component
│   └── screens/
│       └── home_screen.dart # Main screen
├── pubspec.yaml             # Flutter dependencies
├── analysis_options.yaml   # Flutter analysis options
└── README.md
```

## 🛠️ Backend Setup (Python)

### Requirements
- Python 3.8+
- pip

### Installation & Running

1. **Navigate to backend directory:**
   ```bash
   cd backend
   ```

2. **Create virtual environment (recommended):**
   ```bash
   python -m venv venv
   # Windows:
   venv\Scripts\activate
   # macOS/Linux:
   source venv/bin/activate
   ```

3. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Run the server:**
   ```bash
   python main.py
   ```

The server will start at `http://localhost:8000`

### Troubleshooting Backend Issues

If you get dependency conflicts, try:
```bash
pip install --upgrade pip
pip install -r requirements.txt --force-reinstall
```

### API Endpoints

- **REST**: `GET http://localhost:8000/` - Health check
- **GraphQL**: `POST http://localhost:8000/graphql` - GraphQL endpoint
- **GraphQL Playground**: `http://localhost:8000/graphql` - Interactive query interface

### GraphQL Schema

**Queries:**
```graphql
query GetEpisodes {
  getEpisodes {
    id
    title
    description
    played
  }
}
```

**Mutations:**
```graphql
mutation MarkEpisodePlayed($episodeId: Int!) {
  markEpisodePlayed(episodeId: $episodeId) {
    id
    title
    description
    played
  }
}
```

## 📱 Frontend Setup (Flutter)

### Requirements
- Flutter SDK  3.32.2
- Dart SDK 3.8.1

### Installation & Running

1. **Get dependencies (from project root):**
   ```bash
   flutter pub get
   ```

2. **Run the app:**
   ```bash
   flutter run
   ```

### Platform-specific Setup

**Android/iOS:**
```bash
flutter run
```

**Windows:**
```bash
flutter run -d windows
```

**Web:**
```bash
flutter run -d chrome
```



### Demo Modes

The app supports two modes:

#### 1. Mock Data Mode (Default)
- Runs without backend
- Uses in-memory mock data
- Perfect for demo purposes
- Set in `lib/providers/episode_provider.dart`:
  ```dart
  final apiServiceProvider = Provider<ApiService>((ref) {
    return ApiService(useMockData: true); // Mock mode
  });
  ```

#### 2. Backend Connected Mode
- Connects to Python backend
- Real GraphQL API calls
- Change to:
  ```dart
  final apiServiceProvider = Provider<ApiService>((ref) {
    return ApiService(useMockData: false); // Backend mode
  });
  ```

## 🏃‍♂️ Quick Start (Demo Mode)

**Frontend Only (No Backend Required):**
```bash
flutter pub get
flutter run
```

The app will run with mock data, perfect for showcasing the UI and state management.

## 🏃‍♂️ Full Stack Setup

**Terminal 1 (Backend):**
```bash
cd backend
pip install -r requirements.txt
python main.py
```

**Terminal 2 (Frontend - from project root):**
```bash
# Change useMockData to false in lib/providers/episode_provider.dart
flutter pub get
flutter run
```

## 🔧 Development Notes

### Backend Architecture
- **FastAPI**: Modern, fast web framework
- **Strawberry GraphQL**: Type-safe GraphQL schema
- **SQLite**: Simple file-based database
- **Auto-initialization**: Database and sample data created on startup

### Frontend Architecture  
- **Riverpod**: Robust state management with providers
- **Clean Architecture**: Separated models, services, providers, widgets
- **Error Handling**: Comprehensive error states and loading indicators
- **Responsive UI**: Works on mobile and desktop
- **Multi-platform**: Android, iOS, Web, Windows, macOS, Linux

### Key Flutter Dependencies
- `flutter_riverpod` - State management
- `http` - HTTP client for API calls  
- `graphql_flutter` - GraphQL client support

## 📦 Production Considerations

**Backend:**
- Replace SQLite with PostgreSQL/MySQL for production
- Add authentication and authorization
- Implement proper error handling and logging
- Add rate limiting and validation
- Use environment variables for configuration

**Frontend:**
- Add proper error boundaries
- Implement offline support with local caching
- Add audio player functionality
- Implement proper routing for multi-screen apps
- Add comprehensive testing

## 🧪 Testing

**Backend:**
```bash
cd backend
pip install pytest
pytest
```

**Frontend:**
```bash
flutter test
```

**Integration Testing:**
```bash
flutter drive --target=test_driver/app.dart
```

## 📈 Performance

- **Backend**: FastAPI with async support for high concurrency
- **Frontend**: Riverpod's efficient rebuilding and state management
- **Database**: Indexed queries for episode lookups
- **UI**: Optimized ListView.builder for large episode lists
- **Multi-platform**: Optimized for each target platform

## 🎯 Job Application Notes

This project demonstrates:

✅ **Full-stack development** - Python backend + Flutter frontend  
✅ **Modern frameworks** - FastAPI, GraphQL, Riverpod  
✅ **Clean architecture** - Separation of concerns, proper project structure  
✅ **State management** - Professional state handling with Riverpod  
✅ **API design** - GraphQL schema design and implementation  
✅ **Error handling** - Comprehensive error states and user feedback  
✅ **Multi-platform** - Desktop, mobile, and web support  
✅ **Professional code** - Type safety, documentation, clean code practices  

## 🚨 Common Issues & Solutions

**Backend Issues:**
- `strawberry-graphql` version conflicts → Use version 0.206.0
- Port already in use → Change port in `main.py` or kill existing process
- Database permission errors → Check file permissions in project directory

**Frontend Issues:**
- `flutter pub get` fails → Run `flutter clean` then `flutter pub get`
- Platform not found → Run `flutter create . --platforms=windows,web` (add missing platforms)
- Network issues → Check if backend is running and accessible

**VS Code Setup:**
- Install Python and Dart/Flutter extensions
- Use different terminals for backend and frontend
- Enable format on save for both Python and Dart files

## 📝 License

This project is created for demonstration purposes.