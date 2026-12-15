import { useState } from 'react'
import { Link, NavLink } from 'react-router-dom'

// Ligações da navegação principal. As páginas seguintes (US_B005, US_B007, US_B008) acrescentam-se aqui.
const LINKS = [
  { to: '/', label: 'Início', end: true },
]

export default function Header() {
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
          </ul>
        </nav>
      </div>
    </header>
  )
}
