import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom'
import { useTranslation } from 'react-i18next'

/**
 * Main App component
 * Router configuration for all pages
 */
function App() {
  const { i18n } = useTranslation()

  return (
    <Router>
      <div className={i18n.language === 'bn' ? 'font-bengali' : 'font-english'}>
        <Routes>
          {/* Student Routes */}
          {/* <Route path="/student/dashboard" element={<StudentDashboard />} /> */}
          {/* <Route path="/student/chat" element={<ChatPage />} /> */}
          {/* <Route path="/student/quiz" element={<QuizPage />} /> */}

          {/* Teacher Routes */}
          {/* <Route path="/teacher/dashboard" element={<TeacherDashboard />} /> */}

          {/* Parent Routes */}
          {/* <Route path="/parent/dashboard" element={<ParentDashboard />} /> */}

          {/* Auth Routes */}
          {/* <Route path="/login" element={<LoginPage />} /> */}
          {/* <Route path="/register" element={<RegisterPage />} /> */}

          {/* Fallback */}
          <Route path="/" element={<Navigate to="/student/dashboard" replace />} />
          {/* <Route path="*" element={<NotFoundPage />} /> */}
        </Routes>
      </div>
    </Router>
  )
}

export default App
