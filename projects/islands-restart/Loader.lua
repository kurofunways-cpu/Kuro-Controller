-- Islands Restart | carregador automático independente
-- Loader R2: consulta sem cache; não interrompe operações em andamento.
local Http=game:GetService("HttpService")
local root="https://raw.githubusercontent.com/kurofunways-cpu/Kuro-Controller/"
local dir="/projects/islands-restart/"
local function freshGet(url)
 local fresh=url.."?nocache="..Http:GenerateGUID(false)
 local ok,result=pcall(function() return game:HttpGet(fresh,true) end)
 if ok and type(result)=="string" and #result>0 then return result end
 return game:HttpGet(fresh)
end
local function run()
 local raw=freshGet(root.."main"..dir.."release.json")
 local release=Http:JSONDecode(raw)
 assert(type(release)=="table" and release.schema==1,"Manifesto inválido")
 local version=release.version
 assert(type(version)=="number" and version>=10 and version<=100000 and version%1==0,"Manifesto antigo ou inválido: "..tostring(version))
 assert(type(release.commit)=="string" and #release.commit==40 and release.commit:match("^[0-9a-f]+$"),"Commit inválido")
 assert(release.file=="V"..tostring(version)..".lua","Arquivo inválido")
 local source=freshGet(root..release.commit..dir..release.file)
 assert(type(source)=="string" and #source>100 and #source<2000000,"Código vazio ou inválido")
 assert(source:find("-- Islands Recomeço | V"..tostring(version).." |",1,true)==1,"Cabeçalho incompatível")
 local fn,err=loadstring(source,"Islands V"..tostring(version))
 assert(fn,err or "Não foi possível compilar")
 print("[Islands] Loader R2: carregando V"..tostring(version).." | "..release.commit)
 fn()
 print("[Islands] V"..tostring(version).." carregada.")
end
local ok,err=pcall(run)
if not ok then warn("[Islands] Falha ao buscar/executar atualização: "..tostring(err)) end
