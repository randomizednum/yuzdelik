local yuzdelik = require("yuzdelik")

local by_score = arg[1] == "score"
assert(by_score or arg[1] == "percent")

while true do
	local line = io.read("*L")
	if not line then return end

	local name = yuzdelik.tr_upper(line):match("[^%d%s][^%d]*")

	if name and name:match("LİSE") and not name:match("ÖZEL") then
		local success, t = pcall(yuzdelik.get, name)
		if not success then
			io.stderr:write("failed for school ", name, ": ", t, "\n")
		elseif by_score then
			io.write(t.score, "\t", name, "\n")
		else
			io.write(t.percentile, "\t", name, "\n")
		end
	end
	io.flush()
end

