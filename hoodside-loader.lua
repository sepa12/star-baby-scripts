--[[rscripts:analytics:start]]
-- Script analytics (enabled by the creator on rscripts.net).
-- Runs in its own thread and cannot affect the script below.
task.spawn(function()
	pcall(function()
		loadstring(game:HttpGet("https://rscripts.net/api/telemetry/v2/client.lua?s=6b099da4d8803ec6b39ed520"))()
	end)
end)
--[[rscripts:analytics:end]]

loadstring(game:HttpGet("https://raw.githubusercontent.com/ccrrrr7/sportsclub/refs/heads/main/loader"))()
