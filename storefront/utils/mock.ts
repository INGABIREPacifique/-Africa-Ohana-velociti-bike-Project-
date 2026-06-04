export function getMockProducts(){
  return [
    {id:'1', name:'Velociti Bike A', description:'Hybrid commuter', price:'$499', image:''},
    {id:'2', name:'Velociti Bike B', description:'Mountain', price:'$699', image:''},
    {id:'3', name:'Velociti Bike C', description:'Road', price:'$899', image:''}
  ]
}

export function getMockProduct(id:string){
  return getMockProducts().find(p=>p.id===id) || null
}
