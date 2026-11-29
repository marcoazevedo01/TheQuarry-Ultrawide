function Register()
    return "48 8B C4 57 41 56 41 57 48 81 EC C0 01 00 00 48 C7 44 24 48 FE FF FF FF 48 89 58 10 48 89 68 18 48 89 70 20 48 8B 05 ?? ?? ?? ?? 48 33 C4 48 89 84 24 B0 01 00 00 48 8B D9 48 8B 31 4C 8B 79 08"
end

function OnMatchFound(MatchAddress)
    return MatchAddress
end
