-- Conversor de Mods - proteção contra erro de script nos veículos (FS19/FS20).
--
-- No FS19, a cada quadro o jogo chama as partes (especializações) de um veículo em fila. Se uma dá erro,
-- as seguintes daquele evento não rodam: o trator anda, mas câmera, painel ou boneco travam.
-- Este script chama cada parte separada e protegida: se uma der erro, as outras continuam.
--   * veículo convertido (<vehicle conversorProtecao="true">): sempre protegido;
--   * qualquer outro veículo: roda normal; se der erro, a partir daí passa a ser protegido;
--   * cada erro aparece uma vez só no log: "Conversor de Mods ERRO ...".
-- Eventos de carregar e de rede não passam por aqui (ficam como o jogo faz).

if ConversorProtecao ~= nil then
    return -- já carregado por outro mod convertido
end

ConversorProtecao = {
    EVENTOS = {
        onPreUpdate = true, onUpdate = true, onPostUpdate = true, onUpdateTick = true, onPostUpdateTick = true,
        onUpdateEnd = true, onUpdateInterpolation = true, onDraw = true,
        onEnterVehicle = true, onLeaveVehicle = true, onCameraChanged = true, onRegisterActionEvents = true,
        onStartMotor = true, onStopMotor = true,
        onActivate = true, onDeactivate = true, onSelect = true, onUnselect = true,
        onPostAttach = true, onPreDetach = true, onPostDetach = true,
    },
    vistos = {},
    erros = 0,
}
local CP = ConversorProtecao

local function nomeDaParte(veiculo, parte)
    local porNome = rawget(veiculo, "specializationsByName")
    if type(porNome) == "table" then
        for nome, p in pairs(porNome) do
            if p == parte then
                return nome
            end
        end
    end
    return tostring(parte)
end

local function registrarErro(veiculo, evento, parte, erro)
    local nome = parte ~= nil and nomeDaParte(veiculo, parte) or "?"
    local chave = tostring(evento) .. "|" .. nome .. "|" .. tostring(erro)
    if CP.vistos[chave] then
        return
    end
    CP.vistos[chave] = true
    CP.erros = CP.erros + 1
    if CP.erros <= 30 then
        print("Conversor de Mods ERRO veiculo=" .. tostring(rawget(veiculo, "configFileName")) .. " evento=" .. tostring(evento)
            .. " parte=" .. nome .. ": " .. tostring(erro))
    end
end

local function protegidoDeCara(veiculo)
    local xml = rawget(veiculo, "xmlFile")
    if xml == nil or xml == 0 or getXMLBool == nil then
        return false
    end
    local ok, valor = pcall(getXMLBool, xml, "vehicle#conversorProtecao")
    return ok and valor == true
end

if SpecializationUtil ~= nil and SpecializationUtil.raiseEvent ~= nil then
    local chamarOriginal = SpecializationUtil.raiseEvent
    SpecializationUtil.raiseEvent = function(veiculo, evento, ...)
        if not CP.EVENTOS[evento] or type(veiculo) ~= "table" then
            return chamarOriginal(veiculo, evento, ...)
        end
        local todos = rawget(veiculo, "eventListeners")
        local partes = type(todos) == "table" and todos[evento] or nil
        if type(partes) ~= "table" then
            return chamarOriginal(veiculo, evento, ...)
        end
        local modo = rawget(veiculo, "conversorProtecaoModo")
        if modo == nil then
            modo = protegidoDeCara(veiculo)
            rawset(veiculo, "conversorProtecaoModo", modo)
        end
        if not modo then
            local ok, erro = pcall(chamarOriginal, veiculo, evento, ...)
            if not ok then
                rawset(veiculo, "conversorProtecaoModo", true) -- do próximo quadro em diante, uma parte de cada vez
                registrarErro(veiculo, evento, nil, erro)
            end
            return
        end
        for i = 1, #partes do
            local parte = partes[i]
            local funcao = parte ~= nil and parte[evento] or nil
            if funcao ~= nil then
                local ok, erro = pcall(funcao, veiculo, ...)
                if not ok then
                    registrarErro(veiculo, evento, parte, erro)
                end
            end
        end
    end
    print("Conversor de Mods: proteção contra erro de script ligada")
else
    print("Conversor de Mods: SpecializationUtil.raiseEvent não encontrado; proteção não ligada")
end
