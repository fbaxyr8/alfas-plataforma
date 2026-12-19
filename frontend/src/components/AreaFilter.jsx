import { useApi } from '../useApi.js'

// Filtro por área de saúde, usado nas notícias e na agenda. O valor fica no endereço (?area=),
// para que a página filtrada possa ser partilhada ou guardada nos favoritos.
export default function AreaFilter({ value, onChange }) {
  const { data: areas } = useApi('/health-areas')
  return (
    <div className="filter">
      <label htmlFor="filtro-area">Área de saúde</label>
      <select id="filtro-area" value={value} onChange={(event) => onChange(event.target.value)}>
        <option value="">Todas</option>
        {(areas ?? []).map((area) => (
          <option key={area.id} value={area.id}>{area.title}</option>
        ))}
      </select>
    </div>
  )
}
