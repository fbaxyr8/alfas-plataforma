import { Link } from 'react-router-dom'

export default function NotFound() {
  return (
    <section className="page-narrow">
      <h1>Página não encontrada</h1>
      <p>O endereço que procuras não existe ou mudou de sítio.</p>
      <p><Link to="/">Voltar ao início</Link></p>
    </section>
  )
}
