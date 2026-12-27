--!strict
-- Plain server-only tables and synchronous dependencies. No persistence or client identity arguments.
type Request = { itemId: string, sequence: number }
type Catalog = { [string]: number }
type Inventory = { [string]: boolean }
type Session = {
    active: boolean,
    coins: number,
    owned: Inventory,
    lastSequence: number,
    lastItem: string?,
    lastRound: number,
}
type Budget = { take: (number) -> boolean }
type Price = (Catalog, string, number, Inventory) -> number?
type Decode = (unknown) -> Request?

return function(decode: Decode, priceFor: Price, catalog: Catalog)
    local function buy(session: Session, budget: Budget, now: number, raw: unknown): (boolean, string)
        if not session.active then
            return false, "inactive"
        end
        if not budget.take(now) then
            return false, "rate"
        end
        local req = decode(raw)
        if not req then
            return false, "shape"
        end
        if req.sequence == session.lastSequence and req.itemId == session.lastItem then
            if session.owned[req.itemId] ~= true then
                return false, "conflict"
            end
            return true, "replay"
        end
        if req.sequence ~= session.lastSequence + 1 then
            return false, "order"
        end
        local cost = priceFor(catalog, req.itemId, session.coins, session.owned)
        if not cost then
            return false, "denied"
        end
        session.coins -= cost
        session.owned[req.itemId] = true
        session.lastSequence = req.sequence
        session.lastItem = req.itemId
        return true, "granted"
    end

    local function settleRound(session: Session, round: number, eligible: boolean, amount: number): boolean
        if not session.active or not eligible then
            return false
        end
        if not (round > session.lastRound and round <= 9007199254740991 and round % 1 == 0) then
            return false
        end
        if
            not (
                amount > 0
                and amount % 1 == 0
                and session.coins >= 0
                and session.coins % 1 == 0
                and session.coins + amount <= 1000000
            )
        then
            return false
        end
        session.coins += amount
        session.lastRound = round
        return true
    end
    return { buy = buy, settleRound = settleRound }
end
