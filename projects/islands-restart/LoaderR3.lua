-- Islands Restart | Loader R3
-- Busca manifesto em duas fontes, rejeita versões anteriores à V12.
-- Não executa uma versão inferior à última carregada nesta sessão.
local Http=game:GetService("HttpService")
local Players=game:GetService("Players")
local env=type(getgenv)=="function" and getgenv() or _G
local root="https://raw.githubusercontent.com/kurofunways-cpu/Kuro-Controller/"
local dir="/projects/islands-restart/"
local api="https://api.github.com/repos/kurofunways-cpu/Kuro-Controller/contents/projects/islands-restart/release.json?ref=main"
local MIN=12
local function freshGet(url)
 local sep=url:find("?",1,true) and "&" or "?"
 local fresh=url..sep.."nocache="..Http:GenerateGUID(false)
 local ok,result=pcall(function() return game:HttpGet(fresh,true) end)
 if ok and type(result)=="string" and #result>0 then return result end
 return game:HttpGet(fresh)
end
local function notify(message)
 warn("[Islands Loader R3] "..message)
 pcall(function()
  local pg=Players.LocalPlayer:WaitForChild("PlayerGui",5)
  if not pg then return end
  local previous=pg:FindFirstChild("IslandsLoaderNotice")
  if previous then previous:Destroy() end
  local gui=Instance.new("ScreenGui")
  gui.Name="IslandsLoaderNotice";gui.ResetOnSpawn=false;gui.DisplayOrder=100
  local label=Instance.new("TextLabel",gui)
  label.AnchorPoint=Vector2.new(0.5,0);label.Position=UDim2.new(0.5,0,0,12)
  label.Size=UDim2.new(0.85,0,0,54);label.BackgroundColor3=Color3.fromRGB(25,25,25)
  label.TextColor3=Color3.fromRGB(235,235,235);label.TextSize=13;label.Font=Enum.Font.Gotham
  label.TextWrapped=true;label.Text=message
  Instance.new("UICorner",label).CornerRadius=UDim.new(0,8)
  gui.Parent=pg
  task.delay(12,function() if gui.Parent then gui:Destroy() end end)
 end)
end
local function decode64(s)
 local chars="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
 local map={}
 for i=1,#chars do map[chars:sub(i,i)]=i-1 end
 local out,acc,bits={},0,0
 for i=1,#s do
  local ch=s:sub(i,i)
  if ch=="=" then break end
  local n=map[ch]
  if n then
   acc=acc*64+n;bits+=6
   if bits>=8 then
    bits-=8
    local power=2^bits
    out[#out+1]=string.char(math.floor(acc/power))
    acc=acc%power
   end
  elseif not ch:match("%s") then error("Base64 inválido") end
 end
 return table.concat(out)
end
local function validate(data)
 local m=Http:JSONDecode(data)
 assert(type(m)=="table" and m.schema==1,"Manifesto inválido")
 local v=m.version
 assert(type(v)=="number" and v>=MIN and v<=100000 and v%1==0,"Versão antiga ou inválida: "..tostring(v))
 assert(type(m.commit)=="string" and #m.commit==40 and m.commit:match("^[0-9a-f]+$"),"Commit inválido")
 assert(m.file=="V"..tostring(v)..".lua","Arquivo inválido")
 return m
end
local function run()
 local results,errors={},{}
 local sources={
  {"RAW",function() return validate(freshGet(root.."main"..dir.."release.json")) end},
  {"API",function()
   local data=Http:JSONDecode(freshGet(api))
   assert(data.encoding=="base64" and type(data.content)=="string","API sem manifesto")
   return validate(decode64(data.content))
  end}
 }
 for _,source in ipairs(sources) do
  local ok,m=pcall(source[2])
  if ok then results[#results+1]={manifest=m,source=source[1]}
  else errors[#errors+1]=source[1]..": "..tostring(m) end
 end
 assert(#results>0,"Nenhum manifesto atualizado: "..table.concat(errors," | "))
 table.sort(results,function(a,b) return a.manifest.version>b.manifest.version end)
 local chosen=results[1]
 local m=chosen.manifest
 if results[2] and results[2].manifest.version==m.version then
  assert(results[2].manifest.commit==m.commit,"Fontes discordam sobre o commit da mesma versão")
 end
 local last=tonumber(env.IslandsRestartLastVersion) or MIN
 assert(m.version>=last,"Versão antiga recebida: V"..m.version.."; última V"..last)
 local code=freshGet(root..m.commit..dir..m.file)
 assert(type(code)=="string" and #code>100 and #code<2000000,"Código vazio ou inválido")
 assert(code:find("-- Islands Recomeço | V"..tostring(m.version).." |",1,true)==1,"Cabeçalho incompatível")
 local fn,err=loadstring(code,"Islands V"..m.version)
 assert(fn,err or "Falha ao compilar")
 print("[Islands Loader R3] V"..m.version.." | "..chosen.source.." | "..m.commit)
 fn()
 local pg=Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
 assert(pg and pg:FindFirstChild("IslandsRestartV"..m.version),"HUD da versão esperada não encontrado")
 env.IslandsRestartLastVersion=m.version
 notify("Loader R3 | V"..m.version.." carregada ("..chosen.source..")")
end
local ok,err=pcall(run)
if not ok then notify("Falha de atualização: "..tostring(err)) end
