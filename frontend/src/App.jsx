import { Route, Routes } from 'react-router-dom'
import Layout from './components/Layout.jsx'
import Agenda from './pages/Agenda.jsx'
import HealthAreas from './pages/HealthAreas.jsx'
import Home from './pages/Home.jsx'
import Login from './pages/Login.jsx'
import News from './pages/News.jsx'
import NotFound from './pages/NotFound.jsx'
import Register from './pages/Register.jsx'

// Rotas da aplicação. Todas as páginas partilham o layout (cabeçalho, navegação e rodapé).
// As páginas públicas (US_B007) e o registo (US_B005) não exigem sessão.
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
        <Route path="*" element={<NotFound />} />
      </Route>
    </Routes>
  )
}
