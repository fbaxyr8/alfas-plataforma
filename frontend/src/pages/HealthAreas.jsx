import { Link } from 'react-router-dom'
import LoadState from '../components/LoadState.jsx'
import { useApi } from '../useApi.js'

// Ícones provisórios das áreas (o campo icon da base de dados guarda um nome; o guia de estilo,
// US_B003, define a iconografia final).
const ICONS = { maca: '🍎', cerebro: '🧠', lua: '🌙', corrida: '🏃', alerta: '⚠️' }

// US_B007 – áreas de saúde, acessíveis sem sessão.
export default function HealthAreas() {
  const { data: areas, error, loading } = useApi('/health-areas')

  return (
    <section>
      <h1>Áreas de saúde</h1>
      <p className="muted lead">
        Os workshops e webinars da plataforma estão organizados por estas áreas. Em cada uma
        encontras notícias e atividades relacionadas.
      </p>
      <LoadState loading={loading} error={error} empty={areas?.length === 0}
        emptyMessage="Ainda não há áreas de saúde publicadas." />
      <ul className="grid">
        {(areas ?? []).map((area) => (
          <li key={area.id} className="card area-card">
            <span className="area-icon" aria-hidden="true">{ICONS[area.icon] ?? '•'}</span>
            <h2>{area.title}</h2>
            {area.subtitle && <p className="area-subtitle">{area.subtitle}</p>}
            {area.description && <p>{area.description}</p>}
            <p className="card-links">
              <Link to={`/noticias?area=${area.id}`}>Notícias</Link>
              <Link to={`/agenda?area=${area.id}`}>Atividades</Link>
            </p>
          </li>
        ))}
      </ul>
    </section>
  )
}
