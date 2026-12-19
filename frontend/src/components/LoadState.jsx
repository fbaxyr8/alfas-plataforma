// Mensagens comuns enquanto os dados carregam, em caso de erro ou quando a lista vem vazia.
export default function LoadState({ loading, error, empty, emptyMessage }) {
  if (loading) return <p className="muted" role="status">A carregar…</p>
  if (error) return <p className="alert alert-error" role="alert">{error}</p>
  if (empty) return <p className="muted">{emptyMessage}</p>
  return null
}
