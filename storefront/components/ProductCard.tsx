import Image from 'next/image'

export default function ProductCard({product}:{product:any}){
  return (
    <div style={{border:'1px solid #ddd', padding:12}}>
      <div style={{height:160, background:'#f5f5f5'}}>
        {product.image && <Image src={product.image} alt={product.name} width={320} height={160} />}
      </div>
      <h3>{product.name}</h3>
      <div>{product.price}</div>
    </div>
  )
}
