--!strict
local replicated = game:GetService("ReplicatedStorage")
local serverScripts = game:GetService("ServerScriptService")
local config = replicated:FindFirstChild("MonetizationConfig")
local server = serverScripts:FindFirstChild("MonetizationServer")
assert(config and config:IsA("ModuleScript") and config:GetAttribute("GridironMonetizationChunk") == 2, "Install all MonetizationConfig chunks")
assert(server and server:IsA("ModuleScript") and server:GetAttribute("GridironMonetizationChunk") == 5, "Install all MonetizationServer chunks")
local bootstrap = serverScripts:FindFirstChild("MonetizationBootstrap")
if not bootstrap then
	bootstrap = Instance.new("Script")
	bootstrap.Name = "MonetizationBootstrap"
	bootstrap.Parent = serverScripts
end
assert(bootstrap:IsA("Script"), "Conflicting MonetizationBootstrap instance")
bootstrap.Source = [==[local server = require(script.Parent:WaitForChild("MonetizationServer"))
server.Start()
]==]
