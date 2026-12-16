// Formatação de datas e idades em português de Portugal.

const dateFormat = new Intl.DateTimeFormat('pt-PT', { day: 'numeric', month: 'long', year: 'numeric' })
const dateTimeFormat = new Intl.DateTimeFormat('pt-PT', { dateStyle: 'full', timeStyle: 'short' })

// "2026-12-10" -> "10 de dezembro de 2026". Lê a data sem fuso horário, para não mudar de dia.
export function formatDate(isoDate) {
  if (!isoDate) return ''
  const [year, month, day] = isoDate.split('-').map(Number)
  return dateFormat.format(new Date(year, month - 1, day))
}

// "2027-01-14T18:00:00" (UTC, como a API guarda) -> "quinta-feira, 14 de janeiro de 2027 às 18:00" (hora local).
export function formatDateTime(isoDateTime) {
  if (!isoDateTime) return ''
  return dateTimeFormat.format(new Date(`${isoDateTime}Z`))
}

// Idade em anos completos numa data (a mesma regra da API: menor = menos de 18 anos).
export function ageOn(isoBirthDate, today = new Date()) {
  const [year, month, day] = isoBirthDate.split('-').map(Number)
  const hadBirthday = today.getMonth() + 1 > month || (today.getMonth() + 1 === month && today.getDate() >= day)
  return today.getFullYear() - year - (hadBirthday ? 0 : 1)
}

// Data de hoje no formato AAAA-MM-DD (hora local), para o atributo max dos campos de data.
export function todayIso() {
  const now = new Date()
  const pad = (n) => String(n).padStart(2, '0')
  return `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())}`
}
