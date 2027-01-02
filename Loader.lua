local StarterGui = game:GetService("StarterGui")

local BASE = "https://raw.githubusercontent.com/nanesk369-design/Nanesk-Library/main/games/"

local SupportedGames = {
	[14451515684] = "petapeta.lua",               -- PETAPETA
	[110280222997707] = "petapeta_nightmare.lua", -- PETAPETA: School of Nightmares
	[6243699076] = "the_mimic.lua",               -- The Mimic
	[9872472334] = "evade.lua",                   -- Evade
	[4520749081] = "king_legacy.lua",             -- King Legacy
	-- [0] = "underboards.lua",
	-- [0] = "threshold.lua",
}

local function notify(title, text, duration)
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = title,
			Text = text,
			Duration = duration or 4,
		})
	end)
end

local fileName = SupportedGames[game.PlaceId]

if not fileName then
	notify("Nanesk Hub", "Game nay chua duoc support! Tu dong tat.", 4)
	return
end

local ok, err = pcall(function()
	local url = BASE .. fileName .. "?t=" .. tostring(os.clock())
	local src = game:HttpGet(url)
	local fn, compileErr = loadstring(src)
	assert(fn, compileErr)
	fn()
end)

if not ok then
	notify("Nanesk Hub - Loi", tostring(err):sub(1, 90), 5)
	return
end

