import { LeanValidationError, fromJSON } from "leanfran/schema"
import { describe, expect, test } from "vitest"
import { Discount, applyDiscount, twice } from "../src/Domain.lean"

describe("Domain.lean", () => {
  test("twice doubles a Nat", () => {
    expect(twice(21)).toBe(42n)
  })

  test("applyDiscount applies the validated rate", () => {
    expect(applyDiscount(2000, fromJSON(Discount, { rate: 15 }))).toBe(1700n)
  })

  test("Discount validates the proof field and throws LeanValidationError", () => {
    const result = Discount["~standard"].validate({ rate: 120 })
    if (result instanceof Promise) {
      throw new Error("expected synchronous validation")
    }
    if (result.issues === undefined) {
      throw new Error("expected validation issues")
    }
    expect(result.issues.map((issue) => issue.message)).toContain(
      "Discount.le_hundred: rate ≤ 100",
    )

    let caught: unknown
    try {
      applyDiscount(2000, { rate: 120n })
    } catch (error) {
      caught = error
    }
    expect(caught).toBeInstanceOf(LeanValidationError)
    expect(caught).toBeInstanceOf(Error)
    if (caught instanceof Error) {
      expect(caught.stack).toContain("Domain.lean")
    }
  })
})
