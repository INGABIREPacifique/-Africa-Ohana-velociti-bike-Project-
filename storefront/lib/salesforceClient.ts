import axios from 'axios'

const base = process.env.SF_API_BASE_URL || ''

export async function fetchFromSalesforce(path:string, params?:any){
  const url = `${base}${path}`
  const resp = await axios.get(url, {params, headers: {Accept: 'application/json'}})
  return resp.data
}

// TODO: add auth helper to exchange client credentials, manage tokens, and call Experience Cloud site endpoints.
