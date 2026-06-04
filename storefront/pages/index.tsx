import Head from 'next/head'
import Link from 'next/link'
import ProductCard from '../components/ProductCard'
import {getMockProducts} from '../utils/mock'

export default function Home() {
  const products = getMockProducts()

  return (
    <div>
      <Head>
        <title>Velociti Storefront</title>
      </Head>
      <main>
        <h1>Velociti Storefront</h1>
        <div style={{display: 'grid', gridTemplateColumns: 'repeat(3,1fr)', gap: 16}}>
          {products.map((p) => (
            <Link key={p.id} href={`/product/${p.id}`}>
              <a>
                <ProductCard product={p} />
              </a>
            </Link>
          ))}
        </div>
      </main>
    </div>
  )
}
