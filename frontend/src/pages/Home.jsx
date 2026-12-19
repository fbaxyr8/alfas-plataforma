import { Link } from 'react-router-dom'
import { useAuth } from '../auth.jsx'

// Página inicial provisória: o conteúdo definitivo vem do protótipo de UI/UX (US_B001).
export default function Home() {
  const { user } = useAuth()
  return (
    <>
      <section className="hero">
        <h1>Saúde explicada para quem tem a tua idade</h1>
        <p>
          Workshops e webinars sobre nutrição, sono, saúde mental e outros temas, com questionários
          para veres o que aprendeste e badges no fim de cada percurso.
        </p>
        <p className="hero-actions">
          {user
            ? <Link className="button" to="/perfil">Ver o meu perfil</Link>
            : <Link className="button" to="/registo">Criar conta</Link>}
          <Link className="button button-secondary" to="/areas">Explorar as áreas de saúde</Link>
        </p>
      </section>
      <section aria-labelledby="explorar">
        <h2 id="explorar" className="visually-hidden">Explorar</h2>
        <ul className="grid">
          <li className="card">
            <h3><Link to="/areas">Áreas de saúde</Link></h3>
            <p>Nutrição, saúde mental, sono, atividade física e mais.</p>
          </li>
          <li className="card">
            <h3><Link to="/noticias">Notícias</Link></h3>
            <p>O que há de novo na plataforma e nas escolas.</p>
          </li>
          <li className="card">
            <h3><Link to="/agenda">Agenda</Link></h3>
            <p>Webinars ao vivo, oficinas e outras atividades marcadas.</p>
          </li>
        </ul>
      </section>
    </>
  )
}
