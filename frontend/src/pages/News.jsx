import { useSearchParams } from 'react-router-dom'
import AreaFilter from '../components/AreaFilter.jsx'
import LoadState from '../components/LoadState.jsx'
import { formatDate } from '../format.js'
import { useApi } from '../useApi.js'

// US_B007 – notícias publicadas, da mais recente para a mais antiga, com filtro por área.
export default function News() {
  const [params, setParams] = useSearchParams()
  const area = params.get('area') ?? ''
  const { data: news, error, loading } = useApi(area ? `/news?area=${area}` : '/news')

  return (
    <section>
      <h1>Notícias</h1>
      <div className="toolbar">
        <AreaFilter value={area} onChange={(value) => setParams(value ? { area: value } : {})} />
      </div>
      <LoadState loading={loading} error={error} empty={news?.length === 0}
        emptyMessage="Não há notícias para mostrar." />
      <ul className="list">
        {(news ?? []).map((item) => (
          <li key={item.id} className="card">
            <article>
              <p className="meta">
                <time dateTime={item.news_date}>{formatDate(item.news_date)}</time>
                {item.healtharea && <span className="tag">{item.healtharea.title}</span>}
              </p>
              <h2>{item.title}</h2>
              {item.description && <p>{item.description}</p>}
              {item.author && <p className="muted small">Por {item.author}</p>}
            </article>
          </li>
        ))}
      </ul>
    </section>
  )
}
