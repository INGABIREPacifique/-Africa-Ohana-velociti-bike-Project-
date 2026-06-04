import {useRouter} from 'next/router'
import Head from 'next/head'
import {getMockProduct} from '../../utils/mock'

export default function ProductPage() {
  const router = useRouter()
  const {id} = router.query as {id?: string}
  const product = id ? getMockProduct(id) : null

  if (!product) return <div>Loading...</div>

  return (
    <div>
      <Head>
        <title>{product.name} — Velociti</title>
      </Head>
      <main>
        <h1>{product.name}</h1>
        <p>{product.description}</p>
        <strong>{product.price}</strong>
      </main>
    </div>
  )
}
