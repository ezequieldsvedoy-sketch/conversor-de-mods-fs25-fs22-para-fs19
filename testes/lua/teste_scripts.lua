-- Testa conversor_opcoes.lua e conversor_protecao.lua com uma imitação das funções do FS19.
-- Uso: lua5.1 testes/lua/teste_scripts.lua lua/
local pasta = arg[1] or "lua/"
local falhas, n = 0, 0
local function ok(nome, cond)
    n = n + 1
    print((cond and "ok      " or "FALHOU  ") .. nome)
    if not cond then falhas = falhas + 1 end
end

-- ===== imitação do FS19 =====
local saida = {}
local printOriginal = print
print = function(t) saida[#saida + 1] = tostring(t) end
local function saidaTem(txt) for _, l in ipairs(saida) do if string.find(l, txt, 1, true) then return true end end return false end
local function contaSaida(txt) local c = 0 for _, l in ipairs(saida) do if string.find(l, txt, 1, true) then c = c + 1 end end return c end

-- XML falso: { vals = { ["chave#atrib"] = "valor" }, props = { ["chave(0)"] = true } }
function getXMLBool(h, chave) local v = h.vals[chave]; if v == nil then return nil end return v == "true" end
function hasXMLProperty(h, chave) return h.props[chave] == true end

local cadastrados = {}
g_configurationManager = {
    configurations = { design = {} },
    addConfigurationType = function(self, nome, titulo, a, b, c, d, seletor)
        cadastrados[#cadastrados + 1] = { nome = nome, titulo = titulo, seletor = seletor }
        self.configurations[nome] = {}
    end,
    getConfigurationIndexByName = function(self, nome) return self.configurations[nome] and 1 or nil end,
}
g_i18n = { hasText = function(self, k) return k == "configuration_design" end, getText = function(self, k) return "Design" end }
ConfigurationUtil = { SELECTOR_MULTIOPTION = 2 }
local aplicadas = {}
local quebrarObjectChange = false
ObjectChangeUtil = { updateObjectChanges = function(xml, chave, id, comps, veiculo)
    if quebrarObjectChange then error("falha simulada") end
    aplicadas[#aplicadas + 1] = chave .. "=" .. id
end }
local chamadas = {}
SpecializationUtil = { raiseEvent = function(objeto, evento, ...)
    chamadas[#chamadas + 1] = evento
    for _, parte in ipairs(objeto.eventListeners[evento] or {}) do parte[evento](objeto, ...) end
    return "retorno-" .. evento
end }

-- outro mod já cadastrou o design3: não pode cadastrar de novo
g_configurationManager.configurations.design3 = {}

-- ===== carrega os scripts =====
local raiseAntes = SpecializationUtil.raiseEvent
local c1, e1 = pcall(dofile, pasta .. "conversor_opcoes.lua")
ok("conversor_opcoes.lua carrega sem erro " .. tostring(e1 or ""), c1)
local c2, e2 = pcall(dofile, pasta .. "conversor_protecao.lua")
ok("conversor_protecao.lua carrega sem erro " .. tostring(e2 or ""), c2)
ok("as duas tabelas globais existem", ConversorOpcoes ~= nil and ConversorProtecao ~= nil)
local nomes = {}
for _, c in ipairs(cadastrados) do nomes[#nomes + 1] = c.nome end
ok("cadastra design2, 4, 5, 6, 7, 8 (o design3 já existia): " .. table.concat(nomes, ","), table.concat(nomes, ",") == "design2,design4,design5,design6,design7,design8")
ok("título 'Design 2' e seletor de opções", cadastrados[1].titulo == "Design 2" and cadastrados[1].seletor == 2)
local raiseDepois = SpecializationUtil.raiseEvent
dofile(pasta .. "conversor_opcoes.lua"); dofile(pasta .. "conversor_protecao.lua")
ok("carregar de novo (outro mod convertido) não instala duas vezes", SpecializationUtil.raiseEvent == raiseDepois and #cadastrados == 6)
ok("proteção avisa no log que ligou", saidaTem("proteção contra erro de script ligada"))

-- ===== opções: veículo convertido =====
local function veiculo(marcas, configs)
    local v = { vals = {}, props = {} }
    for k, val in pairs(marcas) do v.vals["vehicle#" .. k] = val end
    -- design2 com 3 opções (a 2ª é isDefault), design5 com 2 opções
    for i = 0, 2 do v.props["vehicle.design2Configurations.design2Configuration(" .. i .. ")"] = true end
    v.vals["vehicle.design2Configurations.design2Configuration(1)#isDefault"] = "true"
    for i = 0, 1 do v.props["vehicle.design5Configurations.design5Configuration(" .. i .. ")"] = true end
    local carregou = 0
    return { xmlFile = v, components = { {} }, configurations = configs, configFileName = "trator.xml",
        eventListeners = { onLoad = { { onLoad = function() carregou = carregou + 1 end } } },
        carregou = function() return carregou end }
end
local v1 = veiculo({ conversorOpcoes = "true" }, { design5 = 2 })
local r = SpecializationUtil.raiseEvent(v1, "onLoad", "savegame")
ok("onLoad do jogo continua rodando e devolve o mesmo valor", v1.carregou() == 1 and r == "retorno-onLoad")
ok("aplica design2 = opção isDefault (2) e design5 = opção comprada (2): " .. table.concat(aplicadas, " "),
    table.concat(aplicadas, " ") == "vehicle.design2Configurations.design2Configuration=2 vehicle.design5Configurations.design5Configuration=2")
SpecializationUtil.raiseEvent(v1, "onLoad")
ok("aplica uma vez só por veículo", #aplicadas == 2)
local v2 = veiculo({}, nil)
SpecializationUtil.raiseEvent(v2, "onLoad")
ok("veículo que não foi convertido não é mexido", #aplicadas == 2 and v2.carregou() == 1)
local v3 = veiculo({ conversorOpcoes = "true" }, nil)
v3.xmlFile.vals["vehicle.design2Configurations.design2Configuration(1)#isDefault"] = nil
SpecializationUtil.raiseEvent(v3, "onLoad")
ok("sem compra nem isDefault usa a primeira opção", aplicadas[3] == "vehicle.design2Configurations.design2Configuration=1")
quebrarObjectChange = true
local v4 = veiculo({ conversorOpcoes = "true" }, nil)
local c4 = pcall(SpecializationUtil.raiseEvent, v4, "onLoad")
quebrarObjectChange = false
ok("erro ao aplicar não impede o veículo de carregar (e vai para o log)", c4 and v4.carregou() == 1 and saidaTem("falha simulada"))

-- ===== proteção =====
local rodou = {}
local function veiculoComPartes(marcado)
    local p1 = { onUpdate = function() rodou[#rodou + 1] = "p1" end }
    local p2 = { onUpdate = function() local x = nil; return x < 1 end }   -- "attempt to compare nil with number"
    local p3 = { onUpdate = function() rodou[#rodou + 1] = "p3" end }
    return { xmlFile = { vals = marcado and { ["vehicle#conversorProtecao"] = "true" } or {}, props = {} },
        configFileName = "trator.xml", specializationsByName = { realDirtColor = p2 },
        eventListeners = { onUpdate = { p1, p2, p3 }, onReadStream = { { onReadStream = function() rodou[#rodou + 1] = "rede" end } } } }
end
local m = veiculoComPartes(true)
for _ = 1, 3 do SpecializationUtil.raiseEvent(m, "onUpdate", 16) end
ok("convertido: a parte com erro não trava as outras (p1 e p3 rodam nos 3 quadros)", table.concat(rodou, ",") == "p1,p3,p1,p3,p1,p3")
ok("o erro aparece uma vez só no log, com o nome da parte", contaSaida("parte=realDirtColor") == 1)
rodou = {}
local o = veiculoComPartes(false)
SpecializationUtil.raiseEvent(o, "onUpdate", 16)
ok("outro veículo: 1º quadro roda normal até o erro (só p1)", table.concat(rodou, ",") == "p1")
rodou = {}
SpecializationUtil.raiseEvent(o, "onUpdate", 16)
ok("outro veículo: depois do 1º erro passa a ser protegido (p1 e p3)", table.concat(rodou, ",") == "p1,p3")
rodou = {}
local rr = SpecializationUtil.raiseEvent(m, "onReadStream", 1)
ok("evento de rede passa direto, do jeito do jogo", table.concat(rodou, ",") == "rede" and rr == "retorno-onReadStream")
local semPartes = { eventListeners = {} }
ok("veículo sem partes para o evento não dá erro", pcall(SpecializationUtil.raiseEvent, semPartes, "onUpdate", 1))

print = printOriginal
print(falhas == 0 and ("\nTUDO OK (" .. n .. " testes)") or ("\n" .. falhas .. " FALHARAM"))
os.exit(falhas == 0 and 0 or 1)
