import { Navigate, useLocation } from 'react-router-dom'
import { useAuth } from '../auth.jsx'

// Protege as páginas que exigem sessão: sem sessão, envia para o login e volta depois a esta página.
export default function RequireAuth({ children }) {
  const { user } = useAuth()
  const location = useLocation()
  if (!user) return <Navigate to="/login" replace state={{ from: location.pathname }} />
  return children
}
