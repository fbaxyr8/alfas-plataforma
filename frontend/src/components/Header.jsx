import { useState } from 'react'
import { Link, NavLink } from 'react-router-dom'
import { useAuth } from '../auth.jsx'

// Ligações da navegação principal: páginas públicas (US_B007), acessíveis sem sessão.
const LINKS = [
  { to: '/', label: 'Início', end: true },
  { to: '/areas', label: 'Áreas de saúde' },
  { to: '/noticias', label: 'Notícias' },
  { to: '/agenda', label: 'Agenda' },
]

export default function Header() {
  const { user, logout } = useAuth()
  const [menuOpen, setMenuOpen] = useState(false)
  const closeMenu = () => setMenuOpen(false)

  return (
    <header className="header">
      <div className="container header-bar">
        <Link to="/" className="brand" onClick={closeMenu}>
          <span className="brand-mark" aria-hidden="true">♥</span>
          ALFAS
        </Link>
        <button
          type="button"
          className="menu-toggle"
          aria-expanded={menuOpen}
          aria-controls="navegacao-principal"
          onClick={() => setMenuOpen((open) => !open)}
        >
          Menu
        </button>
        <nav id="navegacao-principal" aria-label="Navegação principal" className={menuOpen ? 'nav open' : 'nav'}>
          <ul>
            {LINKS.map((link) => (
              <li key={link.to}>
                <NavLink to={link.to} end={link.end} onClick={closeMenu}>
                  {link.label}
                </NavLink>
              </li>
            ))}
            {user ? (
              <li className="nav-user">
                <NavLink to="/perfil" onClick={closeMenu}>Olá, {user.name.split(' ')[0]}</NavLink>
                <button type="button" className="link-button" onClick={() => { logout(); closeMenu() }}>
                  Sair
                </button>
              </li>
            ) : (
              <>
                <li>
                  <NavLink to="/login" onClick={closeMenu}>Entrar</NavLink>
                </li>
                <li>
                  <NavLink to="/registo" className="nav-cta" onClick={closeMenu}>Criar conta</NavLink>
                </li>
              </>
            )}
          </ul>
        </nav>
      </div>
    </header>
  )
}
