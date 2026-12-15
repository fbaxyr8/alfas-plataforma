import { Outlet } from 'react-router-dom'
import Footer from './Footer.jsx'
import Header from './Header.jsx'

// Estrutura comum a todas as páginas: o conteúdo de cada rota aparece no <Outlet />.
export default function Layout() {
  return (
    <div className="layout">
      <a className="skip-link" href="#conteudo">Saltar para o conteúdo</a>
      <Header />
      <main id="conteudo" className="container main" tabIndex="-1">
        <Outlet />
      </main>
      <Footer />
    </div>
  )
}
