import { useEffect, useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { apiRequest } from '../api.js'
import { useAuth } from '../auth.jsx'
import LoadState from '../components/LoadState.jsx'
import { formatDate } from '../format.js'
import { useApi } from '../useApi.js'

const LANGUAGE_NAMES = { pt: 'Português', en: 'English' }
const STATE_NAMES = {
  ACTIVE: 'Ativa',
  PENDING_VERIFICATION: 'A aguardar confirmação do email',
  PENDING_CONSENT: 'A aguardar consentimento parental',
  SUSPENDED: 'Suspensa',
  PENDING_DELETION: 'Eliminação pedida',
}

function formFrom(profile) {
  return {
    name: profile.name,
    gender_id: profile.gender_id ?? '',
    schoolyear_id: profile.schoolyear_id ?? '',
    language_id: profile.language_id,
    img_url: profile.img_url ?? '',
  }
}

function initials(name) {
  const parts = name.trim().split(/\s+/)
  return (parts[0][0] + (parts.length > 1 ? parts[parts.length - 1][0] : '')).toUpperCase()
}

// US_B008 – o utilizador vê os seus dados pessoais e altera os que pode alterar
// (GET e PUT /api/users/me, US_B012).
export default function Profile() {
  const { token, logout, updateUser } = useAuth()
  const navigate = useNavigate()
  const me = useApi('/users/me', { token })
  const { data: lookups } = useApi('/lookups')

  const [profile, setProfile] = useState(null)
  const [form, setForm] = useState(null)
  const [errors, setErrors] = useState({})
  const [message, setMessage] = useState({ text: '', type: '' })
  const [saving, setSaving] = useState(false)

  useEffect(() => {
    if (me.data) {
      setProfile(me.data)
      setForm(formFrom(me.data))
    }
  }, [me.data])

  // Sessão expirada (ou conta que deixou de existir): volta ao login.
  useEffect(() => {
    if (me.status === 401 || me.status === 404) {
      logout()
      navigate('/login', { replace: true, state: { from: '/perfil' } })
    }
  }, [me.status, logout, navigate])

  if (!profile || !form) {
    return <section className="page-medium"><h1>O meu perfil</h1><LoadState loading={me.loading} error={me.error} /></section>
  }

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
    const name = form.name.trim()
    const imgUrl = form.img_url.trim()
    const found = {}
    if (name.length < 2 || name.length > 120) found.name = 'O nome deve ter entre 2 e 120 caracteres.'
    if (imgUrl && !/^https?:\/\//.test(imgUrl)) found.img_url = 'Indica um endereço que comece por http:// ou https://.'
    setErrors(found)
    if (Object.keys(found).length > 0) {
      setMessage({ text: 'Corrige os campos assinalados.', type: 'error' })
      return
    }

    setSaving(true)
    setMessage({ text: '', type: '' })
    try {
      const { ok, status, data } = await apiRequest('/users/me', {
        method: 'PUT',
        token,
        body: {
          name,
          gender_id: form.gender_id ? Number(form.gender_id) : null,
          schoolyear_id: form.schoolyear_id ? Number(form.schoolyear_id) : null,
          language_id: Number(form.language_id),
          img_url: imgUrl || null,
        },
      })
      if (ok) {
        setProfile(data)
        setForm(formFrom(data))
        updateUser({ name: data.name })
        setMessage({ text: 'Perfil atualizado.', type: 'success' })
      } else if (status === 401) {
        logout()
        navigate('/login', { replace: true, state: { from: '/perfil' } })
      } else {
        setErrors(data?.campos ?? {})
        setMessage({ text: data?.erro ?? 'Não foi possível guardar as alterações.', type: 'error' })
      }
    } catch {
      setMessage({ text: 'Não foi possível contactar o servidor. Tenta novamente daqui a pouco.', type: 'error' })
    } finally {
      setSaving(false)
    }
  }

  return (
    <section className="page-medium">
      <h1>O meu perfil</h1>

      <div className="card profile-summary">
        {profile.img_url
          ? <img className="avatar" src={profile.img_url} alt="" />
          : <span className="avatar" aria-hidden="true">{initials(profile.name)}</span>}
        <div>
          <p className="profile-name">{profile.name}</p>
          <dl className="details">
            <dt>Email</dt><dd>{profile.email}</dd>
            <dt>Data de nascimento</dt><dd>{formatDate(profile.birth_date)}</dd>
            <dt>Membro desde</dt><dd>{formatDate(profile.created_at.slice(0, 10))}</dd>
            <dt>Conta</dt><dd>{STATE_NAMES[profile.estado] ?? profile.estado}</dd>
          </dl>
        </div>
      </div>

      <h2>Editar dados</h2>
      <form className="form card" onSubmit={handleSubmit} noValidate>
        <label htmlFor="name">Nome completo</label>
        <input type="text" autoComplete="name" required {...field('name')} />
        {fieldError('name')}

        <div className="form-row">
          <div>
            <label htmlFor="schoolyear_id">Ano de escolaridade</label>
            <select {...field('schoolyear_id')}>
              <option value="">Não indicado</option>
              {(lookups?.schoolyears ?? []).map((year) => (
                <option key={year.id} value={year.id}>{year.schoolyear}</option>
              ))}
            </select>
            {fieldError('schoolyear_id')}
          </div>
          <div>
            <label htmlFor="gender_id">Género</label>
            <select {...field('gender_id')}>
              <option value="">Prefiro não indicar</option>
              {(lookups?.genders ?? []).map((gender) => (
                <option key={gender.id} value={gender.id}>{gender.gender}</option>
              ))}
            </select>
            {fieldError('gender_id')}
          </div>
        </div>

        <label htmlFor="language_id">Idioma da plataforma</label>
        <select {...field('language_id')}>
          {(lookups?.languages ?? []).map((language) => (
            <option key={language.id} value={language.id}>{LANGUAGE_NAMES[language.code] ?? language.code}</option>
          ))}
        </select>
        {fieldError('language_id')}

        <label htmlFor="img_url">Fotografia (endereço da imagem)</label>
        <input type="url" placeholder="https://…" {...field('img_url')} />
        {fieldError('img_url')}

        <p className="hint">
          O email e a data de nascimento não se alteram aqui, porque implicam nova confirmação e, nos
          menores, novo consentimento parental.
        </p>
        <p className={message.type === 'success' ? 'form-success' : 'form-error'} role="status" aria-live="polite">
          {message.text}
        </p>
        <button type="submit" className="button" disabled={saving}>
          {saving ? 'A guardar…' : 'Guardar alterações'}
        </button>
      </form>
    </section>
  )
}
