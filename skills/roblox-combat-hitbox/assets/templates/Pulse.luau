--!strict
-- Pure interval test on one server-sampled projectile path. A resting tip cannot deal late damage.
local function crosses(previous: number, current: number, along: number, perpendicular: number): boolean
    return previous >= 0
        and current > previous
        and current < math.huge
        and along >= 0
        and along >= previous - 2
        and along <= current + 2
        and perpendicular >= 0
        and perpendicular <= 4.5
end
return table.freeze({ crosses = crosses })
