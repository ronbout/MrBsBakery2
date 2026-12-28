--!strict

-- ENG-02 compile-only fixture. A string alias alone would accept both categories.
type Input = { Category: "Input", Id: string }
type Output = { Category: "Output", Id: string }

local references: { Source: Input, Result: Output } = {
	Source = { Category = "Input", Id = "fixture.source" },
	Result = { Category = "Output", Id = "fixture.result" },
}

local selected: Input = references.Source
return selected
