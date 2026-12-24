--!strict
-- Tells one player why the server refused what they asked: Player attributes Refusal (a short code) and RefusalAt (server
-- time, so the same reason twice shows twice). The client's ChapterController turns the code into a line.
return function(player: Player, reason: string)
	player:SetAttribute("Refusal", reason)
	player:SetAttribute("RefusalAt", workspace:GetServerTimeNow())
end
