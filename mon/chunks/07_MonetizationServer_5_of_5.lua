--!strict
local parent = game:GetService("ServerScriptService")
local target = parent:FindFirstChild("MonetizationServer")
assert(target and target:IsA("ModuleScript"), "Run the first MonetizationServer chunk")
assert(target:GetAttribute("GridironMonetizationChunk") == 4, "Run MonetizationServer chunks in order")
local source = [===[			policy = game:GetService("PolicyService"), log = warn, wait = task.wait, spawn = task.spawn,
			clock = os.clock, newToken = function() return http:GenerateGUID(false) end,
			granted = Enum.ProductPurchaseDecision.PurchaseGranted,
			pending = Enum.ProductPurchaseDecision.NotProcessedYet,
		})
		folder.Parent = replicated
		return runtime
	end,
})
]===]
target.Source = target.Source .. source
target:SetAttribute("GridironMonetizationChunk", 5)
