import { fromJSON } from "leanfran/schema"
import { Discount, applyDiscount, twice } from "./Domain.lean"

const doubled = twice(21)
const discounted = applyDiscount(2000, fromJSON(Discount, { rate: 15 }))
const validation = Discount["~standard"].validate({ rate: 120 })
if (validation instanceof Promise) {
  throw new TypeError("leanfran validation must be synchronous")
}

console.log(`twice(21) = ${doubled}`)
console.log(`applyDiscount(2000, { rate: 15 }) = ${discounted}`)
if (validation.issues !== undefined) {
  for (const issue of validation.issues) {
    console.log(`validate({ rate: 120 }): ${issue.message}`)
  }
} else {
  console.log(`validate({ rate: 120 }) = ${validation.value.rate}`)
}
