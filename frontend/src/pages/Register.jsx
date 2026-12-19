import { useState } from 'react'
import { Link, Navigate } from 'react-router-dom'
import { apiRequest } from '../api.js'
import { useAuth } from '../auth.jsx'
import { ageOn, todayIso } from '../format.js'
import { useApi } from '../useApi.js'

const ADULT_AGE = 18
const EMAIL_RE = /^[^@\s]+@[^@\s]+\.[^@\s]+$/
const EMPTY = {
  name: '', email: '', password: '', confirm: '', birth_date: '', schoolyear_id: '', gender_id: '',
  guardian_name: '', guardian_email: '',
}

// Validação no browser, com as mesmas regras da API (a API volta a validar tudo).
function validate(form, minor) {
  const errors = {}
  const name = form.name.trim()
  if (name.length < 2 || name.length > 120) errors.name = 'O nome deve ter entre 2 e 120 caracteres.'
  if (!EMAIL_RE.test(form.email.trim())) errors.email = 'Email inválido.'
  if (form.password.length < 8 || form.password.length > 64) {
    errors.password = 'A palavra-passe deve ter entre 8 e 64 caracteres.'
  } else if (!/[A-Za-z]/.test(form.password) || !/\d/.test(form.password)) {
    errors.password = 'A palavra-passe deve ter pelo menos uma letra e um algarismo.'
  }
  if (form.confirm !== form.password) errors.confirm = 'As palavras-passe não coincidem.'
  if (!form.birth_date || form.birth_date > todayIso()) errors.birth_date = 'Indica a tua data de nascimento.'
  if (!form.schoolyear_id) errors.schoolyear_id = 'Indica o teu ano de escolaridade.'
  if (minor) {
    const guardianName = form.guardian_name.trim()
    const guardianEmail = form.guardian_email.trim().toLowerCase()
    if (guardianName.length < 2 || guardianName.length > 120) {
      errors.guardian_name = 'Indica o nome do encarregado de educação.'
    }
    if (!EMAIL_RE.test(guardianEmail)) {
      errors.guardian_email = 'Email inválido.'
    } else if (guardianEmail === form.email.trim().toLowerCase()) {
      errors.guardian_email = 'O email do encarregado de educação tem de ser diferente do teu.'
    }
  }
  return errors
}

