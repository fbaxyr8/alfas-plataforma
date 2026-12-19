import { useState } from 'react'
import { Link, Navigate, useLocation, useNavigate } from 'react-router-dom'
import { useAuth } from '../auth.jsx'

// US_B006 – página de login. Envia as credenciais para POST /api/auth/login.
export default function Login() {
  const { user, login } = useAuth()
  const navigate = useNavigate()
  const location = useLocation()
  const destination = location.state?.from ?? '/'

  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [message, setMessage] = useState('')
  const [submitting, setSubmitting] = useState(false)

  if (user) return <Navigate to={destination} replace />

  async function handleSubmit(event) {
    event.preventDefault()
    if (!email.trim() || !password) {
      setMessage('Indica o email e a palavra-passe.')
      return
    }
    setSubmitting(true)
    setMessage('')
    try {
      const result = await login(email.trim(), password)
      if (result.ok) {
        navigate(destination, { replace: true })
      } else {
        setMessage(result.message)
        setPassword('')
      }
    } catch {
      setMessage('Não foi possível contactar o servidor. Tenta novamente daqui a pouco.')
    } finally {
      setSubmitting(false)
    }
  }

  return (
    <section className="page-narrow">
      <h1>Entrar</h1>
      <p className="muted">Usa o email e a palavra-passe com que te registaste.</p>
      <form className="form card" onSubmit={handleSubmit} noValidate>
        <label htmlFor="email">Email</label>
        <input
          id="email"
          type="email"
          autoComplete="email"
          value={email}
          onChange={(event) => setEmail(event.target.value)}
          required
        />
        <label htmlFor="password">Palavra-passe</label>
        <input
          id="password"
          type="password"
          autoComplete="current-password"
          value={password}
          onChange={(event) => setPassword(event.target.value)}
          required
        />
        <p className="form-error" role="alert" aria-live="assertive">{message}</p>
        <button type="submit" className="button" disabled={submitting}>
          {submitting ? 'A entrar…' : 'Entrar'}
        </button>
        <p className="muted small">Ainda não tens conta? <Link to="/registo">Cria uma aqui</Link>.</p>
      </form>
    </section>
  )
}
