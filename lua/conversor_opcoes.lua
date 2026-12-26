-- Conversor de Mods - opções extras do FS22 no FS19/FS20.
--
-- O FS22 tem opções que o FS19 não conhece: design2, design3 ... design8 (GPS, monitor, adesivos...).
-- Este script:
--   1) cadastra esses tipos de opção no jogo, para aparecerem na loja;
--   2) quando um veículo convertido carrega, aplica a opção escolhida (mostra/esconde as peças).
-- Só age nos veículos com <vehicle conversorOpcoes="true"> no XML (o conversor marca).
-- Tudo roda protegido (pcall): se algo der errado aqui, o veículo carrega mesmo assim.

if ConversorOpcoes ~= nil then
    return -- já carregado por outro mod convertido
end

ConversorOpcoes = {
    TIPOS = { "design2", "design3", "design4", "design5", "design6", "design7", "design8" },
    avisos = 0,
}
local CO = ConversorOpcoes

local function aviso(msg)
    if CO.avisos < 20 then
        CO.avisos = CO.avisos + 1
        print("Conversor de Mods (opcoes): " .. tostring(msg))
    end
end

-- O tipo de opção já existe no jogo? (outro mod ou o próprio jogo pode ter cadastrado)
local function jaExiste(gerente, nome)
    if gerente.getConfigurationIndexByName ~= nil then
        local ok, indice = pcall(gerente.getConfigurationIndexByName, gerente, nome)
        if ok and indice ~= nil then
            return true
        end
    end
    return type(gerente.configurations) == "table" and gerente.configurations[nome] ~= nil
end

local function cadastrarTipos()
    local gerente = g_configurationManager
    if gerente == nil or gerente.addConfigurationType == nil then
        aviso("g_configurationManager não encontrado; as opções extras não vão aparecer na loja")
        return
    end
    local titulo = "Design"
    if g_i18n ~= nil and g_i18n.hasText ~= nil and g_i18n:hasText("configuration_design") then
        titulo = g_i18n:getText("configuration_design")
    end
    local seletor = ConfigurationUtil ~= nil and ConfigurationUtil.SELECTOR_MULTIOPTION or nil
    for _, nome in ipairs(CO.TIPOS) do
        if not jaExiste(gerente, nome) then
            local numero = string.match(nome, "%d+") or ""
            gerente:addConfigurationType(nome, titulo .. " " .. numero, nil, nil, nil, nil, seletor)
        end
    end
end

local function marcado(veiculo)
    return type(veiculo) == "table" and veiculo.xmlFile ~= nil and veiculo.components ~= nil
        and getXMLBool(veiculo.xmlFile, "vehicle#conversorOpcoes") == true
end

-- Qual opção usar: a comprada/salva; se não tiver, a marcada isDefault; se não, a primeira.
local function opcaoEscolhida(veiculo, nome, chave)
    if type(veiculo.configurations) == "table" and veiculo.configurations[nome] ~= nil then
        return veiculo.configurations[nome]
    end
    local i = 0
    while hasXMLProperty(veiculo.xmlFile, chave .. "(" .. i .. ")") do
        if getXMLBool(veiculo.xmlFile, chave .. "(" .. i .. ")#isDefault") == true then
            return i + 1
        end
        i = i + 1
    end
    return 1
end

function CO.aplicar(veiculo)
    for _, nome in ipairs(CO.TIPOS) do
        local chave = "vehicle." .. nome .. "Configurations." .. nome .. "Configuration"
        if hasXMLProperty(veiculo.xmlFile, chave .. "(0)") then
            local opcao = opcaoEscolhida(veiculo, nome, chave)
            ObjectChangeUtil.updateObjectChanges(veiculo.xmlFile, chave, opcao, veiculo.components, veiculo)
        end
    end
end

local ok, erro = pcall(cadastrarTipos)
if not ok then
    aviso("falha ao cadastrar as opções: " .. tostring(erro))
end

-- As peças entram logo antes do evento onLoad do veículo, junto com o design normal do jogo.
if SpecializationUtil ~= nil and SpecializationUtil.raiseEvent ~= nil then
    local chamarOriginal = SpecializationUtil.raiseEvent
    SpecializationUtil.raiseEvent = function(objeto, evento, ...)
        if evento == "onLoad" and type(objeto) == "table" and objeto.conversorOpcoesFeito == nil and marcado(objeto) then
            objeto.conversorOpcoesFeito = true
            local certo, falha = pcall(CO.aplicar, objeto)
            if not certo then
                aviso(tostring(objeto.configFileName) .. ": " .. tostring(falha))
            end
        end
        return chamarOriginal(objeto, evento, ...)
    end
else
    aviso("SpecializationUtil.raiseEvent não encontrado; as opções extras não serão aplicadas")
end