// US_B005 – registo de utilizadores. Menores de 18 anos indicam o encarregado de educação, que
// recebe o pedido de consentimento parental; a conta só fica ativa depois de ele aceitar.
export default function Register() {
  const { user } = useAuth()
  const { data: lookups } = useApi('/lookups')
  const [form, setForm] = useState(EMPTY)
  const [errors, setErrors] = useState({})
  const [message, setMessage] = useState('')
  const [submitting, setSubmitting] = useState(false)
  const [created, setCreated] = useState(null)

  if (user) return <Navigate to="/perfil" replace />

  const minor = form.birth_date !== '' && form.birth_date <= todayIso() && ageOn(form.birth_date) < ADULT_AGE

  function field(name) {
    return {
      id: name,
      name,
      value: form[name],
      onChange: (event) => setForm((current) => ({ ...current, [name]: event.target.value })),
      'aria-invalid': errors[name] ? true : undefined,
      'aria-describedby': errors[name] ? `${name}-erro` : undefined,
    }
  }

  const fieldError = (name) => errors[name] && <p id={`${name}-erro`} className="field-error">{errors[name]}</p>

  async function handleSubmit(event) {
    event.preventDefault()
    const found = validate(form, minor)
    setErrors(found)
    setMessage('')
    if (Object.keys(found).length > 0) {
      setMessage('Corrige os campos assinalados.')
      return
    }
    const body = {
      name: form.name.trim(),
      email: form.email.trim(),
      password: form.password,
      birth_date: form.birth_date,
      schoolyear_id: Number(form.schoolyear_id),
      gender_id: form.gender_id ? Number(form.gender_id) : null,
    }
    if (minor) {
      body.guardian_name = form.guardian_name.trim()
      body.guardian_email = form.guardian_email.trim()
    }
    setSubmitting(true)
    try {
      const { ok, status, data } = await apiRequest('/auth/register', { method: 'POST', body })
      if (ok) {
        setCreated({ email: body.email, guardianEmail: data.consentimento_parental ? body.guardian_email : null })
      } else if (status === 409) {
        setErrors({ email: data.erro })
        setMessage(data.erro)
      } else {
        setErrors(data?.campos ?? {})
        setMessage(data?.erro ?? 'Não foi possível criar a conta.')
      }
    } catch {
      setMessage('Não foi possível contactar o servidor. Tenta novamente daqui a pouco.')
    } finally {
      setSubmitting(false)
    }
  }

  if (created) {
    return (
      <section className="page-narrow">
        <h1>Conta criada</h1>
        <div className="card">
          <p>
            Falta confirmar o teu email. Vais receber uma mensagem em <strong>{created.email}</strong> com
            o link de confirmação.
          </p>
          {created.guardianEmail && (
            <p>
              Como tens menos de {ADULT_AGE} anos, o teu encarregado de educação recebe também um pedido de
              autorização em <strong>{created.guardianEmail}</strong>. A conta fica ativa quando ele aceitar
              (o pedido é válido durante 7 dias).
            </p>
          )}
          <p><Link to="/login">Ir para a página de entrada</Link></p>
        </div>
      </section>
    )
  }

  return (
    <section className="page-medium">
      <h1>Criar conta</h1>
      <p className="muted">Os campos marcados com * são obrigatórios.</p>
      <form className="form card" onSubmit={handleSubmit} noValidate>
        <label htmlFor="name">Nome completo *</label>
        <input type="text" autoComplete="name" required {...field('name')} />
        {fieldError('name')}

        <label htmlFor="email">Email *</label>
        <input type="email" autoComplete="email" required {...field('email')} />
        {fieldError('email')}

        <div className="form-row">
          <div>
            <label htmlFor="password">Palavra-passe *</label>
            <input type="password" autoComplete="new-password" required {...field('password')} />
            {fieldError('password')}
          </div>
          <div>
            <label htmlFor="confirm">Repetir palavra-passe *</label>
            <input type="password" autoComplete="new-password" required {...field('confirm')} />
            {fieldError('confirm')}
          </div>
        </div>
        <p className="hint">Entre 8 e 64 caracteres, com pelo menos uma letra e um algarismo.</p>

        <div className="form-row">
          <div>
            <label htmlFor="birth_date">Data de nascimento *</label>
            <input type="date" max={todayIso()} required {...field('birth_date')} />
            {fieldError('birth_date')}
          </div>
          <div>
            <label htmlFor="schoolyear_id">Ano de escolaridade *</label>
            <select required {...field('schoolyear_id')}>
              <option value="">Escolhe…</option>
              {(lookups?.schoolyears ?? []).map((year) => (
                <option key={year.id} value={year.id}>{year.schoolyear}</option>
              ))}
            </select>
            {fieldError('schoolyear_id')}
          </div>
        </div>

        <label htmlFor="gender_id">Género</label>
        <select {...field('gender_id')}>
          <option value="">Prefiro não indicar</option>
          {(lookups?.genders ?? []).map((gender) => (
            <option key={gender.id} value={gender.id}>{gender.gender}</option>
          ))}
        </select>

        {minor && (
          <fieldset className="consent">
            <legend>Consentimento parental</legend>
            <p>
              Tens menos de {ADULT_AGE} anos, por isso precisamos da autorização do teu encarregado de
              educação. Enviamos-lhe um pedido por email e a tua conta fica ativa quando ele aceitar.
            </p>
            <label htmlFor="guardian_name">Nome do encarregado de educação *</label>
            <input type="text" required {...field('guardian_name')} />
            {fieldError('guardian_name')}
            <label htmlFor="guardian_email">Email do encarregado de educação *</label>
            <input type="email" required {...field('guardian_email')} />
            {fieldError('guardian_email')}
          </fieldset>
        )}

        <p className="form-error" role="alert" aria-live="assertive">{message}</p>
        <button type="submit" className="button" disabled={submitting}>
          {submitting ? 'A criar a conta…' : 'Criar conta'}
        </button>
        <p className="muted small">Já tens conta? <Link to="/login">Entra aqui</Link>.</p>
      </form>
    </section>
  )
}
