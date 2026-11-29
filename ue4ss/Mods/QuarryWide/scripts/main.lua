-- QuarryWide v6: F8 liga/desliga o ajuste reaplicado a cada quadro. So altera a memoria.
local function log(s) print("[QuarryWide] " .. s .. "\n") end

local INTERVALO_BUSCA = 120   -- quadros entre buscas por cameras novas
local loop, cameras, quadro = nil, {}, 0
local reaplicados, erroRegistrado = 0, false

-- cameras recem-criadas entram na fila e sao tratadas no quadro seguinte
local novas = {}
NotifyOnNewObject("/Script/Engine.CameraComponent", function(cam)
    if loop then novas[#novas + 1] = cam end
end)

local function buscar()
    cameras = {}
    for _, cam in ipairs(FindAllOf("CameraComponent") or {}) do
        if cam:IsValid() then cameras[#cameras + 1] = cam end
    end
end

local function ajustar(cam)
    if not cam:IsValid() then return end
    if cam.bConstrainAspectRatio then cam.bConstrainAspectRatio = false end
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
end

local function porQuadro()
    if quadro % INTERVALO_BUSCA == 0 then
        buscar()
        if quadro > 0 and quadro % (INTERVALO_BUSCA * 5) == 0 then
            log("ativo; cameras=" .. #cameras .. " reaplicacoes=" .. reaplicados)
        end
    end
    quadro = quadro + 1
    if #novas > 0 then
        local fila = novas
        novas = {}
        for _, cam in ipairs(fila) do cameras[#cameras + 1] = cam end
    end
    for _, cam in ipairs(cameras) do
        local ok, erro = pcall(ajustar, cam)
        if not ok and not erroRegistrado then erroRegistrado = true; log("erro: " .. tostring(erro)) end
    end
end

local function alternar()
    if loop then
        CancelDelayedAction(loop)
        loop, cameras, novas = nil, {}, {}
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
log("v6 carregado; F8 liga e desliga")
