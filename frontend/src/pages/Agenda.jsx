import { useSearchParams } from 'react-router-dom'
import AreaFilter from '../components/AreaFilter.jsx'
import LoadState from '../components/LoadState.jsx'
import { formatDateTime } from '../format.js'
import { useApi } from '../useApi.js'

const PERIODS = [
  { value: 'proximas', label: 'Próximas' },
  { value: 'passadas', label: 'Já realizadas' },
]

// US_B007 – agenda de atividades: próximas (por omissão) ou já realizadas, com filtro por área.
export default function Agenda() {
  const [params, setParams] = useSearchParams()
  const area = params.get('area') ?? ''
  const period = params.get('periodo') === 'passadas' ? 'passadas' : 'proximas'

  const query = new URLSearchParams({ periodo: period })
  if (area) query.set('area', area)
  const { data: activities, error, loading } = useApi(`/activities?${query}`)

  // Atualiza o endereço; "próximas" é o valor por omissão e não precisa de aparecer.
  function update(changes) {
    const next = { periodo: period, area, ...changes }
    const search = {}
    if (next.periodo === 'passadas') search.periodo = 'passadas'
    if (next.area) search.area = next.area
    setParams(search)
  }

  return (
    <section>
      <h1>Agenda de atividades</h1>
      <div className="toolbar">
        <div className="segmented" role="group" aria-label="Período">
          {PERIODS.map((option) => (
            <button key={option.value} type="button" aria-pressed={period === option.value}
              onClick={() => update({ periodo: option.value })}>
              {option.label}
            </button>
          ))}
        </div>
        <AreaFilter value={area} onChange={(value) => update({ area: value })} />
      </div>
      <LoadState loading={loading} error={error} empty={activities?.length === 0}
        emptyMessage={period === 'proximas' ? 'Não há atividades marcadas.' : 'Ainda não há atividades realizadas.'} />
      <ul className="list">
        {(activities ?? []).map((item) => (
          <li key={item.id} className="card activity">
            <p className="meta">
              <time dateTime={item.activity_datetime}>{formatDateTime(item.activity_datetime)}</time>
              {item.healtharea && <span className="tag">{item.healtharea.title}</span>}
            </p>
            <h2>{item.title}</h2>
            {item.description && <p>{item.description}</p>}
            {item.url && (
              <p><a href={item.url} target="_blank" rel="noreferrer">Mais informações</a></p>
            )}
          </li>
        ))}
      </ul>
    </section>
  )
}
