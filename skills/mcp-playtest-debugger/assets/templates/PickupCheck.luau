--!strict
return function(before: number, after: number, replay: number, amount: number)
    assert(amount > 0 and amount < math.huge and amount % 1 == 0, "invalid fixture")
    assert(before >= 0 and before < math.huge and before % 1 == 0, "invalid baseline")
    assert(after > before and after - before == amount, "wrong grant")
    assert(replay == after, "duplicate or missing balance on replay")
end
