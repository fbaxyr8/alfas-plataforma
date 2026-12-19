import { useEffect, useState } from 'react'
import { apiRequest } from './api.js'

// Carrega dados da API (GET) quando o componente aparece ou quando o caminho muda.
// Devolve { data, error, loading, status }. `error` é a mensagem a mostrar ao utilizador.
export function useApi(path, { token } = {}) {
  const [state, setState] = useState({ data: null, error: '', loading: true, status: null })

  useEffect(() => {
    if (!path) return undefined
    let active = true
    setState((previous) => ({ ...previous, loading: true, error: '' }))
    apiRequest(path, { token })
      .then(({ ok, status, data }) => {
        if (!active) return
        if (ok) setState({ data, error: '', loading: false, status })
        else setState({ data: null, error: data?.erro ?? `Erro ${status} ao carregar os dados.`, loading: false, status })
      })
      .catch(() => {
        if (active) setState({ data: null, error: 'Não foi possível contactar o servidor.', loading: false, status: null })
      })
    return () => { active = false }
  }, [path, token])

  return state
}
