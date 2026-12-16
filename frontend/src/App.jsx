import { Route, Routes } from 'react-router-dom'
import Layout from './components/Layout.jsx'
import RequireAuth from './components/RequireAuth.jsx'
import Agenda from './pages/Agenda.jsx'
import HealthAreas from './pages/HealthAreas.jsx'
import Home from './pages/Home.jsx'
import Login from './pages/Login.jsx'
import News from './pages/News.jsx'
import NotFound from './pages/NotFound.jsx'
import Profile from './pages/Profile.jsx'
import Register from './pages/Register.jsx'

// Rotas da aplicação. Todas as páginas partilham o layout (cabeçalho, navegação e rodapé).
// As páginas públicas (US_B007) não exigem sessão; o perfil (US_B008) exige.
export default function App() {
  return (
    <Routes>
      <Route element={<Layout />}>
        <Route index element={<Home />} />
        <Route path="areas" element={<HealthAreas />} />
        <Route path="noticias" element={<News />} />
        <Route path="agenda" element={<Agenda />} />
        <Route path="login" element={<Login />} />
        <Route path="registo" element={<Register />} />
        <Route path="perfil" element={<RequireAuth><Profile /></RequireAuth>} />
        <Route path="*" element={<NotFound />} />
      </Route>
    </Routes>
  )
}
