# ☀️ Sunshine Analysis Dashboard - Full-Stack Assessment

This is a feature-rich, full-stack data visualization application built for the Revin Krishi Full-Stack Developer Assessment. The project was designed, developed, and polished from scratch, moving from concept to a fully functional prototype in under 48 hours.

## ✨ Key Features

* **Full-Stack Architecture:** A complete client-server application featuring a Flutter frontend and a Python/FastAPI backend.
* **Advanced Interactive Chart:** A primary bar chart with a tappable **drill-down** feature, revealing a detailed hourly line chart for granular data analysis.
* **Dynamic Theming:** A theme toggle allows users to instantly switch between custom-designed **Light and Dark modes**.
* **Flexible Data Filtering:** The UI includes a toggle to switch between 7-day and 30-day data views, powered by a flexible backend API.
* **Professional UX:** The application features a modern UI with smooth **chart animations** and a professional **shimmer loading effect**.
* **Robust State Management:** Utilizes the Provider pattern in Flutter for clean and efficient state management.

## 📸 Screenshots

**Dark Mode**
![Dark Mode](screenshots/dark_mode.png)

**Light Mode**
![Light Mode](screenshots/light_mode.png)

**Interactive Pop-up**
![Interactive Pop-up](screenshots/popup.png)


## 🛠️ Technology Stack

* **Frontend:** Flutter, Dart
* **Backend:** Python, FastAPI
* **State Management:** Provider
* **Data Visualization:** fl_chart
* **Design:** Figma

## 🚀 Setup & Installation

### Backend (FastAPI)
1.  Navigate to the `backend` directory: `cd backend`
2.  Activate the virtual environment: `.\venv\Scripts\activate` (Windows) or `source venv/bin/activate` (macOS/Linux)
3.  Run the server: `uvicorn main:app --reload`
4.  The API will be available at `http://127.0.0.1:8000`.

### Frontend (Flutter)
1.  Navigate to the `frontend` directory: `cd frontend`
2.  Get dependencies: `flutter pub get`
3.  Run the application: `flutter run`

## 🔮 Future Enhancements

* **Real-time Data Integration:** Integrate a live weather API (e.g., OpenWeatherMap) to provide real-time sunshine data.
* **Predictive Analytics:** Implement a simple ML model to forecast sunshine patterns for the upcoming week.
* **Offline Capability:** Add data caching to allow the app to be fully functional without an internet connection.
* **Unit & Integration Testing:** Develop a comprehensive test suite to ensure code quality and long-term maintainability.