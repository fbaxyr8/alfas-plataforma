import { createContext, useCallback, useContext, useMemo, useState } from 'react'
import { apiRequest } from './api.js'

// Sessão do utilizador (token JWT + dados básicos), partilhada por toda a aplicação.
// Fica em sessionStorage: desaparece ao fechar o separador, o que é mais seguro em computadores
// partilhados, como os das escolas.
const STORAGE_KEY = 'alfas.sessao'
const AuthContext = createContext(null)

function readSession() {
  try {
    return JSON.parse(sessionStorage.getItem(STORAGE_KEY))
  } catch {
    return null
  }
}

export function AuthProvider({ children }) {
  const [session, setSession] = useState(readSession)

  const login = useCallback(async (email, password) => {
    const { ok, data } = await apiRequest('/auth/login', { method: 'POST', body: { email, password } })
    if (!ok) {
      return { ok: false, message: data?.erro ?? 'Não foi possível iniciar sessão.' }
    }
    const newSession = { token: data.token, user: data.utilizador }
    sessionStorage.setItem(STORAGE_KEY, JSON.stringify(newSession))
    setSession(newSession)
    return { ok: true }
  }, [])

  const logout = useCallback(() => {
    sessionStorage.removeItem(STORAGE_KEY)
    setSession(null)
  }, [])

  // Atualiza os dados do utilizador guardados na sessão (por exemplo, o nome depois de editar o perfil).
  const updateUser = useCallback((changes) => {
    setSession((current) => {
      if (!current) return current
      const updated = { ...current, user: { ...current.user, ...changes } }
      sessionStorage.setItem(STORAGE_KEY, JSON.stringify(updated))
      return updated
    })
  }, [])

  const value = useMemo(
    () => ({ user: session?.user ?? null, token: session?.token ?? null, login, logout, updateUser }),
    [session, login, logout, updateUser],
  )
  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>
}

export function useAuth() {
  return useContext(AuthContext)
}
