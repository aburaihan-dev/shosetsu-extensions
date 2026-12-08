-- {"id":730421,"ver":"1.0.1","libVer":"1.0.0","author":"aburaihan-dev"}

local baseURL = "https://dragonsheaven.com"

local function shrinkURL(url)
	return (url:gsub("^https?://dragonsheaven%.com", ""))
end

local function expandURL(url)
	return baseURL .. url
end

local function text(v)
	return v:text()
end

local function novelCards(url)
	local doc = GETDocument(url)
	return map(doc:select("#catalog-results a[href^=/novel/]"), function(a)
		local img = a:selectFirst("img")
		return Novel {
			title = a:selectFirst("h3"):text(),
			link = a:attr("href"),
			imageURL = img and expandURL(img:attr("src")) or ""
		}
	end)
end

local function addChapters(chapters, doc, novelURL)
	local rows = doc:select("a[href^=" .. novelURL .. "/]:has(time[datetime])")
	for i = 0, rows:size() - 1 do
		local a = rows:get(i)
		chapters[#chapters + 1] = NovelChapter {
			order = #chapters + 1,
			title = a:child(0):text() .. ". " .. a:child(1):child(0):text(),
			link = a:attr("href"),
			release = a:selectFirst("time[datetime]"):attr("datetime"):sub(1, 10)
		}
	end
end

local function parseNovel(novelURL, loadChapters)
	-- The description and tags are only rendered on the overview tab.
	local doc = GETDocument(expandURL(novelURL) .. "?tab=overview")
	local title = doc:selectFirst("h1"):text()
	local cover = doc:selectFirst("h1"):parent():selectFirst("img")
	local author = doc:selectFirst("h1 + p")

	local info = NovelInfo {
		title = title,
		imageURL = cover and expandURL(cover:attr("src")) or "",
		description = table.concat(map(doc:select("h3:containsOwn(Description) + div p"), text), "\n\n"),
		authors = author and { author:text() } or {},
		genres = map(doc:selectFirst("h1 ~ div:has(a[href^=/genre/])"):select("a[href^=/genre/]"), text),
		tags = map(doc:select("a[href^=/catalog?tag=]"), text)
	}

	if loadChapters then
		local chapters = {}
		local page = 1
		local list = GETDocument(expandURL(novelURL))
		addChapters(chapters, list, novelURL)
		-- 100 chapters per page: follow links to the next page until there is none.
		-- Page 1 has no pager element, so match the link anywhere on the page.
		while list:selectFirst("a[href=" .. novelURL .. "/chapters/" .. (page + 1) .. "]") do
			page = page + 1
			list = GETDocument(expandURL(novelURL .. "/chapters/" .. page))
			addChapters(chapters, list, novelURL)
		end
		info:setChapters(AsList(chapters))
	end

	return info
end

local function getPassage(chapterURL)
	local doc = GETDocument(expandURL(chapterURL))
	local body = doc:selectFirst("#reader-body")
	if body == nil or body:selectFirst("p") == nil then
		error("No chapter text. It may be an early-access (coin) chapter, or the site changed.")
	end
	local title = doc:selectFirst("h1")
	if title then
		body:child(0):before("<h1>" .. title:text() .. "</h1>")
	end
	return pageOfElem(body, true)
end

local function search(data)
	-- Results are a single page. The app may still ask for page 2, 3, ...
	-- and would append the same novels again.
	if (data[PAGE] or 1) > 1 then
		return {}
	end
	local query = data[QUERY]:gsub("[^%w]", function(c)
		return string.format("%%%02X", string.byte(c))
	end)
	return novelCards(expandURL("/catalog?q=" .. query))
end

return {
	id = 730421,
	name = "Dragons Heaven",
	baseURL = baseURL,
	imageURL = baseURL .. "/images/icon-512.png",
	chapterType = ChapterType.HTML,

	listings = {
		Listing("Catalog", true, function(data)
			local page = data[PAGE]
			return novelCards(expandURL(page > 1 and "/catalog/page/" .. page or "/catalog"))
		end)
	},
	parseNovel = parseNovel,
	getPassage = getPassage,

	hasSearch = true,
	isSearchIncrementing = false,
	search = search,

	shrinkURL = shrinkURL,
	expandURL = expandURL
}
