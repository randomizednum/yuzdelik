local provinces = {
	"Adana",
	"Adıyaman",
	"Afyonkarahisar",
	"Ağrı",
	"Aksaray",
	"Amasya",
	"Ankara",
	"Antalya",
	"Ardahan",
	"Artvin",
	"Aydın",
	"Balıkesir",
	"Bartın",
	"Batman",
	"Bayburt",
	"Bilecik",
	"Bingöl",
	"Bitlis",
	"Bolu",
	"Burdur",
	"Bursa",
	"Çanakkale",
	"Çankırı",
	"Çorum",
	"Denizli",
	"Diyarbakır",
	"Düzce",
	"Edirne",
	"Elazığ",
	"Erzincan",
	"Erzurum",
	"Eskişehir",
	"Gaziantep",
	"Giresun",
	"Gümüşhane",
	"Hakkâri",
	"Hatay",
	"Iğdır",
	"Isparta",
	"İstanbul",
	"İzmir",
	"Kahramanmaraş",
	"Karabük",
	"Karaman",
	"Kars",
	"Kastamonu",
	"Kayseri",
	"Kilis",
	"Kırıkkale",
	"Kırklareli",
	"Kırşehir",
	"Kocaeli",
	"Konya",
	"Kütahya",
	"Malatya",
	"Manisa",
	"Mardin",
	"Mersin",
	"Muğla",
	"Muş",
	"Nevşehir",
	"Niğde",
	"Ordu",
	"Osmaniye",
	"Rize",
	"Sakarya",
	"Samsun",
	"Şanlıurfa",
	"Siirt",
	"Sinop",
	"Sivas",
	"Şırnak",
	"Tekirdağ",
	"Tokat",
	"Trabzon",
	"Tunceli",
	"Uşak",
	"Van",
	"Yalova",
	"Yozgat",
	"Zonguldak",
}

local req = require("http.request")
local yuzdelik = {}

function yuzdelik.tr_upper(s)
	return s:gsub("i", "İ")
		:gsub("ı", "I")
		:gsub("ü", "Ü")
		:gsub("ö", "Ö")
		:gsub("ç", "Ç")
		:gsub("ğ", "Ğ")
		:gsub("ş", "Ş")
		:upper()
end

local function percent(s)
	local new_s = ""
	for i = 1, #s do
		local char = s:sub(i, i)
		if char == " " then
			new_s = new_s .. "+"
		elseif not char:match("^%w$") then
			new_s = new_s .. "%" .. string.format("%.2X", string.byte(char))
		else
			new_s = new_s .. char
		end
	end
	return new_s
end

local function raw_search(name, city)
	local pat = "https://liseler.com.tr/liseler.php?q=%s&il=%s&dil=&alan=&ogretim_suresi=&pansiyon=&min_puan=&max_puan=&min_yuzdelik=&max_yuzdelik=&siralama=puan_desc"
	local url = pat:format(percent(name), percent(city))

	local headers, stream = assert(req.new_from_uri(url):go())
	local body = assert(stream:get_body_as_string())
	if headers:get(":status") ~= "200" then error(body) end

	return body
end

local function raw_get(name, city)
	local body = raw_search(name, city)
	local score_s = body:match('<div class="school%-card%-metric%-value">(%d+)</div>')
	local percentile_s = body:match('<div class="school%-card%-metric%-value">([%d%.]+)%%</div>')

	return {
		score = assert(tonumber(score_s)),
		percentile = assert(tonumber(percentile_s))
	}
end

function yuzdelik.get(name)
	name = yuzdelik.tr_upper(name)
	local of_city
	for _, city in ipairs(provinces) do
		local c_up = yuzdelik.tr_upper(city)
		if name:match(c_up) then
			of_city = city
			name = name:gsub(c_up, ""):gsub("^ ", ""):gsub("  ", " ")
			break
		end
	end

	return raw_get(name, of_city)
end

return yuzdelik
