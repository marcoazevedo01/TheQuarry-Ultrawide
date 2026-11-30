-- QuarryWide v7: F8 liga/desliga. Versao leve: verifica poucas cameras por quadro. So altera a memoria.
local function log(s) print("[QuarryWide] " .. s .. "\n") end

local LOTE = 100          -- cameras comuns verificadas por quadro
local QUADROS_NOVA = 300  -- quadros em que uma camera nova e verificada sempre
local loop, cameras, quentes, quadro, proxima = nil, {}, {}, 0, 1
local reaplicados, erroRegistrado = 0, false

-- cameras recem-criadas entram na fila e sao tratadas no quadro seguinte
local novas = {}
NotifyOnNewObject("/Script/Engine.CameraComponent", function(cam)
    if loop then novas[#novas + 1] = cam end
end)

local function ajustar(cam)
    local antes = reaplicados
    local mudou = false
    if cam.bConstrainAspectRatio then cam.bConstrainAspectRatio = false; mudou = true end
    cam.PostProcessSettings.WeightedBlendables.Array:ForEach(function(_, elem)
        local item = elem:get()
        if item.Weight > 0 then
            local obj = item.Object
            if obj and obj:IsValid() then
                local nome = obj:GetFullName()
                pcall(function() nome = nome .. " " .. obj.Parent:GetFullName() end)
                if string.find(string.lower(nome), "16to9", 1, true) then
                    item.Weight = 0.0
                    reaplicados = reaplicados + 1
                end
            end
        end
    end)
    return mudou or reaplicados > antes
end

-- trata uma entrada; devolve false se a camera deixou de existir
local function verificar(e)
    local ok, resultado = pcall(function()
        if not e.cam:IsValid() then return "morta" end
        return ajustar(e.cam)
    end)
    if not ok then
        if not erroRegistrado then erroRegistrado = true; log("erro: " .. tostring(resultado)) end
        return true
    end
    if resultado == "morta" then return false end
    if resultado then
        e.vezes = e.vezes + 1
        -- o jogo restaurou o ajuste nesta camera: passa a ser verificada em todo quadro
        if e.vezes >= 2 and not e.fixa then
            e.fixa = true
            if not e.quente then e.quente = true; quentes[#quentes + 1] = e end
        end
    end
    return true
end

local function remover(lista, i)
    lista[i] = lista[#lista]
    lista[#lista] = nil
end

-- busca completa: feita somente ao ligar com F8
local function buscar()
    cameras, quentes, proxima = {}, {}, 1
    for _, cam in ipairs(FindAllOf("CameraComponent") or {}) do
        local e = { cam = cam, vezes = 0 }
        if verificar(e) then cameras[#cameras + 1] = e end
    end
    log("busca inicial; cameras=" .. #cameras)
end

local function porQuadro()
    if quadro == 0 then buscar() end
    quadro = quadro + 1
    if #novas > 0 then
        local fila = novas
        novas = {}
        for _, cam in ipairs(fila) do
            local e = { cam = cam, vezes = 0, quente = true, expira = quadro + QUADROS_NOVA }
            cameras[#cameras + 1] = e
            quentes[#quentes + 1] = e
        end
    end
    for i = #quentes, 1, -1 do
        local e = quentes[i]
        if not verificar(e) then
            remover(quentes, i)
        elseif not e.fixa and quadro > e.expira then
            e.quente = false
            remover(quentes, i)
        end
    end
    for _ = 1, math.min(LOTE, #cameras) do
        if proxima > #cameras then proxima = 1 end
        local e = cameras[proxima]
        if e.quente or verificar(e) then
            if e.quente and not e.cam:IsValid() then remover(cameras, proxima) else proxima = proxima + 1 end
        else
            remover(cameras, proxima)
        end
        if #cameras == 0 then break end
    end
    if quadro % 600 == 0 then
        log("ativo; cameras=" .. #cameras .. " sempre=" .. #quentes .. " reaplicacoes=" .. reaplicados)
    end
end

local function alternar()
    if loop then
        CancelDelayedAction(loop)
        loop, cameras, quentes, novas = nil, {}, {}, {}
        log("DESLIGADO; reaplicacoes=" .. reaplicados)
    elseif not EngineTickAvailable then
        log("EngineTick indisponivel; ajuste por quadro nao ligado")
    else
        quadro, reaplicados, erroRegistrado = 0, 0, false
        loop = LoopInGameThreadAfterFrames(1, porQuadro)
        log("LIGADO")
    end
end

RegisterKeyBind(Key.F8, function() ExecuteInGameThread(alternar) end)
log("v7 carregado; F8 liga e desliga")
