--
-- Parkour v2
-- MIT License

-- Copyright (c) 2020 Iván Gabriel (Tocutoeltuco)

-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:

-- The above copyright notice and this permission notice shall be included in all
-- copies or substantial portions of the Software.

-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
-- SOFTWARE.
--


math.randomseed(os.time())
local data_version = 14
local room = tfm.get.room
local links = {
	-- keys here become commands (e.g. !donate)
	-- and textarea callbacks (check chat-ui.lua)
	donate = "https://a801-luadev.github.io/?redirect=parkour",
	github = "https://github.com/a801-luadev/parkour",
	discord = "https://discord.gg/eMmFyptwbs",
	map_submission = "https://atelier801.com/topic?f=6&t=898915",
	records = "https://tfmrecords.com/",
	forum = "https://atelier801.com/topic?f=6&t=892086",
	mod_apps = "https://tinyurl.com/pkmodapps",
	mapper_apps = "https://discord.gg/eMmFyptwbs",
	mapper_event = "https://atelier801.com/topic?f=6&t=898915&p=1#m2",
}
local app_times = {
	mapper_apps = 1756267200000,
	mod_apps = 1784764800000,
}

local starting = string.sub(room.name, 1, 2)

local is_tribe = starting == "*\003"
local tribe, module_name, submode, tfm_mode

room.starting = starting
room.lowerName = string.lower(room.name)
room.shortName = string.gsub(room.name, "%-?#parkour", "", 1)

if is_tribe then
	tribe = string.sub(room.name, 3)
else
	local modes = {"bootcamp", "survivor", "vanilla", "racing", "defilante", "village"}
	for i=1, #modes do
		if room.lowerName:find(modes[i], 1, true) then
			tfm_mode = modes[i]
			break
		end
	end
end

local function enlargeName(name)
	if string.sub(name, 1, 1) == "*" then
		return "*#parkour" .. string.sub(name, 2)
	else
		return string.sub(name, 1, 2) .. "-#parkour" .. string.sub(name, 3)
	end
end

local function generateRandomString(length)
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local randomString = ""
    
    for i = 1, length do
        local randomIndex = math.random(1, #chars)
        randomString = randomString .. string.sub(chars, randomIndex, randomIndex)
    end
    
    return randomString
end

local function table_find(tbl, value)
	for index=1, #tbl do
		if tbl[index] == value then
			return index
		end
	end
end

local function printList(list, col, len, player)
	for i=1, len, col do
		tfm.exec.chatMessage(table.concat(list, ' ', i, math.min(i+col-1, len)), player)
	end
end

local function sendChatFmt(msg, player, a, ...)
	local message
	if a == nil then
		message = "<v>[#] <bl>" .. msg
	else
		message = string.format("<v>[#] <bl>" .. msg, a, ...)
	end

	if #message > 1000 then
		-- Potential bug: this ignores empty lines
		for line in message:gmatch("([^\n]+)") do
			tfm.exec.chatMessage(line:sub(1, 1000):gsub('<[^>]+$', ''), player)
		end
	else
		tfm.exec.chatMessage(message:gsub('<[^>]+$', ''), player)
	end
end

local function capitalize(str)
	local first = string.sub(str, 1, 1)
	if first == "+" then
		return "+" .. string.upper(string.sub(str, 2, 2)) .. string.lower(string.sub(str, 3))
	else
		return string.upper(first) .. string.lower(string.sub(str, 2))
	end
end

local function migrateSubmode(onEvent, new_module, new_submode)
	if not module_name then return end

	local prefix = starting

	if prefix ~= "*#" and prefix ~= "@#" then
		prefix = room.name:sub(1, 3)
	end

	local pos = 1 + #prefix + #module_name
	local before = string.match(room.name, "^([^a-zA-Z]-)[a-z_]+", pos)
	local after = string.sub(room.name, pos + #before + #submode)
	local new_room

	if new_submode then
		new_room = "<rose>/room " .. prefix .. new_module .. before .. new_submode .. after
	else
		new_room = "<rose>/room " .. prefix .. new_module .. after
	end

	onEvent("NewPlayer", function(player)
		tfm.exec.chatMessage(new_room, player)
	end)

	onEvent("PlayerDataParsed", function(player)
		tfm.exec.chatMessage(new_room, player)
	end)
end

do
	local savePlayerData = system.savePlayerData
	system.savePlayerData = function(playerName, ...)
		if not playerName then return end
		if tostring(playerName):sub(1, 1) == '*' then return end
		return savePlayerData(playerName, ...)
	end
end

do
	room.moduleMaxPlayers = 50
	local setRoomMaxPlayers = tfm.exec.setRoomMaxPlayers
	function tfm.exec.setRoomMaxPlayers(maxPlayers)
		local ret = setRoomMaxPlayers(maxPlayers)
		room.moduleMaxPlayers = room.maxPlayers
		return ret
	end
end

--[[ Package translations ]]--
--[[ File translations/init.lua ]]--
local translations
translations = setmetatable({}, {
	__index = function()
		return translations.en
	end
})
translations.en = {}
--[[ End of file translations/init.lua ]]--
--[[ End of package translations ]]--
--[[ Package global ]]--
--[[ Package tech/json ]]--
--[[ File tech/json/init.lua ]]--
--
-- json.lua
--
-- Copyright (c) 2019 rxi
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy of
-- this software and associated documentation files (the "Software"), to deal in
-- the Software without restriction, including without limitation the rights to
-- use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies
-- of the Software, and to permit persons to whom the Software is furnished to do
-- so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in all
-- copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
-- SOFTWARE.
--

local json = { _version = "0.1.2" }

-- NOTE: This is a slightly modified version of the script you will find here:
-- https://github.com/rxi/json.lua
-- It has been modified so it uses less runtime, by making the next functions
-- accessible via a single variable and by disabling some encoding/decoding
-- checks. It is not recommended to use this version if you're not 100% sure your
-- data is totally valid.

local string_format = string.format
local string_byte = string.byte
local table_concat = table.concat
local string_gsub = string.gsub
local string_sub = string.sub
local string_find = string.find
local string_char = string.char
local string_match = string.match
local string_gmatch = string.gmatch
local math_floor = math.floor

-------------------------------------------------------------------------------
-- Encode
-------------------------------------------------------------------------------


local encode

local escape_char_map = {
  [ "\\" ] = "\\\\",
  [ "\"" ] = "\\\"",
  [ "\b" ] = "\\b",
  [ "\f" ] = "\\f",
  [ "\n" ] = "\\n",
  [ "\r" ] = "\\r",
  [ "\t" ] = "\\t",
}

local escape_char_map_inv = { [ "\\/" ] = "/" }
for k, v in next, escape_char_map do
  escape_char_map_inv[v] = k
end


local function escape_char(c)
  return escape_char_map[c] or string_format("\\u%04x", string_byte(c))
end


local function encode_nil(val)
  return "null"
end


local function encode_table(val)--, stack)
  local res = {}
  -- stack = stack or {}

  -- Circular reference?
  -- if stack[val] then error("circular reference") end

  -- stack[val] = true

  if rawget(val, 1) ~= nil then-- or next(val) == nil then
    -- Treat as array -- check keys are valid and it is not sparse
    -- local n = 0
    -- for k in next, val do
    --   if type(k) ~= "number" then
    --     error("invalid table: mixed or invalid key types")
    --   end
    --   n = n + 1
    -- end
    -- if n ~= #val then
    --   error("invalid table: sparse array")
    -- end
    -- Encode
    local len = val.__len or #val
    for i = 1, len do
      res[i] = encode(val[i])--, stack)
    end
    --stack[val] = nil
    return "[" .. table_concat(res, ",") .. "]"

  else
    -- Treat as an object
    local n = 0
    for k, v in next, val do
      -- if type(k) ~= "string" then
      --   error("invalid table: mixed or invalid key types")
      -- end
      n = n + 1
      res[n] = encode(k) .. ":" .. encode(v)--, stack) .. ":" .. encode(v, stack)
    end
    --stack[val] = nil
    return "{" .. table_concat(res, ",") .. "}"
  end
end


local function encode_string(val)
  return '"' .. string_gsub(val, '[%z\1-\31\\"]', escape_char) .. '"'
end


local function encode_number(val)
  -- Check for NaN, -inf and inf
  -- if val ~= val or val <= -math.huge or val >= math.huge then
  --   error("unexpected number value '" .. tostring(val) .. "'")
  -- end
  if val % 1 == 0 then
    return tostring(val)
  else
    return string_format("%.14g", val)
  end
end


local type_func_map = {
  [ "nil"     ] = encode_nil,
  [ "table"   ] = encode_table,
  [ "string"  ] = encode_string,
  [ "number"  ] = encode_number,
  [ "boolean" ] = tostring,
}


encode = function(val)--, stack)
  return type_func_map[type(val)](val)--, stack)
end


json.encode = encode


-------------------------------------------------------------------------------
-- Decode
-------------------------------------------------------------------------------

local parse

local function create_set(...)
  local res = {}
  for i = 1, select("#", ...) do
    res[ select(i, ...) ] = true
  end
  return res
end

local space_chars   = create_set(" ", "\t", "\r", "\n")
local delim_chars   = create_set(" ", "\t", "\r", "\n", "]", "}", ",")
local escape_chars  = create_set("\\", "/", '"', "b", "f", "n", "r", "t", "u")
local literals      = create_set("true", "false", "null")

local literal_map = {
  [ "true"  ] = true,
  [ "false" ] = false,
  [ "null"  ] = nil,
}


local function next_char(str, idx, set, negate)
  for i = idx, #str do
    if set[string_sub(str, i, i)] ~= negate then
      return i
    end
  end
  return #str + 1
end


local function decode_error(str, idx, msg)
  local line_count = 1
  local col_count = 1
  for i = 1, idx - 1 do
    col_count = col_count + 1
    if string_sub(str, i, i) == "\n" then
      line_count = line_count + 1
      col_count = 1
    end
  end
  error( string_format("%s at line %d col %d", msg, line_count, col_count) )
end


local function codepoint_to_utf8(n)
  -- http://scripts.sil.org/cms/scripts/page.php?site_id=nrsi&id=iws-appendixa
  if n <= 0x7f then
    return string_char(n)
  elseif n <= 0x7ff then
    return string_char(math_floor(n / 64) + 192, n % 64 + 128)
  elseif n <= 0xffff then
    return string_char(math_floor(n / 4096) + 224, math_floor(n % 4096 / 64) + 128, n % 64 + 128)
  elseif n <= 0x10ffff then
    return string_char(math_floor(n / 262144) + 240, math_floor(n % 262144 / 4096) + 128,
                       math_floor(n % 4096 / 64) + 128, n % 64 + 128)
  end
  error( string_format("invalid unicode codepoint '%x'", n) )
end


local function parse_unicode_escape(s)
  local n1 = tonumber( string_sub(s, 3, 6),  16 )
  local n2 = tonumber( string_sub(s, 9, 12), 16 )
  -- Surrogate pair?
  if n2 then
    return codepoint_to_utf8((n1 - 0xd800) * 0x400 + (n2 - 0xdc00) + 0x10000)
  else
    return codepoint_to_utf8(n1)
  end
end


local function parse_string(str, i)
  -- fast path
  local end_pos = string_find(str, '"', i + 1, true)
  if end_pos then
    local s = string_sub(str, i + 1, end_pos - 1)
    local escape_pos = string_find(s, "\\", 1 + 1, true)
    if not escape_pos then
      return s, end_pos + 1
    end
  end

  -- slow path
  local has_unicode_escape = false
  local has_surrogate_escape = false
  local has_escape = false
  local last
  for j = i + 1, #str do
    local x = string_byte(str, j)

    if x < 32 then
      decode_error(str, j, "control character in string")
    end

    if last == 92 then -- "\\" (escape char)
      if x == 117 then -- "u" (unicode escape sequence)
        local hex = string_sub(str, j + 1, j + 5)
        if not string_find(hex, "%x%x%x%x") then
          decode_error(str, j, "invalid unicode escape in string")
        end
        if string_find(hex, "^[dD][89aAbB]") then
          has_surrogate_escape = true
        else
          has_unicode_escape = true
        end
      else
        local c = string_char(x)
        if not escape_chars[c] then
          decode_error(str, j, "invalid escape char '" .. c .. "' in string")
        end
        has_escape = true
      end
      last = nil

    elseif x == 34 then -- '"' (end of string)
      local s = string_sub(str, i + 1, j - 1)
      if has_surrogate_escape then
        s = string_gsub(s, "\\u[dD][89aAbB]..\\u....", parse_unicode_escape)
      end
      if has_unicode_escape then
        s = string_gsub(s, "\\u....", parse_unicode_escape)
      end
      if has_escape then
        s = string_gsub(s, "\\.", escape_char_map_inv)
      end
      return s, j + 1

    else
      last = x
    end
  end
  decode_error(str, i, "expected closing quote for string")
end


local function parse_number(str, i)
  local x = next_char(str, i, delim_chars)
  local s = string_sub(str, i, x - 1)
  local n = tonumber(s)
  if not n then
    decode_error(str, i, "invalid number '" .. s .. "'")
  end
  return n, x
end


local function parse_literal(str, i)
  local x = next_char(str, i, delim_chars)
  local word = string_sub(str, i, x - 1)
  if not literals[word] then
    decode_error(str, i, "invalid literal '" .. word .. "'")
  end
  return literal_map[word], x
end


local function parse_array(str, i)
  local res = {}
  local n = 1
  i = i + 1

  -- fast path
  local end_pos = string_find(str, "]", i, true)
  if end_pos then
    local s = string_sub(str, i, end_pos - 1)
    local nested = string_find(s, "[", 1, true)
    if not nested then
      -- array of numbers?
      local array_of_num = not string_find(s, "[^,%d%-?%.]")
      if array_of_num then
        for num in string_gmatch(s, "[^,]+") do
          res[n] = tonumber(num)
          n = n + 1
        end
        return res, end_pos + 1
      end
    end
  end

  while 1 do
    local x
    i = next_char(str, i, space_chars, true)
    -- Empty / end of array?
    if string_sub(str, i, i) == "]" then
      i = i + 1
      break
    end
    -- Read token
    x, i = parse(str, i)
    res[n] = x
    n = n + 1
    -- Next token
    i = next_char(str, i, space_chars, true)
    local chr = string_sub(str, i, i)
    i = i + 1
    if chr == "]" then break end
    if chr ~= "," then decode_error(str, i, "expected ']' or ','") end
  end
  return res, i
end


local function parse_object(str, i)
  local res = {}
  i = i + 1
  while 1 do
    local key, val
    i = next_char(str, i, space_chars, true)
    -- Empty / end of object?
    if string_sub(str, i, i) == "}" then
      i = i + 1
      break
    end
    -- Read key
    if string_sub(str, i, i) ~= '"' then
      decode_error(str, i, "expected string for key")
    end
    key, i = parse(str, i)
    -- Read ':' delimiter
    i = next_char(str, i, space_chars, true)
    if string_sub(str, i, i) ~= ":" then
      decode_error(str, i, "expected ':' after key")
    end
    i = next_char(str, i + 1, space_chars, true)
    -- Read value
    val, i = parse(str, i)
    -- Set
    res[key] = val
    -- Next token
    i = next_char(str, i, space_chars, true)
    local chr = string_sub(str, i, i)
    i = i + 1
    if chr == "}" then break end
    if chr ~= "," then decode_error(str, i, "expected '}' or ','") end
  end
  return res, i
end


local char_func_map = {
  [ '"' ] = parse_string,
  [ "0" ] = parse_number,
  [ "1" ] = parse_number,
  [ "2" ] = parse_number,
  [ "3" ] = parse_number,
  [ "4" ] = parse_number,
  [ "5" ] = parse_number,
  [ "6" ] = parse_number,
  [ "7" ] = parse_number,
  [ "8" ] = parse_number,
  [ "9" ] = parse_number,
  [ "-" ] = parse_number,
  [ "t" ] = parse_literal,
  [ "f" ] = parse_literal,
  [ "n" ] = parse_literal,
  [ "[" ] = parse_array,
  [ "{" ] = parse_object,
}


parse = function(str, idx)
  local chr = string_sub(str, idx, idx)
  local f = char_func_map[chr]
  if f then
    return f(str, idx)
  end
  decode_error(str, idx, "unexpected character '" .. chr .. "'")
end


function json.decode(str)
  if type(str) ~= "string" then
    error("expected argument of type string, got " .. type(str))
  end
  local res, idx = parse(str, next_char(str, 1, space_chars, true))
  idx = next_char(str, idx, space_chars, true)
  if idx <= #str then
    decode_error(str, idx, "trailing garbage")
  end
  return res
end
--[[ End of file tech/json/init.lua ]]--
--[[ End of package tech/json ]]--
--[[ Package tech/filemanager ]]--
--[[ File tech/filemanager/init.lua ]]--
local FileManager
do
	FileManager = {}
	FileManager.__index = FileManager

	local string_byte = string.byte
	local string_char = string.char
	local string_sub = string.sub

	local parsers
	parsers = {
		["dictionary"] = function(str, obj, idx)
			local result = {}
			if obj.length then -- premade dict!
				local child
				for i = 1, obj.length do
					child = obj.map[i]
					result[child.name], idx = parsers[child.type](str, child, idx)
				end
			else
				local length
				length, idx = parsers.number(str, nil, idx)

				local strparser = parsers.string
				local parser, child = parsers[obj.objects.type], obj.objects
				local name
				for i = 1, length do
					name, idx = strparser(str, nil, idx)
					result[name], idx = parser(str, child, idx)
				end
			end
			return result, idx
		end,

		["array"] = function(str, obj, idx)
			local result = {}
			if obj.length then -- premade map!
				local child
				for i = 1, obj.length do
					child = obj.map[i]
					result[i], idx = parsers[child.type](str, child, idx)
				end
			else
				local length
				length, idx = parsers.number(str, nil, idx)

				local parser, child = parsers[obj.objects.type], obj.objects
				for i = 1, length do
					result[i], idx = parser(str, child, idx)
				end
			end
			return result, idx
		end,

		["boolean"] = function(str, obj, idx)
			return string_sub(str, idx, idx) == "1", idx + 1
		end,

		["string"] = function(str, obj, idx)
			local length = obj and obj.length
			if not length then
				length, idx = parsers.number(str, nil, idx)
			end

			return string_sub(str, idx, idx - 1 + length), idx + length
		end,

		["number"] = function(str, obj, idx)
			local length = string_byte(str, idx)
			return tonumber(string_sub(str, idx + 1, idx + length)), idx + 1 + length
		end
	}

	local writers
	writers = {
		["dictionary"] = function(data, obj, str)
			if obj.length then -- premade map
				local child
				for i = 1, obj.length do
					child = obj.map[i]
					str = writers[child.type](data[child.name], child, str)
				end
			else
				local _str = ""
				local length = 0

				local strwriter = writers.string
				local writer, child = writers[obj.objects.type], obj.objects
				for key, value in next, data do
					_str = strwriter(key, nil, _str)
					_str = writer(value, child, _str)
					length = length + 1
				end

				str = writers.number(length, nil, str) .. _str
			end
			return str
		end,

		["array"] = function(data, obj, str)
			if obj.length then -- premade map
				local child
				for i = 1, obj.length do
					child = obj.map[i]
					str = writers[child.type](data[i], child, str)
				end
			else
				local length = #data
				str = writers.number(length, nil, str)

				local writer, child = writers[obj.objects.type], obj.objects
				for i = 1, #data do
					str = writer(data[i], child, str)
				end
			end
			return str
		end,

		["boolean"] = function(data, obj, str)
			return str .. (data and "1" or "0")
		end,

		["string"] = function(data, obj, str)
			if not (obj and obj.length) then
				str = writers.number(#data, nil, str)
			end
			return str .. data
		end,

		["number"] = function(data, obj, str)
			local encoded = tostring(data)
			return str .. string_char(#encoded) .. encoded
		end
	}

	local prepare_object
	function prepare_object(obj)
		assert(obj.type, "every object must have a type")

		if obj.type == "dictionary" then
			assert(obj.objects or obj.map, "a dictionary must have either a premade map or an objects list")
			assert(not (obj.objects and obj.map), "a dictionary can't have both a premade map and an objects list")
			assert(not obj.length, "a dictionary can't have the length variable set to it")

			if obj.map then
				obj.length = #obj.map

				local child
				for index = 1, obj.length do
					child = obj.map[index]
					assert(child.name, "every object in the map of a dictionary must have a name")

					prepare_object(child)
				end
			else
				assert(not obj.objects.name, "the object type in a dynamic dictionary can't have a premade name")

				prepare_object(obj.objects)
			end

		elseif obj.type == "array" then
			assert(obj.objects or obj.map, "an array must have either a premade map or an objects list")
			assert(not (obj.objects and obj.map), "an array can't have both a premade map and an objects list")
			assert(not obj.length, "an array can't have the length variable set to it")

			if obj.map then
				obj.length = #obj.map

				local child
				for index = 1, obj.length do
					prepare_object(obj.map[index])
				end
			else
				prepare_object(obj.objects)
			end

		elseif obj.type == "boolean" then
			-- nothing

		elseif obj.type == "string" then
			if obj.length then
				assert(type(obj.length) == "number", "length attribute of a string must be either nil or a number")
			end

		elseif obj.type == "number" then
			-- nothing

		else
			error("unknown object type: '" .. obj.type .. "'")
		end
	end

	local validity_checks
	function validity_checks(data, obj)
		local data_type = type(data)

		if obj.type == "dictionary" then
			assert(data_type == "table", "object must be a table in order to be casted to a dictionary")
			if obj.length then
				local length = 0

				local valid
				for key, value in next, data do
					valid = false
					length = length + 1
					for i = 1, obj.length do
						if obj.map[i].name == key then
							valid = true
							validity_checks(value, obj.map[i])
							break
						end
					end
					assert(valid, "table must have the same keys as the premade dictionary map")
				end

				assert(length == obj.length, "table must have the same length as the premade dictionary map")
			else
				local object = obj.objects
				for key, value in next, data do
					assert(type(key) == "string", "table indexes must be strings in order to be casted to a dynamic dictionary")
					validity_checks(value, object)
				end
			end

		elseif obj.type == "array" then
			assert(data_type == "table", "object must be a table in order to be casted to a array")
			if obj.length then
				assert(#data == obj.length, "table must have the same length as the premade array map")

				for i = 1, #data do
					validity_checks(data[i], obj.map[i])
				end
			else
				local object = obj.objects
				for i = 1, #data do
					validity_checks(data[i], object)
				end
			end

		elseif obj.type == "boolean" then
			-- no specific type needed

		elseif obj.type == "string" then
			assert(data_type == "string", "object must be a string in order to be written as one")
			if obj.length then
				assert(#data == obj.length, "string must have the same length as the allocated for the string")
			end

		elseif obj.type == "number" then
			assert(data_type == "number", "object must be a number in order to be written as one")
		end
	end

	function FileManager.new(struct)
		return setmetatable({
			ready = false,
			struct = struct,
			validity = true
		}, FileManager)
	end

	function FileManager:disableValidityChecks()
		self.validity = false
		return self
	end

	function FileManager:prepare()
		prepare_object(self.struct)
		self.ready = true
		return self
	end

	function FileManager:load(string)
		assert(self.ready, "FileManager needs to be prepared before using it")
		return parsers[self.struct.type](string, self.struct, 1)
	end

	function FileManager:check(data)
		validity_checks(data, self.struct)
		return self
	end

	function FileManager:dump(data)
		assert(self.ready, "FileManager needs to be prepared before using it")

		if self.validity then
			self:check(data)
		end

		return writers[self.struct.type](data, self.struct, "")
	end
end
--[[ End of file tech/filemanager/init.lua ]]--
--[[ File tech/filemanager/split.lua ]]--
local SplitRW

do
  local pack, unpack = table.pack, table.unpack
  local gmatch, match = string.gmatch, string.match
  local rep, min = string.rep, math.min
  local concat = table.concat
  local string_find, string_sub = string.find, string.sub

  local function createInnerPattern(length)
    return "^" .. rep("([^\2]+)\2", length - 1) .. "([^\2]+)$"
  end

  local shop_pattern = createInnerPattern(11)
  local sanction_pattern = createInnerPattern(5)
  local leaderboard_pattern = createInnerPattern(4)

  local function split(str)
    local arr, len = {}, 0
    for val in gmatch(str, '[^\1]+') do
      len = len + 1
      arr[len] = val
    end
    return arr, len
  end

  local function shouldParse(data, state)
    return not state.ts or state.ts < data.ts
  end

  local function parse(str, state, limit, kind)
    if state.parsed then
      return state.items
    end

    local all, count = state.all, state.count
    local index, indexMap, last = state.index, state.indexMap
    local items, item = state.items or {}

    if not state.count then
      all, count = split(str)
      index = 1
      indexMap = {}
      state.all = all
      state.count = count
      state.index = index
      state.indexMap = indexMap
    end

    state.items = items
    last = min(index + limit - 1, count)

    -- This part could be generalized but sadly this is much more efficient
    if kind == "shop" then
      local id, tab, img, price, scale, hidden, shop_img, shop_scale, x, y, so

      for i=index, last do
        id, tab, img, price, scale, hidden, shop_img, shop_scale, x, y, so = match(all[i], shop_pattern)
        id = tonumber(id)
        -- we use existing table here so references in shop_skins remain valid
        item = items[id] or { id = id }

        item.i = i
        item.tab = tonumber(tab)
        item.img = img ~= "." and img
        item.price = tonumber(price) or -1
        item.scale = scale ~= "." and tonumber(scale) or nil
        item.hidden = hidden ~= '0'
        item.shop_img = shop_img ~= "." and shop_img
        item.shop_scale = shop_scale ~= "." and tonumber(shop_scale) or nil
        item.x = x ~= "." and tonumber(x) or nil
        item.y = y ~= "." and tonumber(y) or nil
        item.so = so ~= "." and tonumber(so) or nil

        indexMap[i] = id
        items[item.id] = item
      end

    elseif kind == "sanction" then
      for i=index, last do
        item = pack(match(all[i], sanction_pattern))
        item.i = i
        item.id = tonumber(item[1])
        item.timestamp = tonumber(item[2])
        item.time = tonumber(item[3])
        item.info = tonumber(item[4]) or 0
        item.level = tonumber(item[5])

        indexMap[i] = item.id
        items[item.id] = item
      end

    elseif kind == "leaderboard" then
      for i=index, last do
        item = pack(match(all[i], leaderboard_pattern))
        item[1] = tonumber(item[1])
        item[3] = tonumber(item[3])
        items[i] = item
      end

    else
      error("Invalid kind: " .. tostring(kind))
    end

    state.index = last + 1
    state.prev = index

    if last == count then
      state.parsed = true
    end

    return items
  end

  local function updateAll(state, kind)
    if not state.parsed then
      return
    end

    if kind ~= "leaderboard" then
      error("Invalid kind: " .. tostring(kind))
    end

    local items = state.items
    local all = state.all
	  local oldCount = state.count
    local count = #items

    state.updated = true
    state.count = count

    for i = 1, count do
      all[i] = concat(items[i], "\2")
    end

    -- Remove old serialized entries if the new leaderboard is shorter.
    for i = count + 1, oldCount do
      all[i] = nil
    end

    return true
  end

  local function update(state, item, kind)
    if not state.parsed then
      return
    end

    local all = state.all
    local i = item.i

    state.updated = true

    if not i then
      i = state.count + 1
      state.count = i
      item.i = i
      state.items[item.id] = item
      state.indexMap[i] = item.id
    end

    if kind == "shop" then
      item[1] = item.id
      item[2] = item.tab
      item[3] = item.img or "."
      item[4] = item.price or -1
      item[5] = item.scale or 1
      item[6] = item.hidden and "1" or "0"
      item[7] = item.shop_img or "."
      item[8] = item.shop_scale or 1
      item[9] = item.x or "."
      item[10] = item.y or "."
      item[11] = item.so or "."

    elseif kind == "sanction" then
      item[1] = item.id
      item[2] = item.timestamp
      item[3] = item.time
      item[4] = item.info
      item[5] = item.level

    else
      error("Invalid kind: " .. tostring(kind))
    end

    all[i] = concat(item, "\2")

    return true
  end

  local function dump(state)
    if not state.updated then
      return
    end
    return concat(state.all, "\1")
  end

  local function find(str, kind, id)
    local index = string_find(str, "\1" .. id .. "\2", 1, true)
    if not index then return end

    local nextIndex = string_find(str, "\1", index + 1, true)
    local itemStr = string_sub(str, index + 1, nextIndex - 1)
    local item

    if kind == "shop" then
      item = pack(match(itemStr, shop_pattern))
      item.id = tonumber(item[1])
      item.tab = tonumber(item[2])
      item.img = item[3] ~= "." and item[3]
      item.price = tonumber(item[4]) or -1
      item.scale = item[5] ~= "." and tonumber(item[5]) or nil
      item.hidden = item[6] ~= '0'
      item.shop_img = item[7] ~= "." and item[7]
      item.shop_scale = item[8] ~= "." and tonumber(item[8]) or nil
      item.x = item[9] ~= "." and tonumber(item[9]) or nil
      item.y = item[10] ~= "." and tonumber(item[10]) or nil
      item.so = item[11] ~= "." and tonumber(item[11]) or nil
    elseif kind == "sanction" then
      item = pack(match(itemStr, sanction_pattern))
      item.id = tonumber(item[1])
      item.timestamp = tonumber(item[2])
      item.time = tonumber(item[3])
      item.info = tonumber(item[4]) or 0
      item.level = tonumber(item[5])
    else
      error("Invalid kind: " .. tostring(kind))
    end

    return item
  end

  local function updateSingle(str, item, kind)
    local id = item.id

    if kind == "shop" then
      item[1] = id
      item[2] = item.tab
      item[3] = item.img or "."
      item[4] = item.price or -1
      item[5] = item.scale or 1
      item[6] = item.hidden and "1" or "0"
      item[7] = item.shop_img or "."
      item[8] = item.shop_scale or 1
      item[9] = item.x or "."
      item[10] = item.y or "."
      item[11] = item.so or "."
    elseif kind == "sanction" then
      item[1] = id
      item[2] = item.timestamp
      item[3] = item.time
      item[4] = item.info
      item[5] = item.level
      item = concat(item, "\2")
    else
      error("Invalid kind: " .. tostring(kind))
    end

    local index = string_find(str, "\1" .. id .. "\2", 1, true)
    if not index then
      return str .. item .. "\1"
    end

    local nextIndex = string_find(str, "\1", index + 1, true)
    return string_sub(str, 1, index) .. item .. string_sub(str, nextIndex)
  end
  
  SplitRW = {
    shouldParse = shouldParse,
    split = split,
    parse = parse,
    update = update,
    dump = dump,
    find = find,
    updateSingle = updateSingle,
    updateAll = updateAll,
  }
end
--[[ End of file tech/filemanager/split.lua ]]--
--[[ End of package tech/filemanager ]]--
--[[ File global/packets.lua ]]--
local packets = {}

packets.rooms = {
  crash = 0,
  hourly_record = 3,
  weekly_reset = 4,
  pw_response = 5,
  command_log = 7,
  poll_answer = 8,
  title_logs = 9,
  kill_logs = 10,
  report = 11,
  ban_logs = 12,
  update_error = 13,
  lock_fixed = 14,
  prev_kill = 15,
  skip_map = 16,
  paused_events = 17,
  suspicious = 18,
  verify = 19,
  map_stats = 20,
  christmas_gift = 21,
  player_list = 22,
  creators = 23,
}

packets.bots = {
  join = 0,
  game_update = 1,
  update_pdata = 2,
  --ban = 3,
  announce = 4,
  cm_announce = 5,
  pw_request = 6,
  room_announce = 7,
  change_lock = 8,
  remote_command = 9,
	report_feedback = 10,
  player_list = 11,
  creators = 12,
}
--[[ End of file global/packets.lua ]]--
--[[ File global/event-handler.lua ]]--
local translatedChatMessage
local channels, sendPacket, pipeHandler, channelHandler
local initializingModule = true

local onEvent, totalRuntime, startCycle, cycleId, usedRuntime
do
	-- Configuration
	local CYCLE_DURATION = 4100
	-- LuaJ also pays for Java bindings, allocation and JVM scheduling here.
	-- A normal menu callback measured 36 ms on this host; keep a bounded budget.
	local RUNTIME_LIMIT = 100
	local DONT_SCHEDULE = {
		["Loop"] = true,
		["Keyboard"] = true,
		["After"] = true,
		["ContactListener"] = true,
	}

	-- Optimization
	local os_time = os.time
	local math_floor = math.floor

	-- Runtime breaker
	startCycle = math_floor(os_time() / CYCLE_DURATION)
	cycleId = 0
	usedRuntime = 0
	totalRuntime = 0
	local stoppingAt = 0
	local checkingRuntime = false
	local paused = false
	local scheduled = {_count = 0, _pointer = 1}

	-- Listeners
	local events = {}

	local function errorHandler(name, msg)
		tfm.exec.disableAutoNewGame(true)
		tfm.exec.disableAfkDeath(true)
		tfm.exec.disablePhysicalConsumables(true)
		tfm.exec.disableMortCommand(true)
		tfm.exec.disableAutoShaman(true)
		tfm.exec.newGame(7946879)
		tfm.exec.setGameTime(99999)

		for _, event in next, events do
			event._count = 0
		end

		tfm.exec.chatMessage(name .. " - " .. msg)

		if room.starting == "@#" then
			ui.addTextArea(0, room.shortName .. "\000" .. name .. "\000" .. msg)
			return
		end

		translatedChatMessage("emergency_mode")

		if is_tribe then return end

		tfm.exec.setRoomMaxPlayers(1)

		channels.canRead = false
		sendPacket("common", 0, room.shortName .. "\000" .. name .. "\000" .. msg)
		channelHandler(true) -- load channel now to send all the data

		events.Loop._count = 1
		events.Loop[1] = channelHandler

		events.PlayerDataLoaded._count = 2
		events.PlayerDataLoaded[1] = pipeHandler
		events.PlayerDataLoaded[2] = function(player)
			if channels[player] and channels[player].buffer then
				events.Loop._count = 0
				events.PlayerDataLoaded._count = 0
			end
		end
	end

	-- isDirect = not a scheduled or an indirect call
	local function callListeners(evt, a, b, c, d, e, f, g, offset, isDirect, measure)
    local total = evt._runtime
		local ts

    if measure and cycleId ~= evt._cycle then
      evt._cycle = cycleId

      for index=1, evt._count do
        total[index] = 0
      end
    end

		for index = offset, evt._count do
			if not initializingModule and os_time() >= stoppingAt then
				if index <= evt._count then
					-- If this event didn't end, we need to resume from
					-- where it has been left!
					scheduled._count = scheduled._count + 1
					scheduled[ scheduled._count ] = {evt, a, b, c, d, e, f, g, index}
				end

				if not paused then
					translatedChatMessage("paused_events")
				end

				paused = true
				cycleId = cycleId + 2

				break
			end

			ts = os_time()
			evt[index](a, b, c, d, e, f, g)
      total[index] = total[index] + (os_time() - ts)
		end

		if isDirect then
			if eventAfter and not paused then
				eventAfter()
			end
		end
	end

	local function resumeModule()
		local count = scheduled._count

		do
			local arr, n = {}, 0

			for name, evt in next, events do
				if evt._cycle == cycleId - 3 then
					n = 1 + n
					arr[n] = (
						evt._name .. "\001" ..
						table.concat(evt._runtime, "\002") .. "\001" ..
						table.concat(evt._lines, "\002")
					)
				end
			end

			if n ~= 0 then
				local sendOrRecv = room.starting == "@#" and eventPacketReceived or sendPacket
				sendOrRecv(
					"common", packets.rooms.paused_events,
					room.shortName .. "\000" ..
					(cycleId - startCycle) .. "\000" ..
					totalRuntime .. "\000" ..
					room.uniquePlayers .. "\000" ..
					table.concat(arr, '\000', 1, n)
				)
			end
		end

		local event
		for index = scheduled._pointer, count do
			event = scheduled[index]
			callListeners(event[1], event[2], event[3], event[4], event[5], event[6], event[7], event[8], event[9], false, true)

			if paused then
				if scheduled._count > count then
					-- If a new event has been scheduled, it is this one.
					-- It should be the first one to run on the next attempt to resume.
					event[9] = scheduled[ scheduled._count ][9]

					-- So we set it to start from here
					scheduled._pointer = index
					-- and remove the last item, since we don't want it to
					-- execute twice!
					scheduled._count = scheduled._count - 1
				else
					-- If no event has been scheduled, this one has successfully ended.
					-- We just tell the next attempt to resume to start from the next one.
					scheduled._pointer = index + 1
				end
				return
			end
		end

		-- delete all the scheduled tables since they just use ram!
		scheduled = {_count = 0, _pointer = 1}
		translatedChatMessage("resumed_events")
	end

	local function registerEvent(name)
		local evt = events[name]
		local schedule = not DONT_SCHEDULE[name]

		local event
		event = function(a, b, c, d, e, f, g)
			if initializingModule then
				local done, result = pcall(callListeners, evt, a, b, c, d, e, f, g, 1, false)
				if not done then
					errorHandler(name, result)
				end
				return
			end

			if checkingRuntime then
				if paused then
					if schedule then
						scheduled._count = scheduled._count + 1
						scheduled[ scheduled._count ] = {evt, a, b, c, d, e, f, g, 1}
					end
					return
				end
				-- Directly call callListeners since there's no need of
				-- two error handlers
				callListeners(evt, a, b, c, d, e, f, g, 1, false)
				return
			end

			-- If we call any event inside this one, we don't need to
			-- perform all the runtime breaker checks.
			checkingRuntime = true
			local start = os_time()
			local thisCycle = math_floor(start / CYCLE_DURATION)

			if thisCycle > cycleId then
				-- new runtime cycle
				totalRuntime = totalRuntime + usedRuntime

				cycleId = thisCycle
				usedRuntime = 0
				stoppingAt = start + RUNTIME_LIMIT

				-- if this was paused, we need to resume!
				if paused then
					paused = false
					--checkingRuntime = false

					local done, result = pcall(resumeModule)
					if not done then
						errorHandler("resuming", result)
						return
					end

					-- if resuming took a lot of runtime, we have to
					-- pause again
					if paused then
						usedRuntime = usedRuntime + os_time() - start
						if schedule then
							scheduled._count = scheduled._count + 1
							scheduled[ scheduled._count ] = {evt, a, b, c, d, e, f, g, 1}
						end
						checkingRuntime = false
						return
					end
				end
			else
				stoppingAt = start + RUNTIME_LIMIT - usedRuntime
			end

			if paused then
				if schedule then
					scheduled._count = scheduled._count + 1
					scheduled[ scheduled._count ] = {evt, a, b, c, d, e, f, g, 1}
				end
				checkingRuntime = false
				return
			end

			local done, result = pcall(callListeners, evt, a, b, c, d, e, f, g, 1, true, true)
			if not done then
				errorHandler(name, result)
				return
			end

			checkingRuntime = false
			usedRuntime = usedRuntime + os_time() - start
		end

		return event
	end

	function onEvent(name, callback)
		local evt = events[name]

		if not evt then
			-- Unregistered event
			evt = {_count = 0, _name=name, _lines={}, _cycle=-1, _runtime={}}
			events[name] = evt

			_G["event" .. name] = registerEvent(name)
		end

		-- Register callback
		evt._count = evt._count + 1
		evt[ evt._count ] = callback
		evt._lines[ evt._count ] = debug.traceback(nil, 2):match(':(%d+)')
		evt._runtime[ evt._count ] = 0
	end
end
--[[ End of file global/event-handler.lua ]]--
--[[ File global/translation-handler.lua ]]--
local player_langs = {}

local translatedMessage
do
	local community = tfm.get.room.community
	function translatedMessage(what, who, ...)
		local lang
		if who then
			lang = player_langs[who]
		else
			lang = translations[community]
		end
		local text = lang and lang[what] or translations.en[what] or nil
		if not text then
			return "%" .. what .. "%"
		elseif select("#", ...) > 0 then
			done, text = pcall(string.format, text, ...)
			if not done then
				error(debug.traceback(what .. "," .. text))
			end
		end
		return text
	end
end

--local translatedChatMessage
do
	local chatMessage = tfm.exec.chatMessage
	function translatedChatMessage(what, who, ...)
		if not who then
			for player in next, player_langs do
				translatedChatMessage(what, player, ...)
			end
			return
		end
		local msg = translatedMessage(what, who, ...)
		local length = #msg

		while length > 1000 do
			chatMessage(string.sub(msg, 1, 1000), who)
			msg = string.sub(msg, 1001)
			length = length - 1000
		end
		if length > 0 then
			chatMessage(msg, who)
		end
	end
end

onEvent("NewPlayer", function(player)
	if room.debugLanguage then
		player_langs[player] = translations[room.debugLanguage]
	elseif room.playerList[player] then
		player_langs[player] = translations[room.playerList[player].community]
	else
		player_langs[player] = translations[room.community]
	end
end)

onEvent("PlayerLeft", function(player)
	player_langs[player] = nil
end)
--[[ End of file global/translation-handler.lua ]]--
--[[ File global/communication.lua ]]--
--[[
	-- should not work in tribehouse

	pipeHandler(pipe, data)
	channelHandler(load_now)
	sendPacket(channel, id, packet)

	eventPacketReceived(channel, id, packet)
]]

channels = {
	canRead = true,

	-- isRead, doClean, ttl, customStructure, bots (pipes)
	common = { -- to bots (common data, low traffic)
		room.starting == "@#", true, 10000,
		false,
		"Recordsbot#8598",
		"Buildtool#0800",
	},
	victory = { -- to bots (all victory logs, high traffic)
		room.starting == "@#", true, 10000,
		"(.................[^\000]+)\000",
		"Parkour#5522"
	},
	bots = { -- from bots (all orders, low traffic)
		room.starting ~= "@#", false, 10000,
		false,
		"Parkour#0568",
		"Sharpiebot#0000",
	}
}

local read = {}
local write = {}

local tbl
local channelBots = {}
for name, data in next, channels do
	if name ~= "canRead" then
		tbl = data[1] and read or write

		tbl[name] = {
			name = name,
			read = data[1],
			clean = data[2],
			ttl = data[3],
			structure = data[4],
			buffer = nil
		}
		for index = 5, #data do
			-- bot names (pipes)
			tbl[name][index - 4] = data[index]
			-- last id in pipe
			tbl[name][ data[index] ] = 0

			channelBots[ data[index] ] = tbl[name]
		end

		tbl[name].pipes = #data - 4
		if not data[1] then -- write channel
			-- select random pipe (if there are many, load will distribute)
			tbl[name].selected = math.random(0, #data - 5)
			-- retries left for this channel
			tbl[name].retries = #data - 4
		end
	end
end

for key, val in next, channelBots do
	channels[key] = val
end

local next_load = os.time() + 10000
local timeout

local decoder = {
	["&0"] = "&", ["&1"] = ";", ["&2"] = ","
}
local encoder = {
	["&"] = "&0", [";"] = "&1", [","] = "&2"
}

function sendPacket(channel, id, packet)
	channel = write[channel]

	if not channel then
		error("Unknown channel: " .. channel, 2)
	end

	local buffer = channel.buffer or ""
	local append

	if channel.structure then
		append = packet
	else
		append = ";" .. id .. "," .. string.gsub(packet, "[&;,]", encoder)
	end

	if #buffer + #append > 4985 then -- too large
		buffer = append
	else
		buffer = buffer .. append
	end

	channel.buffer = buffer
end

function pipeHandler(pipe, data)
	local channel = channels[pipe]
	if not channel then return end -- not a channel!

	local expire, data = string.match(data, "^(%d+);(.*)$")
	if not expire then
		expire, data = 0, ""
	end
	expire = tonumber(expire)

	local now = os.time()

	if channel.read then
		if channel[pipe] >= expire or now >= expire then
			-- already read or expired
			return
		end

		channel[pipe] = expire

		if eventPacketReceived then
			if channel.structure then
				for packet in string.gmatch(data, channel.structure) do
					eventPacketReceived(channel.name, -1, packet)
				end

			else
				for id, packet in string.gmatch(data, "(%d+),([^;]*)") do
					packet = string.gsub(packet, "&[012]", decoder)

					eventPacketReceived(channel.name, tonumber(id), packet)
				end
			end
		end

		if channel.clean then
			system.savePlayerData(pipe, "")
		end

	elseif channel.buffer then -- is write and has something to send
		if channel[ channel.selected + 1 ] ~= pipe then
			-- loaded too late
			return
		end

		local buffer = channel.buffer
		channel.buffer = nil

		if now < expire then -- data didn't expire, we have to keep it
			if #data + #buffer <= 4985 then -- if it doesn't fit, we just delete old data
				buffer = data .. buffer
			end
		end

		if string.sub(buffer, 1, 1) ~= ";" then
			buffer = ";" .. buffer
		end

		system.savePlayerData(pipe, (now + channel.ttl) .. buffer)
	end
end
onEvent("PlayerDataLoaded", pipeHandler)

function channelHandler(load_now)
	local now = os.time()

	if timeout and now >= timeout then
		local retry = false

		for name, data in next, write do
			if data.buffer then
				if data.retries > 0 then
					retry = true
					data.retries = data.retries - 1
					data.selected = (data.selected + 1) % data.pipes

					system.loadPlayerData(data[ data.selected + 1 ])
				end
			end
		end

		if retry then
			timeout = now + 1500
		else
			timeout = nil
		end
	end

	if load_now == true or now >= next_load then
		-- load_now may be an int since it's executed in eventLoop
		next_load = now + 10000
		timeout = now + 1500

		for name, data in next, write do
			if data.buffer then
				data.retries = data.pipes
				system.loadPlayerData(data[ data.selected + 1 ])
			end
		end

		if channels.canRead then
			for name, data in next, read do
				for index = 1, data.pipes do
					system.loadPlayerData(data[index])
				end
			end
		end
	end
end
onEvent("Loop", channelHandler)
--[[ End of file global/communication.lua ]]--
--[[ File global/id.lua ]]--
local allocateId

do
  local lastId = {}

  allocateId = function(context, start_id, end_id)
    if not lastId[context] or lastId[context] == end_id then
      lastId[context] = start_id or 1
    else
      lastId[context] = lastId[context] + 1
    end
    return lastId[context]
  end
end
--[[ End of file global/id.lua ]]--
--[[ File global/session.lua ]]--
local newSessionTable

do
  local registered = { _len = 0 }
  local index_tables = {}

  newSessionTable = function(index_tbl)
    local tbl = {}
    registered._len = registered._len + 1
    registered[registered._len] = tbl
    index_tables[tbl] = index_tbl
    return tbl
  end

  onEvent("PlayerLeft", function(player)
    local tbl, index_tbl
    for i=1, registered._len do
      tbl = registered[i]
      index_tbl = index_tables[tbl]
      tbl[index_tbl and index_tbl[player] or player] = nil
    end
  end)
end
--[[ End of file global/session.lua ]]--
--[[ End of package global ]]--

local function initialize_parkour() -- so it uses less space after building
	--[[ Package modes/parkour ]]--
	--[[ File modes/parkour/player.lua ]]--
	local in_room = {}
	local players_file = {}
	local actual_player_count = 0
	
	local savePlayerData
	
	onEvent("NewPlayer", function(player, init)
		in_room[player] = true
	end)
	
	onEvent("PlayerLeft", function(player)
		in_room[player] = nil
	end)
	--[[ End of file modes/parkour/player.lua ]]--
	--[[ File modes/parkour/commands.lua ]]--
	local ranks, perms
	local newCmd, execCmd, logCmd, chatlogCmd
	
	do
	  local gmatch, lower = string.gmatch, string.lower
	  local commands = {}
	
	  logCmd = function(cmd, player, args)
	    if args.logged then return end
	    args.logged = true
	    sendPacket("common", 7, room.shortName .. "\000" .. player .. "\000" .. args[-1])
	  end
	
	  chatlogCmd = function(cmd, player, args, extraTbl)
	    if args.chatlogged then return end
	    args.chatlogged = true
	
	    local msg = "<BL>Ξ [" .. player .. "]<N2> !" .. args[-1]
	    for name in next, in_room do
	      if ranks.admin[name] or ranks.mod[name] or extraTbl and extraTbl[name] then
	        tfm.exec.chatMessage(msg, name)
	      end
	    end
	  end
	
	  newCmd = function(cmd)
	    assert(type(cmd.name) == "string" or type(cmd.name) == "table", "Command name must be a string or a table")
	    assert(type(cmd.fn) == "function", "Command function must be a function")
	    assert(type(cmd.min_args or 0) == "number", "Command min_args must be a number")
	    assert(not cmd.perm or type(cmd.perm) == "string", "Command perm must be a string")
	    assert(not cmd.rank or type(cmd.rank) == "string", "Command rank must be a string")
	    assert(not cmd.log or type(cmd.log) == "boolean", "Command log must be a boolean")
	    assert(not cmd.chatlog or type(cmd.chatlog) == "boolean", "Command chatlog must be a boolean")
	
	    cmd.min_args = cmd.min_args or 0
	
	    local names, name = cmd.name
	    names = type(names) == "table" and names or { names }
	    cmd.name = names
	
	    for i=1, #names do
	      name = names[i]
	      assert(type(name) == "string", "Each command name must be a string")
	
	      name = lower(name)
	      names[i] = name
	
	      assert(commands[name] == nil, "Command '" .. name .. "' is already registered")
	      commands[name] = cmd
	    end
	  end
	
	  execCmd = function(player, args)
	    local cmd = commands[args[0]]
	    if not cmd then return end
	    if not ranks.admin[player] and not ranks.bot[player] then
	      if cmd.perm and not (perms[player] and perms[player][cmd.perm]) then return end
	      if cmd.rank and not ranks[cmd.rank][player] then return end
	    end
	
	    if args._len < cmd.min_args then
	      return translatedChatMessage("invalid_syntax", player)
	    end
	
	    cmd.fn(player, args, cmd)
	
	    if cmd.chatlog then
	      chatlogCmd(cmd, player, args)
	    end
	
	    if cmd.log then
	      logCmd(cmd, player, args)
	    end
	  end
	
	  onEvent("ChatCommand", function(player, msg)
	    local args, argc = { [-1] = msg }, -1
	    for arg in gmatch(msg, "%S+") do
	      argc = argc + 1
	      args[argc] = arg
	    end
	
	    args[0] = lower(args[0])
	    args._len = argc
	    execCmd(player, args)
	  end)
	
	  system.disableChatCommandDisplay(nil)
	end
	--[[ End of file modes/parkour/commands.lua ]]--
	--[[ File modes/parkour/filemanagers.lua ]]--
	local filemanagers = {
		["17"] = FileManager.new({
			type = "dictionary",
			map = {
				{
					name = "ranks",
					type = "dictionary",
					objects = {
						type = "number"
					}
				},
				{
					name = "maps",
					type = "array",
					objects = {
						type = "number"
					}
				},
				{
					name = "maps2",
					type = "array",
					objects = {
						type = "number"
					}
				},
				{
					name = "maps3",
					type = "array",
					objects = {
						type = "number"
					}
				},
				{
					name = "maps4",
					type = "array",
					objects = {
						type = "number"
					}
				},
				{
					name = "maps5",
					type = "array",
					objects = {
						type = "number"
					}
				},
				{
					name = "map_polls",
					type = "array",
					objects = {
						type = "number"
					}
				},
			}
		}):disableValidityChecks():prepare(),
	
		["77"] = FileManager.new({
			type = "dictionary",
			map = {
				{
					name = "ranking",
					type = "string",
				},
				{
					name = "weekly",
					type = "dictionary",
					map = {
						{
							name = "ranks",
							type = "string",
						},
						{
							name = "ts",
							type = "string"
						},
						{
							name = "wl",
							type = "dictionary",
							objects = {
								type= "number"
							}
						}
					}
				},
				{
					name = "coinranking",
					type = "string",
				},
				{
					name = "diff1ranking",
					type = "string",
				},
				{
					name = "diff2ranking",
					type = "string",
				},
				{
					name = "diff3ranking",
					type = "string",
				},
			}
		}):disableValidityChecks():prepare(),
	
		["63"] = FileManager.new({
			type = "dictionary",
			map = {
				{
					name = "sanction",
					type = "dictionary",
					map = {
						{ name = "ts", type = "number" },
						{ name = "mods", type = "array", objects = { type = "string" } },
						{ name = "data", type = "string" },
					}
				}
			}
		}):disableValidityChecks():prepare(),
	
		["54"] = FileManager.new({
			type = "dictionary",
			map = {
				{
					name = "shop",
					type = "dictionary",
					map = {
						{
							name = "ts",
							type = "number",
						},
						{
							name = "last_id",
							type = "number",
						},
						{
							name = "skins",
							type = "string"
						},
					}
				}
			}
		}):disableValidityChecks():prepare(),
	
		["51"] = FileManager.new({
			type = "dictionary",
			map = {
				{
					name = "npc",
					type = "dictionary",
					objects = { -- key is npc name
						type = "dictionary",
						map = {
							{
								name = "action",
								type = "string"
							},
							{
								name = "param",
								type = "string"
							},
							{
								name = "active",
								type = "number"
							},
							{
								name = "look",
								type = "string"
							},
							{
								name = "definition",
								type = "string"
							},
						}
					}
				}
			}
		}):disableValidityChecks():prepare(),
	}
	--[[ End of file modes/parkour/filemanagers.lua ]]--
	--[[ Directory translations/parkour ]]--
	--[[ File translations/parkour/br.lua ]]--
	translations.br = {
		name = "br",
		fullname = "Português",
	
		-- Error messages
		corrupt_map = "<r>Mapa corrompido. Carregando outro.",
		corrupt_map_no_perm = "<r>[ERRO] <n>Este mapa não possui a categoria correta.",
		corrupt_map_hole = "<r>[ERRO] <n>Mapas Parkour não podem conter tocas.",
		corrupt_map_vanilla = "<r>[ERROR] <n>Não foi possível obter informações deste mapa.",
		corrupt_map_mouse_start = "<r>[ERROR] <n>O mapa requer um ponto de partida (spawn).",
		corrupt_map_needing_chair = "<r>[ERROR] <n>O mapa requer a poltrona final.",
		corrupt_map_missing_checkpoints = "<r>[ERROR] <n>O mapa requer ao menos um checkpoint (prego amarelo).",
		corrupt_data = "<r>Infelizmente seus dados corromperam e foram reiniciados.",
		min_players = "<r>Para que dados sejam salvos, ao menos 4 jogadores únicos devem estar na sala. <bl>[%s/%s]",
		tribe_house = "<r>Para que dados sejam salvos, você precisa jogar fora de um cafofo de tribo.",
		invalid_syntax = "<r>Sintaxe inválida.",
		code_error = "<r>Um erro aconteceu: <bl>%s-%s-%s %s",
		emergency_mode = "<r>Começando desativação de emergência, novos jogadores não serão mais permitidos. Por favor, vá para outra sala #parkour.",
		leaderboard_not_loaded = "<r>O ranking ainda não foi carregado. Aguarde um minuto.",
		npc_already_have = "Você ja tem isso.",
		max_power_keys = "<v>[#] <r>Você pode ter no máximo %s poderes na mesma tecla.",
		room_name_length = "<ROSE><b>[ERRO]</b> O nome da sala excede o tamanho máximo de <b>45</b> caracteres. Por favor, escolha um nome menor.",
		bad_outfit = "<r>Seu pelo ou algum item que esteja usando não pode ser usado em Parkour.",
		insufficient_coins = "<v>[#] <r>Você não tem moedas suficiente. ",
		insufficient_event_coins = "<r>Hmm, tem algo errado. Pode verificar a sua bolsa novamente?",
	
		-- Help window
		help = "Ajuda",
		staff = "Staff",
		rules = "Regras",
		tab_misc = "Misc",
		tab_ban = "Ban",
		contribute = "Contribuir",
		changelog = "Novidades",
		help_help = "<p align = 'center'><font size = '14'>Bem-vindo ao <T>#parkour!</T></font></p>\n<font size = '12'><p align='center'><J>Seu objetivo é chegar em todos os checkpoints até que você complete o mapa.</J></p>\n\n<N>• Aperte <O>O</O>, digite <O>!op</O> ou clique no <O>botão de configuração</O> para abrir o <T>menu de opções</T>.\n• Aperte <O>P</O> ou clique no <O>ícone de mão</O> no parte superior direita para abrir o <T>menu de poderes</T>.\n• Aperte <O>L</O> ou digite <O>!lb</O> parar abrir o <T>ranking</T>.\n• Aperte <O>M</O> ou a tecla <O>Delete</O> para <T>/mort</T>, você pode alterar as teclas no moenu de <J>Opções</J>.\n• Para saber mais sobre nossa <O>staff</O> e as <O>regras do parkour</O>, clique nas abas <T>Staff</T> e <T>Regras</T>, respectivamente.\n• Clique <a href='event:discord'><o>aqui</o></a> para obter um link de convide para o nosso servidor no Discord e <a href='event:map_submission'><o>aqui</o></a> para obter o link do tópico de avaliação de mapas.\n• Use as setas <o>para cima</o> ou <o>para baixo</o> quando você precisar rolar a página.\n\n<p align = 'center'><font size = '13'><T>Contribuições agora estão disponíveis! Para mais detalhes, clique na aba <O>Contribuir</O>!</T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>AVISO: A staff do Parkour não faz parte da staff do Transformice e não tem nenhum poder no jogo em si, apenas no módulo.</r>\nStaff do Parkour assegura que o módulo rode com problemas mínimos, e estão sempre disponíveis para dar assistência aos jogadores quando necessário.</font></p>\nVocê pode digitar <D>!staff</D> no chat para ver a lista de staff.\n\n<font color = '#E7342A'>Administradores:</font> São responsáveis por manter o módulo propriamente dito, atualizando-o e corrigindo bugs.\n\n<font color = '#D0A9F0'>Gerenciadores das Equipes:</font> Observam as equipes de Moderação e de Mapas, assegurando que todos estão fazendo um bom trabalho. Também são responsáveis por recrutar novos membros para a staff.\n\n<font color = '#FFAAAA'>Moderadores:</font> São responsáveis por aplicar as regras no módulo e punir aqueles que não as seguem.\n\n<font color = '#25C059'>Mappers:</font> São responsáveis por avaliar, adicionar e remover mapas do módulo para assegurar que você tenha uma jogatina divertida.",
		help_rules = "<font size='+2'><B><J>Todas as regras dos Termos de Condições do Transformice também se aplicam ao #parkour</J></B></font>\n\nSe você vir alguém infringindo alguma dessas regras, por favor, digite <R>!report</R> no chat da sala ou <R>!report (Jogador#tag) [motivo]</R> Se o jogador não estiver mais na sala.\n\nSe você tiver evidência em video do troll, você pode enviar para parkour <font color='#5865f2'><a href='event:discord'>discord</a></font> report-players chat. (screenshots não podem ser aceitas, já que elas podem ser alteradas)\n\n<b>Qualquer reporte relacionado a (Insultos/Obscenidade) precisam ser reportados para <J>Transformice moderadores.</J> Funcionários do Parkour não são funcionários do Transformice, portanto, não temos as ferramentas necessárias para lidar com problemas relacionas ao chat</b>\n\n<R>A premissa de trollagem pode ser aceita no Transformice, mas é proibida no #parkour module\nNote que a trollagem repetida resultará em punições mais longas e severas.</R>\n\n• SEM <R>hacks, glitches ou bugs</R> devem ser usados em salas #parkour\n• <R>VPN farming</R> será considerado <B>exploração</B> e nao é permitido.\n<R><B>.Qualquer um que for pego infringindo essas regras será imediatamente banido</B></R>\n\nPor favor, lembrem-se de que a equipe de parkour é formada por voluntários que também têm vidas fora do jogo. Embora eles se esforcem ao máximo para tornar este module o mais agradável possível, a vida pessoal sempre vem em primeiro lugar. Não peguem no pé da nossa equipe, estamos todos aqui para nos divertir e jogar :)",
		help_rules2 = "<FC><font size='+2'>TROLAGEM</font></FC>\nA forma mais comum de <FC>Trolagem</FC> é quando um jogador usa seus poderes para bloquear intencionalmente um jogador que ainda está tentando completar o mapa.\n<FC>Forçar Ajuda</FC> é quando um jogador tenta forçar ajuda em alguém que não quer recebê-la. Normalmente, jogadores que não querem ajuda terão uma linha vermelha acima da cabeça (pressione F para ativar/desativar essa linha). <R>Independentemente de o jogador ter a linha vermelha ou não, você nunca deve ajudar um jogador que diz ou demonstra (por emotes/ações) que não quer ajuda.</R> Tenha em mente que algumas pessoas gostam de jogar o module sem nenhuma assistência, cada um gosta de vivenciar os jogos de um jeito diferente. <VP>Se houver outra pessoa que queira ajuda no mesmo checkpoint de um jogador que não quer ajuda, você pode ajudar quem quiser.</VP>\n<FC>Trolagem por Vingança</FC> é quando um jogador decide trolar outro jogador que o trolou anteriormente, ou trolou qualquer outra pessoa, como um ato de vingança. Fazer isso pode levar a você ser punido, além de dificultar que os moderadores identifiquem o agressor original. Em vez disso, use o recurso !report para denunciar jogadores que estão trolando.\n<FC>Trolagem Amigável</FC> é quando jogadores trolam seus amigos só por diversão. <VP>Isso NÃO é algo pelo qual punimos os jogadores, a menos que seja solicitado por um ou mais dos amigos que estão sendo trolados.</VP> É sempre bom ter em mente que seus amigos podem nem sempre querer participar dessas brincadeiras. Lembre-se de que, ao se divertir com seus amigos, você deve tomar cuidado para não atrapalhar outros jogadores que estão tentando jogar o mapa. <R>Continuar atrapalhando outros jogadores enquanto troca brincadeiras com seus amigos também pode resultar em punição.</R>",
		help_rules3 = "<FC><font size='+2'>TROLAGEM DIVERSA</font></FC>\n<FC>Missões/Spawn Aleatório</FC>: Se você está tentando completar uma missão de poderes, tenha cuidado com onde você está spawnando seus poderes. Não fique parado usando poderes em lugares onde os jogadores estarão passando ativamente. Muitos jogadores também gostam de trocar de sala e spawnar na cadeira poderes de uma missão sem pensar que outras pessoas podem estar chegando ao final. <R>Se você for pego fazendo isso repetidamente enquanto atrapalha outros jogadores que ainda estão jogando, você pode ser punido.</R> Uma forma fácil de nunca atrapalhar ninguém é ir para o lado mais distante do mapa, para que o poder desapareça imediatamente. Caso contrário, você pode procurar um lugar no mapa que não vá atrapalhar nenhum jogador que esteja vindo.\n<FC>Spam de Poderes/Bagunça</FC>: Muitos jogadores gostam de spammar seus poderes ou spawná-los em cima de outros jogadores que já terminaram o mapa. Isso é permitido, desde que você não esteja atrapalhando ninguém que ainda esteja tentando completar o mapa. A falha contínua em dar passagem para os jogadores que estão vindo resultará em punição. Assim como no caso acima, procure um lugar onde essa bagunça não afete quem ainda não terminou o mapa, ou preste atenção em onde eles estão no mapa para que você possa spawnar em um lugar que não vá bloqueá-los.",
		help_rules4 = "<FC><font size='+2'>HACKEANDO</font></FC>\nSe você ver alguém usando hack, por favor use a função /report para denunciar à equipe do Transformice, além do !report para que possamos garantir que sejam devidamente punidos aqui no module #parkour também. <R>Hack resultará em banimento permanente imediato da conta.</R>\n<FC><font size='+2'>ABUSO DE BUGS</font></FC>\nO uso intencional de comportamentos não previstos para prejudicar o module ou outros jogadores, ou para dar vantagem à sua jogabilidade, resultará em punições de acordo com a gravidade do caso. Isso inclui coisas que possam ameaçar a integridade da capacidade do módulo de funcionar, e formas alternativas de contornar certos obstáculos em mapas que não são superados pelas mecânicas naturais do jogo. <VP>Pegar atalhos ou caminhos diferentes para passar por um checkpoint, diferentes do modo pretendido do mapa, é totalmente permitido e não é um exemplo de abuso de bug, desde que você esteja usando as mecânicas naturais do jogo.</VP> Se você encontrar um bug que cause problemas no módulo ou na jogabilidade, por favor reporte à equipe imediatamente. <R>Não conte a outras pessoas como repetir esses bugs.</R>\n<FC><font size='+2'>FARM COM VPN</font></FC>\nMuitas pessoas usam VPN hoje em dia para navegar na internet com segurança e jogar. Se você for pego usando uma VPN para farmar mapas ou para fins maliciosos, será severamente punido. Isso não é algo que tratamos com leniência, podendo resultar em penalidades no seu perfil de jogador ou banimento permanente do module. Observe que, se você estiver jogando com alguém que está usando uma VPN para adicionar ratos extras à contagem, você <i>provavelmente</i> também receberá punição por isso.\n<R>Hack, Abuso de Bugs e uso de VPNs não é apenas contra as regras do Transformice, mas é claro, também contra as regras do module #parkour.</R>",
		help_rules5 = "<FC><font size='+2'>APELOS DE BANIMENTO</font></FC>\nSe você acredita que foi punido injustamente, você pode entrar em contato com nossa equipe no discord abrindo um ticket. Por favor, tenha paciência com esse processo, já que os tickets geralmente são discutidos entre a equipe, mas normalmente levam no máximo 24 horas para chegar a uma conclusão. Observe que o processo pode ser mais curto ou mais longo dependendo da situação e da disponibilidade dos moderadores.\n<FC><font size='+2'>EVASÃO DE BANIMENTO E BAN ON SIGHT (BoS)</font></FC>\nEvasão de banimento por Hack e banimentos relacionados a VPNs resultarão em banimento permanente imediato caso seja descoberto que você é o dono de uma conta banida por qualquer um desses motivos.\nA evasão de banimento por trolagem é moderada de forma mais flexível. Se você não estiver causando nenhum problema, não há motivo para que uma punição seja aplicada à(s) conta(s) alternativa(s). Se você decidir começar a trolar também nas contas alternativas, tanto a conta principal quanto todas as contas alternativas descobertas como sendo suas receberão punições mais severas, provavelmente resultando em banimento permanente do module. Nesse ponto, você provavelmente seria colocado em uma lista de BoS (Ban on Sight), desde que continue assediando e evadindo banimentos.",
		help_contribute = "<font size='14'>\n<p align='center'>A equipe do parkour adora ter um código aberto, pois isso <t>ajuda a comunidade</t>. Você pode <o>ver</o> ou <o>contribuir</o> com o código no <o><u><a href='event:github'>GitHub</a></u></o>.\n\nManter o módulo é parte de um trabalho <t>voluntário</t>, então qualquer contribuição é <u>bem vinda</u>, seja com a <t>programação</t>, <t>reporte de erros</t>, <t>sugestões</t> e <t>criação de mapas</t>.\nVocê pode <vp>reportar erros</vp> ou <vp>dar sugestões</vp> no nosso <o><u><a href='event:discord'>Discord</a></u></o> e/ou no <o><u><a href='event:github'>GitHub</a></u></o>.\nVocê pode <vp>enviar seus mapas</vp> no nosso <o><u><a href='event:map_submission'>Tópico no Fórum</a></u></o>.\n\nManter o jogo não é caro, mas também não é grátis. Nós adoraríamos se você pudesse incentivar o desenvolvimento do jogo <t>doando qualquer valor</t> <o><u><a href='event:donate'>aqui</a></u></o>.\n<u>Todos os fundos arrecadados serão direcionados para o desenvolvimento do módulo.</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>Versão 2.15.0 - 1/12/2023</o></p>\n\n<font size='11'>• <font size='13'>Sistema de missões implementado. (Aperte <J><B>,</B></J> para abrir painel de missões.)\n\n<font size='11'>• <font size='13'>Adicionado uma opção para desativar as teclas de atalho de todas as interfaces tipo rank, ajuda, loja, etc.\n\n<font size='11'>• <font size='13'>Adicionado <B><J>!cp [PlayerName#tag]</J></B> comando para ir direto para o checkpoint de um jogador especifico.",
	
		-- Report Window
		report_window = "<p align='center'><font size='20'><R><b>Denúncia de Jogador do Parkour</b></R></font></p>\nPor favor, escolha um jogador e o motivo da sua denúncia.\nSe você quiser fornecer mais detalhes, como evidências em vídeo, você pode usar o comando <b>!report</b>:\n<i><b>!report Username#5903</b> trolling Username#1146 youtu.be/dQw4w9WgXcQ</i>",
		report_troll = "Troll",
		report_troll_desc = "Impedir que alguém avance para o próximo checkpoint (ou complete o mapa) abusando de poderes/objetos do parkour.",
		report_force = "Forçar ajuda",
		report_force_desc = "Tentar avançar intencional e repetidamente alguém para o próximo checkpoint (ou completar o mapa) <r>contra a sua vontade</r> usando poderes/objetos do parkour.\n<CH>Se alguém tiver uma linha vermelha abaixo do nome, isso significa que não quer ajuda.</CH>",
		report_hack = "Hack",
		report_hack_desc = "Usar ferramentas/programas externos para obter vantagens injustas.\n<rose>Além disso, você deve denunciá-los à equipe do Transformice usando o comando /report.</rose>",
		report_bug = "Abuso de bug",
		report_bug_desc = "Usar exploits, glitches ou bugs do jogo para obter vantagens injustas.",
		report_send = "<r><b>Enviar Report</b>",
		report_reason = "<r><b>Motivo:</b> <n>",
		report_room = "<r><b>Sala:</b> <n>",
	
		-- Congratulation messages
		reached_level = "<d>Parabéns! Você atingiu o nível <vp>%s</vp>. (<t>%ss</t>)",
		finished = "<d><o>%s</o> terminou o parkour em <vp>%s</vp> segundos, <fc>parabéns!",
		unlocked_power = "<ce><d>%s</d> desbloqueou o poder <vp>%s</vp>.",
		unlocked_skin = "<ce><d>%s</d> desbloqueou uma skin para o <vp>%s</vp> poder.",
	
		-- Information messages
		mod_apps = "<j>As inscrições para moderador do parkour estão abertas! Use esse link: <rose>%s",
		mapper_apps = "<j>As inscrições para mapmaker de parkour estão abertas! Entre no nosso servidor do discord para mais informações: <rose>%s",
		staff_power = "<r>A Staff do Parkour <b>não</b> tem nenhum poder fora das salas #parkour.",
		donate = "<vp>Digite <b>!donate</b> se você gostaria de doar para este módulo!",
		paused_events = "<cep><b>[Atenção!]</b> <n>O módulo está atingindo um estado crítico e está sendo pausado.",
		resumed_events = "<n2>O módulo está se normalizando.",
		welcome = "<n>Bem-vindo(a) ao <t>#parkour</t>!",
		module_update = "<r><b>[Atenção!]</b> <n>O módulo irá atualizar em <d>%02d:%02d</d>.",
		leaderboard_loaded = "<j>O ranking foi carregado. Aperte L para abri-lo.",
		shop_loaded = "<j>Os itens da loja foram carregados",
		kill_minutes = "<R>Seus poderes foram desativados por %s minutos.",
		permbanned = "<r>Você foi banido permanentemente do #parkour.",
		tempbanned = "<r>Você foi banido do #parkour por %s minutos.",
		forum_topic = "<rose>Para mais informações sobre o módulo, acesse o link: %s",
		report = "<j>Quer reportar um jogador de parkour? <t><b>!report Username#0000 [razão]</b></t>",
		killed = "<v>[#] <r>Você está impedido de usar seus poderes por %s minutos devido a uma violação das regras do parkour. Violações contínuas das regras resultarão em um banimento. Por favor, pressione <b>H</b> para revisar as regras.",
		mapper_event = "<CE><B>Concurso de criação de mapas parkour 2024:</B>\n<n>Nos mostre sua criatividade na criação de mapas pela chance de ganhar <D>quejios <n>e <pt>moedas<n>!\n<R>Inscrições abertas até <B>31 de Janeiro de 2024</B>.\n<PS>Para mais informações, visite: %s",
		cmd_usage_report = "<j>Modo de uso: <bl>!report [Player#1234] [razão]",
		reported_not_here = "<bl>O jogador reportado deve estar nessa sala.",
		reported_invalid = "<bl>Este jogador não pode ser reportado.",
		reason_too_short = "<bl>Motivo do report é muito pequeno.",
		report_done = "<j>Obrigado pelo seu report.",
		report_responded = "<v>Os moderadores do parkour estão analisando sua denúncia.",
		report_chat = "<r>Problemas relacionados ao chat (spam, insultos etc.) são tratados pela equipe do Transformice. Por favor, use /report.",
		report_tfm = "<r>Sua denúncia está fora do nosso escopo. Por favor, denuncie através do /report para que a equipe do Transformice possa tomar as medidas necessárias.",
		report_invalid = "<r>Motivo de denúncia inválido.",
		nohelp = "<r>Você está agora mostrando para os outros que não quer ajuda ao ativar a linha vermelha. Aperte <v>F</v> para desativá-la.",
		quest_map = "<ch>O mapa da sua missão está aqui: @%s!",
		powers_disabled = "<r>Os poderes estão desativados nesta sala.",
		powers_enabled = "<vp>Os poderes foram reativados.",
		review_enabled = "<v>[#] <d>O modo de revisão está ativado.",
		review_disabled = "<v>[#] <d>O modo de revisão está desativado.",
		verify_sent = "<v>[#] <j>A solicitação de verificação do Discord foi enviada.",
		claim_done = "<v>[#] <j>Você resgatou um código de recompensa com sucesso.",
		npc_sell_power = "<v>Este poder da loja está em promoção!",
		npc_sell_badge = "<v>Traga moedas suficientes deste tipo e ganhe o emblema!",
		npc_sell_skin = "<v>Você quer essa skin? Consiga esse tipo de moeda para mim.",
		npc_sell_skin_sale = "<v>Essa skin está em promoção!",
		golem_around = "<CH>Alguém está usando o poder de golem, você pode segurar a tecla <V>ESPAÇO <CH>para receber ajuda!",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>E a contagem regressiva começa...",
		easter_egg_1 = "<ch>Menos de 24 horas restantes!",
		easter_egg_2 = "<ch>Eita, você está muito adiantado! Está muito ansioso?",
		easter_egg_3 = "<ch>Uma surpresa está no forno...",
		easter_egg_4 = "<ch>Você sabe o que está prestes a acontecer...?",
		easter_egg_5 = "<ch>O tempo está passando...",
		easter_egg_6 = "<ch>A surpresa está próxima!",
		easter_egg_7 = "<ch>A festa está prestes a começar...",
		easter_egg_8 = "<ch>Que horas são? Já deu a hora?",
		easter_egg_9 = "<ch>Atente-se, o tempo está passando...",
		easter_egg_10 = "<ch>Apenas sente e relaxe, será amanhã sem horário definido!",
		easter_egg_11 = "<ch>Vamos para a cama mais cedo, o tempo vai passar mais rápido!",
		easter_egg_12 = "<ch>Paciência é uma virtude",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
		anniversary = "<bv>Teremos o dobro de moedas parkour na próxima semana (horário da França) e todos os poderes disponiveis para a semana de aniversário!!",
		anniversary_start = "<rose>É A SEMANA DE ANIVERSÁRIO DO PARKOUR! Dobro de moedas e todos os poderes liberados. Muito obrigado por todo apoio e por jogarem esse module!",
		anniversary_end = "<rose>A semana de aniversário do parkour acabou. Muito obrigado por todo apoio e por jogarem esse module!",
	
		-- Records
		records_enabled = "<v>[#] <d>Modo Records está ativado nesta sala. Dados não serão contados e poderes não estão ativados!\nVocê poderá encontrar mais informações sobre records em <b>%s</b>",
		records_admin = "<v>[#] <d>Você é um administrador desta sala de records. Você pode usar os comandos <b>!map</b>, <b>!setcp</b>, <b>!pw</b> e <b>!time</b>.",
		records_completed = "<v>[#] <d>Você completou o mapa! Se você quiser jogar nele novamente, digite <b>!redo</b>.",
		records_submit = "<v>[#] <d>Wow! Parece que você teve o melhor tempo nesta sala. Se você quiser enviar o record, digite <b>!submit</b>.",
		records_invalid_map = "<v>[#] <r>Parece que este mapa não está na rotação de mapas do parkour... Você não pode enviar um recorde para ele",
		records_not_fastest = "<v>[#] <r>Parece que você não é o jogador mais rápido na sala...",
		records_already_submitted = "<v>[#] <r>Você já enviou seu recorde para este mapa!",
		records_submitted = "<v>[#] <d>Seu recorde para o mapa <b>%s</b> foi enviado.",
	
		-- Quests
		daily_q = "Diária",
		weekly_q = "Semanal",
		milestone_q = "Conquistas",
		daily_quests = "<p align='center'><font size='20'><B><D>Missões Diárias</D></B></font>",
		weekly_quests = "<p align='center'><font size='20'><B><D>Missões Semanais</D></B></font>",
		milestone_quests = "<p align='center'><font size='20'><B><D>Conquistas</D></B></font>",
		milestone_title_map = "Complete <B><D>%s/%s</D></B> mapas para ganhar o título <vp>%s</vp>.",
		milestone_title_cp = "Colete <B><D>%s/%s</D></B> checkpoints para ganhar o título <vp>%s</vp>.",
		milestone_1 = "Checkpoint!",
		milestone_2 = "Press M",
		milestone_3 = "Leitão",
		quest_1 = "Complete <B><D>%s/%s</D></B> mapas.",
		quest_2 = "Colete <B><D>%s/%s</D></B> checkpoints.",
		quest_3 = "Complete qualquer mapa em primeiro lugar <B><D>%s/%s</D></B> vezes.",
		quest_4 = "Complete um mapa em menos de <B><D>%s</D></B> segundos.",
		quest_5 = "Complete o mapa <B><D>@%s</D></B>",
		quest_6 = "Use o poder <PT><b>%s</b></PT> <B><D>%s/%s</D></B> vezes.",
		quest_7 = "Complete <B><D>%s/%s</D></B> mapas avaliados <%s>%s</%s>",
		quest_8 = "Complete <B><D>%s/%s</D></B> mapas com <vp>%s</vp>.",
		quest_8_1 = "piso ácido",
		quest_8_2 = "água modificada",
		quest_8_3 = "efeito pegajoso ou escorregadio",
		quest_9 = "Complete o mapa <B><D>@%s</D></B> em primeiro lugar ou em uma sala <vp><a href=\"event:room:nohelp\"><u>sem ajuda</u></a></vp>.",
		quest_10 = "Complete <B><D>%s/%s</D></B> maps avaliados <%s>%s</%s> antes de morrer <B><D>%s</D></B> vezes.",
		quest_life_over = "<r>Você falhou na(s) sua(s) missão nesta rodada porque morreu %s vez(es) antes de completar o mapa.",
		next_reset = "<b><D>Reinicia:\n</b></D>%s",
		quest_completed = "<b><D>Parabéns!</D></b> \n¡Você completou uma missão %s!",
		quest_reset = "<V>[#]</V> <O>Suas missões %s foram reiniciadas.</O>",
		quest_daily_streak = "<V>[#]</V> <O>Sua sequência de missões diárias é de %s dias.</O>",
		quest_weekly_streak = "<V>[#]</V> <O>Sua sequência de missões semanais é de %s semanas.</O>",
		quest_daily_streak_reset = "<V>[#]</V> <O>Sua sequência de missões diárias de %s dias foi interrompida.</O>",
		quest_weekly_streak_reset = "<V>[#]</V> <O>Sua sequência de missões semanais de %s semanas foi interrompida.</O>",
	
		-- Christmas
		find_gift1 = "<ch>Papai Noel passou por aqui! Procure o presente de Natal no mapa e desembrulhe para uma surpresa!",
		find_gift2 = "<ch>Som dos sinos em todos os lugares! Um presente especial de natal apareceu magicamente no mapa – corra e ache ele!",
		find_gift3 = "<ch>Ho, ho, ho! O ajudante do Papai Noel deixou um presente para você nesse mapa!",
		find_gift4 = "<ch>O espírito natalino no ar! Ache o presente escondido nesse mapa!",
		find_gift5 = "<ch>Feliz Natal! Os elfos esconderam um presente para você. Você consegue encontrar ele?",
		found_gift1 = "<ch>Bravo! <J>%s</J> desembrulhou um presente e achou <J>%s</J> moedas dentro!",
		found_gift2 = "<ch>Parabéns, <J>%s</J>! Você ganhou <J>%s</J> moedas brilhantes de presente do Papai Noel!",
		found_gift3 = "<ch>Uma vitória para <J>%s</J>! <J>%s</J> mais rico, obrigado Papai Noel!",
		found_gift4 = "<ch>Parabéns para <J>%s</J> que ganhou <J>%s</J> moedas! O espirito natalino esta com tudo!",
		found_gift5 = "<ch>Papai Noel concedeu <J>%s</J> com <J>%s</J> lindas moedas!",
		christmas_village = "<ROSE>Você pode ir para <b><u>/room #parkour0village</u></b> para trocar seus presentes por recompensas exclusivas!",
	
		-- Halloween
		halloween_msg_1 = "<CE>O véu entre os mundos treme... <B>Materiais arcanos</B> surgiram!",
		halloween_msg_2 = "<J>Um sussurro gelado se espalha pelo ar... reúna os <B>ingredientes sombrios</B> antes que desapareçam.",
		halloween_msg_3 = "<CE>As sombras se agitam — traços brilhantes revelam o que a noite escondeu.",
		halloween_msg_4 = "<J>O caldeirão está faminto! Procure os <B>reagentes proibidos</B> antes que o ritual comece.",
		halloween_msg_5 = "<CE>A lua sangra luz... <B>remanescentes encantados</B> despertam por toda a terra.",
		halloween_collect_hint = "<ROSE>Colete materiais e vá para <b><u>/room #parkour0cauldron</u></b> para preparar poções!",
		halloween_cauldron_hint = "<ROSE>Você pode ir para <b><u>/room #parkour0village</u></b> para trocar suas poções por recompensas exclusivas!",
		halloween_ready = "Pronto",
		halloween_cancel = "Cancelar",
		halloween_npc_1 = "Cuidado onde você olha... meus cristais olham de volta.",
		halloween_npc_2 = "Doce ou mortal? Erre a adivinhação e descubra.",
		halloween_npc_3 = "Psiu... até os fantasmas se calam quando eu falo.",
		halloween_npc_4 = "Já preso na minha teia? Que previsível.",
		halloween_npc_5 = "Você parece vivo. Não se preocupe... isso não vai durar.",
		halloween_npc_6 = "Os morcegos me contaram seu nome. Eu mandei eles esquecerem.",
		halloween_npc_7 = "Os emblemas desaparecem, mas o arrependimento não.",
		halloween_npc_8 = "<O>Não se mexa! Estou lendo sua aura. Hmm... torrada queimada e más decisões.",
		halloween_npc_9 = "<O>Eu já lancei um feitiço uma vez. A tela ficou piscando por horas. Um poder aterrorizante.",
		halloween_npc_10 = "<O>Eu fiquei invisível ontem. Todo mundo me ignorou... prova de que funcionou.",
		halloween_npc_11 = "<O>Você quer ver magia de verdade? Feche os olhos... Pronto. Aterrorizante, não é?",
		halloween_npc_12 = "<O>Eu não preciso dormir. Os sonhos vêm até mim pedir conselhos.",
		halloween_npc_13 = "<O>Meu caldeirão tentou me abandonar uma vez. Eu o amaldiçoei para ficar. O casamento mais feliz que já tive.",
		halloween_npc_14 = "<O>Silêncio! Estou concentrando minha energia... principalmente em parecer impressionante.",
		halloween_npc_15 = "<O>Os espíritos me chamam de poderosa. Os vizinhos me chamam de problemática.",
		halloween_npc_16 = "<O>Eu poderia te transformar em um sapo... mas eu já prometi ao último que ia parar.",
		halloween_bone = "<N>Osso</N>",
		halloween_spider_silk = "<N>Seda de Aranha</N>",
		halloween_bat_wing = "<PT>Asa de Morcego</PT>",
		halloween_ghost_dust = "<PT>Pó Fantasma</PT>",
		halloween_pumpkin_seed = "<FC>Semente de Abóbora</FC>",
		halloween_crystal_shard = "<FC>Fragmento de Cristal</FC>",
		halloween_potion = "Poção",
		halloween_found_material = "<BL>Você encontrou</BL> %s!",
		halloween_cauldron_ritual_begin = "<VP>O ritual começa... Alimente o caldeirão com suas oferendas.",
		halloween_cauldron_ritual_end = "<VP>O ritual acabou. O caldeirão fica em silêncio.",
		halloween_cauldron_no_offerings = "<R>O caldeirão sibila — nenhuma oferenda foi feita.",
		halloween_cauldron_fizzles = "<R>A mistura falha. O caldeirão rejeita seus materiais.",
		halloween_cauldron_complete = "<VP>O ritual está completo! <B>%s</B> ratos uniram forças, e o caldeirão agora transborda com <B>%s</B> poções encantadas!",
		halloween_cauldron_reward = "<BV>O caldeirão recompensa você com <B>%s</B> poções por sua <B>%s%%</B> devoção ao ritual!",
		halloween_cauldron_top_contributor = "<ROSE>#%s - <B>%s</B> deu tudo de si pelo ritual, contribuindo com <B>%s%%</B> e ganhando <B>%s</B> poções cintilantes!",
		halloween_deposits_disabled = "<R>O ritual se aproxima do fim — as oferendas estão agora seladas!",
		halloween_all_deposits_cleared = "<VP>Todas as oferendas foram retiradas!",
		halloween_all_materials_selected = "<VP>Todos os materiais disponíveis foram preparados para o ritual!",
		halloween_deposits_disabled_ui = "Selado",
		halloween_no_deposits_to_clear = "<R>Você não tem oferendas para retirar!",
		halloween_no_materials_available = "<R>Você não carrega nenhum material digno do ritual!",
		halloween_add_all = "ADICIONAR TUDO",
		halloween_remove_all = "REMOVER TUDO",
		halloween_ritual = "Ritual",
		halloween_distribution = "Distribuição",
		halloween_cauldron_need_players = "<R>O ritual requer pelo menos 2 participantes para começar!",
		halloween_cauldron_cancelled = "<R>O ritual foi cancelado por falta de participantes!",
		halloween_insufficient_materials = "<R>Você não tem materiais suficientes para preparar uma Poção.",
		halloween_potion_limit_reached = "<R>Você atingiu o limite de poções! Você não pode adicionar mais materiais ao caldeirão.",
		halloween_materials_limited = "<ROSE>Seus materiais foram ajustados para te conceder <B>%s</B> poções. O excesso de materiais permanece no seu inventário.",
	
		-- Lemonade
		lemonade_welcome = "<j>Bem-vindo ao Festival da Limonada! Pronto para se refrescar? Reúna os ingredientes, descubra como fazer limonada e ganhe recompensas incríveis!",
		lemonade_ice = "<ch>Você sente o friozinho? Parece que alguns cubos de gelo estão escondidos! Hora de trazer o frescor e dar um toque refrescante na sua limonada!",
		lemonade_sugar = "<ch>Que tal adoçar as coisas um pouco? Vamos lá, vamos encontrar açúcar!",
		lemonade_lemon = "<ch>Alerta amarelo! Um limão fugiu da cesta! Corre — sem ele, a limonada simplesmente não é a mesma coisa!",
		lemonade_water = "<ch>A água — a heroína anônima da limonada — desapareceu. Vamos encontrá-la e dar vida a essa limonada!",
		lemonade_badge = "Nossa, está muito quente aqui fora. Se você me trouxer 40 limonadas, esse Emblema é todo seu!",
		lemonade_rip = "Me traga 30 limonadas e eu te entrego essa skin de Lápide!",
		lemonade_balloon = "Ei, você aí! Quer um balão? Então me traga 10 limonadas!",
		lemonade_cloud = "Essa Nuvem não parece que vai chover tão cedo. Quer ela? Então me traga 20 limonadas!",
		lemonade_found = "<v>[#] <j>Que doce! Um um passo mais perto de fazer uma limonada incrível!",
		lemonade_toomuch = "<v>[#] <r>Você já coletou bastante disso para a limonada. Que tal usar um pouco primeiro?",
		lemonade_toomuch_lemonade = "<v>[#] <r>Você atingiu o número máximo de limonadas que pode carregar.",
		lemonade_craft_hint = "<ROSE>Colete ingredientes e vá para <b><u>/room #parkour0lemonade</u></b> para fazer limonadas!",
		lemonade_reward_hint = "<ROSE>Você pode ir para <b><u>/room #parkour0village</u></b> para trocar suas limonadas por recompensas exclusivas!",
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>VOCê ESTÁ NO MODO AFK</b></bv>\nMOVA-SE PARA RENASCER</font>\n\n<font size='30'><u><t>Lembretes:</t></u></font>\n\n<font size='15'><r>Jogadores com uma linha vermelha em cima deles não querem ajuda!\nTrollar/bloquear outros jogadores no parkour NÃO é permitido!<d>\nEntre em nosso <cep><a href='event:discord'>servidor no Discord</a></cep>!\nQuer contribuir com código? Veja nosso <cep><a href='event:github'>repositório no Github</a></cep>\nVocê tem um mapa bom pra enviar? Mande-o em nosso <cep><a href='event:map_submission'>tópico de submissão de mapas</a></cep>\nCheque nosso <cep><a href='event:forum'>tópico oficial no fórum</a></cep> para mais informações!\nNos apoie com <cep><a href='event:donate'>doações!</a></cep>",
		options = "<p align='center'><font size='20'>Opções do Parkour</font></p>\n\nUsar o teclado <b>QWERTY</b> (desativar caso seja <b>AZERTY</b>)\n\nUsar a tecla <J><a href='event:keyboardmort:'><u><b>%s</b></u></a></J> como <b>/mort</b> (desativar caso seja <b>DEL</b>)\n\nMostrar o delay do seu poder\n\nMostrar interface de botões\n\nMensagem de Boas-vindas\n\nMostrar mensagens de mapa completado\n\nMostrar símbolo de não ajudar\n\nDesative as teclas de atalho de todas as interfaces (leaderboard, help, shop, etc.)",
		cooldown = "<v>[#] <r>Aguarde alguns segundos antes de fazer isso novamente.",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'>Teclado <b>QWERTY</b>\n\n<b>Esconder</b> contagem de mapas\n\nUsar <b>tecla padrão</b>",
		unlock_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Complete <v>%s</v> mapas<font size='5'>\n\n</font>para desbloquear<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Complete <v>%s</v> mapas<font size='5'>\n\n</font>para evoluir para<font size='5'>\n\n</font><v>%s</v>",
		unlock_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Seja top <v>%s</v><font size='5'>\n\n</font>para desbloquear<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Seja top <v>%s</v><font size='5'>\n\n</font>para evoluir para<font size='5'>\n\n</font><v>%s</v>",
		maps_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Mapas completados",
		overall_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Ranking Geral",
		weekly_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Ranking Semanal",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>Medalhas (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>A contagem de mapas deste jogador é privado. <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\nPosição no Ranking geral: <b><v>%s</v></b>\n\nPosição no Ranking semanal: <b><v>%s</v></b>\n\n%s%s",
		map_count = "Contagem de mapas: <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		title_count = "<b><j>«!»</j></b> Mapas completados: <b><a href='event:_help:map_count_title'><v>%s</v></a></b>\n\n<b><j>«!»</j></b> Checkpoints coletados: <b><a href='event:_help:checkpoint_count_title'><v>%s</v></a></b>",
		tribe_house_review = "<j>Membros da tribo podem ativar/desativar o modo de revisão aqui usando o comando !review.",
		quest_stats = "\n\nMissões completadas: <b><a href='event:_help:weekly_quest_completions'><j>%s</j></a> / <a href='event:_help:daily_quest_completions'><r>%s</r></a></b>\n\nSequência de missões: <b><a href='event:_help:weekly_quest_streak'><j>%s</j></a> / <a href='event:_help:daily_quest_streak'><r>%s</r></a></b>",
		help_badge = "Medalhas são objetivos que um jogador pode conseguir. Clique nelas para ler suas descrições.",
		help_private_maps = "Este jogador não gosta de divulgar sua contagem de mapas publicamente! Você também pode escondê-la em seu perfil.",
		help_yellow_maps = "Mapas em amarelo são os mapas completados nesta semana.",
		help_red_maps = "Mapas em vermelho são os mapas completados na última hora.",
		help_map_count_title = "Você pode conseguir títulos no <b>Transformice</b> ao completar mapas parkour!",
		help_checkpoint_count_title = "Você pode conseguir títulos no <b>Transformice</b> ao coletar todos os checkpoints em mapas parkour!",
		help_weekly_quest_completions = "Missões completadas em amarelo mostram o número total de missões semanais completadas.",
		help_daily_quest_completions = "Missões completadas em vermelho mostram o número total de missões diárias completadas.",
		help_weekly_quest_streak = "Sequência de missões em amarelo mostra o número atual de semanas consecutivas com uma missão semanal completada.",
		help_daily_quest_streak = "Sequência de missões em vermelho mostra o número atual de dias consecutivos com uma missão diária completada.",
		help_badge_1 = "Este jogador já foi um membro da staff do #parkour no passado.",
		help_badge_2 = "Este jogador está ou já esteve na página 1 do ranking global.",
		help_badge_3 = "Este jogador está ou já esteve na página 2 do ranking global.",
		help_badge_4 = "Este jogador está ou já esteve na página 3 do ranking global.",
		help_badge_5 = "Este jogador está ou já esteve na página 4 do ranking global.",
		help_badge_6 = "Este jogador está ou já esteve na página 5 do ranking global.",
		help_badge_7 = "Este jogador esteve no pódio no fim de um ranking semanal.",
		help_badge_8 = "Este jogador bateu um recorde de 30 mapas por hora.",
		help_badge_9 = "Este jogador bateu um recorde de 35 mapas por hora.",
		help_badge_10 = "Este jogador bateu um recorde de 40 mapas por hora.",
		help_badge_11 = "Este jogador bateu um recorde de 45 mapas por hora.",
		help_badge_12 = "Este jogador bateu um recorde de 50 mapas por hora.",
		help_badge_13 = "Este jogador bateu um recorde de 55 mapas por hora.",
		help_badge_14 = "Este jogador bateu um recorde de 60 mapas por hora.",
		help_badge_15 = "Este jogador bateu um recorde de 65 mapas por hora.",
		help_badge_16 = "Este jogador bateu um recorde de 70 mapas por hora.",
		help_badge_17 = "Este jogador verificou sua conta no servidor oficial do Parkour no Discord (digite <b>!discord</b>).",
		help_badge_18 = "Este jogador teve o tempo mais rápido em 1 mapa.",
		help_badge_19 = "Este jogador teve o tempo mais rápido em 5 mapas.",
		help_badge_20 = "Este jogador teve o tempo mais rápido em 10 mapas.",
		help_badge_21 = "Este jogador teve o tempo mais rápido em 15 mapas.",
		help_badge_22 = "Este jogador teve o tempo mais rápido em 20 mapas.",
		help_badge_23 = "Este jogador teve o tempo mais rápido em 25 mapas.",
		help_badge_24 = "Este jogador teve o tempo mais rápido em 30 mapas.",
		help_badge_25 = "Este jogador teve o tempo mais rápido em 35 mapas.",
		help_badge_26 = "Este jogador teve o tempo mais rápido em 40 mapas.",
		help_badge_27 = "Este jogador teve o tempo mais rápido em 45 mapas.",
		help_badge_28 = "Este jogador teve o tempo mais rápido em 50 mapas.",
		help_badge_29 = "Este jogador teve o tempo mais rápido em 55 mapas.",
		help_badge_30 = "Este jogador teve o tempo mais rápido em 60 mapas.",
		help_badge_31 = "Este jogador comprou essa medalha no Festival da Limonada.",
		help_badge_32 = "Este jogador comprou essa medalha no evento de Halloween.",
		make_public = "tornar público",
		make_private = "tornar privado",
		moderators = "Moderadores",
		mappers = "Mappers",
		managers = "Gerentes",
		administrators = "Administradores",
		close = "Fechar",
		cant_load_bot_profile = "<v>[#] <r>Você não pode ver o perfil deste bot já que o #parkour utiliza-o internamente para funcionar devidamente.",
		cant_load_profile = "<v>[#] <r>O jogador <b>%s</b> parece estar offline ou não existe.",
		like_map = "Você gosta deste mapa?",
		yes = "Sim",
		no = "Não",
		idk = "Não sei",
		vote_map = "<font color='#ffffff' size='13'><b>Você gosta deste mapa? <font size='14'><a href='event:mapPollYes'><PT>Sim</a> <a href='event:mapPollidk'><N>Não sei</a> <a href='event:mapPollNo'><R>Não</a>",
		unknown = "Desconhecido",
		hidden_player = "Jogador anônimo",
		powers = "Poderes",
		press = "<vp>Aperte %s",
		click = "<vp>Use click",
		ranking_pos = "Rank #%s",
		completed_maps = "<p align='center'><BV><B>Mapas completados: %s</B></p></BV>",
		leaderboard = "Ranking",
		position = "<V><p align='center'>Posição",
		username = "<V><p align='center'>Nome",
		community = "<V><p align='center'>Comunidade",
		completed = "<V><p align='center'>Mapas completados",
		overall_lb = "Geral",
		weekly_lb = "Semanal",
		new_lang = "<v>[#] <d>Idioma definido para Português",
		room = "Sala",
		time = "Tempo",
		coins = "moedas",
		buy = "Comprar",
		sell = "vender",
		refund = "reembolso",
		refund_info = "<p align='right'><font size='10'><b><g>Reembolsar 70% das moedas usadas nos itens.",
		equip = "Equipe",
		equipped = "<font size = '10'>Equipado</font>",
		saving = "<p align='right'>Salvando...",
		new_image = "<J>Sua aparência mudou. Você pode voltar ao normal escrevendo !image",
		smol_best = "<j>Novo líder da sala smol: %s com %s mapas completados!",
		event = "Evento",
		settings = "Configurações",
		npc_thanks = "<j>Obrigado!",
	
		-- Power names
		balloon = "Balão",
		masterBalloon = "Balão II",
		bubble = "Balão III",
		fly = "Voar",
		snowball = "Bola de Neve",
		speed = "Velocidade",
		teleport = "Teleporte",
		smallbox = "Caixa Pequena",
		cloud = "Nuvem",
		rip = "Lápide",
		choco = "Choco-tábua",
		bigBox = "Caixa grande",
		trampoline = "Trampolim",
		toilet = "Vaso Sanitário",
		pig = "Leitão",
		sink = "Pia",
		bathtub = "Banheira",
		campfire = "Fogueira",
		chair = "Cadeira",
		link = "Alma gêmea",
		shop_power = "Poder da loja",
		ladder = "Escada",
	}
	translations.pt = translations.br
	--[[ End of file translations/parkour/br.lua ]]--
	--[[ File translations/parkour/cn.lua ]]--
	translations.cn = {
		name = "cn",
		fullname = "中文",
	
		-- Error messages
		corrupt_map = "<r>地圖崩壞。正在載入另一張。",
		corrupt_map_no_perm = "<r>[錯誤] <n>這張地圖是非保護地圖。",
		corrupt_map_hole = "<r>[錯誤] <n>Parkour 地圖不可以放置鼠洞。",
		corrupt_map_vanilla = "<r>[錯誤] <n>無法取得此地圖的資訊。",
		corrupt_map_mouse_start = "<r>[錯誤] <n>此地圖需要有起始位置 (小鼠出生點)。",
		corrupt_map_needing_chair = "<r>[錯誤] <n>地圖需要包括終點椅子。",
		corrupt_map_missing_checkpoints = "<r>[錯誤] <n>地圖需要有最少一個重生點 (黃色釘子)。",
		corrupt_data = "<r>不幸地, 你的資料崩壞了而被重置了。",
		min_players = "<r>房間裡需要至少4名玩家才可以保存資料。 <bl>[%s/%s]",
		tribe_house = "<r>在部落之家遊玩的資料不會被儲存。",
		invalid_syntax = "<r>無效的格式。",
		code_error = "<r>發生了錯誤: <bl>%s-%s-%s %s",
		emergency_mode = "<r>正在啟動緊急終止模式, 新玩家無法加入遊戲。請前往另一個　#parkour 房間。",
		leaderboard_not_loaded = "<r>排行榜沒被加載。請稍後片刻。",
		npc_already_have = "<r>你已經擁有了。",
		max_power_keys = "<v>[#] <r>你只可以在同一個按鍵使用最多 %s 個能力。",
		room_name_length = "<ROSE><b>[錯誤]</b> 房間名字超過了上限 <b>45</b> 個字元。請使用更短的名字。",
		bad_outfit = "<r>你穿著的裝扮中有不能在 parkour 使用的飾物/皮毛。",
		insufficient_coins = "<v>[#] <r>你沒有足夠的金幣。",
		insufficient_event_coins = "<r>呃, 有東西掉了。你要檢查一下背包嗎?",
	
		-- Help window
		help = "幫助",
		staff = "職員",
		rules = "規則",
		tab_misc = "其他",
		tab_ban = "封禁",
		contribute = "貢獻",
		changelog = "新聞",
		help_help = "<p align = 'center'><font size = '14'>歡迎來到 <T>#parkour!</T></font></p>\n<font size = '12'><p align='center'><J>你的目標是到達所有重生點直到完成地圖。</J></p>\n\n<N>• 按 <O>O</O>鍵, 輸入 <O>!op</O> 或是點擊右上方的 <O>齒輪</O> 來開啟 <T>選項目錄</T>。\n• 按 <O>P</O> 鍵或是點擊右上方的 <O>拳頭標誌</O> 來開啟 <T>能力目錄</T>。\n• 按 <O>L</O> 鍵或是輸入 <O>!lb</O> 來開啟 <T>排行榜</T>。\n• 按 <O>M</O> 鍵或是 <O>刪除</O> 鍵來 <T>自殺</T>, 你可以在 <J>選項</J> 目錄中激活按鍵。\n• 要知道更多關於我們 <O>職員</O> 的資訊以及 <O>parkour 的規則</O>, 可點擊 <T>職員</T> 及 <T>規則</T> 的分頁查看。\n• 點擊 <a href='event:discord'><o>這裡</o></a> 來取得 discord 邀請連結及 <a href='event:map_submission'><o>這裡</o></a> 來得到提交地圖的論壇連結。\n• 當你想滾動頁面可使用 <o>上</o> 鍵及 <o>下</o> 鍵。\n\n<p align = 'center'><font size = '13'><T>貢獻現在是開放的! 點擊 <O>貢獻</O> 分頁來了解更多!</T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>免責聲明: Parkour 的職員並不是 Transformice 職員而且在遊戲裡沒有任何權力, 只負責這小遊戲的規管。</r>\nParkour 職員確保小遊戲減少錯誤而運作順暢, 而且可以在有需要時協助玩家。</font></p>\n你可以在聊天框輸入 <D>!staff</D> 來查看職員列表。\n\n<font color = '#E7342A'>工作人員:</font> 他們負責透過更新及修復滴漏洞來維護小遊戲。\n\n<font color = '#D0A9F0'>小隊主管:</font> 他們會觀察管理團隊及地圖團隊, 確保他們在工作上的表現。他們也負責招募新成員加入職員團隊中。\n\n<font color = '#FFAAAA'>管理員:</font> 他們負責執行小遊戲裡的規則以及處分違反規則的玩家。\n\n<font color = '#25C059'>地圖管理員:</font> 他們負責審核, 新增, 以及移除小遊戲裡的地圖來確保你可以享受遊戲過程。",
		help_rules = "<font size='+2'><B><J>所有適用於 Transformice 的條款及規範都適用於 #parkour</J></B></font>\n\n如果你看到任何人違反了這些規則, 請在房間聊天框裡輸入 <R>!report</R> 或是該名玩家已經不在房間裡就使用 <R>!report (名字#編號) [原因]</R>。\n\n如果你有惡作劇的影像證據, 你可以上載到parkour <font color='#5865f2'><a href='event:discord'>discord 伺服器</a></font> 裡的 report-players 頻道。 (因為有編輯的可能, 我們不接受截圖)\n\n<b>任何關於聊天室的舉報 (侮辱/不雅用詞) 需要向 <J>Transformice 管理員moderators</J>舉報。Parkour 職員並不是 Transformice 職員, 所以我們沒有能力處理聊天室相關的問題。</b>\n\n<R>惡作劇在 Transformice 是被允許的, 但是在 #parkour 小遊戲中是被禁止的\n請注意重複進行搗蛋行為會導致更長及更嚴厲的處分。</R>\n\n• 不可在 #parkour 房間中使用 <R>外掛, 漏洞</R>。\n• <R>使用 VPN 刷數據</R> 會被視為 <B>資源破解</B> 而不允許。\n<R><B>o任何人被發現違反以上規定會被馬上封禁。</B></R>\n\n再一次請注意, parkour 職員是義務性而且也有現實生活的考量。儘管他們在努力維持著這個小遊戲的樂趣, 現實生活還是優先於遊戲。請不要讓我們的職員難堪, 我們都是想在遊戲上得到快樂而已 :)",
		help_rules2 = "<FC><font size='+2'>惡作劇</font></FC>\n\n最常見的 <FC>惡作劇</FC> 就是當一名玩家有意圖地使用他的能力來妨礙另一名正在努力完成地圖的玩家進行遊戲。\n\n<FC>強制協助</FC> 是當一名玩家嘗試向另一名不想被協助的玩家施行強制的協助。通常不想被協助的玩家頭頂上都帶有紅線 (按 F 展示紅線)。<R>不論玩家帶有紅線與否, 你都不應該協助 (透過表情/動作) 表示不想被協助的玩家。</R> 要知道有一些玩家可能享受不用被協助地進行遊戲, 每一個人都有自己享受遊戲的方式。<VP>如果在同一個重生點上同時有著想被協助的玩家跟不想被協助的玩家, 你可以協助想要被協助的玩家。</VP>\n\n<FC>惡作劇報復</FC> 是當一名玩家決定報復另一名玩家先前的惡作劇而向他或其他人進行報復性的搗蛋行為。這種行為會讓你被封禁, 而且會讓 parkour 管理員更難找到原本的惡作劇玩家。請使用 !report 功能來舉報進行惡作劇的玩家而不是施展報復行為。\n\n<FC>友誼惡作劇</FC> 是當玩家偶發性跟他們的朋友互相進行惡作劇為樂。 <VP>這不是我們會處分玩家的理由, 除非此行為引致一名或多名朋友不滿而舉報。</VP> 請了解不是所有你的朋友都喜歡被捲入搗蛋行為之中。另外當你跟朋友在玩樂時請小心不要讓其他嘗試完成地圖的玩家被妨礙到。<R>連續地在玩樂時影響到其他人也可能使你被處分。</R>",
		help_rules3 = "<FC><font size='+2'>其他惡作劇</font></FC>\n\n<FC>任務/隨機放置</FC>: 如果你在進行使用能力的任務, 請注意使用能力的地點。不要在玩家頻繁經過的路段施放。有很多玩家也喜歡在換房的同時直接在終結的椅子上使用能力而沒有考慮到其他玩家可能差一點就到達椅子。<R>如果你被抓到重複施放而妨礙到其他玩家, 你可能會被處分。</R> 一個相對容易的折衷做法是去到地圖的邊緣施放, 讓物品因為超過邊長而直接消失。又或是, 你可以在地圖上找一個不會妨礙到其他人的地點施放。\n\n<FC>刷能力/能力惡作劇</FC>: 很多玩家享受刷出一堆能力或是在已完成地圖的玩家的頭上放一堆物品。只要沒有擋到其他仍在完成地圖的玩家都是可接受的。連續地失誤而妨礙到其他玩家則會使你被處分。正如上面說過, 請找一個完全不會影響到其他玩家的位置進行, 或是小心地避開未完成地圖的玩家。",
		help_rules4 = "<FC><font size='+2'>外掛</font></FC>\n如果你看到任何人在開外掛, 請使用 /report 指令向 Transformice 職員舉報, 也同時使用 !report 讓我們確保他們也會在 #parkour 中被處分。<R>外掛會導致帳號在小遊戲中被永久封禁。</R>\n\n<FC><font size='+2'>濫用漏洞</font></FC>\n具意圖地進行此等行為來損害小遊戲或其他玩家, 或使自身得到利益會根據嚴重性進行處分。這包括任何損害小遊戲的完整性或是使用非自然遊戲物理地繞過地圖中某些障礙物。<VP>使用捷徑或不同方式繞過重生點, 只要不是濫用漏洞而且是使用遊戲中的物理則是可接受的。</VP>如果你發現了會讓遊戲產生問題的漏洞, 請馬上向職員提出。<R>不要向其他玩家透露如何重現漏洞。</R>\n\n<FC><font size='+2'>VPN 刷數據</font></FC>\n現在很多人都使用 VPN 來安全地瀏覽網絡及進行遊戲。如果你被抓到使用 VPN 來刷取數據或是作不公平的用途, 你會被嚴厲處分。這是我們絕不退讓的事情而你也可能會因此在小遊戲中被永久封禁。請注意如果你跟使用 VPN 的某玩家一起玩而讓房間充填人數啟動數據紀錄模式, 你也 <i>大概率</i> 會被處分。\n<R>外掛及濫用漏洞及VPN 刷數據不止是違反 Transformice 規則, 也當然違反了 #parkour 遊戲規定。</R>",
		help_rules5 = "<FC><font size='+2'>處分上訴</font></FC>\n\n如果你認為自己被錯誤處分, 你可以在 discord 上聯繫我們的職員團隊並創建上訴票。上訴票及個案都會被團隊檢查商討, 通常會在 24 小時內回覆所以請耐心等待。請注意基於管理員的空閒, 上訴過程可能需時更短也可能更久。\n\n<FC><font size='+2'>逃避處分及黑名單(BoS)</font></FC>\n\n如果發現你使用別的帳號來逃避原本因為使用外掛及其他因 VPN 而被封禁的帳號, 會導致即時的永久封禁。\n至於逃避因惡作劇而被處分的情況則相對沒那麼嚴格。如果你沒有再次引起其他問題, 我們不會處分你其他的帳號。但是如果你使用其他帳號再次惡作劇, 你的兩個/所有帳號都會被更嚴重地處分, 最後也可能會導致帳號在小遊戲中被永久封禁。 在此之後, 如果你仍然繼續挑戰及逃避處分, 你會被歸納在黑名單(BoS List) 中。",
		help_contribute = "<font size='14'>\n<p align='center'>Parkour 管理團隊喜愛開放原始碼是因為它能夠<t>協助社群</t>。 你可以在 <o><u><a href='event:github'>GitHub</a></u></o> <o>查看</o> 以及 <o>修改</o> 原始碼。\n\n維護這個小遊戲是 <t>義務性質</t>, 所以任何在 <t>編程</t>, <t>漏洞回饋</t>, <t>建議</t> 及 <t>地圖創作</t> 上提供的幫助將會是十分 <u>歡迎而且非常感激</u>。\n你可以在 <o><u><a href='event:discord'>Discord</a></u></o> 及/或 <o><u><a href='event:github'>GitHub</a></u></o> <vp>匯報漏洞</vp> 和 <vp>提供意見</vp>。\n你可以在我們的 <o><u><a href='event:map_submission'>論壇帖子</a></u></o> 中 <vp>提交你的地圖</vp>。\n\n維護 Parkour 不是很花費, 但也不完全是免費。我們希望你能夠在 <o><u><a href='event:donate'>這裡</a></u></o> <t>捐贈任何金額</t> 來支持我們。\n<u>所有捐款會用來改善這個小遊戲。</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>版本 2.15.0 - 1/12/2023</o></p>\n\n<font size='11'>• <font size='13'>新增了任務系統。 (按 <J><B>,</B></J> 開啟任務頁面。)\n\n<font size='11'>• <font size='13'>新增了一個隱藏所有快捷按鈕例如排行榜, 幫助, 商店等等的選項。\n\n<font size='11'>• <font size='13'>新增 <B><J>!cp [PlayerName#tag]</J></B> 指令用來設定某玩家的重生點作為自己現在的重生點。",
	
		-- Report Window
		report_window = "<p align='center'><font size='20'><R><b>Parkour 玩家舉報</b></R></font></p>\n請選擇一名玩家和舉報的原因。\n如果你想要提供像是影片證明這樣更詳細的資料, 你可以像這樣使用 <b>!report</b> 指令:\n<i><b>!report 玩家名稱#8787</b> trolling 玩家名稱#4646 youtu.be/dQw4w9WgXcQ</i>",
		report_troll = "惡作劇",
		report_troll_desc = "濫用 parkour 能力/物品來妨礙別人到達下一個重生點 (或是完成地圖)。",
		report_force = "強制協助",
		report_force_desc = "帶有目的且重複的 <r>在違反他人意願下</r> 使用 parkour 能力/物品來嘗試協助別人到達下一個重生點 (或是完成地圖)。\n<CH>如果有人頭上有紅線, 就代表他們不想要被協助。</CH>",
		report_hack = "外掛",
		report_hack_desc = "使用外部工具/程式得到不公平的優勢。\n<rose>而且, 你應該要使用 /report 指令向 Transformice 職員舉報。</rose>",
		report_bug = "濫用漏洞",
		report_bug_desc = "使用漏洞得到不公平的優勢。",
		report_send = "<r><b>送出舉報</b>",
		report_reason = "<r><b>原因:</b> <n>",
		report_room = "<r><b>房間:</b> <n>",
	
		-- Congratulation messages
		reached_level = "<d>恭喜! 你已經到達重生點 <vp>%s</vp>。 (<t>%ss</t>)",
		finished = "<d><o>%s</o> 在 <vp>%s</vp> 秒內完成了地圖, <fc>恭喜!",
		unlocked_power = "<ce><d>%s</d> 解鎖了 <vp>%s</vp> 能力。",
		unlocked_skin = "<ce><d>%s</d> 解鎖了 <vp>%s</vp> 能力的新外觀。",
	
		-- Information messages
		mod_apps = "<j>Parkour 管理員申請現正開放! 請查看這連結: <rose>%s",
		mapper_apps = "<j>Parkour 地圖管理員申請現正開放! 加入我們的 discord 伺服器查看詳情: <rose>%s",
		staff_power = "<r>Parkour 職員 <b>不會</b> 擁有任何在 #parkour 房間以外的權力。",
		donate = "<vp>如果你想為此小遊戲捐款，請輸入<b>!donate</b>！",
		paused_events = "<cep><b>[警告!]</b> <n>小遊戲已達到最高流量限制而被暫停了。",
		resumed_events = "<n2>小遊戲已繼續啟用。",
		welcome = "<n>歡迎來到 <t>#parkour</t>!",
		module_update = "<r><b>[警告!]</b> <n>小遊戲將會在 <d>%02d:%02d</d> 後更新。",
		leaderboard_loaded = "<j>排行榜已載入。請按 L 鍵打開它。",
		shop_loaded = "<j>商店物品已載入。",
		kill_minutes = "<R>你的能力已經被禁止在 %s 分鐘內再次使用。",
		permbanned = "<r>你已經在 #parkour 被永久封禁。",
		tempbanned = "<r>你已經在 #parkour 被封禁了 %s 分鐘。",
		forum_topic = "<rose>更多關於這個小遊戲的資訊可以查看: %s",
		report = "<j>想要舉報 parkour 玩家? 使用 <t><b>!report 玩家名字#0000 [原因]</b></t>",
		killed = "<v>[#] <r>因為你違反了 parkour 規則, 你現在被禁止在 %s 分鐘內使用你的能力。持續違反規則會導致被封禁遊玩此小遊戲。請按 <b>H鍵</b> 查看規則。",
		mapper_event = "<CE><B>Parkour地圖製作大賽 2024:</B>\n<n>在比賽中向我們展示你的製圖創意以贏得 <D>奶酪幣<n> 及 <pt>parkour 金幣<n>!\n<R>提交地圖的期限至 <B>1月 31日, 2024</B>.\n<PS>更多資訊, 可查看: %s",
		cmd_usage_report = "<j>用法: <bl>!report [玩家#1234] [原因]",
		reported_not_here = "<bl>你舉報的玩家需要跟你在同一個房間裡。",
		reported_invalid = "<bl>這個玩家不能被舉報。",
		reason_too_short = "<bl>舉報的原因太短了。",
		report_done = "<j>謝謝你的舉報。",
		report_responded = "<v>Parkour 管理員正在處理你的舉報。",
		report_chat = "<r>聊天室有關的問題 (刷屏, 侮辱等等) 是由 Transformice 職員處理。 請另外使用 /report 指令。",
		report_tfm = "<r>你的舉報是我們負責範圍以外的。請直接使用 /report 使 Transformice 職員能夠處理。",
		report_invalid = "<r>無效的舉報原因。",
		nohelp = "<r>你現在已經展示了紅線, 這是向其他人表示不想要被協助。可以再按 <v>F</v> 鍵取消。",
		quest_map = "<ch>這正是你要完成的任務地圖 @%s !",
		powers_disabled = "<r>能力不能在這個房間裡使用。",
		powers_enabled = "<vp>可以再次使用能力了。",
		review_enabled = "<v>[#] <d>檢查模式開啟了。",
		review_disabled = "<v>[#] <d>檢查模式關閉了。",
		verify_sent = "<v>[#] <j>Discord 認證已發出。",
		claim_done = "<v>[#] <j>你成功領取了兌換代碼的獎勵。",
		npc_sell_power = "<v>這個自定義能力特價發售中!",
		npc_sell_badge = "<v>給我帶來這種貨幣就可以得到這個徽章!",
		npc_sell_skin = "<v>你想要這個外觀嗎? 給我帶來這種貨幣吧。",
		npc_sell_skin_sale = "<v>這個外觀特價發售中!",
		golem_around = "<CH>有人使用了哥林石人的力量, 你可以按 <V>空格<CH> 鍵得到幫助!",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>所以要開始倒數了...",
		easter_egg_1 = "<ch>剩下時間少於 24 小時!",
		easter_egg_2 = "<ch>哇, 你挺早的! 你是不是太興奮了?",
		easter_egg_3 = "<ch>一個驚喜在等待你...",
		easter_egg_4 = "<ch>你知道接下來將會發生什麼...?",
		easter_egg_5 = "<ch>時間滴答滴答在過著...",
		easter_egg_6 = "<ch>驚喜快要到了!",
		easter_egg_7 = "<ch>派對很快要開始...",
		easter_egg_8 = "<ch>查看你的時鐘, 是時候了嗎?",
		easter_egg_9 = "<ch>注意, 時間在一直走...",
		easter_egg_10 = "<ch>坐下來放鬆一下, 馬上就到明天了!",
		easter_egg_11 = "<ch>一起早點到床上, 會使時間過得更快!",
		easter_egg_12 = "<ch>最重要是耐心",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
		anniversary = "<bv>下星期 (法國時間) 將會是雙倍 parkour 金幣周, 而且可以使用所有能力來慶祝 parkour 生日!",
		anniversary_start = "<rose>現在是 PARKOUR 生日周! 可以得到雙倍 parkour 金幣還有所有能力都已經啟用。 謝謝支持遊玩這個小遊戲!",
		anniversary_end = "<rose>Parkour 生日周已完結。謝謝你們支持遊玩這個小遊戲!",
	
		-- Records
		records_enabled = "<v>[#] <d>記錄模式已在這房間啟用。數據不會被記錄而且不能使用能力!\n你可以在這裡查看更多關於記錄模式的資訊: <b>%s</b>",
		records_admin = "<v>[#] <d>你是這房間的管理員。你可以使用以下指令 <b>!map</b>, <b>!setcp</b>, <b>!pw</b> and <b>!time</b>。",
		records_completed = "<v>[#] <d>你已經完成了地圖! 如果你想重新嘗試, 可輸入 <b>!redo</b>。",
		records_submit = "<v>[#] <d>哇! 看來你達成了房間裡最快的通關時間。如果你希望提交你的記錄, 可輸入 <b>!submit</b>。",
		records_invalid_map = "<v>[#] <r>看來這張地圖並不在 parkour 的循環裡... 你不能提交這地圖的記錄!",
		records_not_fastest = "<v>[#] <r>看來你並不是房間裡最快通關的玩家...",
		records_already_submitted = "<v>[#] <r>你已經提交了這地圖的通關時間記錄!",
		records_submitted = "<v>[#] <d>你在地圖 <b>%s</b> 的時間記錄已被提交。",
	
		-- Quests
		daily_q = "每日",
		weekly_q = "每週",
		milestone_q = "榮譽",
		daily_quests = "<p align='center'><font size='20'><B><D>日常任務</D></B></font>",
		weekly_quests = "<p align='center'><font size='20'><B><D>每週任務</D></B></font>",
		milestone_quests = "<p align='center'><font size='20'><B><D>榮譽</D></B></font>",
		milestone_title_map = "完成 <B><D>%s/%s</D></B> 輪地圖後解鎖稱號 <vp>%s</vp>。",
		milestone_title_cp = "收集 <B><D>%s/%s</D></B> 個重生點後解鎖稱號 <vp>%s</vp>。",
		milestone_1 = "下一關!",
		milestone_2 = "快按 M",
		milestone_3 = "小豬",
		quest_1 = "完成 <B><D>%s/%s</D></B> 張地圖。",
		quest_2 = "到達 <B><D>%s/%s</D></B> 次重生點。",
		quest_3 = "在任何地圖中以第一名完成地圖 <B><D>%s/%s</D></B> 次。",
		quest_4 = "在 <B><D>%s</D></B> 秒內完成一張地圖。",
		quest_5 = "完成地圖 <B><D>@%s</D></B>",
		quest_6 = "使用 <PT><b>%s</b></PT> 能力 <B><D>%s/%s</D></B> 次。",
		quest_7 = "完成 <B><D>%s/%s</D></B> 輪 <%s>%s</%s> 地圖。",
		quest_8 = "完成 <B><D>%s/%s</D></B> 輪包括 <vp>%s</vp> 的地圖。",
		quest_8_1 = "酸性地面",
		quest_8_2 = "重力水",
		quest_8_3 = "黏稠或冰滑效果",
		quest_9 = "以第一位或在 <vp><a href=\"event:room:nohelp\"><u>nohelp</u></a></vp> 房間中完成地圖 <B><D>@%s</D></B>。",
		quest_10 = "達成以下條件 <B><D>%s/%s</D></B> 次: 在完成 <%s>%s</%s> 地圖之前不可以死亡超過 <B><D>%s</D></B> 次。",
		quest_life_over = "<r>因為你已經在完成地圖前死了 %s 次, 你的任務在這個回合中失敗了。",
		next_reset = "<b><D>下一次重置:\n</b></D>%s",
		quest_completed = "<b><D>恭喜!</D></b> \n你已經完成了一項%s任務!",
		quest_reset = "<V>[#]</V> <O>你的%s任務已經被重置了。</O>",
		quest_daily_streak = "<V>[#]</V> <O>你已經連續解決任務 %s 天了。</O>",
		quest_weekly_streak = "<V>[#]</V> <O>你已經連續解決每週任務 %s 週了。</O>",
		quest_daily_streak_reset = "<V>[#]</V> <O>你的連續解決任務天數已經中斷掉了。</O>",
		quest_weekly_streak_reset = "<V>[#]</V> <O>你的連續解決任務週數已經中斷掉了。</O>",
	
		-- Christmas
		find_gift1 = "<ch>聖誕老人來了! 在地圖中找尋聖誕禮物然後打開看看有什麼驚喜吧!",
		find_gift2 = "<ch>聖誕鈴聲滿路上! 有一個聖誕禮物神奇地出現在地圖上了 - 找尋它吧!",
		find_gift3 = "<ch>呵, 呵, 呵! 聖誕老人的小助手在現在的地圖中留下了一個禮物給你找尋!",
		find_gift4 = "<ch>空氣中充滿著濃厚的聖誕氣氛! 找出在這地圖中隱藏著的禮物吧!",
		find_gift5 = "<ch>聖誕跑酷快樂! 小精靈們給你藏起了一份禮物。你能找到它嗎?",
		found_gift1 = "<ch>好耶! <J>%s</J> 打開了禮物而且在裡面找到了 <J>%s</J> 枚金幣!",
		found_gift2 = "<ch>好耶, <J>%s</J>! 你剛剛從聖誕老人神奇的禮物中得到了 <J>%s</J> 枚金光閃閃的金幣!",
		found_gift3 = "<ch>是 <J>%s</J> 的勝利! 感謝聖誕老人, 他獲得了更富有的 <J>%s</J> 枚金幣!",
		found_gift4 = "<ch>恭喜 <J>%s</J> 得到了 <J>%s</J> 枚金幣! 聖誕氣氛更濃烈了!",
		found_gift5 = "<ch>聖誕老人的禮物賜給了 <J>%s</J> <J>%s</J> 枚非常吸引的金幣!",
		christmas_village = "<ROSE>你可以到 <b><u>/room #parkour0village</u></b> 使用禮物交換成獨特的獎品!",
	
		-- Halloween
		halloween_msg_1 = "<CE>兩個世界之間的帷幕正在顫抖著... <B>神秘的物質</B> 出現了!",
		halloween_msg_2 = "<J>一陣寒冷刺骨的低語在空氣中傳播開來... 在 <B>黑暗材料</B> 消失前收集他們。",
		halloween_msg_3 = "<CE>混沌的影子 — 在發亮的痕跡會展示隱藏在暗夜中的秘密。",
		halloween_msg_4 = "<J>飢餓的藥鍋! 在混亂開始前找到 <B>被遺忘的試劑</B>。",
		halloween_msg_5 = "<CE>血月愈來愈紅... <B>迷人的殘骸</B> 正在大地甦醒過來。",
		halloween_collect_hint = "<ROSE>收集物品然後到 <b><u>/room #parkour0cauldron</u></b> 熬煮出藥水!",
		halloween_cauldron_hint = "<ROSE>你可以到 <b><u>/room #parkour0village</u></b> 使用藥水交換成獨特的獎勵!",
		halloween_ready = "準備好了",
		halloween_cancel = "取消",
		halloween_npc_1 = "小心看路.. 我的水晶會盯著你",
		halloween_npc_2 = "甜蜜還是致命? 猜錯你就知道了。",
		halloween_npc_3 = "噓... 當我說話的時候就連鬼也安靜下來。",
		halloween_npc_4 = "已經被我的網抓住了? 我就知道。",
		halloween_npc_5 = "你看起來還沒死。不用擔心... 命不久矣了。",
		halloween_npc_6 = "蝙蝠已經告訴我你的名了。我叫他們忘了。",
		halloween_npc_7 = "徽章會隨時間暗淡, 但後悔不會。",
		halloween_npc_8 = "<O>不要動! 我正在感受你的靈氣。嗯... 真嗆喉嚨真失策。",
		halloween_npc_9 = "<O>我曾經施法過一次。屏幕閃爍了好幾個小時。可怕的力量。",
		halloween_npc_10 = "<O>我昨天變隱形了。所有人都忽略了我... 證明那有用。",
		halloween_npc_11 = "<O>你想要看真正的魔術嗎? 閉起眼睛... 看那邊。很恐怖, 不是嗎?",
		halloween_npc_12 = "<O>我不用睡覺。夢會自己跑來找我的意見。",
		halloween_npc_13 = "<O>我的藥鍋曾經試過離開我。我詛咒他留下。這是我最快樂的婚姻。",
		halloween_npc_14 = "<O>安靜! 我正在集中我的能量… 主要是讓他變得更使人難忘。",
		halloween_npc_15 = "<O>這些靈覺得我力量很強。那些鄰居覺得我很麻煩。",
		halloween_npc_16 = "<O>我可以把你變成蟾蜍… 但我已經向最後一隻說過我會就此作罷。",
		halloween_bone = "<N>骨頭</N>",
		halloween_spider_silk = "<N>蜘蛛絲</N>",
		halloween_bat_wing = "<PT>蝙蝠翅膀</PT>",
		halloween_ghost_dust = "<PT>鬼魅塵埃</PT>",
		halloween_pumpkin_seed = "<FC>南瓜種子</FC>",
		halloween_crystal_shard = "<FC>水晶碎片</FC>",
		halloween_potion = "藥水",
		halloween_found_material = "<BL>你找到了</BL> %s!",
		halloween_cauldron_ritual_begin = "<VP>儀式開始了... 向藥鍋獻上你的誠意吧。",
		halloween_cauldron_ritual_end = "<VP>儀式結束了。藥鍋回歸沉靜了。",
		halloween_cauldron_no_offerings = "<R>藥鍋發出嘶嘶聲 — 沒有創造出任何東西。",
		halloween_cauldron_fizzles = "<R>混合物失敗了。藥鍋拒絕了你放進去的物品。",
		halloween_cauldron_complete = "<VP>儀式完成了! <B>%s</B> 隻小鼠同心合力, 藥鍋現在溢出了 <B>%s</B> 個迷人的藥水!",
		halloween_cauldron_reward = "<BV>藥鍋獎勵了你 <B>%s</B> 個藥水, 基於你對儀式投放的 <B>%s%%</B> 誠意!",
		halloween_cauldron_top_contributor = "<ROSE>#%s - <B>%s</B> 全身貢獻給儀式, 投入了 <B>%s%%</B> 誠意而得到了 <B>%s</B> 個閃閃發亮的藥水!",
		halloween_deposits_disabled = "<R>儀式快要完結了 — 現在不再接受貢獻!",
		halloween_all_deposits_cleared = "<VP>已撤回全部貢獻物!",
		halloween_all_materials_selected = "<VP>儀式中所有可用的物品已經準備好!",
		halloween_deposits_disabled_ui = "不接受",
		halloween_no_deposits_to_clear = "<R>你沒有可撤回的物品!",
		halloween_no_materials_available = "<R>你沒有任何可以在儀式中使用的物品!",
		halloween_add_all = "全部加入",
		halloween_remove_all = "全部移除",
		halloween_ritual = "儀式",
		halloween_distribution = "分佈",
		halloween_cauldron_need_players = "<R>開始儀式需要最少 4 人!",
		halloween_cauldron_cancelled = "<R>因為人數不足儀式已經被取消了!",
		halloween_insufficient_materials = "<R>你沒有足夠的物品製作藥水。",
		halloween_potion_limit_reached = "<R>你已經達到了藥水上限! 你不能再加更多的物品到藥鍋裡了。",
		halloween_materials_limited = "<ROSE>你的物品已經被調整成給出 <B>%s</B> 個藥水。多出的物品會保留在你的物品欄裡。 ",
	
		-- Lemonade
		lemonade_welcome = "<j>歡迎來到檸檬氣泡水慶典! 準備好了涼爽一夏嗎? 收集材料, 找出如何製作檸檬氣泡水, 然後得到豐富的獎品吧!",
		lemonade_ice = "<ch>你感覺到涼意嗎? 看來有些冰塊躲起來了! 是時候抓緊涼快讓你的檸檬氣泡水更清新!",
		lemonade_sugar = "<ch>讓東西更甜蜜美好聽起來如何? 來吧, 一起找點方糖!",
		lemonade_lemon = "<ch>黃色警報! 有一顆檸檬從籃子裡大逃脫了! 快點 — 沒了他的話, 檸檬氣泡水就不是那回事了!",
		lemonade_water = "<ch>水 — 檸檬氣泡水裡不可缺少的英雄 — 他不見了。找到他然後讓檸檬氣泡水活過來吧!",
		lemonade_badge = "呼, 這裡是真的熱。如果你可以帶來 40 杯檸檬氣泡水, 徽章就送給你!",
		lemonade_rip = "給我 30 杯檸檬氣泡水我就會交出這個墓碑造型!",
		lemonade_balloon = "喂那邊的! 想要氣球嗎? 那就給我 10 杯檸檬氣泡水!",
		lemonade_cloud = "這團雲看起來不像是要下雨的樣子。想要嗎? 那就給我 20 杯檸檬氣泡水!",
		lemonade_found = "<v>[#] <j>真甜! 距離泡出完美的檸檬氣泡水又接近一步了!",
		lemonade_toomuch = "<v>[#] <r>你為了檸檬氣泡水已經收集了太多這個材料了。試試先消耗一點?",
		lemonade_toomuch_lemonade = "<v>[#] <r>你已經達到你可以攜帶的檸檬氣泡水上限。",
		lemonade_craft_hint = "<ROSE>收集材料然後到 <b><u>/room #parkour0lemonade</u></b> 泡出檸檬氣泡水吧!",
		lemonade_reward_hint = "<ROSE>你可以到 <b><u>/room #parkour0village</u></b> 用檸檬氣泡水交換成獨特的獎品!",
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>你正在掛機模式</b></bv>\n隨意移動來復活</font>\n\n<font size='30'><u><t>提示:</t></u></font>\n\n<font size='15'><r>玩家頭上的紅線表示他們不想被協助!\n在parkour惡作劇/阻礙其他玩家通關是不被允許的!<d>\n加入我們的 <cep><a href='event:discord'>discord 伺服器</a></cep>!\n想在編程上貢獻? 查看 <cep><a href='event:github'>github 編程庫</a></cep> 吧。\n你有好的地圖想提交嗎? 在我們的 <cep><ahref='event:map_submission'>地圖提交帖子</a></cep> 上留言吧。\n查看我們的 <cep><a href='event:forum'>官方帖子</a></cep> 來得到更多資訊!\n透過 <cep><a href='event:donate'>捐款</a></cep> 支持我們吧!",
		options = "<p align='center'><font size='20'>Parkour 選項</font></p>\n\n使用 <b>QWERTY</b> 鍵盤 (使用<b>AZERTY</b>請關閉此項)\n\n使用快捷鍵 <J><a href='event:keyboardmort:'><u><b>%s</b></u></a></J> 來 <b>自殺</b> (使用<b>DEL</b>請關閉此項)\n\n顯示你的能力緩衝時間\n\n展示介面按鈕\n\n歡迎訊息\n\n顯示完成地圖的公告\n\n顯示不用被幫助的標示\n\n隱藏所有快捷按鈕 (排行榜, 幫助, 商店等等。)",
		cooldown = "<v>[#] <r>請等候幾秒再重新嘗試。",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><b>QWERTY</b> 鍵盤\n\n<b>隱藏</b> 地圖通過數\n\n使用 <b>預設鍵</b>",
		unlock_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>完成 <v>%s</v> 張地圖<font size='5'>\n\n</font>來解鎖<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>完成 <v>%s</v> 張地圖<font size='5'>\n\n</font>來升級到<font size='5'>\n\n</font><v>%s</v>",
		unlock_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>階級 <v>%s</v><font size='5'>\n\n</font>來解鎖<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>階級 <v>%s</v><font size='5'>\n\n</font>來升級到<font size='5'>\n\n</font><v>%s</v>",
		maps_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>完成地圖數",
		overall_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>整體排行榜",
		weekly_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>每周排行榜",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>徽章 (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>玩家的地圖通過數已設定為私人。 <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\n整體排行榜名次: <b><v>%s</v></b>\n\n每周排行榜名次: <b><v>%s</v></b>\n\n%s%s",
		map_count = "地圖通過數: <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		title_count = "<b><j>«!»</j></b> 完成地圖次數: <b><a href='event:_help:map_count_title'><v>%s</v></a></b>\n\n<b><j>«!»</j></b> 到達重生點次數: <b><a href='event:_help:checkpoint_count_title'><v>%s</v></a></b>",
		tribe_house_review = "<j>部落成員可以在這裡使用指令 !review 啟用檢查模式。",
		quest_stats = "\n\n任務完成次數: <b><a href='event:_help:weekly_quest_completions'><j>%s</j></a> / <a href='event:_help:daily_quest_completions'><r>%s</r></a></b>\n\n任務完成連續次數: <b><a href='event:_help:weekly_quest_streak'><j>%s</j></a> / <a href='event:_help:daily_quest_streak'><r>%s</r></a></b>",
		help_badge = "徽章是玩家可以得到的成就。點擊它們查看介紹。",
		help_private_maps = "這玩家不想公開分享他的地圖通過數! 你也可以在個人資料中設定隱藏。",
		help_yellow_maps = "黃色標示的地圖是這周完成了的地圖。",
		help_red_maps = "紅色標示的地圖是過去一小時內完成了的地圖。",
		help_map_count_title = "你可以透過完成 parkour 地圖獲得 <b>Transformice</b> 稱號!",
		help_checkpoint_count_title = "你可以透過到達 parkour 裡所有重生點獲得  <b>Transformice</b> 稱號!",
		help_weekly_quest_completions = "黃色的任務完成次數是表示完成每週任務的總次數。",
		help_daily_quest_completions = "紅色的任務完成次數是表示完成每日任務的總次數。",
		help_weekly_quest_streak = "黃色的任務完成連續次數是表示現在週任務的連續完成週數。",
		help_daily_quest_streak = "紅色的任務完成連續次數是表示現在每日任務的連續完成日數。",
		help_badge_1 = "這玩家曾經是parkour 的職員。",
		help_badge_2 = "這玩家是或曾經達成在整體排行榜的第 1 頁上。",
		help_badge_3 = "這玩家是或曾經達成在整體排行榜的第 2 頁以上。",
		help_badge_4 = "這玩家是或曾經達成在整體排行榜的第 3 頁以上。",
		help_badge_5 = "這玩家是或曾經達成在整體排行榜的第 4 頁以上。",
		help_badge_6 = "這玩家是或曾經達成在整體排行榜的第 5 頁以上。",
		help_badge_7 = "這玩家曾經在每周排行榜中得到前三名。",
		help_badge_8 = "這玩家達成了在一小時內通過 30 張地圖的記錄。",
		help_badge_9 = "這玩家達成了在一小時內通過 35 張地圖的記錄。",
		help_badge_10 = "這玩家達成了在一小時內通過 40 張地圖的記錄。",
		help_badge_11 = "這玩家達成了在一小時內通過 45 張地圖的記錄。",
		help_badge_12 = "這玩家達成了在一小時內通過 50 張地圖的記錄。",
		help_badge_13 = "這玩家達成了在一小時內通過 55 張地圖的記錄。",
		help_badge_17 = "這玩家已經在官方 parkour discord 伺服器上驗證了帳戶 (輸入 <b>!discord</b>)。",
		help_badge_18 = "這玩家以最快的時間完成了 1 張地圖。",
		help_badge_19 = "這玩家以最快的時間完成了 5 張地圖。",
		help_badge_20 = "這玩家以最快的時間完成了 10 張地圖。",
		help_badge_21 = "這玩家以最快的時間完成了 15 張地圖。",
		help_badge_22 = "這玩家以最快的時間完成了 20 張地圖。",
		help_badge_23 = "這玩家以最快的時間完成了 25 張地圖。",
		help_badge_24 = "這玩家以最快的時間完成了 30 張地圖。",
		help_badge_25 = "這玩家以最快的時間完成了 35 張地圖。",
		help_badge_26 = "這玩家以最快的時間完成了 40 張地圖。",
		help_badge_31 = "這玩家在 檸檬氣泡水慶典 中取得了這個徽章。",
		help_badge_32 = "這玩家在 萬聖節活動 中取得了這個徽章。",
		make_public = "設定為公開",
		make_private = "設定為私人",
		moderators = "管理員",
		mappers = "地圖管理員",
		managers = "小隊主管",
		administrators = "工作人員",
		close = "關閉",
		cant_load_bot_profile = "<v>[#] <r>你不能查看這機器人的個人資料因為 #parkour 利用它來進行內部運作。",
		cant_load_profile = "<v>[#] <r>玩家 <b>%s</b> 看來不在線或是不存在。",
		like_map = "你喜歡這地圖嗎?",
		yes = "是",
		no = "不是",
		idk = "我不知道",
		vote_map = "<font color='#ffffff' size='13'><b>你喜歡這地圖嗎? <font size='14'><a href='event:mapPollYes'><PT>是</a> <a href='event:mapPollidk'><N>我不知道</a> <a href='event:mapPollNo'><R>不是</a>",
		unknown = "不明物",
		hidden_player = "無名氐",
		powers = "能力",
		press = "<vp>按 %s",
		click = "<vp>左鍵點擊",
		ranking_pos = "排名 #%s",
		completed_maps = "<p align='center'><BV><B>完成的地圖數: %s</B></p></BV>",
		leaderboard = "排行榜",
		position = "<V><p align='center'>位置",
		username = "<V><p align='center'>用戶名",
		community = "<V><p align='center'>社區",
		completed = "<V><p align='center'>完成地圖數",
		overall_lb = "主要排名",
		weekly_lb = "每周排名",
		new_lang = "<v>[#] <d>語言已被更換成 繁體中文",
		room = "房間",
		time = "時間",
		coins = "金幣",
		buy = "買",
		sell = "賣出",
		refund = "退款",
		refund_info = "<p align='right'><font size='10'><b><g>退回已花費金幣的 70%。",
		equip = "裝備",
		equipped = "已裝備",
		saving = "<p align='right'>儲存中...",
		new_image = "<J>你的外表已經更換。你可以輸入 !image 回復正常樣子。",
		smol_best = "<j>新的 smol 模式房間首領: %s 有 %s 次地圖完成紀錄!",
		event = "活動",
		settings = "設定",
		npc_thanks = "<j>謝謝!",
	
		-- Power names
		balloon = "氣球",
		masterBalloon = "氣球 II",
		bubble = "氣球 III",
		fly = "飛行",
		snowball = "雪球",
		speed = "加速",
		teleport = "傳送",
		smallbox = "小箱子",
		cloud = "白雲",
		rip = "墓碑",
		choco = "巧克力棒",
		bigBox = "大箱子",
		trampoline = "彈床",
		toilet = "馬桶",
		pig = "豬",
		sink = "洗手盤",
		bathtub = "浴缸",
		campfire = "營火",
		chair = "椅子",
		link = "伴侣",
		shop_power = "自定義能力",
		ladder = "梯子",
	}
	translations.ch = translations.cn
	--[[ End of file translations/parkour/cn.lua ]]--
	--[[ File translations/parkour/en.lua ]]--
	translations.en = {
		name = "en",
		fullname = "English",
	
		-- Error messages
		corrupt_map = "<r>Corrupt map. Loading another.",
		corrupt_map_no_perm = "<r>[ERROR] <n>This map is not protected properly.",
		corrupt_map_hole = "<r>[ERROR] <n>Parkour maps cannot contain a mouse hole.",
		corrupt_map_vanilla = "<r>[ERROR] <n>Can not get information of this map.",
		corrupt_map_mouse_start = "<r>[ERROR] <n>This map needs to have a start position (mouse spawn point).",
		corrupt_map_needing_chair = "<r>[ERROR] <n>The map needs to have the end chair.",
		corrupt_map_missing_checkpoints = "<r>[ERROR] <n>The map needs to have at least one checkpoint (yellow nail).",
		corrupt_data = "<r>Unfortunately, your data was corrupt and has been reset.",
		min_players = "<r>To save your data, there must be at least 4 unique players in the room. <bl>[%s/%s]",
		tribe_house = "<r>Data will not be saved in tribehouses.",
		invalid_syntax = "<r>Invalid syntax.",
		code_error = "<r>An error appeared: <bl>%s-%s-%s %s",
		emergency_mode = "<r>Initiating emergency shutdown, no new players allowed. Please go to another #parkour room.",
		leaderboard_not_loaded = "<r>The leaderboard has not been loaded yet. Wait a minute.",
		npc_already_have = "<r>You already have this.",
		max_power_keys = "<v>[#] <r>You can only have at most %s powers in the same key.",
		room_name_length = "<ROSE><b>[ERROR]</b> The room name exceeds the allowed length of <b>45</b> characters. Please choose a shorter name.",
		bad_outfit = "<r>Spirit fur is disabled in #parkour because it affects everyone's game performance.",
		insufficient_coins = "<v>[#] <r>You don't have enough coins.",
		insufficient_event_coins = "<r>Hmm, something's off. Mind checking your bag again?",
	
		-- Help window
		help = "Help",
		staff = "Staff",
		rules = "Rules",
		tab_misc = "Misc",
		tab_ban = "Ban",
		contribute = "Contribute",
		changelog = "News",
		help_help = "<p align = 'center'><font size = '14'>Welcome to <T>#parkour!</T></font></p>\n<font size = '12'><p align='center'><J>Your goal is to reach all the checkpoints until you complete the map.</J></p>\n\n<N>• Press <O>O</O>, type <O>!op</O> or click the <O>configuration button</O> to open the <T>options menu</T>.\n• Press <O>P</O> or click the <O>hand icon</O> at the top-right to open the <T>powers menu</T>.\n• Press <O>L</O> or type <O>!lb</O> to open the <T>leaderboard</T>.\n• Press the <O>M</O> or <O>Delete</O> key to <T>/mort</T>, you can toggle the keys in the <J>Options</J> menu.\n• To know more about our <O>staff</O> and the <O>rules of parkour</O>, click on the <T>Staff</T> and <T>Rules</T> tab respectively.\n• Click <a href='event:discord'><o>here</o></a> to get the discord invite link and <a href='event:map_submission'><o>here</o></a> to get the map submission topic link.\n• Use <o>up</o> and <o>down</o> arrow keys when you need to scroll.\n\n<p align = 'center'><font size = '13'><T>Contributions are now open! For further details, click on the <O>Contribute</O> tab!</T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>DISCLAIMER: Parkour staff ARE NOT Transformice staff and DO NOT have any power in the game itself, only within the module.</r>\nParkour staff ensure that the module runs smoothly with minimal issues, and are always available to assist players whenever necessary.</font></p>\nYou can type <D>!staff</D> in the chat to see the staff list.\n\n<font color = '#E7342A'>Administrators:</font> They are responsible for maintaining the module itself by adding new updates and fixing bugs.\n\n<font color = '#D0A9F0'>Team Managers:</font> They oversee the Moderator and Mapper teams, making sure they are performing their jobs well. They are also responsible for recruiting new members to the staff team.\n\n<font color = '#FFAAAA'>Moderators:</font> They are responsible for enforcing the rules of the module and punishing individuals who do not follow them.\n\n<font color = '#25C059'>Mappers:</font> They are responsible for reviewing, adding, and removing maps within the module to ensure that you have an enjoyable gameplay.",
		help_rules = "<font size='+2'><B><J>All rules in the Transformice Terms and Conditions also apply to #parkour</J></B></font>\n\nIf you spot anyone breaking any of these rules, please type <R>!report</R> in room chat\nor <R>!report (User#tag) [reason]</R> if the player is no longer in the room.\n\nIf you have video evidence of trolling, you can upload it to the parkour <font color='#5865f2'><a href='event:discord'>discord</a></font> report-players channel. (screenshots cannot be accepted, as they can be altered)\n\n<b>Any chat related reports (Insults/Obscenity) need to be reported to <J>Transformice moderators.</J> Parkour staff are not part of Transformice staff, thus we do not have the tools to handle chat related issues</b>\n\n<R>The premise of trolling may be allowed in Transformice, but it is prohibited in the #parkour module\nNote that repeated trolling will lead to longer and more severe punishments.</R>\n\n• NO <R>hacks, glitches or bugs</R> are to be used in #parkour rooms\n• <R>VPN farming</R> will be considered an <B>exploit</B> and is not allowed.\n<R><B>Anyone caught breaking these rules will be immediately banned.</B></R>\n\nPlease, remember that parkour staff are volunteers and also have lives outside of the game. While they are doing their best to keep this module as enjoyable as possible, life always comes first. Don’t give our staff a hard time, we’re all here to have fun and play the game :)",
		help_rules2 = "<FC><font size='+2'>TROLLING</font></FC>\n\nThe most common form of <FC>Trolling</FC> is when a player uses their powers to intentionally block a player who is still trying to complete the map.\n\n<FC>Forcing Help</FC> is when a player tries to force help upon someone who does not want it. Typically players who do not want help will have a red line above their mouse (Press F to toggle this line). <R>Regardless if a player has a red line or not, you should never help a player who says or shows (by emotes / actions) that they do not want help.</R> Keep in mind that some people enjoy playing the module without any assistance, everyone likes to experience games differently. <VP>If there is anyone else who does want help at the same checkpoint as a player who does not want help, you are allowed to help the ones who want it.</VP>\n\n<FC>Revenge Trolling</FC> is when a player decides to troll another player who previously trolled them, or anyone else, in an act of revenge. Doing this could lead to you getting sanctioned, and makes it harder for moderators to catch the original aggressor. Instead of doing this, please use the !report feature to report players who are trolling.\n\n<FC>Friendly Trolling</FC> is when players partake in trolling their friends to have fun. <VP>This is NOT something we sanction players for unless it is requested by one or more of the friends who are being trolled.</VP> It is always good to keep in mind that your friends may not always want to be involved in these things. Please remember that when you are having fun with your friends, you should be careful to not get in the way of any other players that are trying to play the map. <R>Continuing to get in the way of others while trolling your friends for fun may also result in a sanction.</R>",
		help_rules3 = "<FC><font size='+2'>MISCELLANEOUS TROLLING</font></FC>\n\n<FC>Quests/Random Spawning</FC>: If you are trying to complete a powers quest, please be mindful of where you are spawning your powers. Do not sit and use powers in places where players are going to actively be passing through. Many players also like to switch rooms and spawn powers directly at the chair for a quest without thinking people may be reaching the end. <R>If you are caught repeatedly doing this while getting in the way of others still playing, you may be sanctioned.</R> An easy way to never get in the way of anyone is by going to the far side of the map so the power is immediately despawned. Otherwise, you could find a place in the map that won’t be in the way of any oncoming parkourers.\n\n<FC>Power Spamming/Shenanigans</FC>: Many players enjoy spamming their powers or spawning them on top of other players who have already finished the map. This is OK as long as you are not getting in the way of anyone still trying to complete the map. Continued failure to yield to oncoming parkourers will result in a sanction. Similar to the case above, please find a place where this tomfoolery won’t affect those who haven’t finished the map, or be mindful of where they are on the map so that you can spawn in a place that won’t block them.",
		help_rules4 = "<FC><font size='+2'>HACKING</font></FC>\nIf you see anyone hacking, please use the /report function to report it to Transformice staff, as well as !report so we can make sure they are properly sanctioned in the #parkour module also. <R>Hacking will result in an immediate permanent ban on the account.</R>\n\n<FC><font size='+2'>ABUSING BUGS</font></FC>\nIntentional use of unintended behaviour to harm the module or other players, or give an advantage to your gameplay will result in sanctions depending on the severity of the case. This includes things that can threaten the integrity of the module's ability to run and workarounds for certain obstacles in maps that are not passed by natural game mechanics. <VP>Taking shortcuts or different ways to get around a checkpoint than the intended way of the map is completely OK and not an example of bug abuse as long as you're using the natural game mechanics.</VP> If you happen to stumble upon a bug that causes issues with the module or gameplay, please report it to the staff immediately. <R>Do not tell others how to repeat these bugs.</R>\n\n<FC><font size='+2'>VPN FARMING</font></FC>\nMany people use a VPN to safely browse the web and play games these days. If you are caught using a VPN to farm maps or for malicious purposes, you will be heavily sanctioned. This is not something we are lenient with and may result in penalties on your player profile or a permanent ban from the module. Note that if you are playing with someone using a VPN to add extra mice to the count, that you are <i>likely</i> to receive punishment for this as well.\n<R>Hacking and Abusing Bugs and VPNs is not only against Transformice rules, but of course the #parkour module rules as well.</R>",
		help_rules5 = "<FC><font size='+2'>BAN APPEALS</font></FC>\n\nIf you believe you have been wrongfully sanctioned, you are able to reach out to our staff team on the discord by creating a ticket. Please be patient with this process as tickets are typically discussed amongst the team, but usually take no more than 24 hours to come to a conclusion. Note that the process could be shorter or longer depending on the situation and moderator availability.\n\n<FC><font size='+2'>BAN EVASION & BAN ON SIGHT (BoS)</font></FC>\n\nBan evasion for Hacking and bans related to VPNs will result in an immediate permanent ban if it is discovered you are the owner of an account banned for either of these reasons.\nBan evasion for trolling is more loosely moderated. If you are not causing any issues, there is no reason for a sanction to be placed on the alt(s). If you do decide to start trolling on alts as well, the main account as well as both/all alt accounts discovered to be owned by you will receive heavier sanctions, likely resulting in a permanent ban from the module. At this point, you would likely be put on a BoS (Ban on Sight) list, as long as you continue harassing and evading bans.",
		help_contribute = "<font size='14'>\n<p align='center'>The parkour management team loves open source code because it <t>helps the community</t>. You can <o>view</o> and <o>modify</o> the source code on <o><u><a href='event:github'>GitHub</a></u></o>.\n\nMaintaining the module is <t>strictly voluntary</t>, so any help regarding <t>code</t>, <t>bug reports</t>, <t>suggestions</t> and <t>creating maps</t> is always <u>welcome and appreciated</u>.\nYou can <vp>report bugs</vp> and <vp>give suggestions</vp> on <o><u><a href='event:discord'>Discord</a></u></o> and/or <o><u><a href='event:github'>GitHub</a></u></o>.\nYou can <vp>submit your maps</vp> in our <o><u><a href='event:map_submission'>Forum Thread</a></u></o>.\n\nMaintaining parkour is not expensive, but it is not free either. We'd love if you could help us by <t>donating any amount</t> <o><u><a href='event:donate'>here</a></u></o>.\n<u>All donations will go towards improving the module.</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>Version 2.15.0 - 1/12/2023</o></p>\n\n<font size='11'>• <font size='13'>Quest system implemented. (Press <J><B>,</B></J> to open the quest page.)\n\n<font size='11'>• <font size='13'>Added an option to disable hotkeys for all interfaces like leaderboard, help, shop etc.\n\n<font size='11'>• <font size='13'>Added the <B><J>!cp [PlayerName#tag]</J></B> command to set your current checkpoint as the specified player's checkpoint.",
	
		-- Report Window
		report_window = "<p align='center'><font size='20'><R><b>Parkour Player Report</b></R></font></p>\nPlease, choose a player and the reason for your report.\nIf you want to provide more details like video evidence, you can use <b>!report</b> command instead:\n<i><b>!report Username#5903</b> trolling Username#1146 youtu.be/dQw4w9WgXcQ</i>",
		report_troll = "Troll",
		report_troll_desc = "Preventing someone from advancing to the next checkpoint (or completing the map) by abusing parkour powers/objects.",
		report_force = "Force Help",
		report_force_desc = "Intentionally and repeatedly trying to advance someone to the next checkpoint (or complete the map) <r>against their will</r> by using parkour power/objects.\n<CH>If someone has a red line under their name, that means they don't want help.</CH>",
		report_hack = "Hack",
		report_hack_desc = "Using external tools/programs to gain unfair advantages.\n<rose>Also, you should report them to Transformice Staff using /report command.</rose>",
		report_bug = "Bug Abuse",
		report_bug_desc = "Using exploits, glitches or game bugs to gain unfair advantages.",
		report_send = "<r><b>Send Report</b>",
		report_reason = "<r><b>Reason:</b> <n>",
		report_room = "<r><b>Room:</b> <n>",
	
		-- Congratulation messages
		reached_level = "<d>Congratulations! You've completed level <vp>%s</vp>. (<t>%ss</t>)",
		finished = "<d><o>%s</o> finished the parkour in <vp>%s</vp> seconds, <fc>congratulations!",
		unlocked_power = "<ce><d>%s</d> unlocked the <vp>%s</vp> power.",
		unlocked_skin = "<ce><d>%s</d> unlocked a skin for the <vp>%s</vp> power.",
	
		-- Information messages
		mod_apps = "<j>Parkour moderator applications are now open! Use this link: <rose>%s",
		mapper_apps = "<j>Parkour mapper applications are now open! Join our discord server for more info: <rose>%s",
		staff_power = "<p align='center'><font size='12'><r>Parkour staff <b>do not</b> have any power outside of #parkour rooms.",
		donate = "<vp>Type <b>!donate</b> if you would like to donate for this module!",
		paused_events = "<cep><b>[Warning!]</b> <n>The module has reached it's critical limit and is being paused.",
		resumed_events = "<n2>The module has been resumed.",
		welcome = "<n>Welcome to <t>#parkour</t>!",
		module_update = "<r><b>[Warning!]</b> <n>The module will update in <d>%02d:%02d</d>.",
		leaderboard_loaded = "<j>The leaderboard has been loaded. Press L to open it.",
		shop_loaded = "<j>Shop items have been loaded.",
		kill_minutes = "<R>Your powers have been disabled for %s minutes.",
		permbanned = "<r>You have been permanently banned from #parkour.",
		tempbanned = "<r>You have been banned from #parkour for %s minutes.",
		forum_topic = "<rose>For more information about the module visit this link: %s",
		report = "<j>Want to report a parkour player? <t><b>!report Username#0000 [reason]</b></t>",
		killed = "<v>[#] <r>You are restricted from using your powers for %s minutes due to your violation of parkour rules. Continued rule violations will result in a ban. Please press <b>H</b> to review the rules.",
		mapper_event = "<CE><B>Parkour mapmaking contest 2024:</B>\n<n>Show us your creativity in map-making for a chance to win <D>cheese coins <n>and <pt>parkour coins<n>!\n<R>Submissions open until <B>January 31, 2024</B>.\n<PS>For more information, visit: %s",
		cmd_usage_report = "<j>Usage: <bl>!report [Player#1234] [reason]",
		reported_not_here = "<bl>Reported player must be in this room.",
		reported_invalid = "<bl>This player cannot be reported.",
		reason_too_short = "<bl>Report reason is too short.",
		report_done = "<j>Thank you for your report.",
		report_responded = "<v>Parkour moderators are handling your report.",
		report_chat = "<r>Chat-related issues (spam, insults etc.) are handled by Transformice staff. Please, use /report instead.",
		report_tfm = "<r>Your report is outside of our scope. Please, report it through /report so Transformice staff can take action.",
		report_invalid = "<r>Invalid report reason.",
		nohelp = "<r>You are now telling others you don't want help by enabling red-line. Press <v>F</v> to toggle it.",
		quest_map = "<ch>Your quest map @%s is here!",
		powers_disabled = "<r>Powers are disabled in this room.",
		powers_enabled = "<vp>Powers are enabled again.",
		review_enabled = "<v>[#] <d>Review mode is enabled.",
		review_disabled = "<v>[#] <d>Review mode is disabled.",
		verify_sent = "<v>[#] <j>Discord verification request is sent.",
		claim_done = "<v>[#] <j>You have claimed a reward code successfully.",
		npc_sell_power = "<v>This shop power is on sale!",
		npc_sell_badge = "<v>Bring me enough coins of this type and get the badge!",
		npc_sell_skin = "<v>Do you want this skin? Get me this type of coins.",
		npc_sell_skin_sale = "<v>This skin is on sale!",
		golem_around = "<CH>Someone is using golem power, you can hold <V>SPACE <CH>key to get help!",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>Finally the countdown begins...",
		easter_egg_1 = "<ch>Less than 24 hours remaining!",
		easter_egg_2 = "<ch>Woah, you're quite early! Aren't you too excited?",
		easter_egg_3 = "<ch>A surprise is waiting...",
		easter_egg_4 = "<ch>Do you know what's about to happen...?",
		easter_egg_5 = "<ch>The clock keeps ticking...",
		easter_egg_6 = "<ch>The time is near!",
		easter_egg_7 = "<ch>The party is about to begin...",
		easter_egg_8 = "<ch>Check your clock, is it time yet?",
		easter_egg_9 = "<ch>Be careful, time is passing...",
		easter_egg_10 = "<ch>Just sit back and relax, it'll be tomorrow in no time!",
		easter_egg_11 = "<ch>Let's go to bed early, it'll make the time go faster!",
		easter_egg_12 = "<ch>Patience is a virtue",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
		anniversary = "<bv>Double parkour coins next week (France time) and all powers are available for parkour's birthday week!",
		anniversary_start = "<rose>IT'S PARKOUR'S BIRTHDAY WEEK! Double parkour coins and all powers have been activated. Thank you for all the support and for playing this module!",
		anniversary_end = "<rose>Parkour's birthday week has ended. Thank you for all the support and for playing this module!",
	
		-- Records
		records_enabled = "<v>[#] <d>Records mode is enabled in this room. Stats won't count and powers aren't enabled!\nYou can find more information about records in <b>%s</b>",
		records_admin = "<v>[#] <d>You're an administrator of this records room. You can use the commands <b>!map</b>, <b>!setcp</b>, <b>!pw</b> and <b>!time</b>.",
		records_completed = "<v>[#] <d>You've completed the map! If you would like to re-do it, type <b>!redo</b>.",
		records_submit = "<v>[#] <d>Wow! Looks like you had the fastest time in the room. If you would like to submit your record, type <b>!submit</b>.",
		records_invalid_map = "<v>[#] <r>Looks like this map is not in parkour rotation... You can't submit a record for it!",
		records_not_fastest = "<v>[#] <r>Looks like you're not the fastest player in the room...",
		records_already_submitted = "<v>[#] <r>You already submitted your record for this map!",
		records_submitted = "<v>[#] <d>Your record for the map <b>%s</b> has been submitted.",
	
		-- Quests
		daily_q = "Daily",
		weekly_q = "Weekly",
		milestone_q = "Milestones",
		daily_quests = "<p align='center'><font size='20'><B><D>Daily Quests</D></B></font>",
		weekly_quests = "<p align='center'><font size='20'><B><D>Weekly Quests</D></B></font>",
		milestone_quests = "<p align='center'><font size='20'><B><D>Milestones</D></B></font>",
		milestone_title_map = "Complete <B><D>%s/%s</D></B> maps to earn <vp>%s</vp> title.",
		milestone_title_cp = "Collect <B><D>%s/%s</D></B> checkpoints to earn <vp>%s</vp> title.",
		milestone_1 = "Checkpoint!",
		milestone_2 = "Press M",
		milestone_3 = "Piglet",
		quest_1 = "Complete <B><D>%s/%s</D></B> maps.",
		quest_2 = "Collect <B><D>%s/%s</D></B> checkpoints.",
		quest_3 = "Complete any map in first place <B><D>%s/%s</D></B> times.",
		quest_4 = "Complete a map in under <B><D>%s</D></B> seconds.",
		quest_5 = "Complete the map <B><D>@%s</D></B>",
		quest_6 = "Use the <PT><b>%s</b></PT> power <B><D>%s/%s</D></B> times.",
		quest_7 = "Complete <B><D>%s/%s</D></B> maps rated <%s>%s</%s>",
		quest_8 = "Complete <B><D>%s/%s</D></B> maps featuring <vp>%s</vp>.",
		quest_8_1 = "acid ground",
		quest_8_2 = "modified water",
		quest_8_3 = "sticky or slippery effect",
		quest_9 = "Complete the map <B><D>@%s</D></B> in first place or in a <vp><a href=\"event:room:nohelp\"><u>nohelp</u></a></vp> room.",
		quest_10 = "Complete <B><D>%s/%s</D></B> maps rated <%s>%s</%s> before dying <B><D>%s</D></B> times.",
		quest_life_over = "<r>You failed your quest(s) this round because you died %s time(s) before completing the map.",
		next_reset = "<b><D>Reset:\n</b></D>%s",
		quest_completed = "<b><D>Congratulations!</D></b> \nYou've completed a %s quest!",
		quest_reset = "<V>[#]</V> <O>Your %s quests have been reset.</O>",
		quest_daily_streak = "<V>[#]</V> <O>Your daily quest streak is %s days.</O>",
		quest_weekly_streak = "<V>[#]</V> <O>Your weekly quest streak is %s weeks.</O>",
		quest_daily_streak_reset = "<V>[#]</V> <O>Your daily quest streak of %s days has been broken.</O>",
		quest_weekly_streak_reset = "<V>[#]</V> <O>Your weekly quest streak of %s weeks has been broken.</O>",
	
		-- Christmas
		find_gift1 = "<ch>Santa has just dropped by! Hunt for the Christmas gift on the map and unwrap a surprise!",
		find_gift2 = "<ch>Jingle all the way! A special Christmas gift has magically appeared on the map – go find it!",
		find_gift3 = "<ch>Ho, ho, ho! Santa's little helper has left a gift for you to find on the current map!",
		find_gift4 = "<ch>The Christmas spirit is in the air! Find the Christmas gift hidden on this map!",
		find_gift5 = "<ch>Merry Parkourmas! The elves have hidden a gift for you. Can you find it?",
		found_gift1 = "<ch>Hooray! <J>%s</J> has unwrapped the gift and found <J>%s</J> coins inside!",
		found_gift2 = "<ch>Hurray, <J>%s</J>! You have just won <J>%s</J> shiny coins from Santa's magical gift!",
		found_gift3 = "<ch>It's a win for <J>%s</J>! <J>%s</J> coins richer thanks to Santa!",
		found_gift4 = "<ch>Congratulations to <J>%s</J> on winning <J>%s</J> coins! The Christmas spirit is shining bright!",
		found_gift5 = "<ch>Santa's gift has bestowed <J>%s</J> with <J>%s</J> dazzling coins!",
		christmas_village = "<ROSE>You can go to <b><u>/room #parkour0village</u></b> to trade your gifts for exclusive rewards!",
	
		-- Halloween
		halloween_msg_1 = "<CE>The veil between worlds trembles... <B>Arcane materials</B> have emerged!",
		halloween_msg_2 = "<J>A cold whisper spreads through the air... gather the <B>dark ingredients</B> before they fade.",
		halloween_msg_3 = "<CE>Shadows stir — glowing traces reveal what the night has hidden.",
		halloween_msg_4 = "<J>The cauldron hungers! Seek the <B>forbidden reagents</B> before the ritual begins.",
		halloween_msg_5 = "<CE>The moon bleeds light... <B>enchanted remnants</B> awaken across the land.",
		halloween_collect_hint = "<ROSE>Collect materials and go to <b><u>/room #parkour0cauldron</u></b> to brew potions!",
		halloween_cauldron_hint = "<ROSE>You can go to <b><u>/room #parkour0village</u></b> to trade your potions for exclusive rewards!",
		halloween_ready = "Ready",
		halloween_cancel = "Cancel",
		halloween_npc_1 = "Careful where you stare.. my crystals stare back.",
		halloween_npc_2 = "Sweet or deadly? Guess wrong, and find out.",
		halloween_npc_3 = "Shh… even the ghosts hush when I speak.",
		halloween_npc_4 = "Caught in my web already? How predictable.",
		halloween_npc_5 = "You look alive. Don’t worry… it won’t last.",
		halloween_npc_6 = "The bats told me your name. I told them to forget it.",
		halloween_npc_7 = "Badges fade, but regret doesn’t.",
		halloween_npc_8 = "<O>Don’t move! I’m reading your aura. Hmm… Burnt toast and bad decisions.",
		halloween_npc_9 = "<O>I cast a spell once. The screen flickered for hours. Terrifying power.",
		halloween_npc_10 = "<O>I turned invisible yesterday. Everyone ignored me… Proof that it worked.",
		halloween_npc_11 = "<O>Do you want to see real magic? Close your eyes... There. Terrifying, isn’t it?",
		halloween_npc_12 = "<O>I don’t need sleep. Dreams come to me for advice.",
		halloween_npc_13 = "<O>My cauldron tried to leave me once. I cursed it to stay. Happiest marriage I’ve had.",
		halloween_npc_14 = "<O>Silence! I’m focusing my energy… Mostly on looking impressive.",
		halloween_npc_15 = "<O>The spirits call me powerful. The neighbors call me problematic.",
		halloween_npc_16 = "<O>I could turn you into a toad… but I already promised the last one I’d stop.",
		halloween_bone = "<N>Bone</N>",
		halloween_spider_silk = "<N>Spider Silk</N>",
		halloween_bat_wing = "<PT>Bat Wing</PT>",
		halloween_ghost_dust = "<PT>Ghost Dust</PT>",
		halloween_pumpkin_seed = "<FC>Pumpkin Seed</FC>",
		halloween_crystal_shard = "<FC>Crystal Shard</FC>",
		halloween_potion = "Potion",
		halloween_found_material = "<BL>You’ve found</BL> %s!",
		halloween_cauldron_ritual_begin = "<VP>The ritual begins... Feed the cauldron with your offerings.",
		halloween_cauldron_ritual_end = "<VP>The ritual is over. The cauldron falls silent.",
		halloween_cauldron_no_offerings = "<R>The cauldron hisses — no offerings were made.",
		halloween_cauldron_fizzles = "<R>The mixture fails. The cauldron rejects your materials.",
		halloween_cauldron_complete = "<VP>The ritual is complete! <B>%s</B> mice joined forces, and the cauldron now overflows with <B>%s</B> enchanted potions!",
		halloween_cauldron_reward = "<BV>The cauldron rewards you with <B>%s</B> potions for your <B>%s%%</B> devotion to the ritual!",
		halloween_cauldron_top_contributor = "<ROSE>#%s - <B>%s</B> gave their all to the ritual, contributing <B>%s%%</B> and earning <B>%s</B> shimmering potions!",
		halloween_deposits_disabled = "<R>The ritual nears its end — offerings are now sealed!",
		halloween_all_deposits_cleared = "<VP>All offerings withdrawn!",
		halloween_all_materials_selected = "<VP>All available materials prepared for the ritual!",
		halloween_deposits_disabled_ui = "Sealed",
		halloween_no_deposits_to_clear = "<R>You have no offerings to withdraw!",
		halloween_no_materials_available = "<R>You carry no materials worthy of the ritual!",
		halloween_add_all = "ADD ALL",
		halloween_remove_all = "REMOVE ALL",
		halloween_ritual = "Ritual",
		halloween_distribution = "Distribution",
		halloween_cauldron_need_players = "<R>The ritual requires at least 2 participants to begin!",
		halloween_cauldron_cancelled = "<R>The ritual has been cancelled due to insufficient participants!",
		halloween_insufficient_materials = "<R>You don’t have enough materials to brew a Potion.",
		halloween_material_limit = "<R>You've reached the maximum limit for this material!",
		halloween_potion_limit_reached = "<R>You've reached the potion limit! You can't add more materials to the cauldron.",
		halloween_materials_limited = "<ROSE>Your materials have been adjusted to grant you <B>%s</B> potions. Excess materials remain in your inventory.",
	
		-- Lemonade
		lemonade_welcome = "<j>Welcome to the Lemonade Festival! Ready to cool off? Gather the ingredients, figure out how to make lemonade, and grab some awesome rewards!",
		lemonade_ice = "<ch>Can you feel the chill? Looks like some ice cubes are hiding! Time to bring the cool and give your lemonade a refreshing boost!",
		lemonade_sugar = "<ch>How about sweetening things up a bit? Come on, let's find some sugar!",
		lemonade_lemon = "<ch>Yellow alert! A lemon has made a great escape from the basket! Hurry — without it, the lemonade's just not the same!",
		lemonade_water = "<ch>Water — the unsung hero of lemonade — has gone missing. Let's find it and bring that lemonade to life!",
		lemonade_badge = "Whew, it's really hot out here. If you bring me 40 lemonades, this Badge is all yours!",
		lemonade_rip = "Bring me 30 lemonades and I'll hand over this Tombstone skin!",
		lemonade_balloon = "Hey there! Want a balloon? Then bring me 10 lemonades!",
		lemonade_cloud = "This Cloud doesn't look like it's raining anytime soon. Want it? Then bring me 20 lemonades!",
		lemonade_found = "<v>[#] <j>Sweet! Another step closer to making awesome lemonade!",
		lemonade_toomuch = "<v>[#] <r>You've collected plenty of this for lemonade. Try using some first?",
		lemonade_toomuch_lemonade = "<v>[#] <r>You've reached the maximum number of lemonades you can carry.",
		lemonade_craft_hint = "<ROSE>Collect ingredients and go to <b><u>/room #parkour0lemonade</u></b> to make lemonades!",
		lemonade_reward_hint = "<ROSE>You can go to <b><u>/room #parkour0village</u></b> to trade your lemonades for exclusive rewards!",
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>YOU'RE ON AFK MODE</b></bv>\nMOVE TO RESPAWN</font>\n\n<font size='30'><u><t>Reminders:</t></u></font>\n\n<font size='15'><r>Players with a red line over them don't want help!\nTrolling/blocking other players in parkour is NOT allowed!<d>\nJoin our <cep><a href='event:discord'>discord server</a></cep>!\nWant to contribute with code? See our <cep><a href='event:github'>github repository</a></cep>\nDo you have a good map to submit? Post it in our <cep><a href='event:map_submission'>map submission topic</a></cep>\nCheck our <cep><a href='event:forum'>official topic</a></cep> for more information!\nSupport us by <cep><a href='event:donate'>donating!</a></cep>",
		options = "<p align='center'><font size='20'>Parkour Options</font></p>\n\nUse <b>QWERTY</b> keyboard (disable if <b>AZERTY</b>)\n\nUse <J><a href='event:keyboardmort:'><u><b>%s</b></u></a></J> hotkey for <b>/mort</b> (disable for <b>DEL</b>)\n\nShow your power cooldowns\n\nShow interface buttons\n\nWelcome message\n\nShow map completion announcements\n\nShow no help symbol\n\nDisable hotkeys for all interfaces (leaderboard, help, shop, etc.)",
		cooldown = "<v>[#] <r>Wait a few seconds before doing that again.",
		event_over = "<j>Your event items have expired and been converted into <v>%s <j>coins.",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><b>QWERTY</b> keyboard\n\n<b>Hide</b> map count\n\nUse <b>default key</b>",
		unlock_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Complete <v>%s</v> maps<font size='5'>\n\n</font>to unlock<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Complete <v>%s</v> maps<font size='5'>\n\n</font>to upgrade to<font size='5'>\n\n</font><v>%s</v>",
		unlock_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Rank <v>%s</v><font size='5'>\n\n</font>to unlock<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Rank <v>%s</v><font size='5'>\n\n</font>to upgrade to<font size='5'>\n\n</font><v>%s</v>",
		maps_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Completed Maps",
		overall_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Overall Leaderboard",
		weekly_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Weekly Leaderboard",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>Badges (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>This player's map count is private. <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\nOverall leaderboard position: <b><v>%s</v></b>\n\nWeekly leaderboard position: <b><v>%s</v></b>\n\n%s%s",
		map_count = "Map count: <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		title_count = "<b><j>«!»</j></b> Finished maps: <b><a href='event:_help:map_count_title'><v>%s</v></a></b>\n\n<b><j>«!»</j></b> Collected checkpoints: <b><a href='event:_help:checkpoint_count_title'><v>%s</v></a></b>",
		tribe_house_review = "<j>Tribe members can toggle review mode here by using !review command.",
		quest_stats = "\n\nCompleted quests: <b><a href='event:_help:weekly_quest_completions'><j>%s</j></a> / <a href='event:_help:daily_quest_completions'><r>%s</r></a></b>\n\nQuest streak: <b><a href='event:_help:weekly_quest_streak'><j>%s</j></a> / <a href='event:_help:daily_quest_streak'><r>%s</r></a></b>",
		help_badge = "Badges are accomplishments a player can get. Click over them to see their description.",
		help_private_maps = "This player doesn't like to share their map count publicly! You can hide them too in your profile.",
		help_yellow_maps = "Maps in yellow are the maps completed this week.",
		help_red_maps = "Maps in red are the maps completed in the past hour.",
		help_map_count_title = "You can get <b>Transformice</b> titles by completing parkour maps!",
		help_checkpoint_count_title = "You can get <b>Transformice</b> titles by collecting all checkpoints in parkour maps!",
		help_weekly_quest_completions = "Quest completions in yellow show the number of weekly quests completed in total.",
		help_daily_quest_completions = "Quest completions in red show the number of daily quests completed in total.",
		help_weekly_quest_streak = "Quest streak in yellow shows the current number of consecutive weeks with a completed weekly quest.",
		help_daily_quest_streak = "Quest streak in red shows the current number of consecutive days with a completed daily quest.",
		help_badge_1 = "This player has been a parkour staff member in the past.",
		help_badge_2 = "This player is or was in the page 1 of the overall leaderboard.",
		help_badge_3 = "This player is or was in the page 2 of the overall leaderboard.",
		help_badge_4 = "This player is or was in the page 3 of the overall leaderboard.",
		help_badge_5 = "This player is or was in the page 4 of the overall leaderboard.",
		help_badge_6 = "This player is or was in the page 5 of the overall leaderboard.",
		help_badge_7 = "This player has been in the podium of the weekly leaderboard when it has reset.",
		help_badge_8 = "This player has got a record of 30 maps per hour.",
		help_badge_9 = "This player has got a record of 35 maps per hour.",
		help_badge_10 = "This player has got a record of 40 maps per hour.",
		help_badge_11 = "This player has got a record of 45 maps per hour.",
		help_badge_12 = "This player has got a record of 50 maps per hour.",
		help_badge_13 = "This player has got a record of 55 maps per hour.",
		help_badge_14 = "This player has got a record of 60 maps per hour.",
		help_badge_15 = "This player has got a record of 65 maps per hour.",
		help_badge_16 = "This player has got a record of 70 maps per hour.",
		help_badge_17 = "This player has verified their discord account in the official parkour server (type <b>!discord</b>).",
		help_badge_18 = "This player has got the fastest time in 1 map.",
		help_badge_19 = "This player has got the fastest time in 5 maps.",
		help_badge_20 = "This player has got the fastest time in 10 maps.",
		help_badge_21 = "This player has got the fastest time in 15 maps.",
		help_badge_22 = "This player has got the fastest time in 20 maps.",
		help_badge_23 = "This player has got the fastest time in 25 maps.",
		help_badge_24 = "This player has got the fastest time in 30 maps.",
		help_badge_25 = "This player has got the fastest time in 35 maps.",
		help_badge_26 = "This player has got the fastest time in 40 maps.",
		help_badge_27 = "This player has got the fastest time in 45 maps.",
		help_badge_28 = "This player has got the fastest time in 50 maps.",
		help_badge_29 = "This player has got the fastest time in 55 maps.",
		help_badge_30 = "This player has got the fastest time in 60 maps.",
		help_badge_31 = "This player has bought this badge in Lemonade Festival.",
		help_badge_32 = "This player has bought this badge in Halloween Event.",
		make_public = "make public",
		make_private = "make private",
		moderators = "Moderators",
		mappers = "Mappers",
		managers = "Managers",
		administrators = "Administrators",
		close = "Close",
		cant_load_bot_profile = "<v>[#] <r>You can't see this bot's profile since #parkour uses it internally to work properly.",
		cant_load_profile = "<v>[#] <r>The player <b>%s</b> seems to be offline or does not exist.",
		like_map = "Do you like this map?",
		yes = "Yes",
		no = "No",
		idk = "I don't know",
		vote_map = "<font color='#ffffff' size='13'><b>Do you like this map? <font size='14'><a href='event:mapPollYes'><PT>Yes</a> <a href='event:mapPollidk'><N>I don't know</a> <a href='event:mapPollNo'><R>No</a>",
		unknown = "Unknown",
		hidden_player = "Anonymous Player",
		powers = "Powers",
		press = "<vp>Press %s",
		click = "<vp>Left click",
		ranking_pos = "Rank #%s",
		completed_maps = "<p align='center'><BV><B>Completed maps: %s</B></p></BV>",
		leaderboard = "Leaderboard",
		position = "<V><p align='center'>Position",
		username = "<V><p align='center'>Username",
		community = "<V><p align='center'>Community",
		completed = "<V><p align='center'>Completed maps",
		overall_lb = "Overall",
		weekly_lb = "Weekly",
		new_lang = "<v>[#] <d>Language set to English",
		room = "Room",
		time = "Time",
		coins = "Coins",
		buy = "Buy",
		sell = "Sell",
		refund = "Refund",
		refund_info = "<p align='right'><font size='10'><b><g>Refunds 70% of the coins spent on items.",
		equip = "Equip",
		equipped = "<font size = '10'>Equipped</font>",
		saving = "<p align='right'>Saving...",
		new_image = "<J>Your appearance has been changed. You can turn it back to normal by typing !image",
		smol_best = "<j>New smol mode room leader: <v>%s</v> with <vp>%s</vp> map completions!",
		event = "Event",
		settings = "Settings",
		npc_thanks = "<j>Thank you!",
	
		-- Power names
		balloon = "Balloon",
		masterBalloon = "Balloon II",
		bubble = "Balloon III",
		fly = "Fly",
		snowball = "Snowball",
		speed = "Speed",
		teleport = "Teleport",
		smallbox = "Small box",
		cloud = "Cloud",
		rip = "Tombstone",
		choco = "Chocoplank",
		bigBox = "Big box",
		trampoline = "Trampoline",
		toilet = "Toilet",
		pig = "Piglet",
		sink = "Sink",
		bathtub = "Bathtub",
		campfire = "Campfire",
		chair = "Chair",
		link = "Soul mate",
		shop_power = "Shop Power",
		ladder = "Ladder",
	}
	--[[ End of file translations/parkour/en.lua ]]--
	--[[ File translations/parkour/es.lua ]]--
	translations.es = {
		name = "es",
		fullname = "Español",
	
		-- Error messages
		corrupt_map = "<r>Mapa corrupto. Cargando otro.",
		corrupt_map_no_perm = "<r>[ERROR] <n>Este mapa no tiene la categoría correcta.",
		corrupt_map_hole = "<r>[ERROR] <n>Mapas de Parkour no pueden tener un agujero.",
		corrupt_map_vanilla = "<r>[ERROR] <n>No se pudo obtener información de este mapa.",
		corrupt_map_mouse_start = "<r>[ERROR] <n>El mapa tiene que tener un punto de inicio de los ratones.",
		corrupt_map_needing_chair = "<r>[ERROR] <n>El mapa tiene que tener el sillón del final.",
		corrupt_map_missing_checkpoints = "<r>[ERROR] <n>El mapa tiene que tener al menos un checkpoint (anclaje amarillo).",
		corrupt_data = "<r>Tristemente, tus datos estaban corruptos. Se han reiniciado.",
		min_players = "<r>Para guardar datos, deben haber al menos 4 jugadores únicos en la sala. <bl>[%s/%s]",
		tribe_house = "<r>Para guardar datos, debes jugar fuera de una casa de tribu.",
		invalid_syntax = "<r>Sintaxis inválida.",
		code_error = "<r>Apareció un error: <bl>%s-%s-%s %s",
		emergency_mode = "<r>Empezando apagado de emergencia, no se admiten más jugadores. Por favor ve a otra sala #parkour.",
		leaderboard_not_loaded = "<r>La tabla de clasificación aun no ha sido cargada. Espera un minuto.",
		max_power_keys = "<v>[#] <r>Solo puedes tener como máximo %s poderes en la misma tecla.",
		room_name_length = "<ROSE><b>[ERROR]</b> El nombre de la sala excede el tamaño máximo de <b>45</b> caracteres. Por favor elige un nombre más corto.",
		bad_outfit = "<r>Tu atuendo contiene un accesorio/piel que no puede ser usado en parkour.",
		insufficient_coins = "<v>[#] <r>No tienes suficientes monedas.",
		insufficient_event_coins = "<r>Hmm, algo anda mal. Te importaria revisar tu cartera de nuevo?",
	
		-- Help window
		help = "Ayuda",
		staff = "Staff",
		rules = "Reglas",
		tab_misc = "Otros",
		tab_ban = "Ban",
		contribute = "Contribuir",
		changelog = "Novedades",
		help_help = "<p align = 'center'><font size = '14'>¡Bienvenido a <T>#parkour!</T></font></p>\n<font size = '12'><p align='center'><J>Tu objetivo es alcanzar todos los checkpoints hasta que completes el mapa.</J></p>\n\n<N>• Presiona la tecla <O>O</O>, escribe <O>!op</O> o clickea el <O>botón de configuración</O> para abrir el <T>menú de opciones</T>.\n• Presiona la tecla <O>P</O> o clickea el <O>ícono de la mano</O> arriba a la derecha para abrir el <T>menú de poderes</T>.\n• Presiona la tecla <O>L</O> o escribe <O>!lb</O> para abrir el <T>ranking</T>.\n• Presiona la tecla <O>M</O> o <O>Delete</O> como atajo para <T>/mort</T>, podes alternarlas en el menú de <J>Opciones</J>.\n• Para conocer más acerca de nuestro <O>staff</O> y las <O>reglas de parkour</O>, clickea en las pestañas de <T>Staff</T> y <T>Reglas</T>.\n• Click <a href='event:discord'><o>here</o></a> to get the discord invite link and <a href='event:map_submission'><o>here</o></a> to get the map submission topic link.\n• Use <o>up</o> and <o>down</o> arrow keys when you need to scroll.\n\n<p align = 'center'><font size = '13'><T>¡Las contribuciones están abiertas! Para más detalles, ¡clickea en la pestaña <O>Contribuir</O>!</T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>NOTA: El staff de Parkour NO ES staff de Transformice y NO TIENEN ningún poder en el juego, sólamente dentro del módulo.</r>\nEl staff de Parkour se asegura de que el módulo corra bien con la menor cantidad de problemas, y siempre están disponibles para ayudar a los jugadores cuando sea necesario.</font></p>\nPuedes escribir <D>!staff</D> en el chat para ver la lista de staff.\n\n<font color = '#E7342A'>Administradores:</font> Son los responsables de mantener el módulo añadiendo nuevas actualizaciones y arreglando bugs.\n\n<font color = '#D0A9F0'>Lideres de Equipos:</font> Ellos supervisan los equipos de Moderadores y Mappers, asegurándose de que hagan un buen trabajo. También son los responsables de reclutar nuevos miembros al staff.\n\n<font color = '#FFAAAA'>Moderadores:</font> Son los responsables de ejercer las reglas del módulo y sancionar a quienes no las sigan.\n\n<font color = '#25C059'>Mappers:</font> Son los responsables de revisar, añadir y quitar mapas en el módulo para asegurarse de que tengas un buen gameplay.",
		help_rules = "<font size='+2'><B><J>Todos los reglamentos establecidos en los términos y condiciones de Transformice también son aplicados a #Parkour</J></B></font>\n\nSi ves a algún jugador incumpliendo alguno de estos reglamentos, por favor escribe <R>!report</R> en el chat de la sala o <R> !report (User#tag) [reason] </R> si el jugador ya no se encuentra en la sala.\n\nSi tienes algún video de envidencia, puedes subirlo al parkour <font color='#5865f2'><a href='event:discord'>discord</a></font> report-players chat. (las capturas de pantalla no pueden ser aceptadas ya que estas pueden ser alteradas/editadas)\n\n<b>Cualquier chat relacionado a insultos, obscenidades deben ser reportados a <J>los moderadores de Transformice.</J> El staff de Parkour no forman parte del staff de Transformice, por lo tanto no tenemos las herramientas necesarias para poder manejar este tipo de  problemas </b> \n\n<R>La premisa de troleo puede ser permitida en Transformice, pero está prohibida en #parkour module\nTen en cuenta que el troleo repetitivo dará como resultado castigos cada vez más severos.</R>\n\n• NO <R>hacks, fallos o bugs</R> deben ser usados #parkour rooms\n• <R>El farmeo usando una VPN</R> será considerado como un <B>exploit</B> y no está permitido\n<R><B>Si alguien es encontrado rompiendo esas reglas será baneado de inmediato.</B></R>\n\nPor favor, recuerda que los que conforman el staff de Parkour son voluntarios y tambien tienen vidas fuera del juego. Aunque se esfuerzan al máximo para mantener este module lo más disfrutable posible, la vida personal siempre es prioriedad. No hagas pasar un mal rato a nuestro staff, todos estamos aquí para jugar y divertirnos :)",
		help_rules2 = "<FC><font size='+2'>TROLEO</font></FC>\n\nLa forma más común de <FC>Troleo</FC> es cuando un jugador usa sus poderes para bloquear intencionalmente a un jugador que está intentando completar el mapa.\n\n<FC>Ayuda forzada</FC> es cuando un jugador intenta forzar ayuda ante alguien que no la quiere. Los jugadores que no quieren ayuda tendrán un linea roja sobre el nombre de su ratón. (Presiona F para alternar esta línea). <R>Independientemente de que un jugador tenga una linea roja o no, nunca debes ayudar a un jugador que diga o muestre (mediante emotes/acciones) que no quiere ayuda.</R> Ten en cuenta que algunos jugadores disfrutan jugar este module sin ayuda, todos disfrutan la experiencia de juego de forma distinta. <VP>Si hay alguien que quiere ayuda en el mismo checkpoint de alguien que no quiere ayuda, tienes permitido ayudar al jugador que quiere ayuda.</VP>\n\n<FC>Troleo de venganza</FC> es cuando un jugador decide trolear a otro jugador que previamente lo ha troleado, o a alguien mas, en un acto de venganza. Hacer esto podría llevarte a ser sancionado y hace más complicado para los moderadores atrapar al agresor original.\nEn lugar de hacer esto, por favor usa la herramienta !report para reportar jugadores que estén troleando.\n\n<FC>Troleo amistoso</FC> es cuando los jugadores participan en trolear a sus amigos para divertirse. <VP>Esto NO es motivo de una sanción, a no ser que sea solicitado por uno o más amigos que están siendo troleados.</VP> Siempre es bueno tener en cuenta que tus amigos no pueden siempre querer estar involucrados en estas cosas. Por favor recuerda que cuando te estés divirtiendo con tus amigos, debes tener cuidado de no ponerte en el camino de cualquier otros jugadores que estén intentando completar el mapa. <R>Continuar en el camino de otros jugadores mientras estas troleando a tus amigos por diversión podría resultar en una sanción.</R>",
		help_rules3 = "<FC><font size='+2'>OTROS TIPOS DE TROLEO</font></FC>\n\n<FC>Misiones/Generación aleatoria</FC>: Si estas intentando completar una misión de poderes, por favor se cuidadoso de donde estas generando tus poderes. No uses tus poderes en lugares donde otros jugadores estén cruzando de forma activa. A muchos jugadores también les gusta cambiar de salas y generar poderes directamente en la silla para completar una misión, sin pensar que otros jugadores pueden estar llegando al final del mapa. <R>Si eres atrapado haciendo repetitivamente esto estorbando el camino de otros jugadores, puedes ser sancionado.</R> Una forma sencilla de no estorbar a nadie es ir al extremo más alejado del mapa, de esta manera el poder desaparecerá inmediatamente.También puedes buscar un lugar en el mapa que no esté en el camino de ningún jugador que este completando el mapa.\n\n<FC>Generación de poderes</FC>: Muchos jugadores disfrutan spamear sus poderes o generarlos sobre otros jugadores que ya han finalizado el mapa. Esto es aceptado mientras no estorbes el camino de alguien que aún esté intentando completar el mapa. No dejar pasar a los jugadores que esten completando el mapa resultará en una sanción para ti. Al igual que el caso anterior, por favor busca un lugar donde estos jueguitos no afecten a los que aún no han finalizado el mapa o ten en cuenta en que parte del mapa se encuentren ellos, para que puedas generar tus poderes libremente sin bloquear a ningun jugador.",
		help_rules4 = "<FC><font size='+2'>HACK</font></FC>\nSi ves a alguien hackeando, por favor usa la función /report para reportarlo a los moderadores de Transformice, también usa !report de esta manera podemos estar seguros de que también estén sancionados en el modulo de parkour. <R>Usar cualquier tipo de hack resultará en un baneo permanente inmediato.</R>\n\n<FC><font size='+2'>ABUSO DE BUGS</font></FC>\nUso intencionado de comportamientos no deseados para dañar el module o a otros jugadores de parkour, así como dar una ventaja a tu juego, esto resultará en sanciones dependiendo de la gravedad del caso. Esto incluye cosas que pueden amenazar la integridad del module y soluciones alternativas para ciertos obstaculos en los mapas que no se superan mediante las mecánicas naturales del juego. <VP>Tomar atajos o camino diferentes para llegar alrededor de un punto de control que no sean los previstos en el mapa está completamente permitido y no es un ejemplo de abuso de bugs, siempre y cuando se usen las mecánicas naturales del juego.</VP> Si encuentras un bug que cause problemas con el module o el juego, por favor repórtalo a los moderadores inmediatamente. <R>No les cuentes a otros como repetir estos bugs.</R>\n\n<FC><font size='+2'>VPN FARMING</font></FC>\nEn estos días muchas personas usan VPN para navegar de forma segura en la web y jugar videojuegos. SI eres atrapado usando VPN para farmear mapas o propósitos maliciosos, serás duramente sancionado. No toleramos este tipo de situaciones y debe resultar en penalidades en tu perfil de jugador o un baneo permanente del module.Ten en cuenta que si estás jugando con alguien que está usando VPN para añadir un jugador extra al contador de jugadores en el que tu estás <i>probablemente</i> también serás sancionado.\n<R>Hackear, abusar de bugs y VPNs está en contra de los reglamentos de Transformice y por supuesto también en contra de los reglamentos de #Parkour.</R>",
		help_rules5 = "<FC><font size='+2'>APELACIONES DE BANEO</font></FC>\n\nSi crees que has sido injustamente sancionado, puedes contactar a nuestro equipo de moderadores a través de discord creando un ticket. Por favor se paciente con este proceso ya que los tickets suelen ser discutidos entre el equipo, pero usualmente no se demora más de 24 horas en llegar a una conclusión. Ten en cuenta que el proceso podría ser más corto o largo dependiendo de la situación y la disponibilidad de moderadores.\n\n<FC><font size='+2'>EVASIÓN DE BAN Y BANEO INMEDIATO (BoS)</font></FC>\n\nEvasión de ban por hack y baneos relacionados al uso de VPNs resultarán en un baneo permanente e inmediato si se descubre que usted es el propietario de una cuenta baneada por cualquiera de estas razones.\nLa evasión de ban por troleo es vagamente moderada. Si no causas problemas, no hay razón para sancionar a una cuenta(s) alternas. Si decides trolear en cuentas alternas, la cuenta principal así como todas las cuentas alternas descubiertas serán sancionadas. probablemente resultando en un baneo permanente del module. En este caso, probablemente serías puesto en una lista de jugadores con baneo inmediato (Ban on Sight), mientras continues hostigando y evadiendo baneos.",
		help_contribute = "<font size='14'>\n<p align='center'>El equipo de administración de parkour ama el codigo abierto porque <t>ayuda a la comunidad</t>. Podés <o>ver</o> y <o>modificar</o> el código de parkour en <o><u><a href='event:github'>GitHub</a></u></o>.\n\nMantener el módulo es <t>estrictamente voluntario</t>, por lo que cualquier ayuda con respecto al <t>código</t>, <t>reportes de bugs</t>, <t>sugerencias</t> y <t>creación de mapas</t> siempre será <u>bienvenida y apreciada</u>.\nPodés <vp>reportar bugs</vp> y <vp>dar sugerencias</vp> en <o><u><a href='event:discord'>Discord</a></u></o> y/o <o><u><a href='event:github'>GitHub</a></u></o>.\nPodés <vp>enviar tus mapas</vp> en nuestro <o><u><a href='event:map_submission'>Hilo del Foro</a></u></o>.\n\nMantener parkour no es caro, pero tampoco es gratis. Realmente apreciaríamos si pudieras ayudarnos <t>donando cualquier cantidad</t> <o><u><a href='event:donate'>aquí</a></u></o>.\n<u>Todas las donaciones serán destinadas a mejorar el módulo.</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>Versión 2.15.0 - 1/12/2023</o></p>\n\n<font size='11'>• <font size='13'>Se implementó un sistema de misiones. (Presiona <J><B>,</B></J> para abrir el panel de misiones.)\n\n<font size='11'>• <font size='13'>Se añadió una opción para desactivar todas las teclas espciales como ranking, ayuda, tienda, etc.\n\n<font size='11'>• <font size='13'>Se añadió el comando <B><J>!cp [PlayerName#tag]</J></B> para ir al checkpoint del jugador especificado.",
	
		-- Report Window
		report_window = "\"<p align='center'><font size='20'><R><b>Reporte de jugador de parkour</b></R></font></p>\nPor favor, selecciona un jugador y la razón de tu reporte. Si quieres otorgar más detalles (evidencia de video, etc) puedes usar el siguiente comando: <b>!report</b> \n<i><b>!report Username#5903</b> trolling Username#1146 youtu.be/dQw4w9WgXcQ</i>\"",
		report_troll = "Troll",
		report_troll_desc = "Impedir a alguien avanzar al siguiente punto de control (o completar el mapa) abusando de los poderes de parkour/objetos.",
		report_force = "Ayuda forzada",
		report_force_desc = "Intencionalmente y repetitivamente intentar avanzar a alguien al siguiente punto de control (o completar el mapa)<r>contra su voluntad</r> usando poderes de parkour/objetos.\n<CH>Si alguien tiene una linea roja sobre su nombre, lo cual significa que no quiere ayuda.</CH>",
		report_hack = "Hack",
		report_hack_desc = "Usando herramientas externas/programas para tener ventajas injustas.\n<rose>Tambien, deberias reportarlo al Staff de Transformice usando /report command.</rose>\"",
		report_bug = "Abuso de bugs",
		report_bug_desc = "Usar glitches, errores o bugs del juego para obtener ventajas injustas.",
		report_send = "<r><b>Enviar reporte</b>",
		report_reason = "<r><b>Razón:</b> <n>",
		report_room = "<r><b>Sala:</b> <n>",
	
		-- Congratulation messages
		reached_level = "<d>¡Felicitaciones! Completaste el nivel <vp>%s</vp>. (<t>%ss</t>)",
		finished = "<d><o>%s</o> completó el parkour en <vp>%s</vp> segundos, <fc>¡felicitaciones!",
		unlocked_power = "<ce><d>%s</d> desbloqueó el poder <vp>%s<ce>.",
		unlocked_skin = "<ce><d>%s</d> desbloqueó una skin para el poder <vp>%s</vp>.",
	
		-- Information messages
		mod_apps = "<j>¡Las aplicaciones para moderador de parkour están abiertas! Usa este link: <rose>%s",
		mapper_apps = "<j>Las aplicaciones para mapeadores de parkour están abiertas! Usa este link: <rose>%s",
		staff_power = "<r>El staff de Parkour <b>no tiene</b> ningún poder afuera de las salas de #parkour.",
		donate = "<vp>¡Escribe <b>!donate</b> si te gustaría donar a este módulo!",
		paused_events = "<cep><b>[¡Advertencia!]</b> <n>El módulo está entrando en estado crítico y está siendo pausado.",
		resumed_events = "<n2>El módulo ha sido reanudado.",
		welcome = "<n>¡Bienvenido a <t>#parkour</t>!",
		module_update = "<r><b>[¡Advertencia!]</b> <n>El módulo se actualizará en <d>%02d:%02d</d>.",
		leaderboard_loaded = "<j>La tabla de clasificación ha sido cargada. Presiona L para abrirla.",
		shop_loaded = "<j>Los objetos de la tienda han sido cargados.",
		kill_minutes = "<R>Tus poderes fueron desactivados por %s minutos.",
		permbanned = "<r>Has sido baneado permanentemente de #parkour.",
		tempbanned = "<r>Has sido baneado de #parkour por %s minutos.",
		forum_topic = "<rose>Para más información del módulo visita este link: %s",
		report = "<j>¿Querés reportar a un jugador de parkour? <t><b>!report Nombredeusuario#0000 [razón]</b></t>",
		killed = "<v>[#] <r>Tienes restringido el uso de tus poderes por %s minutos debido tus violaciones de las reglas de parkour. Las infracciones continuas resultarán en un baneo. Presiona <b>H</b> para revisar las reglas.",
		mapper_event = "<CE><B>Concurso de creación de mapas de Parkour 2024:</B>\n<n>¡Muéstranos tu creatividad al crear mapas para tener una posibilidad de ganar <D>quesos <n>y <pt>monedas<n>!\n<R>Inscripciones abiertas hasta el <B>31 de enero de 2024</B>.\n<PS>Para más información, visita: %s",
		cmd_usage_report = "<j>Uso: <bl>!report [Jugador#1234] [razón]",
		reported_not_here = "<bl>El jugador reportado debe estar en esta sala.",
		reported_invalid = "<bl>Este jugador no puede ser reportado.",
		reason_too_short = "<bl>La razón del reporte es muy corta.",
		report_done = "<j>Gracias por tu reporte.",
		report_responded = "<v>Moderadores de parkour están revisando tu reporte.",
		report_chat = "<r>Problemas relacionados con el chat (spam, insultos etc.) son revisados por el staff de Transformice. Por favor, usa /report",
		report_tfm = "<r>Tu reporte está fuera de alcance. Por favor, usa /report así el staff de Transformice puede tomar acciones.",
		report_invalid = "<r>Razón de reporte inválida.",
		nohelp = "<r>Le estás mostrando a otros que no querés ayuda al activar la línea roja. Presiona <v>F</v> para desactivarla.",
		quest_map = "<ch>¡Este es el mapa @%s de tu misión!",
		powers_disabled = "<r>Los poderes están deshabilitados en esta sala.",
		powers_enabled = "<vp>Los poderes estan habilitados nuevamente.",
		review_enabled = "<v>[#] <d>El modo review está habilitado.",
		review_disabled = "<v>[#] <d>El modo review está deshabilitado.",
		verify_sent = "<v>[#] <j>Solicitud de verificación de discord enviada.",
		claim_done = "<v>[#] <j>Has reclamado un código de recompensa de manera exitosa.",
		npc_sell_power = "<v>Este poder de la tienda está a la venta!",
		npc_sell_badge = "<v>Consígueme suficientes monedas de este tipo y obtén la insignia.",
		npc_sell_skin = "<v>Quieres este objeto? Dame este tipo de monedas.",
		npc_sell_skin_sale = "<v>Este objeto está a la venta!",
		golem_around = "<CH>Alguien está usando golem power, puedes mantener <V>ESPACIO<CH>tecla para obtener ayuda!",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>La cuenta atrás empezó...",
		easter_egg_1 = "<ch>¡Faltan menos de 24 horas!",
		easter_egg_2 = "<ch>¡Wow, viniste temprano! ¿Estás emocionado?",
		easter_egg_3 = "<ch>Una sorpresa nos espera...",
		easter_egg_4 = "<ch>¿Ya sabes lo que está a punto de pasar...?",
		easter_egg_5 = "<ch>El reloj sigue contando...",
		easter_egg_6 = "<ch>¡La sorpresa se acerca!",
		easter_egg_7 = "<ch>La fiesta está por comenzar...",
		easter_egg_8 = "<ch>Mira tu reloj, ¿ya es hora?",
		easter_egg_9 = "<ch>Ten cuidado, el tiempo pasa rápido...",
		easter_egg_10 = "<ch>Siéntate y relájate, ¡ya será mañana en poco tiempo!",
		easter_egg_11 = "<ch>Iré a dormir temprano, ¡el tiempo pasará más rápido!",
		easter_egg_12 = "<ch>La paciencia es una virtud",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
		anniversary = "<bv>¡Doble monedas de parkour la próxima semana (horario francés) y todos los poderes disponibles por la semana de cumpleaños de parkour!",
		anniversary_start = "<rose>¡ES EL CUMPLEAÑOS DE PARKOUR! Doble monedas y todos los poderes han sido activados. ¡Muchas gracias por todo su apoyo y por jugar este módulo!",
		anniversary_end = "<rose>El cumplaños de parkour ha terminado. ¡Muchas gracias por todo su apoyo y por jugar este módulo!",
	
		-- Records
		records_enabled = "<v>[#] <d>El modo de récords está activado en esta sala. ¡Las estadísticas no cuentan y los poderes están desactivados!\nPuedes encontrar más información sobre récords en <b>%s</b>",
		records_admin = "<v>[#] <d>Eres un administrador de esta sala de récords. Puedes usar los comandos <b>!map</b>, <b>!setcp</b>, <b>!pw</b> y <b>!time</b>.",
		records_completed = "<v>[#] <d>¡Completaste el mapa! Si te gustaría rehacerlo, escribe <b>!redo</b>.",
		records_submit = "<v>[#] <d>¡Wow! Parece que completaste el mapa con el tiempo más rápido en la sala. Si te gustaría enviar tu record, escribe <b>!submit</b>.",
		records_invalid_map = "<v>[#] <r>Parece que este mapa no está en la rotación de parkour... ¡No puedes enviar un récord en el!",
		records_not_fastest = "<v>[#] <r>Parece que no eres el más rápido en la sala...",
		records_already_submitted = "<v>[#] <r>¡Ya enviaste un récord para este mapa!",
		records_submitted = "<v>[#] <d>Tu récord para el mapa <b>%s</b> ha sido enviado.",
	
		-- Quests
		daily_q = "Diaria",
		weekly_q = "Semanal",
		daily_quests = "<p align='center'><font size='20'><B><D>Misiones Diarias</D></B></font>",
		weekly_quests = "<p align='center'><font size='20'><B><D>Misiones Semanales</D></B></font>",
		quest_1 = "Completar <B><D>%s/%s</D></B> mapas.",
		quest_2 = "Conseguir <B><D>%s/%s</D></B> checkpoints.",
		quest_3 = "Completa un mapa en primer lugar <B><D>%s/%s</D></B> veces.",
		quest_4 = "Completa un mapa en menos de <B><D>%s</D></B> segundos.",
		quest_5 = "Completa el mapa <B><D>@%s</D></B>",
		quest_6 = "Usa el poder <PT><b>%s</b></PT> <B><D>%s/%s</D></B> veces.",
		next_reset = "<b><D>Reinicio:\n</b></D>%s",
		quest_completed = "<b><D>¡Felicitaciones!</D></b> \n¡Completaste una misión %s!",
		quest_reset = "<V>[#]</V> <O>Tus misiones %s fueron reiniciadas.</O>",
	
		-- Christmas
		find_gift1 = "<ch>Santa acaba de pasar! Busca el regalo de navidad en el mapa y descubre una sorpresa!",
		find_gift2 = "<ch>Jingle all the way! Un regalo navideño especial ha aparecido magicamente en el mapa - ve a buscarlo!",
		find_gift3 = "<ch>Ho, ho, ho! El pequeño ayudante de Santa te ha dejado un regalo que lo encuentres en el mapa actual!",
		find_gift4 = "<ch>El espíritu navideño está en el aire! Encuentra el regalo navideño escondido en este mapa!",
		find_gift5 = "<ch>Merry Parkourmas! Los duendes te han escondido un regalo. ¿Puedes encontrarlo?",
		found_gift1 = "<ch>Hurra! <J>%s</J> has desenvuelto el regalo y encontrado <J>%s</J> monedas dentro!",
		found_gift2 = "<ch>Enhorabuena, <J>%s</J>! Acabas de ganar <J>%s</J> monedas relucientes de parte del regalo mágico de Santa!",
		found_gift3 = "<ch>Es una victoria para<J>%s</J>! <J>%s</J> monedas más rico gracias a Santa!",
		found_gift4 = "<ch>Felicidades a <J>%s</J> por ganar <J>%s</J> monedas! El espíritu navideño brilla con intensidad!",
		found_gift5 = "<ch>El regalo de Santa ha dotado a  <J>%s</J> con<J>%s</J> monedas deslumbrantes!",
	
		-- Halloween
		halloween_msg_1 = "<CE>El velo entre los mundos tiembla... <B>Los materiales arcanos</B> han emergido!",
		halloween_msg_2 = "<J>Un susurro sombrío se extiende a través del aire... colecta los <B>dark ingredients</B> antes de que se esfumen.",
		halloween_msg_3 = "<CE>Las sombras se agitan - rastros brillantes revelan lo que la noche ha ocultado.",
		halloween_msg_4 = "<J>El caldero tiene hambre! Busca los <B>reactivos prohibidos</B> antes de que el ritual comience.",
		halloween_collect_hint = "<ROSE>Recolecta materiales y ve a <b><u>/room #parkour0cauldron</u></b> para preparar pociones!",
		halloween_cauldron_hint = "<ROSE>Puedes ir a <b><u>/room #parkour0village</u></b> para intercambiar tus pociones por recompensas exclusivas!",
		halloween_ready = "Listo",
		halloween_cancel = "Cancelar",
		halloween_npc_1 = "Cuidado dónde miras.. mis cristales te devolverán la mirada.",
		halloween_npc_3 = "Shh... incluso los fantasmas guardan silencio cuando hablo.",
		halloween_npc_4 = "Ya estás atrapado en mi tela? Que predecible.",
		halloween_npc_5 = "Aún luces vivo. No te preocupes... No durará.",
		halloween_npc_6 = "Los murciélagos me dijeron tu nombre. Les dije que lo olvidaran.",
		halloween_npc_7 = "Las insignias se desvanecen, pero el arrepentimiento no.",
		halloween_npc_8 = "<O>No te muevas! Estoy leyendo tu aura. Hmm... Tostada quemada y malas decisiones.",
		halloween_npc_9 = "<O>Una vez lancé un hechizo. La pantalla parpadeó durante horas. Un poder aterrador.",
		halloween_npc_10 = "<O>Me volvi invisible ayer. Todos me ignoraron... Eso prueba que funcionó.",
		halloween_npc_11 = "<O>Quieres ver magia verdadera? Cierra los ojos... Allí. Aterrador, no es así?",
		halloween_npc_12 = "<O>No necesito dormir. Los sueños vienen a mi en busca de consejos.",
		halloween_npc_13 = "<O>Mi caldero intentó abandonarme una vez. Lo maldije para que se quedara. El matrimonio más feliz que he tenido.",
		halloween_npc_14 = "<O>Silencio! Estoy concentrando mi energía... Principalmente en verme impresionante.",
		halloween_npc_15 = "<O> Los espíritus me llaman poderoso. Los vecinos me llaman problematico.",
		halloween_npc_16 = "<O>Podría convertirte en un sapo... pero ya prometí al último que dejaría de hacerlo.",
		halloween_bone = "<N>Hueso</N>",
		halloween_spider_silk = "<N>Tela de araña</N>",
		halloween_bat_wing = "<PT>Ala de muciélago</PT>",
		halloween_ghost_dust = "<PT>Polvo de fantasma</PT>",
		halloween_pumpkin_seed = "<FC>Semilla de calabaza</FC>",
		halloween_crystal_shard = "<FC>Fragmento de cristal</FC>",
		halloween_potion = "Poción",
		halloween_found_material = "<BL>Has encontrado</BL> %s!",
		halloween_cauldron_ritual_begin = "<VP>El ritual ha iniciado... Alimenta a el caldero con tus ofrendas.",
		halloween_cauldron_ritual_end = "<VP>El ritual ha terminado. El caldero cae de forma silenciosa",
		halloween_cauldron_no_offerings = "<R>El caldero silva — las ofrendas no fueron hechas.",
		halloween_cauldron_fizzles = "<R>La mezcla falla. El caldero rechaza tus materiales.",
		halloween_cauldron_complete = "<VP>El ritual esta completado! <B>%s</B> los ratones unieron fuerzas, y el caldero ahora rebalsa con <B>%s</B> pociones encantadas.",
		halloween_cauldron_reward = "<BV>El caldero te recompensa con <B>%s</B> pociones por tu <B>%s%%</B> devoción al ritual!",
		halloween_cauldron_top_contributor = "<ROSE>#%s - <B>%s</B> lo dieron todo en el ritual, contribuyendo con <B>%s%%</B> y ganando <B>%s</B> pociones brillantes!",
		halloween_deposits_disabled = "<R>El ritual se acerca a su fin — las ofrendas ahora estan selladas!",
		halloween_all_deposits_cleared = "<VP>Todas las ofrendas retiradas!",
		halloween_all_materials_selected = "<VP>Todos los materiales disponibles preparados para el ritual!",
		halloween_deposits_disabled_ui = "Sellado",
		halloween_no_deposits_to_clear = "<R>No tienes ofrendas para retirar!",
		halloween_no_materials_available = "<R>No llevas ningún material valioso para el ritual!",
		halloween_add_all = "AÑADIR TODO",
		halloween_remove_all = "ELIMINAR TODO",
		halloween_ritual = "Ritual",
		halloween_distribution = "Distribución",
		halloween_cauldron_need_players = "<R>El ritual requiere al menos 2 participantes para comenzar!",
		halloween_cauldron_cancelled = "<R>El ritual ha sido cancelado debido a la insuficiencia de participantes!",
		halloween_insufficient_materials = "<R>No tienes suficientes materiales para preparar una pocion.",
		halloween_material_limit = "<R>Has alcanzado el limite máximo para este material.",
		halloween_potion_limit_reached = "<R>Has alcanzado el limite de pociones! No puedes añadir mas materiales a el caldero.",
		halloween_materials_limited = "<ROSE>Tus materiales han sido ajustados para garantizarte <B>%s</B> pociones. Los materiales sobrantes permanecen en tu inventario.",
	
		-- Lemonade
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>ESTÁS EN MODO AFK</b></bv>\nMUÉVETE PARA REAPARECER</font>\n\n<font size='30'><u><t>Recordatorios:</t></u></font>\n\n<font size='15'><r>¡Los jugadores con una línea roja sobre ellos no quieren ayuda!\n¡Trollear/bloquear a otros jugadores en parkour NO está permitido!<d>\n¡Únete a nuestro <cep><a href='event:discord'>servidor de discord</a></cep>!\n¿Quieres contribuir con código? Vé a nuestro <cep><a href='event:github'>repositorio de github</a></cep>\n¿Tienes un buen mapa para enviar? Envíalo a nuestro <cep><a href='event:map_submission'>hilo de presentaciones de mapas</a></cep>\n¡Checkea nuestro <cep><a href='event:forum'>hilo oficial</a></cep> para más información!\n¡Ayúdanos <cep><a href='event:donate'>donando!</a></cep>",
		options = "<p align='center'><font size='20'>Opciones de Parkour</font></p>\n\nUsar teclado <b>QWERTY</b> (desactivar si usas <b>AZERTY</b>)\n\nUsar la tecla <J><a href='event:keyboardmort:'><u><b>%s</b></u></a></J> como atajo para <b>/mort</b> (desactivar si usas <b>DEL</b>)\n\nMostrar tiempos de espera de tus poderes\n\nMostrar botones de interfaz\n\nMensaje de bienvenida\n\nMostrar mensajes al completar un mapa\n\nMostrar indicador para no recibir ayuda\n\nDesactivar teclas para todas las interfaces (ranking, ayuda, tienda, etc.)",
		cooldown = "<v>[#] <r>Espera unos segundos antes de hacer eso de nuevo.",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'>Teclado <b>QWERTY</b>\n\n<b>Esconder</b> cantidad de mapas\n\nUsar <b>tecla original</b>",
		unlock_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Completa <v>%s</v> mapas<font size='5'>\n\n</font>para desbloquear<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Completa <v>%s</v> mapas<font size='5'>\n\n</font>para mejorar a<font size='5'>\n\n</font><v>%s</v>",
		unlock_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Posición <v>%s</v><font size='5'>\n\n</font>para desbloquear<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Posición <v>%s</v><font size='5'>\n\n</font>para mejorar a<font size='5'>\n\n</font><v>%s</v>",
		maps_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Mapas Completados",
		overall_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Posición General",
		weekly_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Posición Semanal",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>Insignias (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>La cantidad de mapas de este jugador es privada. <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\nPosición general: <b><v>%s</v></b>\n\nPosición semanal: <b><v>%s</v></b>\n\n%s%s",
		map_count = "Cantidad de mapas: <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		title_count = "<b><j>«!»</j></b> Mapas completados: <b><a href='event:_help:map_count_title'><v>%s</v></a></b>\n\n<b><j>«!»</j></b> Checkpoints obtenidos: <b><a href='event:_help:checkpoint_count_title'><v>%s</v></a></b>",
		help_badge = "Las insignias son logros que un usuario puede obtener. Clickéalas para ver su descripción.",
		help_private_maps = "¡A este jugador no le gusta compartir su cantidad de mapas! Podés esconder la tuya en tu perfil.",
		help_yellow_maps = "Los mapas en amarillo fueron completados en esta semana.",
		help_red_maps = "Los mapas en rojo fueron completados en la última hora.",
		help_map_count_title = "¡Puedes obtener títulos al completar mapas de parkour!",
		help_checkpoint_count_title = "¡Puedes obtener títulos al agarrar todos los checkpoints jugando parkour!",
		help_badge_1 = "Este jugador fue un miembro del staff de parkour.",
		help_badge_2 = "Este jugador está o estuvo en la página 1 del ranking general.",
		help_badge_3 = "Este jugador está o estuvo en la página 2 del ranking general.",
		help_badge_4 = "Este jugador está o estuvo en la página 3 del ranking general.",
		help_badge_5 = "Este jugador está o estuvo en la página 4 del ranking general.",
		help_badge_6 = "Este jugador está o estuvo en la página 5 del ranking general.",
		help_badge_7 = "Este jugador estuvo en el podio cuando el ranking semanal se reinició.",
		help_badge_8 = "Este jugador tiene un record de 30 mapas en una hora.",
		help_badge_9 = "Este jugador tiene un record de 35 mapas en una hora.",
		help_badge_10 = "Este jugador tiene un record de 40 mapas en una hora.",
		help_badge_11 = "Este jugador tiene un record de 45 mapas en una hora.",
		help_badge_12 = "Este jugador tiene un record de 50 mapas en una hora.",
		help_badge_13 = "Este jugador tiene un record de 55 mapas en una hora.",
		help_badge_17 = "Este jugador verificó su cuenta de discord en el servidor oficial de parkour (escribe <b>!discord</b>).",
		help_badge_18 = "Este jugador tuvo el tiempo más rápido en 1 mapa.",
		help_badge_19 = "Este jugador tuvo el tiempo más rápido en 5 mapas.",
		help_badge_20 = "Este jugador tuvo el tiempo más rápido en 10 mapas.",
		help_badge_21 = "Este jugador tuvo el tiempo más rápido en 15 mapas.",
		help_badge_22 = "Este jugador tuvo el tiempo más rápido en 20 mapas.",
		help_badge_23 = "Este jugador tuvo el tiempo más rápido en 25 mapas.",
		help_badge_24 = "Este jugador tuvo el tiempo más rápido en 30 mapas.",
		help_badge_25 = "Este jugador tuvo el tiempo más rápido en 35 mapas.",
		help_badge_26 = "Este jugador tuvo el tiempo más rápido en 40 mapas.",
		help_badge_31 = "Este jugador ha comprado esta insignia en el festival de la limonada.",
		help_badge_32 = "Este jugador ha comprado esta insignia en el evento de Halloween.",
		make_public = "hacer público",
		make_private = "hacer privado",
		moderators = "Moderadores",
		mappers = "Mappers",
		managers = "Líderes",
		administrators = "Administradores",
		close = "Cerrar",
		cant_load_bot_profile = "<v>[#] <r>No puedes ver el perfil de este bot ya que #parkour lo usa internamente para funcionar.",
		cant_load_profile = "<v>[#] <r>El jugador <b>%s</b> parece estar desconectado o no existe.",
		like_map = "¿Te gusta este mapa?",
		yes = "Sí",
		no = "No",
		idk = "No lo sé",
		vote_map = "<font color='#ffffff' size='13'><b>¿Te gusta este mapa? <font size='14'><a href='event:mapPollYes'><PT>Sí</a> <a href='event:mapPollidk'><N>No lo sé</a> <a href='event:mapPollNo'><R>No</a>",
		unknown = "Desconocido",
		hidden_player = "Jugador anónimo",
		powers = "Poderes",
		press = "<vp>Presiona %s",
		click = "<vp>Haz clic",
		ranking_pos = "Rank #%s",
		completed_maps = "<p align='center'><BV><B>Mapas completados: %s</B></p></BV>",
		leaderboard = "Tabla de clasificación",
		position = "<V><p align='center'>Posición",
		username = "<V><p align='center'>Jugador",
		community = "<V><p align='center'>Comunidad",
		completed = "<V><p align='center'>Mapas completados",
		overall_lb = "General",
		weekly_lb = "Semanal",
		new_lang = "<v>[#] <d>Lenguaje cambiado a Español",
		room = "Sala",
		time = "Tiempo",
		coins = "Monedas",
		buy = "Comprar",
		sell = "Vender",
		refund = "Reembolsar",
		refund_info = "<p align='right'><font size='10'><b><g>Reembolsa el 70% de las monedas gastadas en artículos de la tienda.",
		equip = "Equipar",
		equipped = "<font size = '10'>Equipado</font>",
		saving = "<p align='right'>Guardando...",
		new_image = "<J>Tu apariencia ha cambiado. Podés volver a la normalidad escribiendo !image",
		smol_best = "<j>Nuevo líder de la sala pequeña: ¡%s con %s mapas completados!",
		event = "Evento",
		settings = "Ajustes",
		npc_thanks = "<j>Gracias!",
	
		-- Power names
		balloon = "Globo",
		masterBalloon = "Globo II",
		bubble = "Globo III",
		fly = "Volar",
		snowball = "Bola de nieve",
		speed = "Velocidad",
		teleport = "Teletransporte",
		smallbox = "Caja pequeña",
		cloud = "Nube",
		rip = "Tumba",
		choco = "Chocolate",
		bigBox = "Caja grande",
		trampoline = "Trampolín",
		toilet = "Inodoro",
		pig = "Cerdito",
		sink = "Lavamanos",
		bathtub = "Bañera",
		campfire = "Fogata",
		chair = "Silla",
		link = "Pareja",
		shop_power = "Poderes de la tienda",
		ladder = "Escalera",
	}
	--[[ End of file translations/parkour/es.lua ]]--
	--[[ File translations/parkour/fr.lua ]]--
	translations.fr = {
		name = "fr",
		fullname = "Français",
	
		-- Error messages
		corrupt_map = "<r>Carte non opérationnelle. Chargement d'une autre.",
		corrupt_map_no_perm = "<r>[ERREUR] <n>Cette carte n'est pas correctement protégée.",
		corrupt_map_hole = "<r>[ERREUR] <n>Une carte parkour ne peut pas contenir de trou de souris.",
		corrupt_map_vanilla = "<r>[ERROR] <n>Impossible de récolter les informations de cette carte.",
		corrupt_map_mouse_start = "<r>[ERROR] <n>Cette carte a besoin d'un point d'apparition (pour les souris).",
		corrupt_map_needing_chair = "<r>[ERROR] <n>La carte a besoin d'une chaise d'arrivée (point final).",
		corrupt_map_missing_checkpoints = "<r>[ERROR] <n>La carte a besoin d'au moins un point de sauvegarde (étoiles jaunes).",
		corrupt_data = "<r>Malheureusement, tes données ont été corrompues et ont été effacées.",
		min_players = "<r>Pour sauvegarder les données, il doit y avoir au moins 4 souris dans le salon. <bl>[%s/%s]",
		tribe_house = "<r>Les données ne sont pas sauvegardées dans les maisons de tribu.",
		invalid_syntax = "<r>Syntaxe invalide.",
		code_error = "<r>Une erreur est survenue: <bl>%s-%s-%s %s",
		emergency_mode = "<r>Mise en place du blocage d'urgence, aucun nouveau joueur ne peut rejoindre. Merci d'aller dans un autre salon #parkour.",
		leaderboard_not_loaded = "<r>Le tableau des scores n'a pas été encore chargé. Attendez une minute.",
		max_power_keys = "<v>[#] <r>Vous pouvez avoir maximum %s pouvoirs sur la même touche.",
		room_name_length = "<ROSE><b>[ERREUR]</b> Le nom du salon excède la limite autorisée de <b>45</b> caractères. Merci de choisir un nom plus court.",
	
		-- Help window
		help = "Aide",
		staff = "Staff",
		rules = "Règles",
		contribute = "Contribuer",
		changelog = "Changements",
		help_help = "<p align = 'center'><font size = '14'>Bienvenue à <T>#parkour!</T></font>\n\n<font size = '12'><J>Ton but est d'atteindre tous les points de sauvegarde pour finir la carte.</J></font></p>\n\n<font size = '11'><N>• Appuie sur <O>O</O>, écris <O>!op</O> ou clique sur le <O>bouton de configuration</O> pour ouvrir les <T>options</T>.\n• Appuie sur <O>P</O> ou clique sur la <O>main</O> en haut à droite pour voir les <T>pouvoirs</T>.\n• Appuie sur <O>L</O> ou écris <O>!lb</O> pour ouvrir le <T>classement</T>.\n• Utilise la touche <O>M</O> ou la touche <O>Suppr.</O> comme un raccourci pour <T>/mort</T>, tu peux personnaliser les touches dans les <J>Options</J>.\n• Pour en savoir plus à propos du <O>staff</O> et des <O>règles de parkour</O>, clique sur les pages <T>Staff</T> et <T>Règles</T>.\n• Clique <a href='event:discord'><o>ici</o></a> pour avoir le lien d'invitation Discord et <a href='event:map_submission'><o>ici</o></a> pour avoir le lien pour proposer des maps.\n• Utilise les fléches d'<o>en haut</o> et d'<o>en bas</o> si tu as besoin de scroller.\n\n<p align = 'center'><font size = '13'><T>Les contributions sont maintenant ouvertes ! Pour plus d'informations, clique sur la page <O>Contribuer</O> </T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>INFORMATION: Le Staff de Parkour n'est pas le Staff de Transformice, ils n'ont aucun pouvoir sur le jeu en lui-même, seulement dans ce module.</r>\nLe Staff de Parkour s'assure que le module marche bien, avec le moins de problèmes possible et sont toujours disponibles pour aider les joueurs.</font></p>\nVous pouvez écrire <D>!staff</D> dans le chat pour voir la liste du Staff en ligne.\n\n<font color = '#E7342A'>Administrateurs:</font> Ils sont responsables de maintenir le module lui-même en ajoutant des mises à jour et en réparant les bugs.\n\n<font color = '#D0A9F0'>Managers des équipes:</font> Ils surveillent les modérateurs et les créateurs de cartes, surveillant s'ils font bien leur travail. Ils sont aussi responsable du recrutement des nouveaux membres du Staff.\n\n<font color = '#FFAAAA'>Modérateurs:</font> Ils font respecter les règles du module et punissent ceux qui les enfreignent.\n\n<font color = '#25C059'>Mappers:</font> Ils sont aussi responsable de vérifier, ajouter et de supprimer des cartes dans le module pour rendre vos parties plus agréables.",
		help_contribute = "<font size='14'>\n<p align='center'>L'équipe de direction de parkour aime l'open-source car <t>cela aide la communauté</t>. Vous pouvez <o>voir</o> et <o>modifier</o> le code source sur <o><u><a href='event:github'>GitHub</a></u></o>.\n\nEntretenir le module est <t>strictement volontaire</t>, donc toute aide regardant le <t>développement</t>, <t>des signalements de bugs</t>, <t>des suggestions</t> et <t>la création de maps</t> est toujours <u>la bienvenue et apprécié</u>.\nVous pouvez <vp>signaler des bugs</vp> et <vp>faire des suggestions</vp> sur le <o><u><a href='event:discord'>Discord</a></u></o> et/ou <o><u><a href='event:github'>GitHub</a></u></o>.\nVous pouvez <vp>proposer des cartes</vp> sur le <o><u><a href='event:map_submission'>Forum</a></u></o>.\n\nEntretenir le module n'est pas cher, mais ce n'est pas non plus gratuit. Nous apprécierons si vous nous aidiez en <t>faisant un don</t> <o><u><a href='event:donate'>ici</a></u></o>.\n<u>Toutes les donations iront directement dans l'amélioration du module.</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>Version 2.15.0 - 1/12/2023</o></p>\n\n<font size='11'>• <font size='13'>Système de quêtes implémenté. (Appuyez sur <J><B>,</B></J> pour ouvrir l’interface des quêtes.)\n\n<font size='11'>• <font size='13'>Ajout d’une option de désactiver les touches de commande pour afficher les interfaces de classement, d’aide, du magasin etc.\n\n<font size='11'>• <font size='13'>Ajout de la commande <B><J>!cp [NomDuJoueur#Tag]</J></B> pour établir votre point de sauvegarde comme celui du joueur mentionné.",
	
		-- Report Window
	
		-- Congratulation messages
		reached_level = "<d>Félicitations ! Vous avez complété le niveau <vp>%s</vp>. (<t>%ss</t>)",
		finished = "<d><o>%s</o> a fini le parkour en <vp>%s</vp> secondes, <fc>félicitations!",
		unlocked_power = "<ce><d>%s</d> a débloqué le pouvoir <vp>%s</vp>.",
	
		-- Information messages
		mod_apps = "<j>Les candidatures pour devenir modérateur de Parkour sont maintenant ouvertes! Rendez-vous sur cette page: <rose>%s",
		staff_power = "<r>Le staff de parkour <b>n'a pas</b> de pouvoir en dehors du module.",
		donate = "<vp>Tapez <b>!donate</b> si vous souhaitez faire un don pour ce module !",
		paused_events = "<cep><b>[Attention!]</b> <n>Le module a atteint sa limite critique et est en pause.",
		resumed_events = "<n2>Le module n'est plus en pause.",
		welcome = "<n>Bienvenue dans <t>#parkour</t>!",
		module_update = "<r><b>[Attention!]</b> <n>Le module va se réinitialiser dans <d>%02d:%02d</d>.",
		leaderboard_loaded = "<j>Le tableau des scores a été chargé. Appuyer sur L pour l'ouvrir.",
		kill_minutes = "<R>Tes pouvoirs ont été désactivés pour %s minutes.",
		permbanned = "<r>Tu as été banni de #parkour définitevement.",
		tempbanned = "<r>Tu as été banni de #parkour pendant %s minutes.",
		forum_topic = "<rose>Pour plus d'informations sur le module, visite ce lien: %s",
		report = "<j>Besoin de signaler un joueur ? <t><b>!report Pseudo#0000 [raison]</b></t>",
		killed = "<v>[#] <r>Vos pouvoirs ont été restreints pendant %s minutes suite à une violation du réglement de parkour. Des violations ultérieures se conclueront par un banissement. Appuyez sur <b>H</b> pour visionner les règles.",
		mapper_event = "<CE><B>Concours de creation de cartes Parkour 2024:</B>\n<n>Mettez vos talents de créateur de cartes au service de Parkour pour tenter de gagner des <D>fromages <n> et des <pt>pièces de Parkour<n>!\n<R>Possibilité de proposer sa carte jusqu'au  <B>31 Janvier 2024</B>.\n<PS>Pour plus d'information, se rendre sur : %s",
		cmd_usage_report = "<j>Utilisation : <bl>!report [Player#1234] [reason]",
		reported_not_here = "<bl>Le joueur signalé doit se trouver dans le salon.",
		reported_invalid = "<bl>Ce joueur ne peut pas être signalé.",
		reason_too_short = "<bl>La raison du signalement est trop courte.",
		report_done = "<j>Merci d'avoir signalé un joueur.",
		nohelp = "<r>Vous affichez désormais une barre rouge indiquant que vous ne souhaitez pas d'aide. Appuyez sur <v>F</v> pour l'activer ou la désactiver.",
		quest_map = "<ch>La carte @%s pour une de vos quêtes est là !",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>Le compte à rebours a commencé...",
		easter_egg_1 = "<ch>Il reste moins de 24 heures !",
		easter_egg_2 = "<ch>Wow, tu es en avance ! Tu es très excité(e) ?",
		easter_egg_3 = "<ch>Une surprise t'attend...",
		easter_egg_4 = "<ch>Tu sais ce qu'il va se passer...?",
		easter_egg_5 = "<ch>L'horloge tourne...",
		easter_egg_6 = "<ch>La surprise est proche !",
		easter_egg_7 = "<ch>La fête va commencer...",
		easter_egg_8 = "<ch>Regarde l'heure, est-ce le moment ?",
		easter_egg_9 = "<ch>Fais attention, le temps passe...",
		easter_egg_10 = "<ch>Assis-toi et relax, ce sera demain dans peu de temps !",
		easter_egg_11 = "<ch>Allons dormir plus tôt, ça accélérera le temps !",
		easter_egg_12 = "<ch>La patience est une vertue",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
		anniversary = "<bv>Pour l'anniversaire de parkour, les pièces compteront double (heure française) et tous les pouvoirs seront débloqués !",
		anniversary_start = "<rose>C'EST LA SEMAINE D'ANNIVERSAIRE DE PARKOUR ! Les pièces comptent double et tous les pouvoirs sont débloqués. Nous vous remercions de nous soutenir et de jouer à parkour !",
		anniversary_end = "<rose>La semaine d'anniversaire de parkour s'est achevée. Un grand merci à tous pour votre soutien et votre fidélité à parkour !",
	
		-- Records
		records_enabled = "<v>[#] <d>Le mode de records a été activé dans ce salon. Les statistiques ne compteront pas et les pouvoirs sont désactivés !\nTu peux trouver plus d'informations à propos des records sur <b>%s</b>",
		records_admin = "<v>[#] <d>Tu es un administrateur de ce salon de records. Vous pouvez utiliser les commandes <b>!map</b>, <b>!pw</b> et <b>!time</b>.",
		records_completed = "<v>[#] <d>Tu as complété la carte ! Si tu veux la refaire, ecrivez <b>!redo</b>.",
		records_submit = "<v>[#] <d>Wow ! On dirait que tu as fait le temps le plus rapide dans ce salon. Si tu veux envoyez voter record, écris <b>!submit</b>.",
		records_invalid_map = "<v>[#] <r>On dirait que cette carte n'est pas dans la rotation de parkour... Tu ne peux pas envoyer de records pour celle-ci!",
		records_not_fastest = "<v>[#] <r>On dirait que tu n'es pas le joueur le plus rapide dans ce salon...",
		records_already_submitted = "<v>[#] <r>Tu as déjà envoyé ton record pour cette carte!",
		records_submitted = "<v>[#] <d>Ton record pour la carte <b>%s</b> a été envoyé.",
	
		-- Quests
		daily_q = "Quotidien",
		weekly_q = "Hebdomadaire",
		daily_quests = "<p align='center'><font size='20'><B><D>Missions quotidiennes</D></B></font>",
		weekly_quests = "<p align='center'><font size='20'><B><D>Missions hebdomadaires</D></B></font>",
		quest_1 = "Terminez <B><D>%s/%s</D></B> cartes.",
		quest_2 = "Passez<B><D>%s/%s</D></B> points de sauvegarde.",
		quest_3 = "Soyez le premier à compléter une carte <B><D>%s/%s</D></B> fois.",
		quest_4 = "Terminez une carte en moins de <B><D>%s</D></B> secondes.",
		quest_5 = "Terminez la carte <B><D>@%s</D></B>",
		quest_6 = "Utilisez le pouvoir <PT><b>%s</b></PT> <B><D>%s/%s</D></B> fois.",
		next_reset = "<b><D>Réinitialiser :\n</b></D>%s",
		quest_completed = "<b><D>Félicitations !</D></b> \nVous avez complété une mission %s!",
		quest_reset = "<V>[#]</V> <O>Vos missions %s ont été réinitialisées.</O>",
	
		-- Christmas
		find_gift1 = "<ch>Le Père Noël vient d'arriver ! Cherchez des cadeaux de Noël sur la carte et déballe ta surprise !",
		find_gift2 = "<ch>Vive le vent d'hiver ! Un cadeau spécial de Noël vient d'apparaître comme par magie sur la carte - allez le chercher !",
		find_gift3 = "<ch>Ho, ho, ho! L'elf du Père Noël a laissé un cadeau sur la carte pour vous !",
		find_gift4 = "<ch>L'esprit de Noël remplit l'air! Cherchez le cadeau de Noël caché sur la carte !",
		find_gift5 = "<ch>Joyeux Noël ! Les elfs ont caché un cadeau pour vous. Sauriez-vous le trouver ?",
		found_gift1 = "<ch>Hourra! <J>%s</J> a déballé son cadeau et a trouvé <J>%s</J> pièces dedans !",
		found_gift2 = "<ch>Hourra , <J>%s</J> ! Vous avez trouvé <J>%s</J> pièces brillantes dans le cadeau du Père Noël !",
		found_gift3 = "<ch>En plein dans le mille, <J>%s</J> ! <J>%s</J> pièces de plus, merci Papa Noël !",
		found_gift4 = "<ch>Félicitations à <J>%s</J> d'avoir gagné <J>%s</J> pièces! L'esprit de Noël embaume l'air !",
		found_gift5 = "<ch>Le cadeau de Noël a englouti <J>%s</J> de <J>%s</J> scintillantes pièces !",
	
		-- Halloween
	
		-- Lemonade
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>VOUS ÊTES DÉSORMAIS AFK</b></bv>\nBOUGEZ POUR REAPPARAÎTRE</font>\n\n<font size='30'><u><t>Rappels:</t></u></font>\n\n<font size='15'><r>Les joueurs avec une ligne rouge au-dessus d'eux ne veulent pas d'aide!\nTroller/bloquer des joueurs est interdit dans parkour!<d>\nRejoins notre <cep><a href='event:discord'>serveur Discord</a></cep>!\nEnvie de contribuer au code? Viens voir notre <cep><a href='event:github'>GitHub</a></cep>\nTu as une bonne carte à nous proposer? Viens la poster sur notre <cep><a href='event:map_submission'>sujet de proposition de cartes</a></cep>\nJettes un oeil à notre <cep><a href='event:forum'>sujet officiel</a></cep> pour plus d'informations!\nSoutiens le module en faisant un <cep><a href='event:donate'>don!</a></cep>",
		options = "<p align='center'><font size='20'>Options de Parkour</font></p>\n\nUtiliser le clavier <b>QWERTY</b> (désactiver si votre clavier est en <b>AZERTY</b>)\n\nUtiliser <J><a href='event:keyboardmort:'><u><b>%s</b></u></a></J> comme raccourci pour <b>/mort</b> (désactiver pour <b>DEL</b>)\n\nAffiche le temps de recharge de vos compétences\n\nMontrer les boutons d'interface\n\nMessage de bienvenue\n\nAffiche les annonces des cartes achevées\n\nAffichage d'un indicateur pour ne pas être aidé.\n\nDésactiver les touches de contrôle pour tous les interfaces (classement, aide, magasin, etc.)",
		cooldown = "<v>[#] <r>Attends quelques secondes avant de pouvoir recommencer.",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'>Clavier <b>QWERTY</b>\n\n<b>Cacher</b> le nombre de cartes\n\n<b>Touche original</b>",
		unlock_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Complète <v>%s</v> maps<font size='5'>\n\n</font>pour débloquer le pouvoir<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Complète <v>%s</v> maps<font size='5'>\n\n</font>pour améliorer le pouvoir<font size='5'>\n\n</font><v>%s</v>",
		unlock_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Rang <v>%s</v> requis<font size='5'>\n\n</font>pour débloquer le pouvoir<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Rang <v>%s</v> requis<font size='5'>\n\n</font>pour améliorer le pouvoir<font size='5'>\n\n</font><v>%s</v>",
		maps_info = "<p align='center'><font size='11' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Maps complétées",
		overall_info = "<p align='center'><font size='11' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Classement Global",
		weekly_info = "<p align='center'><font size='11' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Classement Hebdomadaire",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>Badges (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>Le nombre de cartes complétées de ce joueur est privé. <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\nPosition dans le classement global: <b><v>%s</v></b>\n\nPosition dans le classement hebdomadaire: <b><v>%s</v></b>\n\n%s%s",
		map_count = "Nombre de maps complétées: <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		title_count = "<b><j>«!»</j></b> Maps terminées : <b><a href='event:_help:map_count_title'><v>%s</v></a></b>\n\n<b><j>«!»</j></b> Checkpoints atteints : <b><a href='event:_help:checkpoint_count_title'><v>%s</v></a></b>",
		help_badge = "Les badges sont des accomplissements que peuvent obtenir les joueurs. Clique sur un badge pour voir sa description.",
		help_private_maps = "Ce joueur ne souhaite pas partager son nombre de maps complétées ! Tu peux également le cacher sur ton profil.",
		help_yellow_maps = "Les cartes en jaune sont les cartes complétées cette semaine.",
		help_red_maps = "Les cartes en rouge ont été complétées cette heure-ci.",
		help_map_count_title = "Tu peux recevoir des titres de <b>Transformice</b> en complétant des maps parkour !",
		help_checkpoint_count_title = "Tu peux recevoir des titres de <b>Transformice</b> en atteignant tous les checkpoints dans les maps parkour !",
		help_badge_1 = "Ce joueur a été un membre du staff de parkour.",
		help_badge_2 = "Ce joueur est ou était sur la page 1 du classement global.",
		help_badge_3 = "Ce joueur est ou était sur la page 2 du classement global.",
		help_badge_4 = "Ce joueur est ou était sur la page 3 du classement global.",
		help_badge_5 = "Ce joueur est ou était sur la page 4 du classement global.",
		help_badge_6 = "Ce joueur est ou était sur la page 5 du classement global.",
		help_badge_7 = "Ce joueur a été sur le podium à la fin d'un classement hebdomadaire.",
		help_badge_8 = "Ce joueur a un record de 30 cartes par heure.",
		help_badge_9 = "Ce joueur a un record de 35 cartes par heure.",
		help_badge_10 = "Ce joueur a un record de 40 cartes par heure.",
		help_badge_11 = "Ce joueur a un record de 45 cartes par heure.",
		help_badge_12 = "Ce joueur a un record de 50 cartes par heure.",
		help_badge_13 = "Ce joueur a un record de 55 cartes par heure.",
		help_badge_17 = "Ce joueur a vérifié son compte discord sur le discord officiel de parkour (écris <b>!discord</b>).",
		help_badge_18 = "Ce joueur a obtenu le temps le plus rapide sur 1 carte.",
		help_badge_19 = "Ce joueur a obtenu le temps le plus rapide sur 5 cartes.",
		help_badge_20 = "Ce joueur a obtenu le temps le plus rapide sur 10 cartes.",
		help_badge_21 = "Ce joueur a obtenu le temps le plus rapide sur 15 cartes.",
		help_badge_22 = "Ce joueur a obtenu le temps le plus rapide sur 20 cartes.",
		help_badge_23 = "Ce joueur a obtenu le temps le plus rapide sur 25 cartes.",
		help_badge_24 = "Ce joueur a obtenu le temps le plus rapide sur 30 cartes.",
		help_badge_25 = "Ce joueur a obtenu le temps le plus rapide sur 35 cartes.",
		help_badge_26 = "Ce joueur a obtenu le temps le plus rapide sur 40 cartes.",
		make_public = "Rendre publique",
		make_private = "Rendre privé",
		moderators = "Modérateurs",
		mappers = "Mappers",
		managers = "Manageurs",
		administrators = "Administrateurs",
		close = "Fermer",
		cant_load_bot_profile = "<v>[#] <r>Tu ne peux pas voir le profile de ce robot car #parkour l'utilise intérieurement pour faire fonctionner le module correctement.",
		cant_load_profile = "<v>[#] <r>Le joueur <b>%s</b> semble être hors ligne ou n'existe pas.",
		like_map = "Aimez-vous cette carte?",
		yes = "Oui",
		no = "Non",
		idk = "Je ne sais pas",
		vote_map = "<font color='#ffffff' size='13'><b>Aimez-vous cette carte? <font size='14'><a href='event:mapPollYes'><PT>Oui</a> <a href='event:mapPollidk'><N>Je ne sais pas</a> <a href='event:mapPollNo'><R>Non</a>",
		unknown = "Inconnu",
		powers = "Pouvoirs",
		press = "<vp>Appuyer sur %s",
		click = "<vp>Clique gauche",
		ranking_pos = "Classement #%s",
		completed_maps = "<p align='center'><BV><B>Cartes complétées: %s</B></p></BV>",
		leaderboard = "Classement",
		position = "<V><p align='center'>Position",
		username = "<V><p align='center'>Pseudo",
		community = "<V><p align='center'>Communauté",
		completed = "<V><p align='center'>Cartes complétées",
		overall_lb = "Permanent",
		weekly_lb = "Hebdomadaire",
		new_lang = "<v>[#] <d>Langue changée vers Français",
		room = "Salon",
		time = "Temps",
		buy = "Buy",
		equip = "Equip",
		equipped = "<font size = '10'>Equipped</font>",
		saving = "<p align='right'>En cours de sauvegarde...",
		new_image = "<J>Votre apparence a été changée, vous pouvez la rétablir en écrivant !image.",
		smol_best = "<j>Nouveau champion du mode smol : %s avec %s map de complétées !",
	
		-- Power names
		balloon = "Ballon",
		masterBalloon = "Ballon II",
		bubble = "Ballon III",
		fly = "Voler",
		snowball = "Boule de neige",
		speed = "Accélération",
		teleport = "Téléportation",
		smallbox = "Petite boîte",
		cloud = "Nuage",
		rip = "Tombe",
		choco = "Planche de chocolat",
		bigBox = "Grande boîte",
		trampoline = "Trampoline",
		toilet = "Toilettes",
		pig = "Cochon",
		sink = "Evier",
		bathtub = "Baignoire",
		campfire = "Feu de Camp",
		chair = "Chaise",
		link = "Âme soeur",
	}
	--[[ End of file translations/parkour/fr.lua ]]--
	--[[ File translations/parkour/he.lua ]]--
	translations.he = {
		name = "he",
		fullname = "עברית",
	
		-- Error messages
		corrupt_map = "<r>מפה משובשת, טוען אחרת.",
		corrupt_map_vanilla = "<r>[שגיאה] <n>לא ניתן לקבל מידע אודות מפה זו.",
		corrupt_map_mouse_start = "<r>[שגיאה] <n>דרוש מקום התחלה במפה זו (נקודת התחלה של העכבר).",
		corrupt_map_needing_chair = "<r>[שגיאה] <n>מפה זו צריכה ספה בנקודה הסופית.",
		corrupt_map_missing_checkpoints = "<r>[שגיאה] <n>נדרשת לפחות נקודת שמירה אחת במפה זו (נקודה צהובה).",
		corrupt_data = "<r>למרבה הצער, נתוניך נפגמו ואופסו.",
		min_players = "<r>על מת שנתוניך ישמרו, חייבים להיות לפחות ארבעה שחקנים שונים בחדר זה. <bl>[%s/%s]",
		tribe_house = "<r>נתונים לא ישמרו בבתי שבט.",
		invalid_syntax = "<r>syntax שגוי.",
		code_error = "<r>שגיאה התגלתה: <bl>%s-%s-%s %s",
		emergency_mode = "<r>מתחיל כיבוי חירום, אין כניסה לשחקנים חדשים. אנא לך לחדר #parkour אחר.",
		leaderboard_not_loaded = "<r>הלוח תוצאות עדיין לא נטען, המתן דקה.",
		max_power_keys = "<v>[#] <r>אתם יכולים שיהיו לכם עד %s כוחות על אותו מקש.",
	
		-- Help window
		help = "עזרה",
		staff = "צוות",
		rules = "חוקים",
		contribute = "תרומה",
		changelog = "חדש",
		help_help = "<p align = 'center'><font size = '14'>ברוך הבא ל-<T>#parkour!</T></font></p>\n<font size = '12'><p align='center'><J>מטרתך להשיג את כל נקודות השמירה עד שאתה מסיים את המפה.</J></p>\n\n<N>• לחץ <O>ם</O>, כתוב <O>!op</O> או לחץ על <O>גלגל השיניים</O> בכדי לפתוח את <T>ההגדרות</T>.\n• לחץ <O>פ</O> או לחץ על <O>כפתור האגרוף</O> בצד ימין למעלה על מנת לפתוח את <T>תפריט הכוחות</T>.\n• לחץ <O>ך</O> או כתוב <O>!lb</O> בכדי לפתוח את <T>לוח התוצאות</T>.\n• לחץ על <O>צ</O> או כפתור ה-<O>Delete</O> כתחליף ל-<T>/mort</T>, אתה יכול להחליף בין המקשים <J>בהגדרות</J>.\n• על מנת לדעת עוד על <O>הצוות</O> שלנו ועל <O>החוקים של פארקור</O>, לחץ על הכרטיסיות <T>צוות</T> ו<T>חוקים</T> לפי הסדר.\n• לחץ <a href='event:discord'><o>כאן</o></a> בכדי לקבל הזמנה לשרת הדיסקורד ו<a href='event:map_submission'><o>כאן</o></a> בכדי לקבל קישור לנושא הגשת המפות.\n• לחץ על חיצי ה<o>למעלה</o> וה<o>למטה</o> כאשר אתה צריך לגלול.\n\n<p align = 'center'><font size = '13'><T>ניתן כעת לתרום! לפרטים נוספים לחצו על הכרטיסייה <O>תרומה</O> tab!</T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>הערה: צוות הפארקור אינו צוות המשחק ואין לו שום כוח במשחק עצמו, אלא רק במודול</r>\nצוות הפארקור מוודא כי המודול רץ בצורה חלקה עם עניינים מינימליים והם תמיד זמינים לעזור לשחקנים מתי שצריך.</font></p>\nאתה יכול לכתוב <D>!staff</D> בצ'אט כדי לראות את רשימת הצוות.\n\n<font color = '#E7342A'>אדמינים:</font> הם אחראים לשמור על המודול עי הוספת עדכונים ותיקוני באגים.\n\n<font color = '#D0A9F0'>מנהלי צוות:</font> הם מפקחים על צוותי הניהול והמפות, מוודאים כי הם מבצעים את עבודתם כשורה. בנוסף, הם האחראים על גיוס חברים חדשים לצוות.\n\n<font color = '#FFAAAA'>מנהלים:</font> הם האחראים לאכוף את חוקי המודול והענשת משתמשים אשר לא שומרים עליהם.\n\n<font color = '#25C059'>צוות מפות:</font> הם האחראים על סקירה, הוספה והסרה של מפות במודול הפארקור בכדי להבטיח שיהיה לכם משחק מהנה.",
		help_contribute = "<font size='14'>\n<p align='center'>צוות הניהול של פארקור אוהב לפתוח את קוד המקור מכיוון שזה <t>עוזר לקהילה</t>. אתה יכול <o>לראות</o> ו<o>לערוך</o> את קוד המקור ב-<o><u><a href='event:github'>GitHub</a></u></o>.\n\nשמירה על המודול היא <t>התנדבותית לחלוטין</t>. לכן, כל עזרה ב<t>קודים</t>, <t>דיווח על באגים</t>, <t>הצעות</t> ו<t>יצירת מפות</t> תמיד <u>מתקבלת בברכה ומוערכת</u>.\nאתה יכול <vp>לדווח אודות באגים</vp> ו<vp>להציע הצעות</vp> ב<o><u><a href='event:discord'>דיסקורד</a></u></o> ו/או ב-<o><u><a href='event:github'>GitHub</a></u></o>.\nאתה יכול <vp>להגיש את מפותיך</vp> ב<o><u><a href='event:map_submission'>נושא הפורום</a></u></o> שלנו.\n\nאחזקת פארקור איננה יקרה, אך גם איננה חינמית. אנו נשמח אם תוכלו לעזור לנו עי <t>תרומה בכל סכום</t> <o><u><a href='event:donate'>כאן</a></u></o>.\n<u>כל התרומות הולכות היישר לשיפור המודול.</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>Version 2.10.0 - 17/04/2021</o></p>\n\n<font size='11'>• <font size='13'><b><j>THREE</J></b> brand new Transformice titles that can only be unlocked by playing <font color='#1A7EC9'><b>#parkour</b></font>!</font>\n• Two new statuses added to the profile.\n• Minor text adjustments.",
	
		-- Report Window
	
		-- Congratulation messages
		reached_level = "<d>ברכות! עלית לרמה <vp>%s</vp>. (<t>%ss</t>)",
		finished = "<d><o>%s</o> סיים את הפארקור תוך <vp>%s</vp> שניות, <fc>ברכות!",
		unlocked_power = "<ce><d>%s</d> השיג את הכח <vp>%s</vp>.",
	
		-- Information messages
		mod_apps = "<j>הגשות מועמדות להיות מנהל/ת פארקור פתוחות כעת! השתמש בקישור זה: <rose>%s",
		staff_power = "<r>לצוות פארקור <b>אין</b> שום כוחות מחוץ לחדרי פארקור.",
		donate = "<vp>הקלד <b>!donate</b> אם תרצה לתרום עבור מודול זה!",
		paused_events = "<cep><b>[אזהרה!]</b> <n>המשחק הגיע למגבלה קריטית ונעצר כעת.",
		resumed_events = "<n2>המשחק נמשך.",
		welcome = "<n>ברוכים הבאים ל<t>#parkour</t>!",
		module_update = "<r><b>[אזהרה!]</b> <n>המשחק יעדוכן בעוד <d>%02d:%02d</d>.",
		leaderboard_loaded = "<j>לוח התוצאות נטען. לחץ L כדי לפתוח אותו.",
		kill_minutes = "<R>כוחותיך הושבתו ל-%s דקות.",
		permbanned = "<r>הורחקת לצמיתות מ-#parkour.",
		tempbanned = "<r>הורחקת מ-#parkour למשך %s דקות.",
		forum_topic = "<rose>למידע נוסף אודות פארקור כנסו לקישור: %s",
		report = "<j>רוצים לדווח על שחקן? <t><b>!report Username#0000 [reason]</b></t>",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>הספירה מתחילה...",
		easter_egg_1 = "<ch>פחות מ24 שעות נותרו!",
		easter_egg_2 = "<ch>וואו, הגעת מוקדם! גם אתה מתרגש?",
		easter_egg_3 = "<ch>הפתעה מחכה...",
		easter_egg_4 = "<ch>אתה יודע מה הולך לקרות...?",
		easter_egg_5 = "<ch>השעון ממשיך לתקתק...",
		easter_egg_6 = "<ch>ההפתעה קרבה!",
		easter_egg_7 = "<ch>המסיבה עוד רגע מתחילה...",
		easter_egg_8 = "<ch>תסתכל בשעות, כבר הגיע הזמן?",
		easter_egg_9 = "<ch>תיזהר, הזמן עובר מהר...",
		easter_egg_10 = "<ch>פשוט שב ותירגע, מחר יגיע במהרה!",
		easter_egg_11 = "<ch>לך לישון מוקדם, זה יגרום לזמן לעבור מהר יותר!",
		easter_egg_12 = "<ch>סבלנות היא מעלה",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
	
		-- Records
		records_enabled = "<v>[#] <d>מצב שיאים הופעל בחדר זה. סטטיסטיקה לא תיחשב וכוחות לא יפעלו. תוכלו למצוא מידע נוסף על שיאים ב <b>%s</b>",
		records_admin = "<v>[#] <d>הנך מנהל של חדר השיאים הזה. אתה יכול להשתמש בפקודות <b>!map</b>, <b>!setcp</b>, <b>!pw</b> ו-<b>!time</b>.",
		records_completed = "<v>[#] <d>השלמתם את המפה! אם ברצונכם להשלימה שוב, כתבו <b>!redo</b>.",
		records_submit = "<v>[#] <d>וואו! נראה שיש לכם את הזמן הכי מהיר בחדר. אם ברצונכם להגיש את השיא, כתבו <b>!submit</b>.",
		records_invalid_map = "<v>[#] <r>נראה כי מפה זו אינה חלק ממפות פארקור... אינכם יכולים להגיש שיא בשבילה!",
		records_not_fastest = "<v>[#] <r>נראה כי אינך השחקן הכי מהיר בחדר...",
		records_already_submitted = "<v>[#] <r>כבר הגשת את השיא שלך בשביל מפה זו!",
		records_submitted = "<v>[#] <d>השיא שלך למפה <b>%s</b> הוגש.",
	
		-- Quests
	
		-- Christmas
	
		-- Halloween
	
		-- Lemonade
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>אתה במצב AFK</b></bv>\nזוז כדי לחזור</font>\n\n<font size='30'><u><t>תזכורות:</t></u></font>\n\n<font size='15'><r>שחקנים עם קו אדום מעליהם אינם מעוניינים בעזרה!\nהטרלת/חסימת שחקנים אחרים בפארקור אסורה!<d>\nהצטרפו ל<cep><a href='event:discord'>שרת הדיסקורד</a></cep> שלנו!\nרוצה לתרום קוד? ראה את <cep><a href='event:github'>מאגר ה-GitHub</a></cep> שלנו.\nיש לך מפה טובה להגיש?  שלח את זה ב<cep><a href='event:map_submission'>נושא הגשת המפות</a></cep> שלנו\nבידקו את <cep><a href='event:forum'>הנושא הרשמי</a></cep> שלנו למידע נוסף!\nתמוך בנו על ידי <cep><a href='event:donate'>תרומה!</a></cep>",
		options = "<p align='center'><font size='20'>אפשרויות פארקור</font></p>\n\nהשתמש במקלדת <b>QWERTY</b> (כבה אם <b>AZERTY</b> בשימוש)\n\nהשתמש באות <b>צ</b> במקום <b>/mort</b> (משבית את <b>DEL</b>)\n\nהראה את זמן טעינת הכוחות\n\nהראה כפתור כוחות\n\nהראה כפתור עזרה\n\nהראה הכרזות השלמת מפות\n\nהצג סימן 'ללא עזרה'\n\nDisable all UI (leaderboard, help, shop etc.) hotkeys",
		cooldown = "<v>[#] <r>המתן מספר שניות לפני שאתה עושה זאת.",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><b>QWERTY</b> מקלדת\n\n<b>הסתר</b> ספירת מפות\n\nהשתמש ב<b>מקשים מקוריים</b>",
		unlock_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>השלם <v>%s</v> מפות<font size='5'>\n\n</font>בכדי להשיג<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>השלם <v>%s</v> מפות<font size='5'>\n\n</font>כדי לשדרג ל<font size='5'>\n\n</font><v>%s</v>",
		unlock_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>דרגה <v>%s</v><font size='5'>\n\n</font>בכדי להשיג<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>דרגה <v>%s</v><font size='5'>\n\n</font>כדי לשדרג ל<font size='5'>\n\n</font><v>%s</v>",
		maps_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>מפות שהושלמו",
		overall_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>לוח תוצאות כללי",
		weekly_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>לוח תוצאות שבועי",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>תגים (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>מספר המפות של שחקן זה הינו פרטי. <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\nדרגה בלוח התוצאות הכללי: <b><v>%s</v></b>\n\nדרגה בלוח התוצאות השבועי: <b><v>%s</v></b>\n\n%s%s",
		map_count = "מספר מפות: <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		help_badge = "תגים הינם הישגים ששחקן יכול לקבל. לחץ עליהם על מנת לקבל פירוט.",
		help_private_maps = "משתמש זה אינו מעוניין לשתף את מספר המפות שלו בפומבי! אתה יכול להסתיר את זה גם בפרופיל שלך.",
		help_yellow_maps = "מפות בצהוב הן מפות שהושלמו בשבוע זה.",
		help_red_maps = "מפות באדום הן מפות שהושלמו בשעה האחרונה.",
		help_badge_1 = "משתמש זה היה חלק מצוות הפארקור בעבר.",
		help_badge_2 = "משתמש זה נמצא או היה בעמוד הראשון של לוח התוצאות הכללי.",
		help_badge_3 = "משתמש זה נמצא או היה בעמוד השני של לוח התוצאות הכללי.",
		help_badge_4 = "משתמש זה נמצא או היה בעמוד השלישי של לוח התוצאות הכללי.",
		help_badge_5 = "משתמש זה נמצא או היה בעמוד הרביעי של לוח התוצאות הכללי.",
		help_badge_6 = "משתמש זה נמצא או היה בעמוד החמישי של לוח התוצאות הכללי.",
		help_badge_7 = "שחקן זה היה בפודיום בסוף של לוח התוצאות השבועי בסוף שבוע",
		help_badge_8 = "השחקן הזה השיג שיא של 30 מפות תוך שעה.",
		help_badge_9 = "השחקן הזה השיג שיא של 35 מפות תוך שעה.",
		help_badge_10 = "השחקן הזה השיג שיא של 40 מפות תוך שעה.",
		help_badge_11 = "השחקן הזה השיג שיא של 45 מפות תוך שעה.",
		help_badge_12 = "השחקן הזה השיג שיא של 50 מפות תוך שעה.",
		help_badge_13 = "השחקן הזה השיג שיא של 55 מפות תוך שעה.",
		help_badge_17 = "שחקן זה אימת את משתמש הדיסקורד שלו בשרת הדיסקורד הרשמי של פארקור (כתבו <b>!discord</b>).",
		help_badge_18 = "שחקן זה עשה את הזמן המהיר ביותר במפה אחת.",
		help_badge_19 = "שחקן זה עשה את הזמן המהיר ביותר ב-5 מפות.",
		help_badge_20 = "שחקן זה עשה את הזמן המהיר ביותר ב-10 מפות.",
		help_badge_21 = "שחקן זה עשה את הזמן המהיר ביותר ב-15 מפות.",
		help_badge_22 = "שחקן זה עשה את הזמן המהיר ביותר ב-20 מפות.",
		help_badge_23 = "שחקן זה עשה את הזמן המהיר ביותר ב-25 מפות.",
		help_badge_24 = "שחקן זה עשה את הזמן המהיר ביותר ב-30 מפות.",
		help_badge_25 = "שחקן זה עשה את הזמן המהיר ביותר ב-35 מפות.",
		help_badge_26 = "שחקן זה עשה את הזמן המהיר ביותר ב-40 מפות.",
		make_public = "הפוך לציבורי",
		make_private = "הפוך לפרטי",
		moderators = "מנהלים",
		mappers = "צוות מפות",
		managers = "מנהלי צוות",
		administrators = "אדמינים",
		close = "סגור",
		cant_load_bot_profile = "<v>[#] <r>אינך יכול לראות את הפרופיל של הבוט הזה כיוון שפארקור משתמש בו באופן פנימי כדי לעבוד בצורה ראויה.",
		cant_load_profile = "<v>[#] <r>השחקן <b>%s</b> ככל הנראה מנותק או איננו קיים.",
		like_map = "האם אתה אוהב את המפה הזו?",
		yes = "כן",
		no = "לא",
		idk = "לא יודע",
		vote_map = "<font color='#ffffff' size='13'><b>האם אתה אוהב את המפה הזו? <font size='14'><a href='event:mapPollYes'><PT>כן</a> <a href='event:mapPollidk'><N>לא יודע</a> <a href='event:mapPollNo'><R>לא</a>",
		unknown = "לא ידוע",
		powers = "כוחות",
		press = "<vp>לחץ %s",
		click = "<vp>לחיצה שמאלית",
		ranking_pos = "דרגה #%s",
		completed_maps = "<p align='center'><BV><B>מפות שהושלמו: %s</B></p></BV>",
		leaderboard = "לוח תוצאות",
		position = "<V><p align='center'>דרגה",
		username = "<V><p align='center'>שם משתמש",
		community = "<V><p align='center'>קהילה",
		completed = "<V><p align='center'>מפות שהושלמו",
		overall_lb = "כללי",
		weekly_lb = "שבועי",
		new_lang = "<v>[#] <d>השפה הוגדרה ל-עברית",
	
		-- Power names
		balloon = "בלון",
		masterBalloon = "בלון II",
		bubble = "בלון III",
		fly = "תעופה",
		snowball = "כדור שלג",
		speed = "מהירות",
		teleport = "שיגור",
		smallbox = "קופסא קטנה",
		cloud = "ענן",
		rip = "קבר",
		choco = "קרש שוקולד",
		bigBox = "קופסא גדולה",
		trampoline = "טרמפולינה",
		toilet = "אסלה",
		pig = "חזיר",
		sink = "כיור",
		bathtub = "אמבטיה",
		campfire = "מדורה",
		chair = "כסא",
		link = "נפש תאומה",
	}
	--[[ End of file translations/parkour/he.lua ]]--
	--[[ File translations/parkour/hu.lua ]]--
	translations.hu = {
		name = "hu",
		fullname = "Magyar",
	
		-- Error messages
		corrupt_map = "<r>Sérült pálya. Egy másik pálya betöltése folyamatban...",
		corrupt_map_no_perm = "<r>[HIBA] <n>Ez a pálya nincs megfelelően védve.",
		corrupt_map_hole = "<r>[HIBA] <n>A parkour pályák nem tartalmazhatnak egérlyukat.",
		corrupt_map_vanilla = "<r>[HIBA] <n>Nem található információ a pályáról.",
		corrupt_map_mouse_start = "<r>[HIBA] <n>Ennek a pályának rendelkeznie kell egy kezdőponttal (egér spawnpointja).",
		corrupt_map_needing_chair = "<r>[HIBA] <n>A pályának rendelkeznie kell egy fotellel.",
		corrupt_map_missing_checkpoints = "<r>[HIBA] <n>A pályának rendelkeznie kell legalább egy ellenőrző ponttal (sárga szög).",
		corrupt_data = "<r>Sajnos az adataid megsérültek, így újra lettek állítva.",
		min_players = "<r>Az adatok mentéséhez legalább 4 egérnek tartózkodnia kell a szobában. <bl>[%s/%s]",
		tribe_house = "<r>Az adatok nem kerülnek megntésre a törzsházakban.",
		invalid_syntax = "<r>Érvénytelen szintakszis.",
		code_error = "<r>Hiba jelent meg: <bl>%s-%s-%s %s",
		emergency_mode = "<r>Vészleállítás kezdeményezése, új játékosok nem engedélyezettek. Kérjük, menj egy másik #parkour szobába.",
		leaderboard_not_loaded = "<r>A ranglista még nem töltött be. Várj egy percet.",
		max_power_keys = "<v>[#] <r>Legfeljebb %s képességet használhatsz ugyanazon a billentyűgombon.",
		room_name_length = "<ROSE><b>[HIBA]</b> A szoba neve túllépi a megengedett <b>45</b> karakterszámot. Válassz egy rövidebb nevet.",
	
		-- Help window
		help = "Segítség",
		staff = "Személyzet",
		rules = "Szabályzat",
		contribute = "Hozzájárulás",
		changelog = "Hírek",
		help_help = "<p align = 'center'><font size = '14'>Üdvözlünk a <T>#parkour</T>-on!</font></p>\n<font size = '11'><p align='center'><J>A célod, hogy elérd az összes ellenőrző pontot, miközben teljesíted a pályát.</J></p>\n\n<N>• Nyomd meg az <O>O</O> betűt, írd be a <O>!op</O> parancsot vagy kattints a  <O>konfigurációs gombra</O> a <T>beállítások menüjéhez</T> való megnyitáshoz.\n• Nyomd meg a <O>P</O> gombot vagy kattints a <O>kéz ikonra</O> a jobb felső sarokban a <T>képességek menüjéhez</T> való megnyitáshoz.\n• Nyomd meg az <O>L</O> gombot vagy írd be a <O>!lb</O> parancsot a <T>ranglista</T> megnyitásához.\n• Nyomd meg az <O>M</O> gombot vagy a <O>Delete</O> gombot <T>/mort</T> parancshoz, megváltoztathatod a gombokat az <J>Beállítások</J> menüben.\n• Ha szeretnél többet tudni a <O>személyzetről</O> és a <O>parkour szabályairól</O>, akkor kattints a <T>Személyzet</T> és <T>Szabályzat</T> fülre.\n• Kattints <a href='event:discord'><o>ide</o></a> a Discord meghívó linkért és <a href='event:map_submission'><o>ide</o></a> kattintva megkaphatod a pályabenyújtási téma linkjét.\n• Használd a <o>fel</o> és <o>le</o> nyilakat, amikor görgetned kell a menüben.\n\n<p align = 'center'><font size = '13'><T>A hozzájárulások már nyitva vannak! További részletekért kattints a <O>Hozzájárulás</O> fülre!</T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>FELHÍVÁS: A Parkour személyzet NEM Transformice személyzet és NEM rendelkeznek hatalommal a játékban, csak a modulon belül.</r>\nA Parkour személyzete gondoskodik arról, hogy a modul zökkenőmentesen működjön minimális problémákkal. Ők mindig rendelkezésre állnak, hogy szükség esetén segítsék a játékosokat.</font></p>\nÍrd be a <D>!staff</D> parancsot a chatbe, hogy lásd a személyzet listáját.\n\n<font color = '#E7342A'>Rendszergazdák <i>(admin)</i>:</font> Ők felelnek a modul karbantartásáért az új frissítések és hibák kijavításával.\n\n<font color = '#D0A9F0'>Csapatvezetők <i>(manager)</i>:</font> Ők felügyelik a Moderátorok és Pálya legénység csapatát odafigyelve arra, hogy megfelelően végezzék a munkájukat. Továbbá ők felelősek az új tagok toborzásáért a személyzet csapatába.\n\n<font color = '#FFAAAA'>Moderátorok <i>(mod)</i>:</font> Ők felelnek a modul szabályzatának betartásáért és a rájuk nem hallgató személyek büntetéséért.\n\n<font color = '#25C059'>Pálya legénység <i>(mapper)</i>:</font> Ők felelnek a pályák felülvizsgálatáért, hozzáadásáért és eltávolításáért a modulon belül annak érdekében, hogy a játékmenet élvezetes legyen.",
		help_contribute = "<font size='14'>\n<p align='center'>A parkour menedzsment csapata szereti a nyílt forráskódot, mert ez <t>segít a közösségnek</t>. <o>Megtekintheted</o> és <o>módosíthatod</o> a nyílt forráskódot a <o><u><a href='event:github'>GitHub</a></u></oú>-on.\n\nA modul karbantartása <t>szigorúan önkéntes</t>, ezért a <t>kód</t> olvasásával, <t>hibajelentésekkel</t>, <t>javaslatokkal</t> és <t>pályakészítéssel</t> kapcsolatos bármilyen segítséget <u>mindig örömmel fogadunk és értékeljük</u>.\nTehetsz <vp>hibajelentéseket</vp> és <vp>javaslatokat</vp> a <o><u><a href='event:discord'>Discord</a></u></o>-on és/vagy <o><u><a href='event:github'>GitHub</a></u></o>-on.\nA <vp>pályádat beküldheted</vp> a mi <o><u><a href='event:map_submission'>Fórum témánkba</a></u></o>.\n\nA parkour fenntartása nem drága, de nem is ingyenes. Szeretnénk, ha <t>bármekkora összeggel</t> támogatnál minket <o><u><a href='event:donate'>ide</a></u></o> kattintva.\n<u>Minden támogatás a modul fejlesztésére irányul.</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>Verzió 2.15.0 - 1/12/2023</o></p>\n\n<font size='11'>• <font size='13'>Küldetésrendszer kivitelezve. (Nyomd meg a  <J><B>,</B></J> hogy megnyisd a küldetés oldalt.)\n\n<font size='11'>• <font size='13'>Hozzáadtunk a lehetőséget a gyorsbillenytűk letiltására minden felülethez, mint pl. ranglista, súgó, bolt, stb.)\n\n<font size='11'>• <font size='13'>Hozzáadtuk a <B><J>!cp [JátékosNév#tag]</J></B> parancsot hogy be tudd állítani a saját szintedet az adott játékos szintjére.",
	
		-- Report Window
	
		-- Congratulation messages
		reached_level = "<d>Gratulálunk! Elérted a következő szintet: <vp>%s</vp>. (<t>%ss</t>)",
		finished = "<d><o>%s</o> befejezte a parkour pályát <vp>%s</vp> másodperc alatt. <fc>Gratulálunk!",
		unlocked_power = "<ce><d>%s</d> feloldotta a(z) <vp>%s</vp> képességet.",
	
		-- Information messages
		mod_apps = "<j>A Parkour Moderátor jelentkezések nyitva vannak! Használd ezt a linket: <rose>%s",
		staff_power = "<r>A parkour személyzetének <b>nincs</b> hatalma a #parkour pályákon kívül.",
		donate = "<vp>Írd be a <b>!donate</b> parancsot, ha adományozni szeretnél a modul részére!",
		paused_events = "<cep><b>[Figyelem!]</b> <n>A modul elérte a kritikus határát, így szüneteltetés alatt áll.",
		resumed_events = "<n2>A modul folytatódik.",
		welcome = "<n>Üdvözlünk a <t>#parkour</t>-on!",
		module_update = "<r><b>[Figyelem!]</b> <n>A modul frissül <d>%02d:%02d</d> percen belül.",
		leaderboard_loaded = "<j>A ranglista be lett töltve. Nyomd meg az <b>L</b> gombot a megnyitásához.",
		kill_minutes = "<R>A képességeidet %s percre letiltottuk.",
		permbanned = "<r>Véglegesen ki lettél tiltva a #parkour-ból.",
		tempbanned = "<r>Ki lettél tiltva %s másodpercre a #parkour-ból.",
		forum_topic = "<rose>Ha szeretnél több információt a modulról látogasd meg a linket: %s",
		report = "<j>Szeretnél jelenteni egy parkour játékost? <t><b>!report Felhasználónév#0000 [indok]</b></t>",
		killed = "<v>[#] <r>A parkour szabályainak megsértése miatt %s percig nem használhatod képességeidet. A szabályok folyamatos megsértése kitiltást von maga után. Nyomd meg a <b>H</b> gombot a szabályok áttekintéséhez.",
		mapper_event = "<CE><B>Parkour pályakészítő verseny 2024:</B>\n<n>Mutasd meg a kreativitásodat pályakészítésben, hogy esélyed legyen nyerni<D>sajt érmét <n>és <pt>parkour érmét<n>!\n<R>Jelentkezni lehet eddig: <B>Január 31, 2024</B>.\n<PS>Több infóért látogass el ide: %s",
		cmd_usage_report = "<j>Használat: <bl>!report [Játékos#1234] [indok]",
		reported_not_here = "<bl>A jelentett játékosnak ebben a szobában kell lennie.",
		reported_invalid = "<bl>Ezt a játékost nem lehet jelenteni.",
		reason_too_short = "<bl>A jelentés indoka túl rövid.",
		report_done = "<j>Köszönjük a jelentésed.",
		nohelp = "<r>Most jelzed a többieknek, hogy nem kérsz segítséget azzal, hogy bekapcsoltad a piros vonalat. Nyomd meg ezt <v>F</v> hogy megváltoztasd.",
		quest_map = "<ch>A küldetés pályád @%s itt van!",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>Szóval a visszaszámlálás elkezdődött...",
		easter_egg_1 = "<ch>Kevesebb, mint 24 óra maradt hátra!",
		easter_egg_2 = "<ch>Wow, korán érkeztél! Túl izgatott vagy?",
		easter_egg_3 = "<ch>A meglepetés már vár...",
		easter_egg_4 = "<ch>Tudod, hogy mi fog történni...?",
		easter_egg_5 = "<ch>Az óra ketyeg tovább...",
		easter_egg_6 = "<ch>A meglepetés már közel!",
		easter_egg_7 = "<ch>A party épphogy kezdődik...",
		easter_egg_8 = "<ch>Csekkold az órád, eljött már az idő?",
		easter_egg_9 = "<ch>Légy óvatos, az idő eltelik...",
		easter_egg_10 = "<ch>Csak dőlj hátra és pihenj, nemsoká holnap lesz!",
		easter_egg_11 = "<ch>Feküdj le hamar, úgy gyorsabban telik az idő!",
		easter_egg_12 = "<ch>A türelem egy jó tulajdonság",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
		anniversary = "<bv>Dupla parkour érmék jövő héten (francia idő szerint) és minden képesség elérhető a parkour szülinapi hetén!",
		anniversary_start = "<rose>A PARKOUR SZÜLINAPI HETE VAN! Dupla érmék és minden képesség aktiválva van. Köszönjük a támogatást, és hogy játszol a modulon!",
		anniversary_end = "<rose>A parkour szülinapi hete véget ért. Parkour's birthday week has ended. Köszönjük a támogatást, és hogy játszol a modulon!",
	
		-- Records
		records_enabled = "<v>[#] <d>Rekord mód lett aktiválva ebben a szobában. Az adatok nem számítanak és a képességek nem engedélyezettek!\nTöbb információt találhatsz a Rekordról itt: <b>%s</b>",
		records_admin = "<v>[#] <d>Egy adminisztrátor vagy ebben a Rekord szobában. Használhatod a <b>!map</b>, <b>!setcp</b>, <b>!pw</b> és <b>!time</b> parancsokat.",
		records_completed = "<v>[#] <d>Teljesítetted a pályát! Ha újra akarod csinálni, írd be: <b>!redo</b>.",
		records_submit = "<v>[#] <d>Hűha! Úgy tűnik, te voltál a leggyorsabb a szobában. Ha be szeretnéd küldeni a rekordod, írd be: <b>!submit</b>.",
		records_invalid_map = "<v>[#] <r>Úgy tűnik, hogy ez a pálya nincs a Parkour körforgásában... Nem tudod benyújtani a rekordod!",
		records_not_fastest = "<v>[#] <r>Úgy tűnik, nem te vagy a leggyorsabb játékos a szobában...",
		records_already_submitted = "<v>[#] <r>Már beküldted a rekordod ehhez a pályához!",
		records_submitted = "<v>[#] <d>A <b>%s</b> rekordod ehhez a pályához be lett küldve.",
	
		-- Quests
		daily_q = "Napi",
		weekly_q = "Heti",
		daily_quests = "<p align='center'><font size='20'><B><D>Napi küldetések</D></B></font>",
		weekly_quests = "<p align='center'><font size='20'><B><D>Heti küldetések</D></B></font>",
		quest_1 = "Teljesíts  <B><D>%s/%s</D></B> pályát.",
		quest_2 = "Gyűjts <B><D>%s/%s</D></B> checkpointot.",
		quest_3 = "Teljesítsd bármelyik pályát az első helyen <B><D>%s/%s</D></B> alkalommal.",
		quest_4 = "Teljesíts egy pályát kevesebb mint <B><D>%s</D></B> másodperc alatt.",
		quest_5 = "Teljesítsd ezt a pályát: <B><D>@%s</D></B>",
		quest_6 = "Használd a/z <PT><b>%s</b></PT> képességet <B><D>%s/%s</D></B> alkalommal.",
		next_reset = "<b><D>Frissül:\n</b></D>%s",
		quest_completed = "<b><D>Gratulálunk!</D></b> \nTeljesítetted a %s küldetést!",
		quest_reset = "<V>[#]</V> <O>A %s küldetéseid frissültek.</O>",
	
		-- Christmas
		find_gift1 = "<ch>Mikulás épp itt volt! Vadássz a Karácsonyi ajándék után a pályán, és bontsd ki a meglepetést!",
		find_gift2 = "<ch>Cseng és bong az út! Egy különleges Karácsonyi ajándék csodás módon előbukkant a pályán - keresd meg!",
		find_gift3 = "<ch>Ho, ho, hó! Mikulás kis segédje itthagyott egy ajándékot neked, hogy megtaláld az aktuális pályán!",
		find_gift4 = "<ch>Karácsony szelleme már köztünk száll! Találd meg a rejtett Karácsonyi ajándékot a pályán!",
		find_gift5 = "<ch>Boldog Parkourácsonyt! A manók elrejtettek egy titkos ajándékot neked. Meg fogod tudni találni?",
		found_gift1 = "<ch>Hurrá! <J>%s</J> kibontotta az ajándékot és talált <J>%s</J> érmét benne!",
		found_gift2 = "<ch>Hurrá, <J>%s</J>! Te nyertél <J>%s</J> fényes érmét a Mikulás varázslatos ajándékából!",
		found_gift3 = "<ch>A nyertes épp <J>%s</J>! <J>%s</J> érmével gazdagabb, Mikulásnak köszönhetően!",
		found_gift4 = "<ch>Gratuláció neked <J>%s</J> mert nyertél <J>%s</J> érmét! A Karácsony szelleme fényesen ragyog!",
		found_gift5 = "<ch>Mikulás ajándéka megjutalmazta <J>%s</J> -t <J>%s</J> káprázatos érmével!",
	
		-- Halloween
	
		-- Lemonade
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>AFK MÓDBAN VAGY</b></bv>\nMOZOGJ HOGY ÚJRAÉLEDJ</font>\n\n<font size='30'><u><t>Emlékeztetők:</t></u></font>\n\n<font size='15'><r>A játékosok piros vonallal a fejük felett nem kérnek segítséget!\nTrollkodás/blokkolás más játékosokkal szemben a parkourban NEM megengedett!<d>\nCsatlakozz a <cep><a href='event:discord'>discord szerverünkhöz</a></cep>!\nSzertnél közreműködni kódolással? Tekintsd meg a <cep><a href='event:github'>github gyűjteményünket</a></cep>\nVan egy jó pályád amit bemutatnál? Posztold ki a <cep><a href='event:map_submission'>pálya beadvány témához</a></cep>\nCsekkold le a <cep><a href='event:forum'>official topic fület</a></cep> több információért!\nTámogass minket <cep><a href='event:donate'>adománnyal!</a></cep>",
		options = "<p align='center'><font size='20'>Parkour Beállítások</font></p>\n\nHasználd a <b>QWERTY</b> billentyűzetet (tiltsd le, ha <b>AZERTY</b>-d van)\n\nHasználd az <J><a href='event:keyboardmort:'><u><b>%s</b></u></a></J> gombot a <b>/mort</b> parancshoz (tiltsd le, ha <b>DEL</b> legyen)\n\nMutassa a képességek újratöltési idejét\n\nMutasd a felület gombokat\n\nÜdvözlő üzenet\n\nMutassa a teljesített pályák mennyiségét\n\nJelenítse meg a <b>nincs segítség</b> szimbólumot\n\nGyorsbillentyűk kikapcsolása (ranglista, segítség, bolt, stb.)",
		cooldown = "<v>[#] <r>Várj néhány másodpercet, mielőtt újra ezt tennéd.",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><b>QWERTY</b> billentyűzet\n\nTeljesített pályák <b>elrejtése</b>\n\nUse <b>default key</b>",
		unlock_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Teljesíts <v>%s</v> pályát<font size='5'>\n\n</font>a(z) <v>%s</v><font size='5'>\n\n</font>feloldásához",
		upgrade_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Teljesíts <v>%s</v> pályát<font size='5'>\n\n</font>a(z) <v>%s</v><font size='5'>\n\n</font>frissítéséhez",
		unlock_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Érd el a(z) <v>%s</v><font size='5'>\n\n</font>rangot a(z) <v>%s</v><font size='5'>\n\n</font>feloldásához",
		upgrade_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Érd el a(z) <v>%s</v><font size='5'>\n\n</font>rangot a(z) <v>%s</v><font size='5'>\n\n</font>frissítéséhez",
		maps_info = "<p align='center'><font size='11' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Teljesített pálya",
		overall_info = "<p align='center'><font size='11' face='Lucida Console,Liberation Mono,Courier New'>Pozíció a Teljes ranglistán:<font size='5'>\n\n</font><b><v>%s</v></b>",
		weekly_info = "<p align='center'><font size='11' face='Lucida Console,Liberation Mono,Courier New'>Pozíció a Heti ranglistán:<font size='5'>\n\n</font><b><v>%s</v></b>",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>Kitűzők (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>A játékos teljesített pályáinak száma privát. <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\nPozíció a Teljes ranglistán: <b><v>%s</v></b>\n\nPozíció a Heti ranglistán: <b><v>%s</v></b>\n\n%s%s",
		map_count = "Pályák száma: <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		title_count = "<b><j>«!»</j></b> Befejezett pályák: <b><a href='event:_help:map_count_title'><v>%s</v></a></b>\n\n<b><j>«!»</j></b> Összegyűjtött ellenőrző pontok: <b><a href='event:_help:checkpoint_count_title'><v>%s</v></a></b>",
		help_badge = "A Kitűzők olyan eredmények, melyeket a játékosok szerezhetnek. Kattints rájuk, hogy lásd a leírásukat.",
		help_private_maps = "A játékos nem szeretné nyilvánosan megosztani a Teljesített pályáinak a számát! Te is elrejtheted a profilodon.",
		help_yellow_maps = "A sárga pálya teljesítve lett ezen a héten.",
		help_red_maps = "A piros pálya teljesítve lett az elmúlt egy órában.",
		help_map_count_title = "Szerezhetsz <b>Transformice</b> címeket, ha befejezed a pályákat.",
		help_checkpoint_count_title = "Szerezhetsz <b>Transformice</b> címeket, ha eléred az összes ellenőrző pontot.",
		help_badge_1 = "Ez a játékos korábban a parkour személyzetének tagjai között volt.",
		help_badge_2 = "Ez a játékos Teljes ranglistán az 1. oldalon van/volt.",
		help_badge_3 = "Ez a játékos Teljes ranglistán az 2. oldalon van/volt.",
		help_badge_4 = "Ez a játékos Teljes ranglistán az 3. oldalon van/volt.",
		help_badge_5 = "Ez a játékos Teljes ranglistán az 4. oldalon van/volt.",
		help_badge_6 = "Ez a játékos Teljes ranglistán az 6. oldalon van/volt.",
		help_badge_7 = "Ez a játékos a Heti ranglistán a dobogón volt.",
		help_badge_8 = "Ennek a játékosnak a rekordja 30 pálya/óra.",
		help_badge_9 = "Ennek a játékosnak a rekordja 35 pálya/óra.",
		help_badge_10 = "Ennek a játékosnak a rekordja 40 pálya/óra.",
		help_badge_11 = "Ennek a játékosnak a rekordja 45 pálya/óra.",
		help_badge_12 = "Ennek a játékosnak a rekordja 50 pálya/óra.",
		help_badge_13 = "Ennek a játékosnak a rekordja 55 pálya/óra.",
		help_badge_17 = "Ez a játékos hitelesítette a discord fiókját a Parkour hivatalos Discord szerverén (írd be <b>!discord</b>).",
		help_badge_18 = "Ez a játékos volt a leggyorsabb a pályán 1 alkalommal.",
		help_badge_19 = "Ez a játékos volt a leggyorsabb a pályán 5 alkalommal.",
		help_badge_20 = "Ez a játékos volt a leggyorsabb a pályán 10 alkalommal.",
		help_badge_21 = "Ez a játékos volt a leggyorsabb a pályán 15 alkalommal.",
		help_badge_22 = "Ez a játékos volt a leggyorsabb a pályán 20 alkalommal.",
		help_badge_23 = "Ez a játékos volt a leggyorsabb a pályán 25 alkalommal.",
		help_badge_24 = "Ez a játékos volt a leggyorsabb a pályán 30 alkalommal.",
		help_badge_25 = "Ez a játékos volt a leggyorsabb a pályán 35 alkalommal.",
		help_badge_26 = "Ez a játékos volt a leggyorsabb a pályán 40 alkalommal.",
		make_public = "nyilvános",
		make_private = "privát",
		moderators = "Moderátorok",
		mappers = "Pálya legénység",
		managers = "Csapatvezetők",
		administrators = "Rendszergazdák",
		close = "Bezár",
		cant_load_bot_profile = "<v>[#] <r>Nem láthatod ennek a BOT-nak a profilját, mivel valószínűleg a #parkour a belső működésekhez használja.",
		cant_load_profile = "<v>[#] <r><b>%s</b> felhasználó kijelentkezett állapotban van vagy nem létezik.",
		like_map = "Tetszik ez a pálya?",
		yes = "Igen",
		no = "Nem",
		idk = "Nem tudom",
		vote_map = "<font color='#ffffff' size='13'><b>Tetszik ez a pálya? <font size='14'><a href='event:mapPollYes'><PT>Igen</a> <a href='event:mapPollidk'><N>Nem tudom</a> <a href='event:mapPollNo'><R>Nem</a>",
		unknown = "Ismeretlen",
		powers = "Képességek",
		press = "<vp>Nyomd meg: %s",
		click = "<vp>Bal klikk",
		ranking_pos = "Rang #%s",
		completed_maps = "<p align='center'><BV><B>Teljesített pályák: %s</B></p></BV>",
		leaderboard = "Ranglista",
		position = "<V><p align='center'>Pozíció",
		username = "<V><p align='center'>Felhasználónév",
		community = "<V><p align='center'>Közösség",
		completed = "<V><p align='center'>Teljesített pályák",
		overall_lb = "Teljes",
		weekly_lb = "Heti",
		new_lang = "<v>[#] <d>A játék nyelvét Magyarra változtattad",
		room = "Szoba",
		time = "Idő",
		buy = "Buy",
		equip = "Equip",
		equipped = "<font size = '10'>Equipped</font>",
		saving = "<p align='right'>Mentés...",
		new_image = "<J>A kinézeted megváltozott. Vissza tudod állítani az eredeti állapotba, ha beírod az !image parancsot",
		smol_best = "<j>Új vezetője a smol szobának: %s , %s pálya teljesítésével!",
	
		-- Power names
		balloon = "Léggömb",
		masterBalloon = "Léggömb II",
		bubble = "Léggömb III",
		fly = "Repülés",
		snowball = "Hógolyó",
		speed = "Gyorsítás",
		teleport = "Teleport",
		smallbox = "Kis doboz",
		cloud = "Felhő",
		rip = "Sírkő",
		choco = "Csokoládé deszka",
		bigBox = "Nagy doboz",
		trampoline = "Trambulin",
		toilet = "Toalet",
		pig = "Malac",
		sink = "Mosdókagyló",
		bathtub = "Fürdőkád",
		campfire = "Tábortűz",
		chair = "Szék",
		link = "Lélektárs",
	}
	--[[ End of file translations/parkour/hu.lua ]]--
	--[[ File translations/parkour/id.lua ]]--
	translations.id = {
		name = "id",
		fullname = "Bahasa Indonesia",
	
		-- Error messages
		corrupt_map = "<r>Peta rusak. Sedang Memuat peta lainnya.",
		corrupt_map_no_perm = "<r>[KESALAHAN] <n>Peta ini tidak dilindungi dengan benar.",
		corrupt_map_hole = "<r>[KESALAHAN] <n>Peta parkour tidak boleh mengandung lubang tikus.",
		corrupt_map_vanilla = "<r>[KESALAHAN] <n>Tidak bisa mendapatkan informasi dari peta ini.",
		corrupt_map_mouse_start = "<r>[KESALAHAN] <n>Peta ini harus memiliki posisi awal (titik spawn tikus).",
		corrupt_map_needing_chair = "<r>[KESALAHAN] <n>Peta harus memiliki kursi di akhir.",
		corrupt_map_missing_checkpoints = "<r>[KESALAHAN] <n>Peta harus memiliki setidaknya satu cekpoin (paku kuning).",
		corrupt_data = "<r>Sayangnya, data anda rusak dan telah disetel ulang.",
		min_players = "<r>Untuk menyimpan data anda, setidaknya ada 4 pemain unik di ruangan ini. <bl>[%s/%s]",
		tribe_house = "<r>Data tidak akan tersimpan di Rumah suku.",
		invalid_syntax = "<r>Sintaks tidak valid.",
		code_error = "<r>Terjadi kesalahan: <bl>%s-%s-%s %s",
		emergency_mode = "<r>Penghentian darurat, tidak ada pemain baru diizinkan. Dimohon untuk pergi ke ruangan #parkour lain.",
		leaderboard_not_loaded = "<r>Papan peringkat belum bisa dimuat. Mohon Tunggu sebentar.",
		max_power_keys = "<v>[#] <r>Anda hanya bisa memiliki paling banyak %s kemampuan dengan kata kunci yang sama.",
		room_name_length = "<ROSE><b>[KESALAHAN]</b> Nama ruangan melebihi panjang yang diizinkan yaitu <b>45</b> karakter. Silakan pilih nama yang lebih pendek.",
	
		-- Help window
		help = "Bantuan",
		staff = "Staff",
		rules = "Peraturan",
		contribute = "Kontribusi",
		changelog = "Berita",
		help_help = "<p align = 'center'><font size = '14'>Selamat datang di ruangan <T>#parkour!</T></font></p>\n<font size = '12'><p align='center'><J>Tujuan anda adalah meraih semua cekpoin sebelum menyelesaikan peta</J></p>\n\n<N>• Tekan <O>O</O>, ketik <O>!op</O> atau klik pada <O>tombol konfigurasi</O> untuk membuka <T>menu Opsi</T>.\n• Tekan <O>P</O> atau klik <O>ikon kepalan tangan</O> pada kanan atas untuk membuka <T>menu Kemampuan</T>.\n• Tekan <O>L</O> atau ketik <O>!lb</O> untuk membuka <T>Papan Peringkat</T>.\n• Tekan <O>M</O> atau tombol <O>Delete</O> untuk <T>/mort</T>, anda bisa mengaktifkan tombol di menu <J>Opsi</J>.\n• Untuk mengetahui <O>staf</O> kami dan <O>aturan parkour</O>, klik pada tab <T>Staf</T> dan <T>Peraturan</T>.\n• Klik <a href='event:discord'><o>disini</o></a> untuk mendapatkan tautan discord dan <a href='event:map_submission'><o>disini</o></a> untuk mendapatkan tautan topik mengenai pengajuan peta.\n• Gunakan <o>atas</o> dan <o>bawah</o> tombol panah ketika anda ingin melakukan scroll.\n\n<p align = 'center'><font size = '13'><T>Kontribusi telah dibuka! Untuk info lebih lanjut, klik pada tab <O>Kontribusi</O>!</T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>DISCLAIMER: Staf Parkour BUKAN staf Transformice dan TIDAK memiliki wewenang apapun didalam game itu sendiri, hanya di dalam modul.</r>\nStaf parkour memastikan modul berjalan sempurna dengan masalah yang minim, dan akan selalu tersedia untuk membantu pemain kapan pun dibutuhkan.</font></p>\nanda bisa mengetik <D>!staff</D> di chat untuk melihat list staf.\n\n<font color = '#E7342A'>Admin:</font> Mereka bertanggung jawab dalam mengembangkan modul dengan menambahkan update baru ataupun memperbaiki bug.\n\n<font color = '#D0A9F0'>Manager Tim:</font> Mereka mengawasi tim dari moderator dan mappers untuk memastikan mereka mengerjakan perkerjaan mereka dengan baik. Mereka juga bertanggung jawab untuk merekrut anggota baru ke tim staf.\n\n<font color = '#FFAAAA'>Moderator:</font> Mereka bertanggung jawab untuk menegakkan aturan dari modul dan memberikan sanksi untuk individu yang tidak mengikutinya.\n\n<font color = '#25C059'>Mappers:</font> Mereka bertanggung jawab dalam meninjau, menambahkan, menghapus peta yang ada di modul untuk memastikan permainan yang menyenangkan.",
		help_contribute = "<font size='14'>\n<p align='center'>Tim managemen parkour menyukai kode sumber terbuka karena itu  <t>membantu komunitas</t>. anda bisa <o>melihat</o> dan <o>memodifikasi</o> kode sumber dari <o><u><a href='event:github'>GitHub</a></u></o>.\n\nMemelihara modul <t>sepenuhnya bersifat sukarela</t>, sehingga bantuan mengenai <t>kode</t>, <t>laporan bug</t>, <t>saran</t> dan <t>pembuatan peta</t> selalu <u>diterima dan dihargai</u>.\nanda bisa <vp>melaporkan bug</vp> dan <vp>memberikan saran</vp> pada <o><u><a href='event:discord'>Discord</a></u></o> dan/atau <o><u><a href='event:github'>GitHub</a></u></o>.\nanda bisa <vp>mengirimkan peta anda</vp> di <o><u><a href='event:map_submission'>Forum Thread</a></u></o> kami.\n\nMemelihara parkour memang tidak mahal, tapi juga tidak gratis. Kami akan senang jika anda bisa membantu kami dengan <t>berdonasi berapapun jumlahnya</t> <o><u><a href='event:donate'>disini</a></u></o>.\n<u>Semua donasi akan digunakan untuk meningkatkan modul.</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>Versi 2.14.0 - 24/10/2023</o></p>\n\n<font size='11'>• <font size='13'>Menambahkan sistem toko, memungkinkan pemain untuk mendapakan koin dengan menyelesaikan peta dan membeli skin kotak kecil, kotak besar, balon, trampolin dan  papan cokelat",
	
		-- Report Window
	
		-- Congratulation messages
		reached_level = "<d>Selamat! Kamu telah menyelesaikan level <vp>%s</vp>. (<t>%ss</t>)",
		finished = "<d><o>%s</o> telah menyelesaikan parkour dalam <vp>%s</vp> detik, <fc>selamat!",
		unlocked_power = "<ce><d>%s</d> telah membuka kemampuan <vp>%s</vp>.",
	
		-- Information messages
		mod_apps = "<j>Aplikasi untuk moderator parkour telah dibuka! Gunakan link ini: <rose>%s",
		staff_power = "<p align='center'><font size='12'><r>Staf parkour <b>tidak memiliki</b> wewenang apapun di selain ruangan #parkour.",
		donate = "<vp>Ketik <b>!donate</b> jika anda ingin berdonasi untuk modul ini!",
		paused_events = "<cep><b>[Perhatian!]</b> <n>Modul mencapai batas kritis terpaksa dihentikan sementara.",
		resumed_events = "<n2>Modul telah dimulai kembali.",
		welcome = "<n>Selamat datang di <t>#parkour</t>!",
		module_update = "<r><b>[Perhatian!]</b> <n>Modul akan diperbarui dalam waktu <d>%02d:%02d</d>.",
		leaderboard_loaded = "<j>Papan peringkat sudah dimuat. Ketuk L untuk membukanya.",
		kill_minutes = "<R>Kemampuan anda dimatikan paksa selama %s menit.",
		permbanned = "<r>Anda telah diblokir selamanya di #parkour.",
		tempbanned = "<r>Anda telah diblokir dari #parkour selama %s menit.",
		forum_topic = "<rose>Untuk informasi lebih lanjut mengenai modul kunjungi tautan: %s",
		report = "<j>Ingin melaporkan pemain parkour? <t><b>!report Username#0000 [alasan]</b></t>",
		killed = "<v>[#] <r>Kamu dibatasi dalam menggunakan kekuatan selama %s menit karena melanggar aturan parkur. Pelanggaran yang berlanjut akan mendapatkan hukuman ban. Mohon menekan <b>H</b> untuk melihat aturan.",
		mapper_event = "<CE><B>Kontes Pembuatan Peta Parkour 2024:</B>\n<n>Tunjukkan kreativitas kamu dalam pembuatan peta untuk kesempatan memenangkan <D>koin keju <n>dan <pt>koin parkour<n>!\n<R>Pengajuan dibuka sampai <B>31 Januari 2024</B>.\n<PS>Untuk informasi lebih lanjut, kunjungi: %s",
		cmd_usage_report = "<j>Penggunaan: <bl>!report [Pemain#1234] [alasan]",
		reported_not_here = "<bl>Pemain yang dilaporkan harus berada di ruangan ini.",
		reported_invalid = "<bl>Pemain ini tidak dapat dilaporkan.",
		reason_too_short = "<bl>Alasan laporan terlalu singkat.",
		report_done = "<j>Terima kasih atas laporannya.",
		nohelp = "<r>Anda sekarang memberi tahu orang lain bahwa Anda tidak ingin bantuan dengan mengaktifkan garis merah. Tekan <v>F</v> untuk mengalihkan.",
		quest_map = "<ch>Peta quest Anda @%s ada di sini!",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>Jadi penghitung waktu mundur dimulai...",
		easter_egg_1 = "<ch>Kurang dari 24 jam lagi!",
		easter_egg_2 = "<ch>Woah, anda terlalu cepat! Apakah anda bersemangat?",
		easter_egg_3 = "<ch>Sebuah kejutan sedang menunggu...",
		easter_egg_4 = "<ch>Apakah anda mengetahui apa yang akan terjadi...?",
		easter_egg_5 = "<ch>Jam terus berjalan...",
		easter_egg_6 = "<ch>Kejutannya sudah dekat!",
		easter_egg_7 = "<ch>Perayaannya akan segera dimulai...",
		easter_egg_8 = "<ch>Cek jam anda, apakah sudah waktunya?",
		easter_egg_9 = "<ch>Hati-hati, waktu terus berlalu...",
		easter_egg_10 = "<ch>Cukup duduk dan rileks, itu akan terjadi besok!",
		easter_egg_11 = "<ch>Ayo pergi tidur lebih cepat, itu akan membuat waktu lebih cepat!",
		easter_egg_12 = "<ch>Kesabaran adalah sebuah kebajikan",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
		anniversary = "<bv>Koin parkour berlipat dua minggu depan (waktu Prancis) dan semua kekuatan tersedia untuk minggu ulang tahun parkour!",
		anniversary_start = "<rose>INILAH MINGGU ULANG TAHUN PARKOUR! Koin parkour berlipat dua dan semua kekuatan telah diaktifkan. Terima kasih atas semua dukungan dan telah memainkan modul ini!",
		anniversary_end = "<rose>Minggu ulang tahun Parkour telah berakhir. Terima kasih atas semua dukungan dan telah memainkan modul ini!",
	
		-- Records
		records_enabled = "<v>[#] <d>Mode rekor diaktifkan di room ini. Statistik tidak dihitung dan kekuatan tidak diaktifkan!\nAnda bisa mencari informasi lebih lanjut mengenai rekor di <b>%s</b>",
		records_admin = "<v>[#] <d>Anda adalah admin di ruangan rekor ini. Anda bisa menggunakan perintah <b>!map</b>, <b>!setcp</b>, <b>!pw</b> dan <b>!time</b>.",
		records_completed = "<v>[#] <d>Anda telah menyelesaikan peta! Jika anda ingin mengulangi-nya lagi, ketik <b>!redo</b>.",
		records_submit = "<v>[#] <d>Wow! Sepertinya anda memiliki waktu tercepat di ruangan. Jika anda ingin mengirimkan rekor anda, ketik <b>!submit</b>.",
		records_invalid_map = "<v>[#] <r>Sepertinya ruangan ini tidak masuk dalam rotasi parkour... Anda tidak bisa mengirim rekor ini!",
		records_not_fastest = "<v>[#] <r>Sepertinya anda bukan pemain tercepat di ruangan ini...",
		records_already_submitted = "<v>[#] <r>Anda sudah mengirimkan rekor anda untuk peta ini!",
		records_submitted = "<v>[#] <d>Rekor anda untuk peta <b>%s</b> telah dikirim.",
	
		-- Quests
		daily_q = "Harian",
		weekly_q = "Mingguan",
		daily_quests = "<p align='center'><font size='20'><B><D>Kegiatan Harian</D></B></font>",
		weekly_quests = "<p align='center'><font size='20'><B><D>Kegiatan Mingguan</D></B></font>",
		quest_1 = "Menyelesaikan <B><D>%s/%s</D></B> peta.",
		quest_2 = "Kumpulkan <B><D>%s/%s</D></B> checkpoin.",
		quest_3 = "Selesaikan peta apa saja di posisi pertama <B><D>%s/%s</D></B> kali.",
		quest_4 = "Selesaikan peta di bawah <B><D>%s</D></B> detik.",
		quest_5 = "Selesaikan peta <B><D>@%s</D></B>",
		quest_6 = "Menggunakan kekuatan <PT><b>%s</b></PT> <B><D>%s/%s</D></B> kali.",
		next_reset = "<b><D>Atur ulang:\n</b></D>%s",
		quest_completed = "<b><D>Selamat!</D></b> \nKamu menyelesaikan kegiatan %s!",
		quest_reset = "<V>[#]</V> <O>Kegiatan %s kamu sudah di atur ulang.</O>",
	
		-- Christmas
		find_gift1 = "<ch>Santa baru saja datang! Cari hadiah Natal di peta dan buka kejutanmu!",
		find_gift2 = "<ch>Jingle sepanjang jalan! Sebuah hadiah Natal spesial telah muncul secara ajaib di peta – pergilah menemukannya!",
		find_gift3 = "<ch>Ho, ho, ho! Pembantu kecil Santa telah meninggalkan hadiah untukmu untuk ditemukan di peta saat ini!",
		find_gift4 = "<ch>Semangat Natal ada di udara! Temukan hadiah Natal yang tersembunyi di peta ini!",
		find_gift5 = "<ch>Selamat Parkourmas! Para elf telah menyembunyikan hadiah untukmu. Bisakah kamu menemukannya?",
		found_gift1 = "<ch>Hore! <J>%s</J> telah membuka hadiah dan menemukan <J>%s</J> koin di dalamnya!",
		found_gift2 = "<ch>Hore, <J>%s</J>! Kamu baru saja memenangkan <J>%s</J> koin berkilauan dari hadiah ajaib Santa!",
		found_gift3 = "<ch>Inilah kemenangan untuk <J>%s</J>! <J>%s</J> koin lebih kaya, berkat Santa!",
		found_gift4 = "<ch>Selamat kepada <J>%s</J> yang memenangkan <J>%s</J> koin! Semangat Natal bersinar terang!",
		found_gift5 = "<ch>Hadiah dari Santa telah memberkahi <J>%s</J> dengan <J>%s</J> koin yang memukau!",
	
		-- Halloween
	
		-- Lemonade
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>ANDA DALAM MODE AFK</b></bv>\nPINDAH UNTUK RESPAWN</font>\n\n<font size='30'><u><t>Pengingat:</t></u></font>\n\n<font size='15'><r>Pemain dengan simbol merah tidak menginginkan bantuan!\nTrolling/pemblokiran pemain lain di parkur TIDAK dizinkan!<d>\nBergabung dengan <cep><a href='event:discord'>discord server</a> kami</cep>!\nIngin berkontribusi dengan kode? Lihat <cep><a href='event:github'>repository github</a> kami</cep>\nKamu memiliki peta bagus untuk diajukan? Posting di <cep><a href='event:map_submission'>topik pengajuan peta</a> kami</cep>\nCek <cep><a href='event:forum'>topik resmi</a></cep> kami untuk informasi lebih lanjut!\nDukung kami dengan <cep><a href='event:donate'>donasi!</a></cep>",
		options = "<p align='center'><font size='20'>Opsi Parkour</font></p>\n\nGunakan keyboard <b>QWERTY</b> (nonaktifkan jika <b>AZERTY</b>)\n\nTekan <J><a href='event:keyboardmort:'><u><b>%s</b></u></a></J> hotkey untuk <b>/mort</b> (jika dinonaktifkan menjadi <b>DEL</b>)\n\nPerlihatkan cooldown kemampuan anda\n\nTampilkan tombol antarmuka\n\nPesan sambutan\n\nAktifkan pengumuman penyelesaian peta\n\nAktifkan simbol tidak memerlukan bantuan\n\nDisable all UI (leaderboard, help, shop etc.) hotkeys",
		cooldown = "<v>[#] <r>Mohon Tunggu beberapa detik untuk melakukan-nya kembali.",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'>Keyboard <b>QWERTY</b>\n\n<b>Tutup</b> penghitung peta\n\nGunakan <b>kunci default</b>",
		unlock_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Selesaikan <v>%s</v> peta<font size='5'>\n\n</font>untuk membuka<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Selesaikan <v>%s</v> peta<font size='5'>\n\n</font>untuk meningkatkan ke<font size='5'>\n\n</font><v>%s</v>",
		unlock_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Peringkat <v>%s</v><font size='5'>\n\n</font>untuk membuka<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Peringkat <v>%s</v><font size='5'>\n\n</font>untuk meningkatkan ke<font size='5'>\n\n</font><v>%s</v>",
		maps_info = "<p align='center'><font size='11' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Peta yang diselesaikan",
		overall_info = "<p align='center'><font size='11' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Papan Peringkat Keseluruhan",
		weekly_info = "<p align='center'><font size='11' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Papan Peringkat Mingguan",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>Lencana (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>Jumlah peta pada pemain ini bersifat Pribadi. <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\nPosisi papan peringkat keseluruhan: <b><v>%s</v></b>\n\nPosisi papan peringkat mingguan: <b><v>%s</v></b>\n\n%s%s",
		map_count = "Jumlah peta: <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		title_count = "<b><j>«!»</j></b> Peta diselesaikan <b><a href='event:_help:map_count_title'><v>%s</v></a></b>\n\n<b><j>«!»</j></b> Cekpoin diperoleh: <b><a href='event:_help:checkpoint_count_title'><v>%s</v></a></b>",
		help_badge = "Lencana adalah pencapaian yang bisa didapatkan pemain. Klik diatasnya untuk melihat deskripsi-nya.",
		help_private_maps = "Pemain ini tidak mau memperlihatkan jumlah peta mereka ke publik! jika ingin, anda juga bisa menyembunyikan-nya di profil anda.",
		help_yellow_maps = "Peta dengan warna kuning adalah peta yang sudah diselesaikan dalam minggu ini.",
		help_red_maps = "Peta dengan warna merah adalah peta yang sudah diselelesaikan dalam satu jam terakhir.",
		help_map_count_title = "Kamu bisa mendapatkan gelar <b>Transformice</b> dengan menyelesaikan peta parkour!",
		help_checkpoint_count_title = "Kamu bisa mendapatkan gelar <b>Transformice</b> dengan memperoleh semua checkpoin di peta parkour!",
		help_badge_1 = "Pemain ini pernah menjadi anggota staf parkour sebelumnya.",
		help_badge_2 = "Pemain ini berada atau pernah di halaman 1 dari papan peringkat keseluruhan.",
		help_badge_3 = "Pemain ini berada atau pernah di halaman 2 dari papan peringkat keseluruhan.",
		help_badge_4 = "Pemain ini berada atau pernah di halaman 3 dari papan peringkat keseluruhan.",
		help_badge_5 = "Pemain ini berada atau pernah di halaman 4 dari papan peringkat keseluruhan.",
		help_badge_6 = "Pemain ini berada atau pernah di halaman 5 dari papan peringkat keseluruhan.",
		help_badge_7 = "Pemain ini pernah berada di podium pada akhir papan peringkat mingguan.",
		help_badge_8 = "Pemain ini memiliki rekor menyelesaikan 30 peta per jam.",
		help_badge_9 = "Pemain ini memiliki rekor menyelesaikan 35 peta per jam.",
		help_badge_10 = "Pemain ini memiliki rekor menyelesaikan 40 peta per jam.",
		help_badge_11 = "Pemain ini memiliki rekor menyelesaikan 45 peta per jam.",
		help_badge_12 = "Pemain ini memiliki rekor menyelesaikan 50 peta per jam.",
		help_badge_13 = "Pemain ini memiliki rekor menyelesaikan 55 peta per jam.",
		help_badge_17 = "Pemain ini telah memverifikasi akun mereka di server discord resmi parkour (ketik <b>!discord</b>).",
		help_badge_18 = "Pemain ini menjadi yang tercepat pada 1 peta.",
		help_badge_19 = "Pemain ini menjadi yang tercepat pada 5 peta.",
		help_badge_20 = "Pemain ini menjadi yang tercepat pada 10 peta.",
		help_badge_21 = "Pemain ini menjadi yang tercepat pada 15 peta.",
		help_badge_22 = "Pemain ini menjadi yang tercepat pada 20 peta.",
		help_badge_23 = "Pemain ini menjadi yang tercepat pada 25 peta.",
		help_badge_24 = "Pemain ini menjadi yang tercepat pada 30 peta.",
		help_badge_25 = "Pemain ini menjadi yang tercepat pada 35 peta.",
		help_badge_26 = "Pemain ini menjadi yang tercepat pada 40 peta.",
		make_public = "publikasikan",
		make_private = "privasikan",
		moderators = "Moderator",
		mappers = "Mappers",
		managers = "Manager",
		administrators = "Admin",
		close = "Tutup",
		cant_load_bot_profile = "<v>[#] <r>Anda tidak bisa melihat profil bot ketika #parkour menggunakan-nya secara internal untuk bekerja lebih baik.",
		cant_load_profile = "<v>[#] <r>Pemain <b>%s</b> sepertinya sedang offline atau nama pemain ini tidak tersedia.",
		like_map = "Apakah anda menyukai peta ini?",
		yes = "Ya",
		no = "Tidak",
		idk = "Tidak tahu",
		vote_map = "<font color='#ffffff' size='13'><b>Apakah anda menyukai peta ini? <font size='14'><a href='event:mapPollYes'><PT>Ya</a> <a href='event:mapPollidk'><N>Tidak tahu</a> <a href='event:mapPollNo'><R>Tidak</a>",
		unknown = "Tidak diketahui",
		powers = "Kemampuan",
		press = "<vp>Tekan %s",
		click = "<vp>Klik kiri",
		ranking_pos = "Peringkat #%s",
		completed_maps = "<p align='center'><BV><B>Peta diselesaikan: %s</B></p></BV>",
		leaderboard = "Papan Peringkat",
		position = "Peringkat",
		username = "Nama panggilan",
		community = "Komunitas",
		completed = "Peta diselesaikan",
		overall_lb = "Keseluruhan",
		weekly_lb = "Mingguan",
		new_lang = "<v>[#] <d>Bahasa telah diubah ke Bahasa Indonesia",
		room = "Ruangan",
		time = "Waktu",
		buy = "Beli",
		equip = "Pakai",
		equipped = "<font size = '10'>Dipakai</font>",
		saving = "<p align='right'>Menyimpan...",
		new_image = "<J>Penampilan Anda telah diubah. Anda dapat mengembalikannya ke normal dengan mengetik !image",
		smol_best = "<j>Pemimpin ruangan mode smol baru: %s dengan %s penyelesaian peta!",
	
		-- Power names
		balloon = "Balon",
		masterBalloon = "Balon II",
		bubble = "Balon III",
		fly = "Terbang",
		snowball = "Bola Salju",
		speed = "Speed",
		teleport = "Teleportasi",
		smallbox = "Kotak Kecil",
		cloud = "Awan",
		rip = "Batu Nisan",
		choco = "Papan Cokelat",
		bigBox = "Kotak besar",
		trampoline = "Trampolin",
		toilet = "Toilet",
		pig = "Babi",
		sink = "Wastafel",
		bathtub = "Bak Mandi",
		campfire = "Api Unggun",
		chair = "Kursi",
		link = "Jodoh",
	}
	--[[ End of file translations/parkour/id.lua ]]--
	--[[ File translations/parkour/jp.lua ]]--
	translations.jp = {
		name = "jp",
		fullname = "日本語",
	
		-- Error messages
		corrupt_map = "<r>マップに問題がありました。別のマップを読み込み中。",
		corrupt_map_no_perm = "<r>[エラー] <n>このマップは正しく保護されていません。",
		corrupt_map_hole = "<r>[エラー] <n>Parkourマップにはネズミの穴を含めることができません。",
		corrupt_map_vanilla = "<r>[エラー] <n>このマップの情報を読み込めませんでした。",
		corrupt_map_mouse_start = "<r>[エラー] <n>マップにスタートポイント（ねずみの初期位置）が必要です。",
		corrupt_map_needing_chair = "<r>[エラー] <n>マップにはゴール地点の椅子を含める必要があります。",
		corrupt_map_missing_checkpoints = "<r>[エラー] <n>マップには少なくとも1つのチェックポイント（黄ネイル）が必要です。",
		corrupt_data = "<r>残念ながら、あなたのデータに問題が発生したため、リセットされました。",
		min_players = "<r>ルームに4人以上のプレイヤーがいないと、データは保存されません。<bl>[%s/%s]",
		tribe_house = "<r>トライブハウスにいると、データは保存されません。",
		invalid_syntax = "<r>無効な構文。",
		code_error = "<r>問題が発生しました: <bl>%s-%s-%s %s",
		emergency_mode = "<r>緊急シャットダウンを実行中。他の#parkourルームへ移動してください。",
		leaderboard_not_loaded = "<r>リーダーボードはまだ読み込み中。 しばらくお待ちください。",
		npc_already_have = "<r>あなたはすでにこれを持っています。",
		max_power_keys = "<v>[#] <r>同じキーには最大%sつのパワーしか持つことができません。",
		room_name_length = "<ROSE><b>[エラー]</b> ルームの名前が<b>45</b>文字を超えているようです。もっと短い名前をお選びください。",
		bad_outfit = "<r>#parkourでは、全員のゲームパフォーマンスに影響を与えるため、スピリット毛皮は無効化されています。",
		insufficient_coins = "<v>[#] <r>コインが足りません。",
		insufficient_event_coins = "<r>うーん…何かおかしいですね。もう一度バッグを確認してもらえますか？",
	
		-- Help window
		help = "ヘルプ",
		staff = "スタッフ",
		rules = "ルール",
		tab_misc = "その他",
		tab_ban = "バン",
		contribute = "ご協力",
		changelog = "ニュース",
		help_help = "<p align = 'center'><font size = '14'><T>#parkour</T>へようこそ！</font></p>\n<font size = '12'><p align='center'><J>椅子にたどり着くまで、すべてのチェックポイントを通過しましょう。</J></p>\n\n<N>• 「<O>O</O>」を押す、「<O>!op</O>」と入力する、または<O>設定ボタン</O>をクリックすることで<T>設定メニュー</T>を開くことができます。\n• 「<O>P</O>」を押す、または右上の<O>手のアイコン</O>をクリックすることで、<T>パワーメニュー</T>を開くことができます。\n• <T>リーダーボード</T>を開くには、「<O>L</O>」を押し、あるいは「<O>!lb</O>」と入力します。\n• <T>自殺する</T>には「<O>M</O>」か「<O>Delete</O>」を押します。<J>設定</J>メニューからキーをトッグルできます。\n• Parkourの<O>スタッフ</O>や<O>ルール</O>についてもっと知りたいと思った場合、 <T>スタッフ</T>タブか<T>ルール</T>タブをクリックしてみてください。\n• Discordサーバーの招待リンクは<a href='event:discord'><o>こちら</o></a>。 マップ提供のリンクは<a href='event:map_submission'><o>こちら</o></a>。\n• <o>上矢印キー</o>と<o>下矢印キー</o>でスクロールできます。\n\n<p align = 'center'><font size = '13'><T>協力を開始しました！ 詳しくは「<O>ご協力</O>」タブをクリックしてください。</T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>免責事項：ParkourスタッフはTransformiceスタッフではなく、ゲーム自体では何の権限も持たず、モジュール内でのみ権限を持ちます。</r>\nParkourスタッフは、モジュールが最小限の問題でスムーズに動作することを保証し、必要に応じていつでもプレイヤーを手伝います。</font></p>\nチャットに「<D>!staff</D>」と入力すると、スタッフのリストが表示されます。\n\n<font color = '#E7342A'>管理者：</font> 更新を追加したりバグを修正したりして、モジュール自体を保守する責任があります。\n\n<font color = '#D0A9F0'>チーム・マネージャー：</font> モデレーターとマッパーたちを監督し、適切に仕事を遂行していることを確認します。 また、スタッフチームに新しいメンバーを採用する責任もあります。\n\n<font color = '#FFAAAA'>モデレーター：</font> モジュールのルールを施行し、守らなかったプレイヤーを罰する責任があります。\n\n<font color = '#25C059'>マッパー：</font> 楽しいゲームプレイを保証するために、モジュール内のマップをレビュー、追加、削除する責任があります。",
		help_contribute = "<font size='14'>\n<p align='center'>Parkour管理チームは、<t>コミュニティに役立つ</t>ため、オープンソースコードが大好きです。 <o><u><a href='event:github'>GitHub</a></u></o>でソースコードを<o>閲覧</o>や<o>変更</o>することができます。\n\nこのモジュールの保守は<t>自主的</t>なものであるため、<t>コード</t>、<t>バグの報告</t>、<t>提案</t>、<t>マップの作成</t>に関する協力は<u>大歓迎で、ありがたいです</u>。\n<o><u><a href='event:discord'>Discord</a></u></o>や<o><u><a href='event:github'>GitHub</a></u></o>で<vp>バグを報告したり</vp>、<vp>提案を行ったり</vp>できます。 \n<o><u><a href='event:map_submission'>フォーラムスレッド</a></u></o>に<vp>マップを送信</vp>できます。\n\nParkourの維持は高くないですが、無料でもありません。<t>金額に関わらず<o><u><a href='event:donate'>こちら</a></u></o>にご寄付いただけましたら</t>幸いです。\n<u>すべての寄付金はこのモジュールの改善に使用されます。</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>バージョン 2.15.0 - 1/12/2023</o></p>\n\n<font size='11'>• <font size='13'>新しいクエストシステムが追加されました。 (「<J><B>,</B></J>」を押すとクエストが表示されます)\n\n<font size='11'>• <font size='13'>リーダーボード、ヘルプ、ショップなどのすべてのインターフェイスのホットキーを無効にするオプションを追加しました。\n\n<font size='11'>• <font size='13'>プレイヤーのチェックポイントを今自分がいるチェックポイントとして設定する「<B><J>!cp [PlayerName#tag]</J></B>」コマンドを追加しました。",
	
		-- Report Window
		report_window = "<p align='center'><font size='20'><R><b>Parkourプレイヤーの報告</b></R></font></p>\nプレイヤーと報告の理由を選んでください。\n動画証拠などの詳細情報を提供したい場合は、代わりに<b>!report</b>コマンドを使うことができます：\n<i><b>!report Username#5903</b> trolling Username#1146 youtu.be/dQw4w9WgXcQ</i>",
		report_troll = "荒らし",
		report_troll_desc = "Parkourパワーやオブジェクトを悪用して、他のプレイヤーが次のチェックポイントへ進めないように（またはマップをクリアできないように）邪魔をする行為。",
		report_force = "無理やり助け",
		report_force_desc = "<r>他のプレイヤーの意思に反して</r>、Parkourパワーやオブジェクトを使って意図的かつ繰り返して次のチェックポイントへ進ませようとする（またはマップをクリアさせようとする）行為。\n<CH>名前の下に赤い線があるプレイヤーは助けを求めていません。</CH>",
		report_hack = "ハック",
		report_hack_desc = "不正な優位を得るために外部ツールやプログラムを使用する行為。\n<rose>/report コマンドを使用してTransformiceスタッフに報告してください。</rose>",
		report_bug = "バグの悪用",
		report_bug_desc = "不正な優位を得る目的で、エクスプロイト、グリッチ、またはゲームの不具合を利用する行為。",
		report_send = "<r><b>報告を送信</b>",
		report_reason = "<r><b>理由：</b> <n>",
		report_room = "<r><b>ルーム：</b> <n>",
	
		-- Congratulation messages
		reached_level = "<d>やった！レベル<vp>%s</vp>クリア！(<t>%ss</t>)",
		finished = "<d><o>%s</o>は<vp>%s</vp>秒でparkourをクリアしました。<fc>お疲れ様！",
		unlocked_power = "<ce><d>%s</d>は<vp>%s</vp>パワーをゲットしました。",
		unlocked_skin = "<ce><d>%s</d>は<vp>%s</vp>パワーのスキンをゲットしました。",
	
		-- Information messages
		mod_apps = "<j>Parkourモデレーターを募集中です！こちらのリンクをご覧ください：<rose>%s",
		mapper_apps = "<j>Parkourマッパーを募集中です！詳しくはDiscordサーバーから：<rose>%s",
		staff_power = "<p align='center'><font size='12'><r>Parkourスタッフは#parkourルーム以外では権限を<b>持ちません</b>。",
		donate = "<vp>寄付をご希望の方は「<b>!donate</b>」と入力してください！",
		paused_events = "<cep><b>[注意]</b> <n>このモジュールは限界に達し、一時停止しています。",
		resumed_events = "<n2>モジュールは再開されました。",
		welcome = "<n><t>#parkour</t>へようこそ！",
		module_update = "<r><b>[注意]</b> <n>モジュールがアップデートされるまで：<d>%02d:%02d</d>.",
		leaderboard_loaded = "<j>リーダーボードが読み込まれました。表示するにはLキーを押してください。",
		shop_loaded = "<j>ショップアイテムが読み込まれました。",
		kill_minutes = "<R>あなたのパワーは%s分間無効化されました。",
		permbanned = "<r>#parkourから永久BANされました。",
		tempbanned = "<r>#parkourから%s分間BANされました。",
		forum_topic = "<rose>このモジュールについて詳しくはこちら： %s",
		report = "<j>Parkourプレイヤーを報告するには <t><b>!report Username#0000 [理由]</b></t>",
		killed = "<v>[#] <r>Parkourのルールを守らなかったため、%s分間パワーを使うことできません。ルールを何回も無視し続けるとBANされます。「<b>H</b>」を押してルールを確認してください。",
		mapper_event = "<CE><B>Parkourマップ作成コンテスト2024年：</B>\n<n>あなたの創造力を見せて、<D>チーズコイン<n>や<pt>パルクールコイン<n>がもらえますよ！\n<R>マップの提出期限は<B>2024年1月31日</B>です。\n<PS>詳細：%s",
		cmd_usage_report = "<j>使用法: <bl>!report [Player#1234] [理由]",
		reported_not_here = "<bl>報告するプレイヤーはこの部屋にいなければいけません。",
		reported_invalid = "<bl>このプレイヤーを報告することができません。",
		reason_too_short = "<bl>報告の理由が短すぎます。",
		report_done = "<j>ご報告ありがとうございます。",
		report_responded = "<v>Parkourのモデレーターがあなたの報告に対応中です。",
		report_chat = "<r>チャット関連の問題（スパム、悪口など）はTransformiceスタッフが対応します。 代わりに/reportをご利用ください。",
		report_tfm = "<r>あなたの報告はParkourスタッフの対応範囲外です。Transformiceスタッフが対応できるよう、/report コマンドを使って報告してください。",
		report_invalid = "<r>報告の理由は無効です。",
		nohelp = "<r>赤線を有効にしたことによって、他の人に助けを求めていないことを伝えています。切り替えるには <v>F</v> を押してください。",
		quest_map = "<ch>あなたのクエストマップ @%s が来ました！",
		powers_disabled = "<r>このルームではパワーが無効になっています。",
		powers_enabled = "<vp>パワーが再び有効化されました。",
		review_enabled = "<v>[#] <d>レビュー・モードが有効です。",
		review_disabled = "<v>[#] <d>レビュー・モードは無効です。",
		verify_sent = "<v>[#] <j>Discord確認リクエストが送信されました。",
		claim_done = "<v>[#] <j>報酬コードを無事に受け取ることができました。",
		npc_sell_power = "<v>このショップ・パワーはセール中です！",
		npc_sell_badge = "<v>この種類のコインを十分集めて、バッジを手に入れよう！",
		npc_sell_skin = "<v>このスキンが欲しいって？この種類のコインを持ってきて。",
		npc_sell_skin_sale = "<v>このスキンはセール中です！",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>いよいよカウントダウンが始まった...",
		easter_egg_1 = "<ch>残り24時間を切った！",
		easter_egg_2 = "<ch>わあ、ずいぶん早いね！ワクワクしすぎじゃない？",
		easter_egg_3 = "<ch>サプライズが待っている...",
		easter_egg_4 = "<ch>これから何が起こるんだろうね…？",
		easter_egg_5 = "<ch>時間は刻々と過ぎていく...",
		easter_egg_6 = "<ch>もうすぐだよ！",
		easter_egg_7 = "<ch>パーティーは今にも始まるよ...",
		easter_egg_8 = "<ch>時間を確認して。まだか？",
		easter_egg_9 = "<ch>気をつけよう、時間は過ぎていく...",
		easter_egg_10 = "<ch>リラックスして。すぐに明日が来るよ。",
		easter_egg_11 = "<ch>早く寝よう！早く明日になってほしい！",
		easter_egg_12 = "<ch>忍耐は美徳",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
		anniversary = "<bv>来週（フランス時間）Parkourコインが2倍になり、Parkourの誕生週にはすべてのパワーが使用可能になります！",
		anniversary_start = "<rose>Parkourの誕生週です！Parkourコインが2倍になり、すべてのパワーが使用可能です。応援とこのモジュールをプレイしていただきありがとうございます。",
		anniversary_end = "<rose>Parkourの誕生週が終了しました。応援とこのモジュールをプレイしていただきありがとうございます。",
	
		-- Records
		records_enabled = "<v>[#] <d>このルームではRecordsモードが有効です。パワーは無効で、statsも保存されません。\nRecordsについて詳しくはこちら：<b>%s</b>",
		records_admin = "<v>[#] <d>あなたはこのルームの管理者です。「<b>!map</b>」、 「<b>!setcp</b>」、「 <b>!pw</b>」、「<b>!time</b>」というコマンドを使うことができます。",
		records_completed = "<v>[#] <d>マップをクリアしました！やり直したい場合は、「<b>!redo</b>」と入力してください。",
		records_submit = "<v>[#] <d>すごい！このルームで最速タイムを出したようですね。記録を提出したい場合、「<b>!submit</b>」と入力してください。",
		records_invalid_map = "<v>[#] <r>このマップはParkourのローテーションに入っていないようです。記録は提出できません。",
		records_not_fastest = "<v>[#] <r>このルームの一番速いプレイヤーはあなたではないようです...。",
		records_already_submitted = "<v>[#] <r>このマップの記録はすでに提出されています！",
		records_submitted = "<v>[#] <d>マップ<b>%s</b>の記録が提出されました。",
	
		-- Quests
		daily_q = "デイリー",
		weekly_q = "ウィークリー",
		milestone_q = "マイルストーン",
		daily_quests = "<p align='center'><font size='20'><B><D>デイリー・クエスト</D></B></font>",
		weekly_quests = "<p align='center'><font size='20'><B><D>ウィークリー・クエスト</D></B></font>",
		milestone_quests = "<p align='center'><font size='20'><B><D>マイルストーン</D></B></font>",
		quest_1 = "<B><D>%s/%s</D></B>マップをクリアする。",
		quest_2 = "<B><D>%s/%s</D></B>チェックポイントを通過する。",
		quest_3 = "1位でゴールに<B><D>%s/%s</D></B>回到達する。",
		quest_4 = "<B><D>%s</D></B>秒以内にマップをクリアする。",
		quest_5 = "マップ<B><D>@%s</D>をクリアする。</B>",
		quest_6 = "<PT><b>%s</b></PT>パワーを<B><D>%s/%s</D></B>回使う。",
		next_reset = "<b><D>リセット:\n</b></D>%s",
		quest_completed = "<b><D>おめでとう!</D></b> \n%sクエストを完了しました!",
		quest_reset = "<V>[#]</V> <O>%sクエストがリセットされました。</O>",
	
		-- Christmas
		find_gift1 = "<ch>サンタさんがやってきた！このマップにあるクリスマスプレゼントを探して開けてみよう。",
		find_gift2 = "<ch>ジングルベル！特別なクリスマスプレゼントが現れたよ。探しに行こう！",
		find_gift3 = "<ch>ホッホッホー! サンタさんのお手伝いをする小人はこのマップのどこかにプレゼントを置いて去っていった！",
		find_gift4 = "<ch>クリスマススピリットが漂っている！このマップに隠されたクリスマスプレゼントを見つけよう！",
		find_gift5 = "<ch>メリークリスマス！小人の妖精たちがあなたへのプレゼントを隠したようだ。見つけられるかな？",
		found_gift1 = "<ch>フレー！<J>%s</J>はプレゼントを開けてコインを<J>%s</J>枚ゲットした！",
		found_gift2 = "<ch>フレー、<J>%s</J>! サンタさんの魔法のプレゼントから、キラキラのコインを<J>%s</J>枚ゲットした！",
		found_gift3 = "<ch><J>%s</J>の勝ちだ！サンタさんのおかげで、コインが<J>%s</J>枚増えた！",
		found_gift4 = "<ch><J>%s</J>はコインを<J>%s</J>枚ゲットした！おめでとう。クリスマスを感じるね~",
		found_gift5 = "<ch>サンタさんのプレゼントは<J>%s</J>にキラキラのコインを<J>%s</J>枚授けた！",
	
		-- Halloween
		halloween_msg_1 = "<CE>世界と世界の間にあるヴェールが震える…<B>アーケインの素材<B>が現れた！",
		halloween_msg_2 = "<J>冷たいささやき声が風に運ばれる…<B>闇の材料</B>が消えてしまう前に集めよ。",
		halloween_msg_3 = "<CE>影が動く。…輝く痕跡が夜に隠されたものを明かす。",
		halloween_msg_4 = "<J>大釜が飢えている！儀式が始まる前に<B>禁断の試薬</B>を探せ。",
		halloween_msg_5 = "<CE>月は光を流す….大地で<B>魅惑的な残滓</B>が目覚める。",
		halloween_collect_hint = "<ROSE>材料を集めて、<b><u>/room #parkour0cauldron</u></b>に行って、魔法の薬を作りましょう!",
		halloween_cauldron_hint = "<ROSE><b><u>/room #parkour0village</u></b>に行って、魔法の薬を限定報酬と交換することができます！",
		halloween_ready = "準備完了",
		halloween_cancel = "キャンセル",
		halloween_npc_1 = "見つめる場所には気をつけて…私の水晶が、じっと見つめ返すから。",
		halloween_npc_2 = "甘いのか、それとも致命的なのか？間違った選択をすれば、すぐにわかるだろう。",
		halloween_npc_3 = "シー…私が口を開けば、幽霊さえも黙り込む。",
		halloween_npc_4 = "もう私の網にかかったの？ なんて予想通りなんだ。",
		halloween_npc_5 = "元気そうだね。心配しないで…長くは続かないから。",
		halloween_npc_6 = "コウモリが君の名前を教えてくれた。忘れるよう言っておいたんだ。",
		halloween_npc_7 = "バッジは消えても、後悔は消えない。",
		halloween_npc_8 = "<O>動くな！今あなたのオーラを読み取ろうとしている。ふむふむ…こげパンと失敗だらけだ。",
		halloween_npc_9 = "<O>かつて一度だけ魔法をかけたことがある。画面が何時間もちらついた。恐ろしい力だ。",
		halloween_npc_10 = "<O>昨日、私は透明になった。みんな私を無視した。成功の証拠だ。",
		halloween_npc_11 = "<O>本物の魔法を見たいのか？さあ、目を閉じて。ほら！恐ろしいだろう？",
		halloween_npc_12 = "<O>睡眠なんて必要ない。夢はアドバイスを求めて私のもとへやってくる。",
		halloween_npc_13 = "<O>かつて大釜は私から離れようとしたけど、どこにも行けないように呪いをかけてやった。これまでで一番幸せな結婚生活だ。",
		halloween_npc_14 = "<O>静かにして！今集中しているんだ。主に威圧感を出すのに、ね。",
		halloween_npc_15 = "<O>霊たちは私を力強いと呼ぶ。隣人たちは私を厄介者と呼ぶ。",
		halloween_npc_16 = "<O>お前をヒキガエルに変えてやりたいが、もう二度とやらないと約束しちゃったんだ。",
		halloween_bone = "<N>骨</N>",
		halloween_spider_silk = "<N>クモの糸</N>",
		halloween_bat_wing = "<PT>コウモリの翼</PT>",
		halloween_ghost_dust = "<PT>ゴースト・ダスト</PT>",
		halloween_pumpkin_seed = "<FC>カボチャの種</FC>",
		halloween_crystal_shard = "<FC>水晶の破片</FC>",
		halloween_potion = "魔法の薬",
		halloween_found_material = "%s<BL>を見つけました</BL>！",
		halloween_cauldron_ritual_begin = "<VP>儀式が始まる…捧げ物を大釜に注ぎ込んで。",
		halloween_cauldron_ritual_end = "<VP>儀式は終わった。大釜は静まり返る。",
		halloween_cauldron_no_offerings = "<R>大釜はシューッと音を立てる。捧げ物はなかった。",
		halloween_cauldron_fizzles = "<R>混合は失敗した。大釜はあなたの材料を拒んだ。",
		halloween_cauldron_complete = "<VP>儀式が完了した。 <B>%s</B>匹のネズミが力を合わせ、大釜から<B>%s</B>本の魔法の薬が溢れ出ている！",
		halloween_cauldron_reward = "<BV>大釜があなたに<B>%s</B>本の魔法の薬を報酬として与えました。 儀式の捧げものに対するあなたの<B>%s%%</B>の誠意に基づいています！",
		halloween_cauldron_top_contributor = "<ROSE>#%s - <B>%s</B>は儀式に全力を尽くし、<B>%s%%</B>を貢献して、キラキラの魔法の薬を<B>%s</B>本獲得しました！",
		halloween_deposits_disabled = "<R>儀式は終わりに近づく…。捧げ物はもうできない。",
		halloween_all_deposits_cleared = "<VP>すべての捧げ物を撤回しました！",
		halloween_all_materials_selected = "<VP>儀式のために用意された全ての材料が揃いました！",
		halloween_deposits_disabled_ui = "もう受け取れません",
		halloween_no_deposits_to_clear = "<R>取り出す捧げ物はありません！",
		halloween_no_materials_available = "<R>儀式で使用できる素材は一切持っていません！",
		halloween_add_all = "全部追加",
		halloween_remove_all = "全部取り出す",
		halloween_ritual = "儀式",
		halloween_distribution = "分布",
		halloween_cauldron_need_players = "<R>儀式を始めるには2人以上の参加者が必要。",
		halloween_cauldron_cancelled = "<R>参加者が足りないため、儀式は中止された。",
		halloween_insufficient_materials = "<R>魔法の薬を作るのに十分な材料を持っていない。",
		halloween_material_limit = "<R>この素材の上限に達しました！",
		halloween_potion_limit_reached = "<R>魔法の薬の上限に達しました！大釜にこれ以上材料を追加できません。",
		halloween_materials_limited = "<ROSE>あなたの素材は<B>%s</B>本のポーションを与えるように調整されました。余分な素材はあなたのインベントリに残ります。",
	
		-- Lemonade
		lemonade_welcome = "<j>レモネード祭りへようこそ！ 涼む準備はできましたか？材料を集めて、レモネードの作り方を見つけて、素敵な報酬を手に入れましょう！",
		lemonade_ice = "<ch>寒さを感じますか？いくつかの角氷が隠れているみたいです。さあ、冷たさを加え、レモネードにさわやかな刺激を与えましょう！",
		lemonade_sugar = "<ch>甘さが足りないんですか？砂糖を探してみましょう！",
		lemonade_lemon = "<ch>大変です！レモンが籠から脱走してしまいました。急いでください。レモンがなければ、レモネードが作れません。",
		lemonade_badge = "はあ、今日は本当に暑いね。レモネードを40杯持ってきてくれたら、このバッジは君のものだ！",
		lemonade_rip = "レモネードを30杯持ってきてくれたら、この墓石のスキンをあげるよ！",
		lemonade_balloon = "やあ！風船が欲しいのか？じゃあ、レモネードを10杯ちょうだい。",
		lemonade_cloud = "この雲を見ると、雨が降る気がしないな。欲しいのか？なら、レモネードを20杯持ってきてくれ。",
		lemonade_found = "<v>[#] <j>やった！最高のレモネードを作るのにまた一歩近づきました。",
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>AFKモードに入りました。</b></bv>\n復活するためには動いてください。</font>\n\n<font size='30'><u><t>リマインダー：</t></u></font>\n\n<font size='15'><r>名前の下に赤い線があるプレイヤーは助けを求めていません。\n他のプレイヤーの邪魔をしてはいけません。<d>\nParkourの<cep><a href='event:discord'>Discordサーバー</a></cep>に入ってみてください！\nコードで貢献したい場合、私たちの<cep><a href='event:github'>githubリポジトリ</a></cep>をご覧ください。\n提出したい良いマップはありますか。 Parkourの<cep><a href='event:map_submission'>マップ投稿トピック</a></cep>に投稿してください。 \n詳しくは私たちの<cep><a href='event:forum'>公式トピック</a></cep>をチェックしてみてください。\n<cep><a href='event:donate'>寄付</a></cep>して私たちを応援してください。",
		options = "<p align='center'><font size='20'>設定</font></p>\n\n <b>QWERTY</b>キーボードを使用する（<b>AZERTY</b>の場合は無効にする）\n\n<b>/mort</b>のホットキーを「<J><a href='event:keyboardmort:'><u><b>%s</b></u></a></J>」にする(無効にすると「<b>DEL</b>」になる)\n\nパワーのクールダウンを表示する\n\nインターフェイスのボタンを表示する\n\n歓迎のメッセージ\n\nマップクリアの発表を表示する\n\n「ヘルプなし」の印をつける\n\nすべてのインターフェースのホットキーを無効にする（リーダーボード、ヘルプ、ショップ、など。）",
		cooldown = "<v>[#] <r>もう一度実行する前に、数秒待ってください。",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><b>QWERTY</b>キーボード\n\nマップの数を<b>非表示</b>\n\n<b>デフォルト・キー</b>を使用する",
		unlock_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'><v>%s</v>マップをクリアして<font size='5'>\n\n</font><v>%s</v><font size='5'>\n\n</font>をゲット",
		upgrade_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'><v>%s</v>マップをクリアして<font size='5'>\n\n</font><v>%s</v><font size='5'>\n\n</font>にアップグレード",
		unlock_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>ランキング<v>%s</v>で<font size='5'>\n\n</font><v>%s</v><font size='5'>\n\n</font>をゲット",
		upgrade_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>ランキング<v>%s</v>で<font size='5'>\n\n</font><v>%s</v><font size='5'>\n\n</font>にアップグレード",
		maps_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>クリアしたマップ",
		overall_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>総合リーダーボード",
		weekly_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>週間リーダーボード",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>バッジ (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>このプレイヤーのマップ数は非公開です。 <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\n総合リーダーボードの順位： <b><v>%s</v></b>\n\n週間リーダーボードの順位： <b><v>%s</v></b>\n\n%s%s",
		map_count = "マップ数： <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		title_count = "<b><j>«!»</j></b> クリアしたマップ：<b><a href='event:_help:map_count_title'><v>%s</v></a></b>\n\n<b><j>«!»</j></b> 通過したチェックポイント：<b><a href='event:_help:checkpoint_count_title'><v>%s</v></a></b>",
		help_badge = "バッジはプレイヤーが手に入れた実績です。 クリックすると説明が表示されます。",
		help_private_maps = "このプレイヤーは自分のマップ数を非公開にしています。 あなたもプロフィールで非表示にすることができます。",
		help_yellow_maps = "黄色いのは今週クリアしたマップの数です。",
		help_red_maps = "赤いのは過去一時間以内にクリアしたマップの数です。",
		help_map_count_title = "Parkourのマップをクリアすることで<b>Transformice</b>のタイトルがもらえますよ！",
		help_checkpoint_count_title = "Parkourマップのすべてのチェックポイントを通過すれば<b>Transformice</b>のタイトルがもらえますよ！",
		help_badge_1 = "このプレイヤーはかつてparkourスタッフでした。",
		help_badge_2 = "このプレイヤーは、総合リーダーボードの1ページ目にいる、またはいたことがあります。",
		help_badge_3 = "このプレイヤーは、総合リーダーボードの2ページ目にいる、またはいたことがあります。",
		help_badge_4 = "このプレイヤーは、総合リーダーボードの3ページ目にいる、またはいたことがあります。",
		help_badge_5 = "このプレイヤーは、総合リーダーボードの4ページ目にいる、またはいたことがあります。",
		help_badge_6 = "このプレイヤーは、総合リーダーボードの5ページ目にいる、またはいたことがあります。",
		help_badge_7 = "このプレイヤーは週間リーダーボードでトップ3に入ったことがあります。",
		help_badge_8 = "このプレイヤーは1時間あたり30マップの記録を持っている。",
		help_badge_9 = "このプレイヤーは1時間あたり35マップの記録を持っている。",
		help_badge_10 = "このプレイヤーは1時間あたり40マップの記録を持っている。",
		help_badge_11 = "このプレイヤーは1時間あたり45マップの記録を持っている。",
		help_badge_12 = "このプレイヤーは1時間あたり50マップの記録を持っている。",
		help_badge_13 = "このプレイヤーは1時間あたり55マップの記録を持っている。",
		help_badge_17 = "このプレイヤーは、Parkourの公式Discordサーバーでアカウントを確認しました（「<b>!discord</b>」と入力してください）。",
		help_badge_18 = "このプレイヤーは1マップで最速タイムを出している。",
		help_badge_19 = "このプレイヤーは5マップで最速タイムを出している。",
		help_badge_20 = "このプレイヤーは10マップで最速タイムを出している。",
		help_badge_21 = "このプレイヤーは15マップで最速タイムを出している。",
		help_badge_22 = "このプレイヤーは20マップで最速タイムを出している。",
		help_badge_23 = "このプレイヤーは25マップで最速タイムを出している。",
		help_badge_24 = "このプレイヤーは30マップで最速タイムを出している。",
		help_badge_25 = "このプレイヤーは35マップで最速タイムを出している。",
		help_badge_26 = "このプレイヤーは40マップで最速タイムを出している。",
		help_badge_31 = "このプレイヤーはレモネード祭りでこのバッジを買った。",
		help_badge_32 = "このプレイヤーはハロウィーン・イベンドでこのバッジを買った。",
		make_public = "公開する",
		make_private = "非公開にする",
		moderators = "モデレーター",
		mappers = "マッパー",
		managers = "マネージャー",
		administrators = "管理者",
		close = "閉じる",
		cant_load_bot_profile = "<v>[#] <r>#parkourは正しく動作するためにこのボットを使用しているため、このボットのプロフィールを見ることができません。",
		cant_load_profile = "<v>[#] <r>T<b>%s</b>というプレイヤーはオフラインか、または存在しません。",
		like_map = "このマップは気に入りましたか",
		yes = "はい",
		no = "いいえ",
		idk = "わからない",
		vote_map = "<font color='#ffffff' size='13'><b>このマップは気に入りましたか<font size='14'><a href='event:mapPollYes'><PT>はい</a> <a href='event:mapPollidk'><N>わからない</a> <a href='event:mapPollNo'><R>いいえ</a>",
		unknown = "不明",
		hidden_player = "匿名プレイヤー",
		powers = "パワー",
		press = "<vp>%sを押す",
		click = "<vp>左クリック",
		ranking_pos = "ランキング #%s",
		completed_maps = "<p align='center'><BV><B>クリアしたマップ: %s</B></p></BV>",
		leaderboard = "リーダーボード",
		position = "<V><p align='center'>順位",
		username = "<V><p align='center'>名前",
		community = "<V><p align='center'>コミュニティ",
		completed = "<V><p align='center'>クリアしたマップ",
		overall_lb = "総合",
		weekly_lb = "週間",
		new_lang = "<v>[#] <d>言語を日本語に設定しました。",
		room = "ルーム",
		time = "時間",
		coins = "コイン",
		buy = "買う",
		sell = "売る",
		refund = "払い戻し",
		refund_info = "<p align='right'><font size='10'><b><g>アイテムに消費されたコインの70%を払い戻します。",
		equip = "装備する",
		equipped = "<font size = '10'>装備中</font>",
		saving = "<p align='right'>保存中...",
		new_image = "<J>あなたの外見が変更されました。!imageと入力すれば元に戻せます。",
		smol_best = "<j>新しいsmolモードのルームリーダー: %s、%sマップをクリアしました！",
		event = "イベント",
		settings = "設定",
		npc_thanks = "<j>ありがとう！",
	
		-- Power names
		balloon = "風船",
		masterBalloon = "風船 II",
		bubble = "風船 III",
		fly = "飛行",
		snowball = "雪玉",
		speed = "ダッシュ",
		teleport = "テレポート",
		smallbox = "小さい箱",
		cloud = "雲",
		rip = "墓石",
		choco = "チョコ板",
		bigBox = "大きい箱",
		trampoline = "トランポリン",
		toilet = "便器",
		pig = "子豚",
		sink = "流し",
		bathtub = "風呂",
		campfire = "焚き火",
		chair = "椅子",
		link = "パートナー",
		shop_power = "ショップ・パワー",
		ladder = "はしご",
	}
	--[[ End of file translations/parkour/jp.lua ]]--
	--[[ File translations/parkour/pl.lua ]]--
	translations.pl = {
		name = "pl",
		fullname = "Polski",
	
		-- Error messages
		corrupt_map = "<r>Zepsuta mapa. Ładowanie innej.",
		corrupt_map_no_perm = "<r>[ERROR] <n>Ta mapa nie jest odpowiednio chroniona.",
		corrupt_map_hole = "<r>[ERROR] <n>Mapy Parkour nie mogą zawierać mysiej norki.",
		corrupt_map_vanilla = "<r>[BŁĄD] <n>Nie można uzyskać informacji o tej mapie.",
		corrupt_map_mouse_start = "<r>[BŁĄD] <n>Ta mapa musi mieć pozycję początkową (punkt odradzania myszy).",
		corrupt_map_needing_chair = "<r>[BŁĄD] <n>Mapa musi mieć końcowy fotel.",
		corrupt_map_missing_checkpoints = "<r>[BŁĄD] <n>Mapa musi mieć co najmniej jeden punkt kontrolny (żółty gwóźdź).",
		corrupt_data = "<r>Niestety Twoje dane zostały uszkodzone i zostały zresetowane.",
		min_players = "<r>Aby zapisać dane, w pokoju musi być co najmniej 4 graczy. <bl>[%s/%s]",
		tribe_house = "<r>Dane nie będą zapisywane w chatce plemiennej.",
		invalid_syntax = "<r>Niepoprawna składnia.",
		code_error = "<r>Wystąpił błąd: <bl>%s-%s-%s %s",
		emergency_mode = "<r>Inicjowanie wyłączenia awaryjnego, nowi gracze nie mogą dołączyć. Przejdź do innego pokoju #parkour.",
		leaderboard_not_loaded = "<r>Tabela liderów nie została jeszcze załadowana. Poczekaj minutę.",
		max_power_keys = "<v>[#] <r>Możesz mieć co najwyżej %s moce na tym samym klawiszu. ",
		room_name_length = "<ROSE><b>[ERROR]</b> Nazwa pokoju musi zawierać odpowiednią liczbe <b>45</b> znaków. Proszę zmienić nazwę.",
		bad_outfit = "<r>Twój strój zawiera przedmiot/futerko które nie może być używane na #parkour.",
	
		-- Help window
		help = "Pomoc",
		staff = "Obsługa",
		rules = "Zasady",
		contribute = "Udział",
		changelog = "Aktualności",
		help_help = "<p align = 'center'><font size = '14'>Witamy w <T>#parkour!</T></font></p>\n<font size = '12'><p align='center'><J>Twoim celem jest dotarcie do wszystkich punktów kontrolnych, dopóki nie ukończysz mapy.</J></p>\n\n<N>• Naciśnij <O>O</O>, napisz <O>!op</O> Lub kliknij <O>przycisk konfiguracji</O> aby otworzyć <T>menu opcji</T>.\n• Naciśnij <O>P</O> lub kliknij <O>ikonę dłoni</O> w prawym górnym rogu, aby otworzyć <T>menu mocy</T>.\n• Naciśnij <O>L</O> lub napisz <O>!lb</O> aby otworzyć <T>tabelę wyników</T>.\n• Naciśnij <O>M</O> lub <O>Delete</O> klawisz do <T>/mort</T>, możesz przełączać klawisze w <J>Options</J> menu.\n• Aby dowiedzieć się więcej o naszym <O>personelu</O> oraz <O>zasadach na parkourze</O>, kliknij na <T>obsługę</T> i <T>zasady</T> .\n• Kliknij <a href='event:discord'><o>tutaj</o></a> aby uzyskać link zapraszający zgodny i <a href='event:map_submission'><o>tutaj</o></a> aby uzyskać link do tematu przesyłania mapy.\n• Użyj strzałki w <o>góre</o> i w <o>dół</o>, kiedy musisz przewijać.\n\n<p align = 'center'><font size = '13'><T>Udziały są teraz otwarte! Aby uzyskać więcej informacji, kliknij <O>Udział</O>!</T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>WYJAŚNIAMY: Personel Parkour NIE JEST personelem Transformice i NIE MA żadnej mocy w samej grze, tylko w module.</r>\nPersonel w Parkour zapewnnia, że moduł działa płynnie przy minimalnych problemach i są zawsze dostępni, aby pomóc graczom w razie potrzeby.</font></p>\nAby zobaczyć listę aktywnych osób z personelu napisz <D>!staff</D> na czacie.\n\n<font color = '#E7342A'>Administratorzy:</font> Są odpowiedzialni za utrzymanie samego modułu poprzez dodawanie nowych aktualizacji i naprawianie błędów.\n\n<font color = '#D0A9F0'>Kierownicy zespołów:</font> Nadzorują zespoły moderatorów i twórców map, upewniając się, że dobrze wykonują swoje zadania. Odpowiadają również za rekrutację nowych członków do zespołu.\n\n<font color = '#FFAAAA'>Moderatoratorzy:</font> Są odpowiedzialni za egzekwowanie zasad modułu i karanie osób, które ich nie przestrzegają.\n\n<font color = '#25C059'>Mapperzy:</font> Są odpowiedzialni za przeglądanie, dodawanie i usuwanie map w modułach, aby zapewnić przyjemną rozgrywkę.",
		help_contribute = "<font size='14'>\n<p align='center'>Zespół zarządzający w parkour uwielbia otwarte kody, ponieważ <t>pomagają społeczności</t>. Możesz <o>zobaczyć</o> i <o>modyfikować</o> kod źródłowy na <o><u><a href='event:github'>GitHub</a></u></o>.\n\nUtrzymanie modułu jest <t>dobrowolne</t>, więc wszelka pomoc dotycząca <t>kodów</t>, <t>zgłaszania błędów</t>, <t>propozycje</t> oraz <t>tworzenie map</t> jest zawsze <u>mile widziane i doceniane</u>.\nMożesz <vp>zgłaszać błędy</vp> oraz <vp>dać propozycje</vp> na <o><u><a href='event:discord'>Discord</a></u></o> lub <o><u><a href='event:github'>GitHub</a></u></o>.\n<vp>Swoje mapy możesz przesyłać</vp> w naszym <o><u><a href='event:map_submission'>wątku na forum</a></u></o>.\n\nUtrzymanie parkour nie jest drogie, ale też nie darmowe. Możesz nam pomóc <t>przekazując dowolną kwotę</t> <o><u><a href='event:donate'>tutaj</a></u></o>.\n<u>Wszystkie darowizny zostaną przeznaczone na ulepszenie modułu.</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>Wersja 2.15.0 - 1/12/2023</o></p>\n\n<font size='11'>• <font size='13'>Dodano system zadań. (Naciśnij <J><B>,</B></J> aby otworzyć listę zadań.)\n\n<font size='11'>• <font size='13'>Dodano możliwość wyłączenia klawiszy dla całego interfejsu np tabela liderów, pomoc, sklep itd.\n\n<font size='11'>• <font size='13'>Dodano <B><J>!cp [NazwaGracza#tag]</J></B>Komendę która pozwala zmienić twój aktualny punkt kontrolny na puknt kontrolny danego gracza.",
	
		-- Report Window
		report_window = "<p align='center'><font size='20'><R><b>Parkour zgłaszanie graczy</b></R></font></p>\nProszę wybrać gracza oraz powód zgłoszenia. Jeśli chcesz dodać więcej szczegółów jak nagranie możesz użyć<b>!report</b> następująca komenda:\n<i><b>!report Nazwagracza#5903</b> trolling Username#1146 youtu.be/dQw4w9WgXcQ</i>",
		report_troll = "Przeszkadzanie",
		report_troll_desc = "Utrudnianie komuś przejścia do kolejnego punktu kontrolnego lub ukończenia mapy poprzez nadużywanie mocy.",
		report_force = "Wymuszona Pomoc.",
		report_force_desc = "Umyślne i nadgorliwe próby pomocy komuś przejścia na kolejny punkt kontrolny czy zakończenia mapy <r>Wbrew woli tej osoby</r> poprzez używanie mocy.\n<CH>Jeśli ktoś ma czerwona linie nad nazwą oznacza to że ta osoba nie chce pomocy.</CH>",
		report_hack = "Hack",
		report_hack_desc = "Używanie narzędzi zewnętrznych/programów żeby uzyskać niesprawiedliwą przewagę.\n<rose>Powinieneś również zgłosić ich do zespołu transformice /report </rose>",
		report_bug = "Nadużywanie błędów",
		report_bug_desc = "Używanie błedów glitchy żeby uzyskać niesprawiedliwą przewagę",
		report_send = "<r><b>Wyślij zgłoszenie</b>",
		report_reason = "<r><b>Powód:</b> <n>",
		report_room = "<r><b>Pokój:</b> <n>",
	
		-- Congratulation messages
		reached_level = "<d>Gratulacje! Ukończyłeś poziom <vp>%s</vp>. (<t>%ss</t>)",
		finished = "<d><o>%s</o> skończyłeś parkour w <vp>%s</vp> sekundach, <fc>Gratulacje!",
		unlocked_power = "<ce><d>%s</d> odblokował <vp>%s</vp> moc.",
		unlocked_skin = "<ce><d>%s</d> odblokowałeś skórkę do <vp>%s</vp> mocy.",
	
		-- Information messages
		mod_apps = "<j>Rekrutacja na  moderatora Parkour jest już otwarta! Użyj tego linku: <rose>%s",
		mapper_apps = "<j>Aplikacja na mappera Parkour została otwarta! Dołącz do naszego discorda po więcej informacji: <rose>%s",
		staff_power = "<r>Parkour staff <b>nie</b> mają jakiejkolwiek mocy poza #parkour .",
		donate = "<vp>Wpisz <b>!donate</b>, jeśli chcesz przekazać darowiznę na ten moduł!",
		paused_events = "<cep><b>[Uwaga!]</b> <n>Moduł osiągnął limit krytyczny i jest wstrzymywany.",
		resumed_events = "<n2>Moduł został wznowiony.",
		welcome = "<n>Witamy w <t>#parkour</t>!",
		module_update = "<r><b>[Uwaga!]</b> <n>Moduł zaktualizuje się za <d>%02d:%02d</d>.",
		leaderboard_loaded = "<j>Tablica wyników została załadowana. Naciśnij L, aby go otworzyć.",
		shop_loaded = "<j> Sklep przedmiotów został załadowany",
		kill_minutes = "<R>Twoje moce zostały wyłączone na %s minut.",
		permbanned = "<r>Zostałeś trwale zbanowany na #parkour.",
		tempbanned = "<r>Zostałeś zbanowany na #parkour na %s minut.",
		forum_topic = "<rose>Więcej informacji o module znajdziesz pod tym linkiem: %s",
		report = "<j>Chcesz zgłosić gracza parkour? <t><b>!report Nazwagracza#0000 [powód]</b></t>",
		killed = "<v>[#] <r>Zostałeś zawieszony w używaniu swoich mocy na %s minut z powodu naruszenia regulaminu parkour. Dalsze naruszanie zasada zakończy się banem. Naciśnij  <b>H</b> żeby zobaczyć zasady.",
		mapper_event = "<CE><B>Konkurs tworzenia map Parkour 2024:</B>\n<n>Pokaż nam swoją kreatywność podczas tworzenia mapy masz szansę wygrać <D>serków do ekwipunku <n>oraz <pt>monet parkour<n>!\n<R>Możesz wysłać swoją propozycję do<B>31 Stycznia, 2024</B>.\n<PS>Po więcej informacji odwiedź: %s",
		cmd_usage_report = "<j>Użyj: <bl>!report [Gracz1234] [powód]",
		reported_not_here = "<bl>Zgłoszony gracz musi być w tym pokoju.",
		reported_invalid = "<bl>Ten gracz nie może być zgłoszony.",
		reason_too_short = "<bl>Powód zgłoszenia jest zbyt długi.",
		report_done = "<j>Dziękujemy za zgłoszenie.",
		report_responded = "<v>Moderatorzy Parkour zajmują się twoim zgłoszeniem.",
		report_chat = "<r>Rzeczami związanymi z czatem typu spam, obrażanie etc zajmują się moderatorzy gry użyj /report aby ich zgłosić",
		report_tfm = "<r>Twoje zgłoszenie nie jest związane z regulaminem modułu użyj /report żeby moderacja transformice mogła się tym zająć",
		report_invalid = "<r> niepoprawny powód zgłoszenia",
		nohelp = "<r>Teraz mówisz innym że nie chcesz pomocy poprzez włączenie czerwonej linii. Kliknij <v>F</v> Aby ją wyłączyć.",
		quest_map = "<ch>Twoja mapa do ukończenia zadania @%s jest tutaj!",
		powers_disabled = "<r>Moce są wyłączone w tym pokoju.",
		powers_enabled = "<vp>Moce są dostępne ponownie.",
		review_enabled = "<v>[#]<d>Przegląd jest włączony",
		review_disabled = "<v>[#]<d>Przegląd jest wyłączony",
		verify_sent = "<v>[#]<j>Wniosek weryfikacji na discordzie został wysłany.",
		claim_done = "<v>[#]<j>Odebrałeś nagrodę z kodu prawidłowo.",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>Więc, odliczanie się rozpoczęło...",
		easter_egg_1 = "<ch>Pozostało mniej niż 24 godziny czasu!",
		easter_egg_2 = "<ch>Jesteś zbyt wcześnie! Aż tak jesteś podekscytowany?",
		easter_egg_3 = "<ch>Niespodzianka czeka...",
		easter_egg_4 = "<ch>Czy wiesz co się stanie...?",
		easter_egg_5 = "<ch>Zegar wciąż tyka...",
		easter_egg_6 = "<ch>Niespodzianka jest blisko!",
		easter_egg_7 = "<ch>Impreza niedługo się zacznie...",
		easter_egg_8 = "<ch>Sprawdź swój zegarek, jest jeszcze czas?",
		easter_egg_9 = "<ch>Uważaj, czas płynie...",
		easter_egg_10 = "<ch>Usiądź i zrelaksuj się, to będzie jutro!",
		easter_egg_11 = "<ch>Idź do łóżka wcześniej to przyśpieszy czas!",
		easter_egg_12 = "<ch>Cierpliwość jest cnotą",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
		anniversary = "<bv>Podwójne monety parkour w następnym tygodniu (Czasu Francuskiego) oraz wszystko moce są odblokowane na czas urodzin parkour!",
		anniversary_start = "<rose>Trwa Urodzinowy tydzień parkour! Podwójne monety oraz wszystkie moce zostały odblokowane. Dziękujemy za całe wsparcie oraz granie w ten moduł!",
		anniversary_end = "<rose>Urodzinowy tydzień parkour zakończył się. Dziękujemy za wsparcie oraz granie w ten moduł!",
	
		-- Records
		records_enabled = "<v>[#] <d> W tym pokoju włączony jest tryb rekordów.  Statystyki się nie liczą, a uprawnienia nie są włączone!\nWięcej informacji na temat rekordów można znaleźć w <b>%s</b>",
		records_admin = "<v>[#] <d>Jesteś administratorem tego pokoju z rekordami.  Możesz użyć poleceń <b>!map</b>, <b>!setcp</b>, <b>!pw</b> and <b>!time</b>.",
		records_completed = "<v>[#] <d>Ukończyłeś mapę!  Jeśli chcesz to zrobić ponownie, wpisz <b>!redo</b>.",
		records_submit = "<v>[#] <d>Łał! Wygląda na to, że miałeś najszybszy czas w pokoju. Jeśli chcesz przesłać swój rekord, wpisz <b>!submit</b>.",
		records_invalid_map = "<v>[#] <r>Wygląda na to, że na tej mapie nie ma rotacji parkour... Nie możesz przesłać jej rekordu!",
		records_not_fastest = "<v>[#] <r>Wygląda na to, że nie jesteś najszybszym graczem w pokoju...",
		records_already_submitted = "<v>[#] <r>Już przesłałeś swój rekord na tej mapie!",
		records_submitted = "<v>[#] <d>Twój rekord na mapie <b>%s</b> został przesłany.",
	
		-- Quests
		daily_q = "Codzienne",
		weekly_q = "Tygodniowe",
		daily_quests = "<p align='center'><font size='20'><B><D>Codzienne zadania</D></B></font>",
		weekly_quests = "<p align='center'><font size='20'><B><D>Tygodniowe zadania</D></B></font>",
		quest_1 = "Ukończone <B><D>%s/%s</D></B> maps.",
		quest_2 = "Zbierz <B><D>%s/%s</D></B> punkty kontrolne.",
		quest_3 = "Ukończ dowolną mapę jako pierwszy <B><D>%s/%s</D></B> Czasowe.",
		quest_4 = "Ukończ mapę poniżej <B><D>%s</D></B> sekund.",
		quest_5 = "Ukończ mapę<B><D>@%s</D></B>",
		quest_6 = "Użyj <PT><b>%s</b></PT>moc <B><D>%s/%s</D></B>razy.",
		next_reset = "<b><D>Reset:\n</b></D>%s",
		quest_completed = "<b><D>Gratulacje!</D></b>\nUkończyłeś %s zadanie!",
		quest_reset = "<V>[#]</V> <O>Twoje %s zadania zostały zresetowane.</O>",
	
		-- Christmas
		find_gift1 = "<ch>Mikołaj właśnie wpadł! Poluj na prezenty które znajdują się na mapie żeby zdobyć niespodziankę!",
		find_gift2 = "<ch>Święta na całego! Na mapie pojawiły się w magiczny sposób prezenty leć je znaleźć",
		find_gift3 = "<ch>Ho, ho, ho! Pomocnik Mikołaja zostawił ci prezent leć go znaleźć na obecnej mapie!",
		find_gift4 = "<ch>Duch świąt unosi się w powietrzu! Znajdź prezent świąteczny ukryty na tej mapie!",
		find_gift5 = "<ch>Wesołych Świąt! Elfy ukryły dla ciebie prezent czy jesteś w stanie go znaleźć?",
		found_gift1 = "<ch>Brawo! <J>%s</J>otworzył prezent i znalazł w nim <J>%s</J> monet!",
		found_gift2 = "<ch>Brawo, <J>%s</J>! >Właśnie wygrałeś <J>%s</J> błyszczące monety z prezentu od Mikołaja!",
		found_gift3 = "<ch>  Wygrał <J>%s</J>! <J>%s</J> złote monety, dzięki Mikołajowi!",
		found_gift4 = "<ch> Gratulacje dla <J>%s</J> wygranej <J>%s</J> ,monet!  Duch Bożego narodzenia jaśnieje!",
		found_gift5 = "<ch> Prezentem od świętego Mikołaja został obdarowany <J>%s</J> a w nim <J>%s</J> olśniewających monet!",
	
		-- Halloween
	
		-- Lemonade
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>JESTEŚ W TRYBIE AFK</b></bv>\nPORUSZAJ SIĘ, ABY GRAĆ DALEJ</font>\n\n<font size='30'><u><t>Przypomnienie:</t></u></font>\n\n<font size='15'><r>Gracze z czerwoną linią nad nimi nie chcą pomocy!\nTrollowanie/blokowanie innych graczy na parkour jest zabronione!<d>\nDołącz na nasz <cep><a href='event:discord'>serwer discord</a></cep>!\nChcesz współtworzyć kod?  Zobacz nasz <cep><a href='event:github'> github </a></cep>\nCzy masz dobrą mapę do przesłania?  Opublikuj ją w naszym <cep><a href='event:map_submission'>temacie przesyłania map</a></cep>\nSprawdź nasz <cep><a href='event:forum'>watek na forum</a></cep> żeby dowiedzieć się więcej\nWesprzyj nas przez <cep><a href='event:donate'>darowizmy!</a></cep>",
		options = "<p align='center'><font size='20'>Parkour Opcje</font></p>\n\nUżyj <b>QWERTY</b> klawiatura (wyłącz jeśli <b>AZERTY</b>)\n\nUżyj klawisza<J><a href='event:keyboardmort:'><u><b>%s</b></u></a></J> zamiast <b>/mort</b> (wyłącz <b>DEL</b>)\n\nPokaż swoje czasy odnowienia mocy\n\nPokaż ustawienia przycisków\n\nPowitalna wiadomość\n\nPokaż ogłoszenia o ukończeniu mapy\n\nPokaż symbol bez pomocy\n\nWylączoną klawisze dla całego interfejsu (tabela liderów, pomoc, sklep, itd.)",
		cooldown = "<v>[#] <r>Poczekaj kilka sekund, zanim zrobisz to ponownie.",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><b>QWERTY</b> klawiatura\n\n<b>pokaż</b> liczbę map\n\nUżyj <b>domyślnego klawisza</b> ",
		unlock_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Ukończyć <v>%s</v> mapę<font size='5'>\n\n</font>odblokować<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Ukończyć<v>%s</v> mapę<font size='5'>\n\n</font>uaktualnić do<font size='5'>\n\n</font><v>%s</v>",
		unlock_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Ranga<v>%s</v><font size='5'>\n\n</font>odblokować<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Ranga <v>%s</v><font size='5'>\n\n</font>uaktualnić do<font size='5'>\n\n</font><v>%s</v>",
		maps_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Ukończone mapy",
		overall_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Ogólny ranking",
		weekly_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Tygodniowa tablica wyników",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>Odznaki (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>Liczba map tego gracza jest prywatna. <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\nOgólna pozycja w tabeli liderów: <b><v>%s</v></b>\n\nTygodniowa pozycja w tabeli liderów: <b><v>%s</v></b>\n\n%s%s",
		map_count = "Map count: <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		title_count = "<b><j>«!»</j></b> Ukończone Mapy:<b><a href='event:_help:map_count_title'><v>%s</v></a></b>\n\n<b><j>«!»</j></b>Zebrane Punkty Kontrolne<b><a href='event:_help:checkpoint_count_title'><v>%s</v></a></b>",
		help_badge = "Odznaki to osiągnięcie, które gracz może zdobyć. Kliknij je, aby zobaczyć ich opis.",
		help_private_maps = "Ten gracz nie lubi publicznie udostępniać liczby swoich map! Możesz je również ukryć w swoim profilu.",
		help_yellow_maps = "Ilość map w kolorze żółtym oznacza ilość ukończonych map w tym tygodniu.",
		help_red_maps = "Ilość map w kolorze czerwonym oznacza ilość ukończonych map w ciągu ostatniej godziny.",
		help_map_count_title = "Możesz otrzymać<b>Transformice</b>Tytuły przechodząc mapy parkour!",
		help_checkpoint_count_title = "Możesz otrzymać<b>Transformice</b>Tytuły zbierając wszystkie punkty kontrolne na mapach parkour!",
		help_badge_1 = "Ten gracz był w przeszłości członkiem zespołu parkour. ",
		help_badge_2 = "Ten gracz jest lub był na pierwszej stronie ogólnej tabeli wyników.",
		help_badge_3 = "Ten gracz jest lub był na stronie 2 ogólnej tabeli wyników.",
		help_badge_4 = "Ten gracz jest lub był na stronie 3 ogólnej tabeli wyników.",
		help_badge_5 = "Ten gracz jest lub był na stronie 4 ogólnej tabeli wyników.",
		help_badge_6 = "Ten gracz jest lub był na stronie 5 ogólnej tabeli wyników.",
		help_badge_7 = "Ten gracz był na podium na koniec tygodniowej tabeli liderów.",
		help_badge_8 = "Ten gracz ma rekord 30 map na godzinę.",
		help_badge_9 = "Ten gracz ma rekord 35 map na godzinę.",
		help_badge_10 = "Ten gracz ma rekord 40 map na godzinę.",
		help_badge_11 = "Ten gracz ma rekord 45 map na godzinę.",
		help_badge_12 = "Ten gracz ma rekord 50 map na godzinę.",
		help_badge_13 = "Ten gracz ma rekord 55 map na godzinę.",
		help_badge_17 = "Ten gracz zweryfikował swoje konto na naszym oficjalnym Discordzie (napisz <b>!discord</b>).",
		help_badge_18 = "Ten gracz uzyskał najszybszy czas na 1 mapie.",
		help_badge_19 = "Ten gracz uzyskał najszybszy czas na 5 mapach.",
		help_badge_20 = "Ten gracz uzyskał najszybszy czas na 10 mapach.",
		help_badge_21 = "Ten gracz uzyskał najszybszy czas na 15 mapach.",
		help_badge_22 = "Ten gracz uzyskał najszybszy czas na 20 mapach.",
		help_badge_23 = "Ten gracz uzyskał najszybszy czas na 25 mapach.",
		help_badge_24 = "Ten gracz uzyskał najszybszy czas na 30 mapach.",
		help_badge_25 = "Ten gracz uzyskał najszybszy czas na 35 mapach.",
		help_badge_26 = "Ten gracz uzyskał najszybszy czas na 40 mapach.",
		help_badge_31 = "Ten gracz kupił te odznakę na wydarzeniu festynu lemoniady ",
		make_public = " pokaż",
		make_private = "ukryj",
		moderators = "Moderatorzy",
		mappers = "Maperzy",
		managers = "Menedżerowie",
		administrators = "Administratorzy",
		close = "Zamknij",
		cant_load_bot_profile = "<v>[#] <r>Nie możesz zobaczyć profilu tego bota, ponieważ #parkour używa go wewnętrznie do prawidłowego działania.",
		cant_load_profile = "<v>[#] <r>Gracz <b>%s</b> wydaje się być offline lub nie istnieje.",
		like_map = "Podoba ci się ta mapa?",
		yes = "Tak",
		no = "Nie",
		idk = "Nie wiem",
		vote_map = "<font color='#ffffff' size='13'><b>Podoba ci się ta mapa? <font size='14'><a href='event:mapPollYes'><PT>Tak</a> <a href='event:mapPollidk'><N>Nie wiem</a> <a href='event:mapPollNo'><R>Nie</a>",
		unknown = "Nieznany",
		powers = "Moce",
		press = "<vp>Naciśnij %s",
		click = "<vp>Lewy przycisk",
		ranking_pos = "Rang #%s",
		completed_maps = "<p align='center'><BV><B>Ukończone mapy: %s</B></p></BV>",
		leaderboard = "Tabela liderów",
		position = "<V><p align='center'>Pozycja",
		username = "<V><p align='center'>Nazwa",
		community = "<V><p align='center'>Społeczność",
		completed = "<V><p align='center'>Ukończone mapy",
		overall_lb = "Ogólnie",
		weekly_lb = "Co tydzień",
		new_lang = "<v>[#] <d>Ustawiono język Polski",
		room = "Pokój",
		time = "Czas",
		buy = "Kup",
		sell = "Sprzedaż",
		refund = "Zwrot",
		refund_info = "<p align='right'><font size='10'><b><g>Zwrot 70% wydanych monet na przedmiot.",
		equip = "Wyposaż",
		equipped = "<font size = '10'>Wyposażono</font>",
		saving = "<p align='right'> Zapisywanie...",
		new_image = "<J>Twój wygląd został zmieniony. Możesz to cofnąć używając !image",
		smol_best = "<j>Nowy lider trybu smol: %s z %s Ukończonymi mapami!",
		event = "Wydarzenie",
		settings = "Ustawienia",
	
		-- Power names
		balloon = "Balon",
		masterBalloon = "Balon II",
		bubble = "Balon III",
		fly = "Latanie",
		snowball = "Śnieżka",
		speed = "Prędkość",
		teleport = "Teleport",
		smallbox = "Małe pudełko",
		cloud = "Chmurka",
		rip = "Grób",
		choco = "Deska czekoladowa",
		bigBox = "Duże pudło",
		trampoline = "Trampolina",
		toilet = "Toaleta",
		pig = "Świnka",
		sink = "Umywalka",
		bathtub = "Wanna",
		campfire = "Ognisko",
		chair = "Krzesło",
		link = "Partner/ka",
		shop_power = "Pokaż Moce",
		ladder = "Drabina",
	}
	--[[ End of file translations/parkour/pl.lua ]]--
	--[[ File translations/parkour/ro.lua ]]--
	translations.ro = {
		name = "ro",
		fullname = "Română",
	
		-- Error messages
		corrupt_map = "<r>Hartă coruptă. Se încarcă alta.",
		corrupt_map_vanilla = "<r>[EROARE] <n>Nu pot primi informațiile acestei hărți.",
		corrupt_map_mouse_start = "<r>[EROARE] <n>Această hartă are nevoie de o poziție de start (punct de start pentru șoareci).",
		corrupt_map_needing_chair = "<r>[EROARE] <n>Această hartă are nevoie de un fotoliu de final.",
		corrupt_map_missing_checkpoints = "<r>[EROARE] <n>Harta are nevoie de măcar un checkpoint (cui galben).",
		corrupt_data = "<r>Din păcate, progresul tău era corupt și a fost resetat.",
		min_players = "<r>Pentru a-ți salva progresul, trebuie să fie măcar 4 jucători unici pe sală. <bl>[%s/%s]",
		tribe_house = "<r>Progresul nu va fi salvat în casele de trib.",
		invalid_syntax = "<r>Sintaxă invalidă.",
		code_error = "<r>O eroare a apărut: <bl>%s-%s-%s %s",
		emergency_mode = "<r>Inițiând închidere de urgență, niciun jucător nou nu este permis. Te rugăm să te duci pe altă sală de #parkour.",
		leaderboard_not_loaded = "<r>Clasamentul nu a fost încă încărcat. Așteaptă un minut.",
		max_power_keys = "<v>[#] <r>Poți avea maximum %s puteri pe aceeași tastă.",
	
		-- Help window
		help = "Ajutor",
		staff = "Personal",
		rules = "Reguli",
		contribute = "Contribuie",
		changelog = "Noutăți",
		help_help = "<p align = 'center'><font size = '14'>Bine ai venit pe <T>#parkour!</T></font></p>\n<font size = '12'><p align='center'><J>Scopul tău este să ajungi la toate checkpoint-urile până completezi harta.</J></p>\n\n<N>• Apasă <O>O</O>, scrie <O>!op</O> sau dă click pe <O>butonul de configurație</O> pentru a deschide <T>meniul de opțiuni</T>.\n• Apasă <O>P</O> sau dă click pe <O>iconița mână</O> din colțul din dreapta-sus pentru a deschide <T>meniul de puteri</T>.\n• Apasă <O>L</O> sau scrie <O>!lb</O> pentru a deschide <T>clasamentul</T>.\n• Apasă pe <O>M</O> sau <O>Delete</O> pentru a folosi <T>/mort</T>, poți schimba tastele în meniul de <J>Opțiuni</J>.\n• Pentru a afla mai multe despre <O>personalul nostru</O> sau despre <O>regulile parkourului</O>, dă click pe tab-urile <T>Personal</T> și respectiv <T>Reguli</T>.\n• Dă click <a href='event:discord'><o>aici</o></a> pentru a primi link-ul de invitație pentru serverul de discord și <a href='event:map_submission'><o>aici</o></a> pentru a putea trimite propriile hărți.\n• Folosește săgețile <o>sus</o> și <o>jos</o> când vrei să navighezi.\n\n<p align = 'center'><font size = '13'><T>Contribuțiile sunt acum deschide! Pentru mai multe detalii, dă click pe tab-ul <O>Contribuie</O> tab!</T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>DISCLAIMER: Personalul parkour NU FAC PARTE din personalul Transformice și NU au nicio putere în joc ci doar în acest modul.</r>\nPersonalul parkour se asigură că modulul rulează bine cu probleme minime, și sunt mereu disponibili să ajute jucătorii când este nevoie.</font></p>\nPoți scrie <D>!staff</D> în chat pentru a vedea personalul.\n\n<font color = '#E7342A'>Administratorii:</font> Ei sunt responsabili cu întreținerea modulului, adăugând actualizări noi și rezolvând probleme.\n\n<font color = '#D0A9F0'>Managerii de echipă:</font> Ei au grijă ca Moderatorii și Mapperii își fac treaba cum trebuie.  Ei sunt de asemenea responsabili cu aducerea de personal nou în echipă.\n\n<font color = '#FFAAAA'>Moderatorii:</font> Ei sunt responsabili cu aplicarea regulilor modulului și pedepsirea celor care nu le respectă.\n\n<font color = '#25C059'>Mapperii:</font>Ei sunt responsabili cu verificarea, adăugarea, și eliminarea hărților din modul pentru a-ți asigura un experiență plăcută de joc.",
		help_contribute = "<font size='14'>\n<p align='center'>Echipa parkour adoră codul open source deoarece <t>ajută comunitatea</t>. Poți <o>vedea</o> și <o>modifica</o> codul sursă pe <o><u><a href='event:github'>GitHub</a></u></o>.\n\nÎntreținerea modulului este <t>strict voluntară</t>, așa că orice ajutor în legătură cu <t>codul</t>, <t>probleme ale jocului</t>, <t>sugestii</t> și <t>crearea de hărți</t> este mereu <u>primită și apreciată</u>.\nPoți <vp>raporta probleme</vp> și <vp>da sugestii</vp> pe <o><u><a href='event:discord'>Discord</a></u></o> și/sau <o><u><a href='event:github'>GitHub</a></u></o>.\nPoți să <vp>trimiți hărțile</vp> în discuția <o><u><a href='event:map_submission'>de pe forum</a></u></o>.\n\nÎntreținerea parkourului nu este scumpă, dar nici gratis. Am aprecia dacă ne-ai ajuta <t>donând orice sumă</t> <o><u><a href='event:donate'>aici</a></u></o>.\n<u>Toate donațiile vor duce la îmbunătățirea modulului.</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>Version 2.10.0 - 17/04/2021</o></p>\n\n<font size='11'>• <font size='13'><b><j>TREI</J></b> titluri Transformice noi care pot fi deblocate doar jucând <font color='#1A7EC9'><b>#parkour</b></font>!</font>\n• Două statusuri noi adăugate profilului.\n• Ajustări minore de text.",
	
		-- Report Window
	
		-- Congratulation messages
		reached_level = "<d>Felicitări! Ai atins nivelul <vp>%s</vp>. (<t>%ss</t>)",
		finished = "<d><o>%s</o> a terminat parkour în <vp>%s</vp> secunde, <fc>felicitări!",
		unlocked_power = "<ce><d>%s</d> a deblocat puterea <vp>%s</vp>.",
	
		-- Information messages
		mod_apps = "<j>Aplicațiile pentru moderator sunt deschide! Folosește acest link: <rose>%s",
		staff_power = "<r>Personalul parkour <b>nu are</b> nicio putere în afara sălilor de #parkour.",
		donate = "<vp>Scrie <b>!donate</b> dacă dorești să donezi pentru acest modul!",
		paused_events = "<cep><b>[Atenție!]</b> <n>Modulul a atins limita critcă și este pauzat.",
		resumed_events = "<n2>Modulul a fost eliberat.",
		welcome = "<n>Bine ai venit pe <t>#parkour</t>!",
		module_update = "<r><b>[Atenție!]</b> <n>Modulul se va actualiza în <d>%02d:%02d</d>.",
		leaderboard_loaded = "<j>Clasamentul a fost încărcat. Apasă L pentru a-l deschide.",
		kill_minutes = "<R>Puterile tale au fost oprite pentru %s minute.",
		permbanned = "<r>Ai fost banat permanent de la #parkour.",
		tempbanned = "<r>Ai fost banat de la #parkour pentru %s minute.",
		forum_topic = "<rose>Pentru mai multe informații despre modul vizitează link-ul: %s",
		report = "<j>Vrei să raportezi un jucător? <t><b>!report Username#0000 [reason]</b></t>",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>Numărătoarea a început...",
		easter_egg_1 = "<ch>Au mai rămas mai puțin de 24 de ore!",
		easter_egg_2 = "<ch>Wow, ai venit cam devreme! Ești prea nerăbdător?",
		easter_egg_3 = "<ch>O surpriză vă așteaptă...",
		easter_egg_4 = "<ch>Ai vreo idee de ce va avea loc...?",
		easter_egg_5 = "<ch>Ceasul continuă să ticăie...",
		easter_egg_6 = "<ch>Surpriza e aproape!",
		easter_egg_7 = "<ch>Petrecerea e pe cale să înceapă...",
		easter_egg_8 = "<ch>Verifică ceasul, e timpul?",
		easter_egg_9 = "<ch>Ai grijă, timpul trece...",
		easter_egg_10 = "<ch>Relaxează-te, va fi mâine în curând!",
		easter_egg_11 = "<ch>Hai să ne culcăm devreme, va face timpul să treacă mai repede!",
		easter_egg_12 = "<ch>Răbdarea e o virtute",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
	
		-- Records
		records_enabled = "<v>[#] <d>Modul de record a fost pornit pe această sală. Statisticile nu vor conta iar puterile sunt dezactivate!\nPoți afla mai multe pe <b>%s</b>",
		records_admin = "<v>[#] <d>Ești un administrator pe această sală de recorduri. Poți folosi comenzile <b>!map</b>, <b>!setcp</b>, <b>!pw</b> și <b>!time</b>.",
		records_completed = "<v>[#] <d>Ai completat harta! Dacă vrei să încerci din nou, scrie <b>!redo</b>.",
		records_submit = "<v>[#] <d>Wow! Se pare că ai avut cel mai scurt timp de pe sală. Dacă vrei să îți trimiți recordul, scrie <b>!submit</b>.",
		records_invalid_map = "<v>[#] <r>Se pare că această hartă nu este în rotația parkour... Nu poți trimite un record pentru ea!",
		records_not_fastest = "<v>[#] <r>Se pare că nu ești cel mai rapid jucător de pe sală...",
		records_already_submitted = "<v>[#] <r>Deja ai trimis un record pentru această hartă!",
		records_submitted = "<v>[#] <d>Recordul tău pentru harta <b>%s</b> a fost trimis.",
	
		-- Quests
	
		-- Christmas
	
		-- Halloween
	
		-- Lemonade
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>EȘTI ÎN MODUL AFK</b></bv>\nMIȘCĂ-TE PENTRU A JUCA</font>\n\n<font size='30'><u><t>Reamintire:</t></u></font>\n\n<font size='15'><r>Jucătorii cu o linie roșie deasupra lor nu doresc ajutor!\nTrolling/blocarea altor jucători în parkour NU este permisă!<d>\nAlătură-te <cep><a href='event:discord'>serverului nostru de discord</a></cep>!\nVrei să contribui cu cod? Vizitează <cep><a href='event:github'>pagina noastră github</a></cep>\nAi o hartă bună? Posteaz-o în <cep><a href='event:map_submission'>firul pentru hărți parkour</a></cep>\nVerifică <cep><a href='event:forum'>firul oficial</a></cep> pentru mai multe informații!\nAjută-ne <cep><a href='event:donate'>donând!</a></cep>",
		options = "<p align='center'><font size='20'>Opțiuni Parkour</font></p>\n\nFolosește <b>QWERTY</b> (oprește dacă <b>AZERTY</b>)\n\nFolosește scurtătura <J><a href='event:keyboardmort:'><u><b>%s</b></u></a></J> pentru <b>/mort</b> (oprește pentru <b>DEL</b>)\n\nArată-ți cooldown-urile pentru puteri\n\nArată butonul de puteri\n\nArată butonul de ajutor\n\nArată anunțurile de completare a hărților\n\nArată simbolul de „fără ajutor”\n\nDisable all UI (leaderboard, help, shop etc.) hotkeys",
		cooldown = "<v>[#] <r>Așteaptă câteva secunde pentru a face asta din nou.",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'>tastatură <b>QWERTY</b>\n\n<b>Ascunde</b> numărul hărților completate\n\nPune <b>tasta obișnuită</b>",
		unlock_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Completează <v>%s</v> hărți<font size='5'>\n\n</font>pentru a debloca<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Completează <v>%s</v> hărți<font size='5'>\n\n</font>pentru a îmbunătăți<font size='5'>\n\n</font><v>%s</v>",
		unlock_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Fii pe locul <v>%s</v><font size='5'>\n\n</font>pentru a debloca<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Fii pe locul <v>%s</v><font size='5'>\n\n</font>pentru a îmbunătăți<font size='5'>\n\n</font><v>%s</v>",
		maps_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Hărți completate",
		overall_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Clasamentul general",
		weekly_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Clasamentul săptămânal",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>Insigne (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>Hărțile acestui jucător sunt private. <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\nPoziția în clasamentul general: <b><v>%s</v></b>\n\nPoziția în clasamentul săptămânal<b><v>%s</v></b>\n\n%s%s",
		map_count = "Hărți completate: <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		title_count = "<b><j>«!»</j></b> Hărți completate: <b><a href='event:_help:map_count_title'><v>%s</v></a></b>\n\n<b><j>«!»</j></b> Checkpointuri colectate: <b><a href='event:_help:checkpoint_count_title'><v>%s</v></a></b>",
		help_badge = "Insignele sunt realizări pe care jucătorii le pot debloca. Apasă pe ele pentru a afla mai multe.",
		help_private_maps = "Acest jucător nu vrea să-și arate numărul hărților! Le poți ascunde și tu pe profil.",
		help_yellow_maps = "Hărțile galbene sunt hărțile completate în această săptămână.",
		help_red_maps = "Hărțile roșii sunt hărțile completate în ultima oră.",
		help_map_count_title = "Poți primi titluri <b>Transformice</b> completând hărți parkour!",
		help_checkpoint_count_title = "Poți primi titluri <b>Transformice</b> colectând toate checkpointurile în hărți parkour!",
		help_badge_1 = "Acest jucător a fost parte din personalul parkour.",
		help_badge_2 = "Acest jucător este sau a fost în prima pagină a clasamentului general.",
		help_badge_3 = "Acest jucător este sau a fost în a doua pagină a clasamentului general.",
		help_badge_4 = "Acest jucător este sau a fost în a treia pagină a clasamentului general.",
		help_badge_5 = "Acest jucător este sau a fost în a patra pagină a clasamentului general.",
		help_badge_6 = "Acest jucător este sau a fost în a cincea pagină a clasamentului general.",
		help_badge_7 = "Acest jucător a fost pe podium la finalul clasamentului săptămânal.",
		help_badge_8 = "Acest jucător a reușit să termine 30 de hărți într-o oră.",
		help_badge_9 = "Acest jucător a reușit să termine 35 de hărți într-o oră.",
		help_badge_10 = "Acest jucător a reușit să termine 40 de hărți într-o oră.",
		help_badge_11 = "Acest jucător a reușit să termine 45 de hărți într-o oră.",
		help_badge_12 = "Acest jucător a reușit să termine 50 de hărți într-o oră.",
		help_badge_13 = "Acest jucător a reușit să termine 55 de hărți într-o oră.",
		help_badge_17 = "Acest jucător și-a verificat contul de discord pe serverul oficial parkour (scrie <b>!discord</b>).",
		help_badge_18 = "Acest jucător are record pe o hartă.",
		help_badge_19 = "Acest jucător are record pe 5 hărți.",
		help_badge_20 = "Acest jucător are record pe 10 hărți.",
		help_badge_21 = "Acest jucător are record pe 15 hărți.",
		help_badge_22 = "Acest jucător are record pe 20 hărți.",
		help_badge_23 = "Acest jucător are record pe 25 hărți.",
		help_badge_24 = "Acest jucător are record pe 30 hărți.",
		help_badge_25 = "Acest jucător are record pe 35 hărți.",
		help_badge_26 = "Acest jucător are record pe 40 hărți.",
		make_public = "fă public",
		make_private = "fă privat",
		moderators = "Moderatori",
		mappers = "Mappers",
		managers = "Manageri",
		administrators = "Administratori",
		close = "Închide",
		cant_load_bot_profile = "<v>[#] <r>Nu poți vedea profilul acestui bot întrucât #parkour îl folosește intern pentru a funcționa cum trebuie.",
		cant_load_profile = "<v>[#] <r>Jucătorul <b>%s</b> pare să fie offline sau nu există.",
		like_map = "Îți place această hartă?",
		yes = "Da",
		no = "Nu",
		idk = "Nu știu bro, nu-s de aici",
		vote_map = "<font color='#ffffff' size='13'><b>Îți place această hartă? <font size='14'><a href='event:mapPollYes'><PT>Da</a> <a href='event:mapPollidk'><N>Nu știu</a> <a href='event:mapPollNo'><R>Nu</a>",
		unknown = "Necunoscut",
		powers = "Puteri",
		press = "<vp>Apasă %s",
		click = "<vp>Click stânga",
		ranking_pos = "Rang #%s",
		completed_maps = "<p align='center'><BV><B>Hărți completate: %s</B></p></BV>",
		leaderboard = "Clasament",
		position = "<V><p align='center'>Poziție",
		username = "<V><p align='center'>Nume",
		community = "<V><p align='center'>Comunitate",
		completed = "<V><p align='center'>Hărți completate",
		overall_lb = "În general",
		weekly_lb = "Săptămânal",
		new_lang = "<v>[#] <d>Limbă a fost setată în Română",
		room = "Room",
		time = "Time",
		buy = "Buy",
		equip = "Equip",
		equipped = "<font size = '10'>Equipped</font>",
	
		-- Power names
		balloon = "Balon",
		masterBalloon = "Balon II",
		bubble = "Balon III",
		fly = "Zboară",
		snowball = "Bulgăre",
		speed = "Viteză",
		teleport = "Teleportare",
		smallbox = "Cutie mică",
		cloud = "Nor",
		rip = "Sicriu",
		choco = "Ciocoscândură",
		bigBox = "Cutie mare",
		trampoline = "Trambulină",
		toilet = "Toaletă",
		pig = "Porc",
		sink = "Chiuvetă",
		bathtub = "Cadă",
		campfire = "Foc de tabără",
		chair = "Scaun",
		link = "Suflet pereche",
	}
	--[[ End of file translations/parkour/ro.lua ]]--
	--[[ File translations/parkour/ru.lua ]]--
	translations.ru = {
		name = "ru",
		fullname = "Русский",
	
		-- Error messages
		corrupt_map = "<r>Поврежденная карта. Загружаем другую.",
		corrupt_map_no_perm = "<r>[ОШИБКА] <n>Эта карта не защищена должным образом.",
		corrupt_map_hole = "<r>[ОШИБКА] <n>На картах Паркур не может быть мышиной норы.",
		corrupt_map_vanilla = "<r>[ОШИБКА] <n>Не удается получить информацию о карте.",
		corrupt_map_mouse_start = "<r>[ОШИБКА] <n>Карта должна иметь начальную позицию (точку появления мыши).",
		corrupt_map_needing_chair = "<r>[ОШИБКА] <n>На карте должно находиться кресло для окончания раунда.",
		corrupt_map_missing_checkpoints = "<r>[ОШИБКА] <n>Карта должна иметь хотя бы один чекпоинт (желтый гвоздь).",
		corrupt_data = "<r>К сожалению, Ваши данные повреждены и были сброшены.",
		min_players = "<r>Чтобы сохранить Ваши данные, в комнате должно быть как минимум 4 уникальных игрока. <bl>[%s/%s]",
		tribe_house = "<r>Данные не будут сохранены в комнате племени.",
		invalid_syntax = "<r>Неверный синтаксис.",
		code_error = "<r>Появилась ошибка: <bl>%s-%s-%s %s",
		emergency_mode = "<r>Активировано аварийное отключение, новые игроки не смогут зайти. Пожалуйста, перейдите в другую комнату #parkour.",
		leaderboard_not_loaded = "<r>Таблица лидеров еще не загружена. Подождите минуту.",
		max_power_keys = "<v>[#] <r>У Вас может быть только максимум %s способностей для одной клавиши.",
		room_name_length = "<ROSE><b>[ОШИБКА]</b> Название комнаты превышает допустимые <b>45</b> символов. Пожалуйста, выберите название покороче.",
	
		-- Help window
		help = "Помощь",
		staff = "Команда модераторов",
		rules = "Правила",
		contribute = "Содействие",
		changelog = "Изменения",
		help_help = "<p align = 'center'><font size = '14'>Добро пожаловать в <T>#parkour!</T></font></p>\n<font size = '12'><p align='center'><J>Ваша цель - собрать все чекпоинты, чтобы завершить карту.</J></p>\n\n<N>• Нажмите <O>O</O>, введите <O>!op</O> или нажмите на <O> шестеренку</O> чтобы открыть <T>меню настроек</T>.\n• Нажмите <O>P</O> или нажмите на <O>руку</O> в правом верхнем углу, чтобы открыть <T>меню со способностями</T>.\n• Нажмите <O>L</O> или введите <O>!lb</O> чтобы открыть <T>Список лидеров</T>.\n• Нажмите <O>M</O> или <O>Delete</O> чтобы не прописывать <T>/mort</T>.\n• Чтобы узнать больше о нашей <O>команде</O> и о <O>правилах Паркура</O>, нажмите на <T>Команда</T> и <T>Правила</T>.\n• Нажмите <a href='event:discord'><o>здесь</o></a>, чтобы получить ссылку на приглашение в наш Дискорд канал. Нажмите <a href='event:map_submission'><o>здесь</o></a> чтобы получить ссылку на тему отправки карты.\n• Используйте клавиши <o>вверх</o> и <o>вниз</o> чтобы листать меню.\n\n<p align = 'center'><font size = '13'><T>Вкладки теперь открыты! Для получения более подробной информации, нажмите на вкладку <O>Содействие</O> !</T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>ОБЯЗАННОСТИ: Команда Паркура НЕ команда Трансформайс и НЕ имеет никакой власти в самой игре, только внутри модуля.</r>\nКоманда Паркура обеспечивают исправную работу модуля с минимальными проблемами и всегда готова помочь игрокам в случае необходимости.</font></p>\nВы можете ввести <D>!staff</D> в чат, чтобы увидеть нашу команду.\n\n<font color = '#E7342A'>Администраторы:</font> Hесут ответственность за поддержку самого модуля, добавляя новые обновления и исправляя ошибки.\n\n<font color = '#D0A9F0'>Руководители команд:</font> Kонтролируют команды модераторов и картостроителей, следя за тем, чтобы они хорошо выполняли свою работу. Они также несут ответственность за набор новых членов в команду.\n\n<font color = '#FFAAAA'>Модераторы:</font> Hесут ответственность за соблюдение правил модуля и наказывают тех, кто не следует им.\n\n<font color = '#25C059'>Картостроители:</font> Oтвечают за просмотр, добавление и удаление карт в модуле, обеспечивая вам приятный игровой процесс.",
		help_contribute = "<font size='14'>\n<p align='center'>Команда управления Паркуром предпочитает открытый исходный код, потому что он <t>помогает сообществу</t>. Вы можете <o>посмотреть</o> и <o>улучшить</o> исходный код на <o><u><a href='event:github'>GitHub</a></u></o>.\nПоддержание модуля<t>строго добровольно</t>, так что любая помощь в отношении <t>кода</t>, <t>бага репортов</t>, <t>предложений</t> и <t>созданию карт</t> всегда <u>приветствуется и ценится</u>.\nВы можете <vp>оставлять жалобу</vp> и <vp>предлагать улучшения</vp> в нашем <o><u><a href='event:discord'>Дискорде</a></u></o> и/или в <o><u><a href='event:github'>GitHub</a></u></o>.\nВы можете <vp>отправить свои карты</vp> на нашем <o><u><a href='event:map_submission'>форуме</a></u></o>.\n\nПоддержание Паркура не дорогое, но и не бесплатное. Мы будем рады, если Вы поможете нам <t>любой суммой</t> <o><u><a href='event:donate'>здесь</a></u></o>.\n<u>Все пожертвования пойдут на улучшение модуля.</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>Версия 2.15.0 - 1/12/2023</o></p>\n\n<font size='11'>• <font size='13'>Введение квест-системы. (Нажмите <J><B>,</B></J> чтобы открыть страницу квестов.)\n\n<font size='11'>• <font size='13'>Добавлена возможность отключения горячих клавиш для всех меню, таких как: таблица лидеров, помощь, магазин и т.д.\n\n<font size='11'>• <font size='13'>Добавлена <B><J>!cp [ИмяИгрока#tag]</J></B> команда, устанавливающая Ваш текущий чекпоинт в качестве чекпоинта указанного игрока.",
	
		-- Report Window
	
		-- Congratulation messages
		reached_level = "<d>Поздравляем! Вы достигли уровня <vp>%s</vp>. (<t>%ss</t>)",
		finished = "<d><o>%s</o> завершили Паркур за <vp>%s</vp> секунд, <fc>поздравляем!",
		unlocked_power = "<ce><d>%s</d> разблокировали способность <vp>%s</vp>.",
	
		-- Information messages
		mod_apps = "<j>Приложения Паркура модератора теперь открыты! Используйте эту ссылку: <rose>%s",
		staff_power = "<r>Команда Паркура <b>не</b> имеет власти вне #parkour комнат.",
		donate = "<vp>Введите <b>!donate</b>, если хотите пожертвовать на этот модуль!",
		paused_events = "<cep><b>[Предупреждение!]</b> <n> Модуль достиг критического предела и сейчас временно остановлен.",
		resumed_events = "<n2>Модуль был возобновлен.",
		welcome = "<n>Добро пожаловать в<t>#parkour</t>!",
		module_update = "<r><b>[Предупреждение!]</b> <n>Модуль будет обновлен в <d>%02d:%02d</d>.",
		leaderboard_loaded = "<j>Таблица лидеров была загружена. Нажмите L, чтобы открыть ее.",
		kill_minutes = "<R>Ваши способности отключены на %s минут.",
		permbanned = "<r>Вы были навсегда забанены в #parkour.",
		tempbanned = "<r>Вы были забанены в #parkour на %s минут.",
		forum_topic = "<rose>Для получения дополнительной информации о модуле, посетите эту ссылку: %s",
		report = "<j>Хотите пожаловаться на игрока в Паркур? <t><b>!report Никнейм#0000 [причина]</b></t>",
		killed = "<v>[#] <r>Вы не можете использовать свои способности %s минут из-за нарушения правил Паркура. Продолжительное нарушение правил ведет к бану. Пожалуйста, нажмите <b>H</b>, чтобы просмотреть правила.",
		mapper_event = "<CE><B>Конкурс карт для Паркура 2024:</B>\n<n>Покажите нам Вашу кративность в создании карт, чтобы выиграть <D>сыр <n>и <pt>монеты Паркура<n>!\n<R>Приём заявок открыт до <B>31 января 2024 года</B>.\n<PS>Для дополнительной информации, посетите: %s",
		cmd_usage_report = "<j>Применение: <bl>!report [Игрок#1234] [причина]",
		reported_not_here = "<bl>Игрок, на которого вы пожаловались, должен быть в этой комнате.",
		reported_invalid = "<bl>На этого игрока нельзя подать жалобу.",
		reason_too_short = "<bl>Причина жалобы слишком короткая.",
		report_done = "<j>Спасибо за обращение.",
		nohelp = "<r>Теперь Вы сообщаете другим, что не хотите помощи, активируя красную линию. Нажмите <v>F</v> чтобы переключить.",
		quest_map = "<ch>Ваша карта квеста @%s уже здесь!",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>Итак, наступает обратный отсчет...",
		easter_egg_1 = "<ch>Остается меньше, чем 24 часа!",
		easter_egg_2 = "<ch>Вау, Вы пришли очень рано! Вы слишком взволнованы?",
		easter_egg_3 = "<ch>Ожидается сюрприз...",
		easter_egg_4 = "<ch>Вы знаете о том, что должно произойти...?",
		easter_egg_5 = "<ch>Часы продолжают тикать...",
		easter_egg_6 = "<ch>Сюрприз близок!",
		easter_egg_7 = "<ch>Вечеринка скоро начнется...",
		easter_egg_8 = "<ch>Взгляните на часы, не пора ли?",
		easter_egg_9 = "<ch>Будьте осторожны, время идет...",
		easter_egg_10 = "<ch>Просто сядьте и расслабьтесь, это будет завтра в кратчайшие сроки!",
		easter_egg_11 = "<ch>Давайте ляжем спать пораньше, это сделает время быстрее!",
		easter_egg_12 = "<ch>Терпение - это добродетель",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
		anniversary = "<bv>Все способности и удвоение монет доступны на следующей неделе (по времени Франции), посвященной дню рождения Паркур!",
		anniversary_start = "<rose>НЕДЕЛЯ ДНЯ РОЖДЕНИЯ ПАРКУР! Двойные монеты и все способности были активированы. Спасибо вам за всю поддержку и за то, что вы играете в этот модуль!",
		anniversary_end = "<rose>Неделя дня рождения Паркур закончилась. Спасибо вам за всю поддержку и за то, что вы играете в этот модуль!",
	
		-- Records
		records_enabled = "<v>[#] <d>RВ этой комнате включен режим рекордов. Статистика не учитывается, а умения отключены!\nВы можете найти больше информации в <b>%s</b>",
		records_admin = "<v>[#] <d>Вы администратор этой комнаты. Вы можете использовать команды <b>!map</b>, <b>!setcp</b>, <b>!pw</b> и <b>!time</b>.",
		records_completed = "<v>[#] <d>Вы прошли карту! Если Вы хотите сделать это заново, введите <b>!redo</b>.",
		records_submit = "<v>[#] <d>Вот Это Да! Похоже, Вы быстрее всех прошли карту. Если хотите поделиться своим рекордом, введите  <b>!submit</b>.",
		records_invalid_map = "<v>[#] <r>Похоже, эта карта не в ротации паркура... Вы не можете сохранить рекорд для нее!",
		records_not_fastest = "<v>[#] <r>Кажется, Вы не самый быстрый игрок в комнате...",
		records_already_submitted = "<v>[#] <r>Вы уже отправили свой рекорд для этой карты!",
		records_submitted = "<v>[#] <d>Ваш рекорд на этой карте <b>%s</b> был сохранен.",
	
		-- Quests
		daily_q = "Ежедневные",
		weekly_q = "Недельные",
		daily_quests = "<p align='center'><font size='20'><B><D>Ежедневные задания</D></B></font>",
		weekly_quests = "<p align='center'><font size='20'><B><D>Недельные задания</D></B></font>",
		quest_1 = "Пройдите <B><D>%s/%s</D></B> карт.",
		quest_2 = "Соберите <B><D>%s/%s</D></B> контрольных точек.",
		quest_3 = "Пройдите любую карту, заняв первое место <B><D>%s/%s</D></B> раз.",
		quest_4 = "Пройдите карту меньше, чем за <B><D>%s</D></B> секунд.",
		quest_5 = "Пройдите карту <B><D>@%s</D></B>",
		quest_6 = "Используйте <PT><b>%s</b></PT> способность <B><D>%s/%s</D></B> раз.",
		next_reset = "<b><D>Сброс:\n</b></D>%s",
		quest_completed = "<b><D>Поздравляем!</D></b> \nВы завершили %s задание!",
		quest_reset = "<V>[#]</V> <O>Ваши %s заданий были сброшены.</O>",
	
		-- Christmas
		find_gift1 = "<ch>Санта только что заглянул в гости! Отыщите рождественский подарок на карте и разверните \"сюрприз\"!",
		find_gift2 = "<ch>Звените всю дорогу! На карте волшебным образом появился особый рождественскй подарок - найдите его!",
		find_gift3 = "<ch>Хо, хо, хо! Маленький помощник Санты оставил для Вас подарок, который нужно найти на данной карте!",
		find_gift4 = "<ch>Рождественское настроение витает в воздухе! Отыщите рождественский подарок, спрятанный на этой карте!",
		find_gift5 = "<ch>Веселого Паркурждества! Эльфы спрятали для Вас подарок. Сможете его найти?",
		found_gift1 = "<ch>Ура! <J>%s</J> развернули подарок и нашли <J>%s</J> монеты внутри!",
		found_gift2 = "<ch>Ура, <J>%s</J>! Вы только что выиграли <J>%s</J> сверкающих монет из волшебного подарка Санты!",
		found_gift3 = "<ch>Это победа для <J>%s</J>! На <J>%s</J> монет богаче, спасибо Санте!",
		found_gift4 = "<ch>Поздравляем <J>%s</J> с выигрышем <J>%s</J> монет! Дух Рождества сияет ярко!",
		found_gift5 = "<ch>Санта одарил <J>%s</J> <J>%s</J> ослепительными монетами!",
	
		-- Halloween
	
		-- Lemonade
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>ВЫ В РЕЖИМЕ АФК</b></bv>\nНажмите клавишу передвижения, чтобы возродиться</font>\n\n<font size='30'><u><t>Напоминания:</t></u></font>\n\n<font size='15'><r>Игроки с красной линией над их именами не хотят помощи!\nТроллинг/блокировка пути другим игрокам запрещены!<d>\nПрисоединяйтесь к нашему дискорд серверу! <cep><a href='event:discord'>Дискорд сервер</a></cep>!\nХотите внести собственный вклад в код? Смотрите наш <cep><a href='event:github'>репозиторий github</a></cep>\nУ Вас есть хорошая карта, которую можно отправить? Разместите её в нашей <cep><a href='event:map_submission'>теме для публикации карт </a></cep>\nПроверьте наш <cep><a href='event:forum'>официальный пост</a></cep> для большей информации!\nПоддержите нас <cep><a href='event:donate'>здесь!</a></cep>",
		options = "<p align='center'><font size='20'>Параметры Паркура</font></p>\n\nИспользуйте <b>раскладку QWERTY</b> на клавиатуре\n(отключить если <b>AZERTY</b>)\nИспользуйте <J><a href='event:keyboardmort:'><u><b>%s</b></u></a></J> горячую клавишу <b>/mort</b> (отключить <b>DEL</b>)\n\nПоказать Ваше время перезарядки\n\nПоказать кнопки интерфейса\n\nПриветственное сообщение\n\nПоказать объявление о завершении карты\n\nПоказать символ \"помощь не нужна\"\n\nОтключить все горячие клавиши пользовательского интерфейса\n(таблица лидеров, помощь, магазин и т.д.)",
		cooldown = "<v>[#] <r>Подождите несколько минут, чтобы повторить действие.",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><b>QWERTY</b> клавиатура\n\n<b>Скрыть</b> Подсчет карт\n\n<b>дефолт клавиша</b>",
		unlock_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Пройденные <v>%s</v> карты<font size='5'>\n\n</font>разблокированы<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Пройденные <v>%s</v> карты<font size='5'>\n\n</font>обновлены<font size='5'>\n\n</font><v>%s</v>",
		unlock_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Ранг <v>%s</v><font size='5'>\n\n</font>разблокирован<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power_rank = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>Ранг <v>%s</v><font size='5'>\n\n</font>обновлен<font size='5'>\n\n</font><v>%s</v>",
		maps_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Пройденые карты",
		overall_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Общая таблица лидеров",
		weekly_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Еженедельная таблица лидеров",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>Бейджи (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>Количество карт этого игрока является частным.<a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\nОбщая таблица лидеров: <b><v>%s</v></b>\n\nЕженедельначя таблица лидеров: <b><v>%s</v></b>\n\n%s%s",
		map_count = "Количество карт: <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		title_count = "<b><j>«!»</j></b> Пройденные карты: <b><a href='event:_help:map_count_title'><v>%s</v></a></b>\n\n<b><j>«!»</j></b> Собранные чекпоинты: <b><a href='event:_help:checkpoint_count_title'><v>%s</v></a></b>",
		help_badge = "Значки - это достижение, которое может получить игрок. Нажмите на них, чтобы увидеть их описание.",
		help_private_maps = "Этот игрок не любит открыто публиковать количество своих карт! Вы также можете скрыть их в своем профиле.",
		help_yellow_maps = "Желтым цветом обозначены карты, завершенные на этой неделе.",
		help_red_maps = "Карты красного цвета - это карты, завершенные за последний час.",
		help_map_count_title = "Вы можете получить титулы <b>Трансформайс</b>, завершая карты паркура!",
		help_checkpoint_count_title = "Вы можете получить титулы <b>Трансформайс</b>, собирая все чекпоинты на картах паркура!",
		help_badge_1 = "Этот игрок в прошлом был сотрудником паркура.",
		help_badge_2 = "Этот игрок находится или был на странице 1 общей таблицы лидеров.",
		help_badge_3 = "Этот игрок находится или был на странице 2 общей таблицы лидеров.",
		help_badge_4 = "Этот игрок находится или был на странице 3 общей таблицы лидеров.",
		help_badge_5 = "Этот игрок находится или был на странице 4 общей таблицы лидеров.",
		help_badge_6 = "Этот игрок находится или был на странице 5 общей таблицы лидеров.",
		help_badge_7 = "Этот игрок был в еженедельной таблицы лидеров.",
		help_badge_8 = "У этого игрока рекорд - 30 карт в час.",
		help_badge_9 = "У этого игрока рекорд - 35 карт в час.",
		help_badge_10 = "У этого игрока рекорд - 40 карт в час.",
		help_badge_11 = "У этого игрока рекорд - 45 карт в час.",
		help_badge_12 = "У этого игрока рекорд - 50 карт в час.",
		help_badge_13 = "У этого игрока рекорд - 55 карт в час.",
		help_badge_17 = "Этот пользователь подтвердил свою учетную запись на официальном канале сервера паркура (нажмите <b>!discord</b>).",
		help_badge_18 = "Этот игрок показал лучшее время на 1 карте.",
		help_badge_19 = "Этот игрок показал лучшее время на 5 картах.",
		help_badge_20 = "Этот игрок показал лучшее время на 10 картах.",
		help_badge_21 = "Этот игрок показал лучшее время на 15 картах.",
		help_badge_22 = "Этот игрок показал лучшее время на 20 картах.",
		help_badge_23 = "Этот игрок показал лучшее время на 25 картах.",
		help_badge_24 = "Этот игрок показал лучшее время на 30 картах.",
		help_badge_25 = "Этот игрок показал лучшее время на 35 картах.",
		help_badge_26 = "Этот игрок показал лучшее время на 40 картах.",
		make_public = "сделать публичным",
		make_private = "сделать приватым",
		moderators = "Модераторы",
		mappers = "Maпперы",
		managers = "Mенеджеры",
		administrators = "Администрация",
		close = "Закрыть",
		cant_load_bot_profile = "<v>[#] <r>Вы не можете просмотреть профиль этого бота, так как #parkour использует его для корректной работы модуля.",
		cant_load_profile = "<v>[#] <r>Игрок <b>%s</b>, похоже, не в сети или его не существует.",
		like_map = "Вам нравится эта карта?",
		yes = "Да",
		no = "Нет",
		idk = "Я не знаю",
		vote_map = "<font color='#ffffff' size='13'><b>Вам нравится эта карта? <font size='14'><a href='event:mapPollYes'><PT>Да</a> <a href='event:mapPollidk'><N>Я не знаю</a> <a href='event:mapPollNo'><R>Нет</a>",
		unknown = "Неизвестно",
		powers = "Способности",
		press = "<vp>Нажмите %s",
		click = "<vp>Щелчок левой кнопкой мыши",
		ranking_pos = "Рейтинг #%s",
		completed_maps = "<p align='center'><BV><B>Пройденные карты: %s</B></p></BV>",
		leaderboard = "Таблица лидеров",
		position = "<V><p align='center'>Должность",
		username = "<V><p align='center'>Имя пользователя",
		community = "<V><p align='center'>Сообщество",
		completed = "<V><p align='center'>Пройденные карты",
		overall_lb = "В целом",
		weekly_lb = "Еженедельно",
		new_lang = "<v>[#] <d>Язык установлен на Русский",
		room = "Комната",
		time = "Время",
		buy = "Купить",
		equip = "Надеть",
		equipped = "<font size = '10'>Надето</font>",
		saving = "<p align='right'>Сохраняется...",
		new_image = "<J>Ваш внешний вид был изменен. Вы можете вернуть его в нормальное состояние, введя !image",
		smol_best = "<j>Новый лидер комнаты режима Смол: %s с %s пройденными картами!",
	
		-- Power names
		balloon = "Шар",
		masterBalloon = "Шар II",
		bubble = "Пузырь",
		fly = "Полет",
		snowball = "Снежок",
		speed = "Скорость",
		teleport = "Телепорт",
		smallbox = "Маленький ящик",
		cloud = "Облако",
		rip = "Могила",
		choco = "Шоколадная палка",
		bigBox = "Большая коробка",
		trampoline = "Батут",
		toilet = "Туалет",
		pig = "Свинья",
		sink = "Тонуть",
		bathtub = "Ванна",
		campfire = "Костёр",
		chair = "Стул",
		link = "Партнер",
	}
	--[[ End of file translations/parkour/ru.lua ]]--
	--[[ File translations/parkour/tr.lua ]]--
	translations.tr = {
		name = "tr",
		fullname = "Türkçe",
	
		-- Error messages
		corrupt_map = "<r>Harita bozulmuş. Başka bir tane yükleniyor.",
		corrupt_map_no_perm = "<r>[HATA] <n>Bu harita yanlış kategorilendirilmiş.",
		corrupt_map_hole = "<r>[HATA] <n>Parkur haritalarında fare deliği bulunamaz.",
		corrupt_map_vanilla = "<r>[HATA] <n>Bu harita hakkında bilgi alınamıyor.",
		corrupt_map_mouse_start = "<r>[HATA] <n>Bu haritanın bir başlangıç noktası olması gerekiyor (fare başlangıç noktası).",
		corrupt_map_needing_chair = "<r>[HATA] <n>Haritanın bitiş koltuğu olması gerekiyor.",
		corrupt_map_missing_checkpoints = "<r>[HATA] <n>Haritada en az bir kontrol noktası olması gerekiyor(sarı çivi).",
		corrupt_data = "<r>Maalesef, sizin verileriniz kayboldu ve sıfırlandı.",
		min_players = "<r>Verinizin kaydedilebilmesi için odada en az 4 farklı oyuncunun bulunması gerekmektedir. <bl>[%s/%s]",
		tribe_house = "<r>Veri kabile evlerinde işlenmeyecektir..",
		invalid_syntax = "<r>Geçersiz söz dizimi.",
		code_error = "<r>Bir sorun oluştu: <bl>%s-%s-%s %s",
		emergency_mode = "<r>Acil durum modu başlatılıyor, yeni oyunculara izin verilmemektedir. Lütfen başka bir #parkour odasına geçin.",
		leaderboard_not_loaded = "<r>Lider tablosu henüz yüklenemedi. Lütfen bekleyin.",
		npc_already_have = "<r>Buna zaten sahipsin.",
		max_power_keys = "<v>[#] <r>Aynı tuşta sadece %s güç bulundurabilirsin",
		room_name_length = "<ROSE><b>[HATA]</b> Oda adı, izin verilen <b>45</b karakter uzunluğunu aşıyor. Lütfen daha kısa bir oda adı seçin.",
		bad_outfit = "<r>Spirit kürkü, herkesin oyun performansını etkilediği için #parkour'da kullanılamaz.",
		insufficient_coins = "<v>[#] <r>Yeterli miktarda coin bulunmamakta.",
		insufficient_event_coins = "<r>Sanırım bir şeyler yanlış, çantanı tekrar kontrol eder misin?",
	
		-- Help window
		help = "Yardım",
		staff = "Ekip",
		rules = "Kurallar",
		tab_misc = "Diğer",
		tab_ban = "Ceza",
		contribute = "Bağış",
		changelog = "Yenilikler",
		help_help = "<p align = 'center'><font size = '14'>Hoş geldiniz <T>#parkour!</T></font></p>\n<font size = '12'><p align='center'><J>Amacınız haritayı tamamlayana kadar bütün kontrol noktalarına ulaşmak.</J></p>\n\n<font size='11'><N>•  Ayarlar menüsü açmak için klavyeden <O>O</O> tuşuna basabilir, <O>!op</O> yazabilir veya <O>çark</O> simgesine tıklayabilirsiniz.\n• Beceri menüsüne ulaşmak için klavyeden <O>P</O> tuşuna basabilir veya sağ üst köşedeki <O>El</O> simgesine tıklayabilirsiniz.\n• Lider tablosuna ulaşmak için <O>L</O> tuşuna basabilir veya <O>!lb</O> yazabilirsiniz.\n• Ölmek için <O>M</O> veya <O>Delete</O> tuşuna basabilirsiniz. <O>Delete</O> tuşunu kullanabilmek için <J>Ayarlar</J> kısımından <O>M</O> tuşu ile ölmeyi kapatmanız gerekmektedir.\n•  Ekip ve parkur kuralları hakkında daha fazla bilgi bilgi almak için, <O>Ekip</O> ve <O>Kurallar</O> sekmesine tıklayın.\n• <a href='event:discord'><o>Buraya Tıklayarak</o></a> discord davet bağlantımıza ulaşabilir ve <a href='event:map_submission'><o>Buraya Tıklayarak</o></a> da harita göndermek için konu bağlantısını alabilirsiniz.\n• Kaydırma yapmanız gerektiğinde <o>yukarı</o> ve <o>aşağı</o> ok tuşlarını kullanın.\n\n<p align = 'center'><font size = '13'><T>Artık bize bağışta bulunabilirsiniz! Daha fazla bilgi için, <O>Bağış</O> sekmesine tıklayın!</T></font></p>",
		help_staff = "<p align = 'center'><font size = '13'><r>Bildiri: Parkur ekibi Transformice'ın ekibi DEĞİLDİR, sadece parkur modülünde yetkililerdir.</r>\nParkur ekibi modülün akıcı bir şekilde kalmasını sağlar ve her zaman oyunculara yardımcı olurlar.</font></p>\nEkip listesini görebilmek için <D>!staff</D> yazabilirsiniz.\n\n<font color = '#E7342A'>Yöneticiler:</font> Modülü yönetir, yeni güncellemeler getirir ve hataları düzeltirler.\n\n<font color = '#D0A9F0'>Ekip Yöneticileri:</font> Moderatörleri ve Haritacıları kontrol eder ve işlerini iyi yaptıklarından emin olurlar. Ayrıca ekibe yeni moderatör almaktan da onlar sorumludur.\n\n<font color = '#FFAAAA'>Moderatörler:</font> Kuralları uygulamak ve uygulamayan oyuncuları cezalandırmaktan sorumludurlar.\n\n<font color = '#25C059'>Haritacılar:</font> Yeni yapılan haritaları inceler, harita listesine ekler ve siz oyuncularımızın eğlenceli bir oyun deneyimi geçirmenizi sağlarlar.",
		help_rules = "<font size='+2'><B><J>Transformice'ın bütün kural ve koşulları #parkour içinde geçerlidir</J></B></font>\n\nEğer kurallara uymayan bir oyuncu görürseniz, lütfen oda sohbetine <R>!report</R> yazın\nveya oyuncu artık odada değilse <R>!report (Kullanıcı#etiket) [sebep]</R> yazın.\n\nTrolleme ile ilgili video kanıtınız varsa, bunu parkour <font color='#5865f2'><a href='event:discord'>discord</a></font> report-players kanalına yükleyebilirsiniz. (ekran görüntüleri kabul edilmez, çünkü değiştirilebilirler)\n\n<b>Sohbetle ilgili tüm şikayetler (Hakaret/Küfür) <J>Transformice moderatörlerine</J> bildirilmelidir. Parkour ekibi Transformice ekibinin bir parçası değildir, bu nedenle sohbetle ilgili sorunları ele alacak araçlara sahip değiliz</b>\n\n<R>Transformice’te trolleme belirli ölçüde serbest olabilir, ancak #parkour modülünde yasaktır\nSürekli bir şekilde trollemekten dolayı ceza alan bir oyuncu eğer hala trollemeye devam ederse cezaları daha ağır olacaktır.</R>\n\n• #parkour odalarında <R>hile kullanmak ve açıklardan/hatalardan faydalanmak</R> YASAKTIR!\n• <R>VPN farmı</R> bir <b>istismar</b> olarak habul edilir ve yasaktır\n<R><B>Bu kuralları ihlal eden herkes derhal yasaklanacaktır.</B></R>\n\nLütfen parkour ekibinin gönüllülerden oluştuğunu ve oyun dışında da hayatları olduğunu unutmayın. Bu modülü olabildiğince keyifli tutmak için ellerinden geleni yaparken, gerçek hayat her zaman önceliklidir. Ekibimize zorluk çıkarmayın; hepimiz burada eğlenmek ve oyunu oynamak için bulunuyoruz :)\n",
		help_rules2 = "<FC><font size='+2'>TROLLEME</font></FC>\n\n<FC>Trollemenin</FC> en yaygın biçimi, bir oyuncunun güçlerini kullanarak hâlâ haritayı tamamlamaya çalışan başka bir oyuncuyu kasıtlı olarak engellemesidir.\n\n<FC>Zorla Yardım Etme</FC>, bir oyuncunun yardım istemeyen birine zorla yardım etmeye çalışmasıdır. Genellikle yardım istemeyen oyuncuların faresinin üzerinde kırmızı bir çizgi bulunur (bu çizgiyi açıp kapatmak için F tuşuna basın). <R>Bir oyuncunun kırmızı çizgisi olup olmadığına bakılmaksızın, yardım istemediğini söyleyen veya (ifadeler/hareketlerle) belli eden bir oyuncuya asla yardım etmemelisiniz.</R> Bazı oyuncuların modülü hiç yardım almadan oynamaktan keyif aldığını unutmayın; herkes oyunları farklı şekilde deneyimlemek ister. <VP>Eğer yardım istemeyen bir oyuncuyla aynı kontrol noktasında yardım isteyen başka oyuncular da varsa, yardım isteyenlere yardım etmenize izin verilir.</VP>\n\n<FC>İntikam Amaçlı Trolleme</FC>, bir oyuncunun daha önce kendisini veya başkalarını trollemiş birine karşılık olarak trolleme yapmasıdır. Bunu yapmak yaptırıma uğramanıza neden olabilir ve moderatörlerin asıl suçluyu yakalamasını zorlaştırır. Bunun yerine, trolleyen oyuncuları bildirmek için lütfen !report özelliğini kullanın.\n\n<FC>Arkadaşça Trolleme</FC>, oyuncuların eğlenmek amacıyla arkadaşlarıyla birbirlerini trollemesidir. <VP>Bu, trollemeye maruz kalan arkadaşlardan biri veya birkaçı şikayet etmediği sürece yaptırım uyguladığımız bir durum DEĞİLDİR.</VP> Arkadaşlarınızın her zaman bu tür şeylere dahil olmak istemeyebileceğini unutmamak önemlidir. Arkadaşlarınızla eğlenirken, haritayı oynamaya çalışan diğer oyuncuların önüne geçmemeye dikkat etmelisiniz. <R>Arkadaşlarınızla eğlenmek için trolleme yaparken başkalarının önüne geçmeye devam etmeniz de yaptırımla sonuçlanabilir.</R>",
		help_rules3 = "<FC><font size='+2'>DİĞER TROLLEME TÜRLERİ</font></FC>\n\n<FC>Görevler/Rastgele Güç Kullanımı</FC>: Eğer bir güç görevi tamamlamaya çalışıyorsanız, güçlerinizi nerede kullandığınıza dikkat edin. Oyuncuların aktif olarak geçeceği yerlerde oturup güç kullanmayın. Ayrıca birçok oyuncu oda değiştirip, başkalarının sona ulaşıyor olabileceğini düşünmeden görev için sandalyenin yanında doğrudan güç kullanmaktadır. <R>Başkalarının oyununu engelleyerek bunu tekrar tekrar yaparken yakalanırsanız yaptırıma uğrayabilirsiniz.</R> Kimsenin yoluna çıkmamanın en kolay yolu haritanın uzak bir köşesine giderek gücün anında yok olmasını sağlamaktır. Alternatif olarak, haritada diğer parkurcuların yolunu kesmeyecek bir yer bulabilirsiniz.\n\n<FC>Güç Spamı/Yaramazlıklar</FC>: Birçok oyuncu güçlerini spamlamaktan veya haritayı bitirmiş oyuncuların üstüne güç yerleştirmekten hoşlanır. Bu, hâlâ haritayı tamamlamaya çalışan oyuncuların önüne geçmediğiniz sürece kabul edilebilir. Gelen parkurculara yol vermemeye devam etmeniz yaptırımla sonuçlanacaktır. Yukarıdaki duruma benzer şekilde, bu tür hareketlerin haritayı henüz bitirmemiş oyuncuları etkilemeyeceği bir yer bulun ya da onların haritadaki konumuna dikkat ederek onları engellemeyecek şekilde güç kullanın.",
		help_rules4 = "<FC><font size='+2'>HİLE</font></FC>\nBirinin hile kullandığını görürseniz, bunu Transformice ekibine bildirmek için lütfen /report komutunu kullanın, ayrıca #parkour modülünde de uygun şekilde cezalandırılmalarını sağlamak için !report yazın. <R>Hile kullanımı, hesabın derhal kalıcı olarak yasaklanmasıyla sonuçlanır.</R>\n\n<FC><font size='+2'>HATA İSTİSMARI</font></FC>\nOyuna ait beklenmeyen davranışları kasıtlı olarak kullanarak modüle veya diğer oyunculara zarar vermek ya da kendinize avantaj sağlamak, durumun ciddiyetine bağlı olarak yaptırımlarla sonuçlanır. Buna, modülün düzgün çalışmasını tehdit eden şeyler ve haritalardaki bazı engelleri oyunun doğal mekanikleri dışında aşmaya yönelik yöntemler dahildir. <VP>Haritada tasarlanan yol dışında kestirmeler kullanmak veya kontrol noktalarını farklı yollarla geçmek, doğal oyun mekanikleri kullanıldığı sürece tamamen kabul edilebilir ve hata istismarı sayılmaz.</VP> Eğer modülde veya oynanışta sorunlara neden olan bir hatayla karşılaşırsanız, lütfen bunu derhal yetkililere bildirin. <R>Bu hataların nasıl tekrar edileceğini başkalarına anlatmayın.</R>\n\n<FC><font size='+2'>VPN FARMING</font></FC>\nGünümüzde birçok kişi internette güvenli gezinmek ve oyun oynamak için VPN kullanmaktadır. Ancak bir VPN’i harita farmı yapmak veya kötü amaçlarla kullandığınız tespit edilirse ağır yaptırımlarla karşılaşırsınız. Bu konuda tolerans gösterilmez ve oyuncu profilinize cezalar uygulanabilir ya da modülden kalıcı olarak yasaklanabilirsiniz. Ayrıca, oyuncu sayısını artırmak için VPN kullanan biriyle birlikte oynuyorsanız, sizin de <i>büyük ihtimalle</i> ceza alacağınızı unutmayın. <R>Hile kullanımı, hata istismarı ve VPN kötüye kullanımı yalnızca Transformice kurallarına değil, aynı zamanda #parkour modül kurallarına da aykırıdır.</R>\n",
		help_rules5 = "<FC><font size='+2'>CEZA İTİRAZLARI</font></FC>\n\nHaksız yere cezalandırıldığınızı düşünüyorsanız, Discord üzerinden bir ticket oluşturarak ekibimizle iletişime geçebilirsiniz. Bu süreçte lütfen sabırlı olun; ticketlar genellikle ekip içinde tartışılır ve çoğu durumda 24 saat içinde sonuca ulaşılır. Ancak duruma ve moderatörlerin uygunluğuna bağlı olarak bu süre daha kısa veya daha uzun olabilir.\n\n<FC><font size='+2'>CEZADAN KAÇINMA & GÖRÜLDÜĞÜ ANDA BAN (BoS)</font></FC>\n\nHile (hack) veya VPN ile ilgili yasaklardan kaçınmaya çalışmak, bu sebeplerle yasaklanmış bir hesabın sahibi olduğunuz tespit edilirse derhal kalıcı uzaklaştırma ile sonuçlanır.\nTrolleme nedeniyle verilen cezalardan kaçınma ise daha esnek şekilde değerlendirilir. Eğer herhangi bir sorun çıkarmıyorsanız, yan (alt) hesaplarınıza ceza uygulanması için bir sebep yoktur. Ancak alt hesaplarınızda da trolleme yapmaya başlarsanız, ana hesabınız ve size ait olduğu tespit edilen tüm alt hesaplar daha ağır yaptırımlara maruz kalır ve bu durum büyük ihtimalle modülden kalıcı olarak yasaklanmanızla sonuçlanır. Bu aşamada, cezalardan kaçınmaya ve rahatsız etmeye devam ettiğiniz sürece büyük olasılıkla BoS (görülür görülmez uzaklaştırma) listesine alınırsınız.\n",
		help_contribute = "<font size='14'>\n<p align='center'>Parkur yönetim ekibi açık kaynak kodunu seviyor çünkü <t>bu topluluğa yardım ediyor</t>. Kaynak kodunu <o>görüntüleyebilir</o> ve <o>değiştirebilirsiniz</o> <o><u><a href='event:github'>GitHub'a Git</a></u></o>.\n\nModülün bakımı <t>isteklere göredir</t>, bu yüzden yardımda bulunmak için <t>kodlara</t> göz atmanız, <t>hataları bildirmeniz</t>, <t>öneride bulunmanız</t> ve <t>harita oluşturmanız</t> her zaman <u>hoş karşılanır ve takdir edilir</u>.\n<o><u><a href='event:discord'>Discord</a></u></o> veya <o><u><a href='event:github'>GitHub</a></u></o> hakkında <vp>hataları bildirmeniz</vp> ve <vp>öneride bulunmanız</vp> çok işimize yarıyacaktır.\n<o><u><a href='event:map_submission'>Forumdaki Konumuza</a></u></o> <vp>Haritalarınızı</vp> gönderebilirsiniz.\n\nParkour bakımı pahalı değil ama ücretsiz de değil. Herhangi bir miktar bağışlayarak bize yardımcı olabilirseniz seviniriz.</t><o><u><a href='event:donate'>Bağış Yapmak İçin Tıkla</a></u></o>.\n<u>Tüm bağışlar modülün geliştirilmesine yönelik olacaktır.</u></p>",
		help_changelog = "<font size='13'><p align='center'><o>Version 2.15.0 - 1/12/2023</o></p>\n\n<font size='11'>• <font size='13'>Görev sistemi eklendi. (Görevler sayfasını açmak için <B><J>,</J></B> tuşuna basın.)\n\n<font size='11'>• <font size='13'>Kısayol tuşlarını (lider tablosu, yardım, market vb.) devre dışı bırakmak için bir ayar eklendi. \n\n<font size='11'>• <font size='13'>Artık <B><J>!cp [kullanıcıadı#etiket]</J></B> yazarak belirttiğiniz oyuncunun bulunduğu seviyeye ışınlanabilirsiniz.",
	
		-- Report Window
		report_window = "<p align='center'><font size='20'><R><b>Parkour Oyuncu Şikayeti</b></R></font></p>\nLütfen bir oyuncu ve rapor sebebi seçin.\nDaha fazla detay (video kanıtı gibi) vermek isterseniz, bunun yerine <b>!report</b> komutunu kullanabilirsiniz:\n<i><b>!report KullanıcıAdı#5903</b> trolling KullanıcıAdı#1146 youtu.be/dQw4w9WgXcQ</i>",
		report_troll = "Trol",
		report_troll_desc = "Parkur güçlerini/nesnelerini kötüye kullanarak birinin bir sonraki kontrol noktasına (veya haritayı tamamlamasına) ilerlemesini engellemek.",
		report_force = "Zorla Yardım",
		report_force_desc = "Parkur güçlerini/nesnelerini kullanarak birinin bir sonraki kontrol noktasına (veya haritayı tamamlamasına) ilerlemesini <r>istemediği halde</r> kasıtlı ve sürekli olarak engellemek.\n<CH>Bir oyuncunun isminin altında kırmızı çizgi varsa, bu o oyuncunun yardım istemediği anlamına gelir.</CH>",
		report_hack = "Hack",
		report_hack_desc = "Haksız avantajlar elde etmek için harici araç/programlar kullanmak.\n<rose>Ayrıca /report komutunu kullanarak Transformice Ekibine bildirmelisiniz.</rose>",
		report_bug = "Oyun Açıkları",
		report_bug_desc = "Haksız avantaj sağlamak için açık, bug veya hataları kullanmak.",
		report_send = "<b>Bildir</b>",
		report_reason = "<r><b>Sebep:</b> <n>",
		report_room = "<r><b>Oda:</b> <n>",
	
		-- Congratulation messages
		reached_level = "<d>Tebrikler! <vp>%s</vp>. seviyeyi tamamladınız. (<t>%ss</t>)",
		finished = "<d><o>%s</o> parkuru <vp>%s</vp> saniyede bitirdi, <fc>Tebrikler!",
		unlocked_power = "<ce><d>%s</d>, <vp>%s</vp> becerisini açtı.",
		unlocked_skin = "<ce><d>%s</d>, <vp>%s</vp> becerisi için bir eşya görünümü kazandı.",
	
		-- Information messages
		mod_apps = "<j>Parkour moderatör alımları açıldı! Bu bağlantıyı kullanın: <rose>%s",
		mapper_apps = "<j>Parkour harita ekibi başvuruları açılmıştır! Daha fazla bilgi için Discord sunucumuza katılın: <rose>%s",
		staff_power = "<r>Parkour personelinin #parkour odalarının dışında hiçbir gücü <b>yoktur</b>.",
		donate = "<vp>Bu modül için bağış yapmak istiyorsanız <b>!donate</b> yazın!",
		paused_events = "<cep><b>[Dikkat!]</b> <n>Modül kritik seviyeye ulaştı ve durduruluyor.",
		resumed_events = "<n2>Modül devam ettirildi.",
		welcome = "<n><t>#parkour</t>! Odasına hoş geldiniz.",
		module_update = "<r><b>[Dikkat!]</b> <n> Modül <d>%02d:%02d</d> içinde güncellenecektir.",
		leaderboard_loaded = "<j>Lider tablosu güncellendi. Görüntülemek için klavyeden L tuşuna basın.",
		shop_loaded = "<j>Market eşyaları yüklendi.",
		kill_minutes = "<R>Becerilerin %s dakika boyunca devre dışı bırakılmıştır.",
		permbanned = "<r>#Parkour'dan kalıcı olarak yasaklandınız.",
		tempbanned = "<r>#Parkour'dan %s dakika boyunca yasaklandınız.",
		forum_topic = "<rose>Modül hakkında daha fazla bilgi edinmek için bağlantıya gidin: %s",
		report = "<j>Bir parkur oyuncusunu rapor etmek mi istiyorsunuz? <t><b>!report KullanıcıAdı#0000 [sebep]</b></t>",
		killed = "<v>[#] <r>#Parkour kurallarını ihlal ettiğiniz için becerilerinizi %s dakika süreyle kullanamazsınız. Devam eden kural ihlalleri uzaklaştırma ile sonuçlanacaktır. Kuralları incelemek için lütfen <b>H</b> tuşuna basın.",
		mapper_event = "<CE><B>Parkour harita yapma yarışması 2024:</B>\n<n>Yaratıcı haritalar yaparak <D>peynir <n>ve <pt>parkour coin <n>kazanma şansı yakalayın!\n<R>Harita gönderimleri <B>31 Ocak 2024</B>'e kadar açık.\n<PS>Daha fazla bilgi için, şu adresi ziyaret edin: %s",
		cmd_usage_report = "<j>Kullanım: <bl>!report [KullanıcıAdı#1234] [Sebep]",
		reported_not_here = "<bl>Raporlanan oyuncu ile aynı odada olmalısınız.",
		reported_invalid = "<bl>Bu oyuncu raporlanamaz.",
		reason_too_short = "<bl>Rapor sebebi çok kısa.",
		report_done = "<j>Raporunuz için teşekkürler.",
		report_responded = "<v>Parkour moderatörleri raporunuzu inceliyor.",
		report_chat = "<r>Sohbetle ilgili sorunlar (spam, hakaret vb.) sadece Transformice moderatörleri tarafından çözülebilir. Lütfen bunun yerine /report komutunu kullanın.",
		report_tfm = "<r>Raporunuz bizim kapsamımızın dışındadır. Lütfen Transformice moderatörlerinin ilgilenebilmesi için /report komutunu kullanarak raporlayın.",
		report_invalid = "<r>Geçersiz rapor sebebi.",
		nohelp = "<r>Kırmızı çizgiyi etkinleştirerek diğerlerine yardım istemediğinizi bildiriyorsunuz. Açmak/kapatmak için <v>F</v> tuşuna basın.",
		quest_map = "<ch>Görev haritanız @%s burada!",
		powers_disabled = "<r>Yetenekler bu odada çalışmamaktadır.",
		powers_enabled = "<vp>Yetenekler tekrardan kullanılabilir.",
		review_enabled = "<v>[#] <d>Değerlendirme modu aktifleştirildi.",
		review_disabled = "<v>[#] <d>Değerlendirme modu kapatıldı.",
		verify_sent = "<v>[#] <j>Discord doğrulama isteği gönderildi.",
		claim_done = "<v>[#] <j>Hediye kodunu başarıyla aktifleştirdin.",
		npc_sell_power = "<v>Bu market gücü indirimde!",
		npc_sell_badge = "<v>Bu coin türünde yeterli miktarda getir ve bu rozet senin olsun!",
		npc_sell_skin = "<v>Bu eşyayı istiyor musun? Bana bu coinlerden getir.",
		npc_sell_skin_sale = "<v>Bu eşya indirimde!",
		golem_around = "<CH>Birisi golem gücünü kullanıyor, <V>BOŞLUK <CH>tuşuna basılı tutarak yardım alabilirsin!",
	
		-- Easter Eggs
		easter_egg_0 = "<ch>Ve geri sayım başlıyor...",
		easter_egg_1 = "<ch>24 saatten daha az kaldı!",
		easter_egg_2 = "<ch>Vay be, bayağı erkencisin! Çok mu heyecanlandın?",
		easter_egg_3 = "<ch>Bir sürprizim var...",
		easter_egg_4 = "<ch>Birazdan ne olacak biliyor musun...?",
		easter_egg_5 = "<ch>Saat işliyor...",
		easter_egg_6 = "<ch>Sürpriz yakın!",
		easter_egg_7 = "<ch>Parti başlamak üzere...",
		easter_egg_8 = "<ch>Saatini kontrol et, zamanı geldi mi?",
		easter_egg_9 = "<ch>Dikkatli ol, zaman geçiyor...",
		easter_egg_10 = "<ch>Arkana yaslan ve rahatla, yarın vaktinde devam edecek!",
		easter_egg_11 = "<ch>Hadi artık yat, böylece zaman daha hızlı geçecek!",
		easter_egg_12 = "<ch>Sabır erdemdir",
		easter_egg_13 = "<ch>https://youtu.be/9jK-NcRmVcw",
		anniversary = "<bv>Gelecek hafta (Fransa saatiyle) iki kat Parkour coin aktif ve Parkour'un doğum günü haftasında tüm güçler açık!",
		anniversary_start = "<rose>PARKUR'UN DOĞUM GÜNÜ HAFTASI BAŞLADI! İki kat parkur parası ve tüm güçler etkinleştirildi. Tüm desteğiniz ve bu modülü oynadığınız için teşekkürler!",
		anniversary_end = "<rose>Parkur'un doğum günü haftası sona erdi. Tüm desteğiniz ve bu modülü oynadığınız için teşekkürler!",
	
		-- Records
		records_enabled = "<v>[#] <d>Rekor modu bu odada açık. İstatistikleriniz bu odada sayılmaz ve güçlerinizi kullanamazsınız!\nRekorlar hakkında daha fazla bilgi edinmek için <b>%s</b>  .",
		records_admin = "<v>[#] <d>Bu rekor odasının yöneticisisiniz. <b>!map</b>, <b>!setcp</b>, <b>!pw</b> ve <b>!time</b> komutlarını kullanabilirsiniz.",
		records_completed = "<v>[#] <d>Haritayı tamamladınız! Eğer tekrar yapmak istiyorsanız <b>!redo</b> yazabilirsiniz.",
		records_submit = "<v>[#] <d>Harika! Görünüşe göre bu haritayı en kısa sürede siz tamamladınız. Rekorunuzu göndermek isterseniz <b>!submit</b> yazın.",
		records_invalid_map = "<v>[#] <r>Görünüşe göre bu harita parkur biçiminde değil... Bu harita için rekor gönderemezsiniz!",
		records_not_fastest = "<v>[#] <r>Görünüşe göre odada bu haritayı en kısa sürede bitiren siz değilsiniz...",
		records_already_submitted = "<v>[#] <r>Bu harita için zaten bir rekor gönderdin!",
		records_submitted = "<v>[#] <d>Rekorunuz bu harita için <b>%s</b> olarak gönderildi.",
	
		-- Quests
		daily_q = "Günlük",
		weekly_q = "Haftalık",
		milestone_q = "Başarımlar",
		daily_quests = "<p align='center'><font size='20'><B><D>Günlük Görevler</D></B></font>",
		weekly_quests = "<p align='center'><font size='20'><B><D>Haftalık Görevler</D></B></font>",
		milestone_quests = "<p align='center'><font size='20'><B><D>Başarımlar</D></B></font>",
		milestone_title_map = "<B><D>%s/%s</D></B> harita tamamlayarak <vp>%s</vp> ünvanını kazan.",
		milestone_title_cp = "<B><D>%s/%s</D></B> kontrol noktası toplayarak <vp>%s</vp> ünvanını kazan.",
		milestone_2 = "M tuşuna basın",
		quest_1 = "<B><D>%s/%s</D></B> harita tamamlayın.",
		quest_2 = "<B><D>%s/%s</D></B> kontrol noktası (CP) toplayın.",
		quest_3 = "Herhangi bir haritayı <B><D>%s/%s</D></B> defa ilk sırada tamamlayın.",
		quest_4 = "Bir haritayı <B><D>%s</D></B> saniyenin altında tamamlayın.",
		quest_5 = "<B><D>@%s</D></B> haritasını tamamlayın.",
		quest_6 = "<PT><b>%s</b></PT> becerisini <B><D>%s/%s</D></B> kere kullanın.",
		quest_7 = "<B><D>%s/%s</D></B> adet <%s>%s</%s> dereceli harita tamamlayın.",
		quest_8 = "<B><D>%s/%s</D></B> adet <vp>%s</vp> içeren harita tamamlayın.",
		quest_8_1 = "asit zemin",
		quest_8_2 = "değiştirilmiş su",
		quest_8_3 = "yapışkanlık veya kayganlık efekti",
		quest_9 = "<B><D>@%s</D></B> haritasını birinci olarak veya bir <vp><a href=\"event:room:nohelp\"><u>nohelp</u></a></vp> odasında tamamlayın.",
		quest_10 = "<B><D>%s/%s</D></B> adet <%s>%s</%s> dereceli haritayı <B><D>%s</D></B> kez ölmeden önce tamamlayın.",
		quest_life_over = "<r>Haritayı tamamlamadan önce %s defa öldüğün için bu turdaki ilgili görev(ler) başarısız sayıldı.",
		next_reset = "<b><D>Sıfırlama:\n</b></D>%s",
		quest_completed = "<b><D>Tebrikler!</D></b> \nBir %s görev tamamladınız!",
		quest_reset = "<V>[#]</V> <O>%s görevleriniz sıfırlandı.</O>",
		quest_daily_streak = "<V>[#]</V> <O>Günlük görev seriniz %s gündür devam ediyor.</O>",
		quest_weekly_streak = "<V>[#]</V> <O>Haftalık görev seriniz %s haftadır devam ediyor.</O>",
		quest_daily_streak_reset = "<V>[#]</V> <O>%s günlük görev seriniz bozuldu.</O>",
		quest_weekly_streak_reset = "<V>[#]</V> <O>%s haftalık görev seriniz bozuldu.</O>",
	
		-- Christmas
		find_gift1 = "<ch>Noel Baba'nın parkur partisi başladı! Haritada saklı hediyeyi bul ve sürprizini aç!",
		find_gift2 = "<ch>Zil sesleri çalıyor! Haritada sihirli bir yılbaşı hediyesi belirdi – bulmak için hazır mısın?",
		find_gift3 = "<ch>Ho, ho, ho! Noel Baba'nın küçük yardımcısı, haritada bulmanız için bir hediye bıraktı!",
		find_gift4 = "<ch>Yılbaşı coşkusu her tarafa yayıldı! Bu haritada saklı yılbaşı hediyesini bulun!",
		find_gift5 = "<ch>Mutlu Parkurlar! Elf'ler senin için bir hediye sakladı. Onu bulabilir misin?",
		found_gift1 = "<ch>Yaşasın! <J>%s</J> hediye kutusunu açtı ve içinde <J>%s</J> coin buldu!",
		found_gift2 = "<ch>Tebrikler, <J>%s</J>! Noel Baba'nın sihirli hediyesinden <J>%s</J> coin kazandın!",
		found_gift3 = "<J>%s</J> <ch>şanslı gününde! Yılbaşı hediyesi sayesinde <J>%s</J> coin daha zengin!",
		found_gift4 = "<ch>Tebrikler, <J>%s</J>! <J>%s</J> coin kazandın!",
		found_gift5 = "<ch>Muazzam! <J>%s</J>, Noel Baba'nın sürpriz hediyesini açtın ve <J>%s</J> coin kaptın!",
		christmas_village = "<ROSE>Şimdi <b><u>/room #parkour0village</u></b> odasına giderek hediye kutularını özel ödüllerle takas edebilirsin!",
	
		-- Halloween
		halloween_msg_1 = "<CE>Perde inceliyor... <B>Büyülü malzemeler</B> ortaya saçıldı! Toplayabildiğini topla!",
		halloween_msg_2 = "<J>Bir ses duydun mu? Karanlıktan <B>fısıltılar</B> geliyor... Hızlıca malzemeleri topla!",
		halloween_msg_3 = "<CE>Gölgeler kıpırdanıyor! Parlayan izleri takip et, gece ne bıraktıysa senindir.",
		halloween_msg_4 = "<J>Kazan fokur fokur! <B>Gizemli malzemeleri</B> bul ve ritüeli başlat!",
		halloween_msg_5 = "<CE>Ay ışığı tuhaf parlıyor... <B>Büyülü kalıntılar</B> etrafa saçıldı!",
		halloween_collect_hint = "<ROSE>Malzemeleri topla ve <b><u>/room #parkour0cauldron</u></b> odasına giderek iksir yap!",
		halloween_cauldron_hint = "<ROSE>Şimdi <b><u>/room #parkour0village</u></b> odasına giderek iksirlerini özel ödüllerle takas edebilirsin!",
		halloween_ready = "Hazır",
		halloween_cancel = "İptal",
		halloween_npc_1 = "Çok bakma, kristaller kıskanır sonra.",
		halloween_npc_2 = "Tatlı mı zehirli mi? Denemeden bilemezsin.",
		halloween_npc_3 = "Şşşt... Sessiz ol. Ben konuşunca hayaletler bile susar.",
		halloween_npc_4 = "Ağımda mısın? Ah, klasik.",
		halloween_npc_5 = "Hâlâ yaşıyor musun? İlginç.",
		halloween_npc_6 = "Yarasalar adını söyledi, ben de onlara unutmalarını söyledim.",
		halloween_npc_7 = "Rozetler solar... ama pişmanlık kalır.",
		halloween_npc_8 = "<O>Kımıldama! Auranı okuyorum. Hmm… Yanık tost ve kötü kararlar.",
		halloween_npc_9 = "<O>Bir kez büyü yaptım. Ekran saatlerce titredi. Korkunç bir güçtü.",
		halloween_npc_10 = "<O>Dün görünmez oldum. Herkes beni görmezden geldi… Demek ki işe yaradı.",
		halloween_npc_11 = "<O>Gerçek bir büyü görmek ister misin? Gözlerini kapa… İşte. Korkunç, değil mi?",
		halloween_npc_12 = "<O>Uykuya ihtiyacım yok. Rüyalar benden tavsiye almaya gelir.",
		halloween_npc_13 = "<O>Bir kere kazanım beni terk etmeye kalktı. Gitmemesi için lanetledim. En mutlu evliliğimdi.",
		halloween_npc_14 = "<O>Sessizlik! Enerjimi odaklıyorum… Çoğunlukla etkileyici görünmeye.",
		halloween_npc_15 = "<O>Ruhlar bana güçlü der. Komşular sorunlu diyor.",
		halloween_npc_16 = "<O>Seni bir kurbağaya çevirebilirim… Ama sonuncusuna bir daha yapmayacağıma söz verdim.",
		halloween_bone = "<N>Kemik</N>",
		halloween_spider_silk = "<N>Örümcek Ağı</N>",
		halloween_bat_wing = "<PT>Yarasa Kanadı</PT>",
		halloween_ghost_dust = "<PT>Hayalet Tozu</PT>",
		halloween_pumpkin_seed = "<FC>Balkabağı Tohumu</FC>",
		halloween_crystal_shard = "<FC>Kristal Parçası</FC>",
		halloween_potion = "İksir",
		halloween_found_material = "%s <BL>buldun!</BL>",
		halloween_cauldron_ritual_begin = "<VP>Ritüel başlıyor! Topladığın malzemeleri kazana at!",
		halloween_cauldron_ritual_end = "<VP>Ritüel tamamlandı. Kazan sessizliğe büründü.",
		halloween_cauldron_no_offerings = "<R>Kazan tıslıyor... Hiç malzeme atılmadı.",
		halloween_cauldron_fizzles = "<R>Karışım tutmadı. Bu malzemeler işe yaramıyor gibi.",
		halloween_cauldron_complete = "<VP>Ritüel tamamlandı! <B>%s</B> fare güçlerini birleştirdi, kazan <B>%s</B> büyülü iksirle taşıyor!",
		halloween_cauldron_reward = "<BV>Kazan sana <B>%s</B> iksir veriyor! Ritüele olan <B>%%%s</B> katkın için teşekkür ediyor.",
		halloween_cauldron_top_contributor = "<ROSE>#%s - <B>%s</B> tüm gücünü ritüele adadı, <B>%%%s</B> katkıyla <B>%s</B> parıldayan iksir kazandı!",
		halloween_deposits_disabled = "<R>Süre bitiyor! Artık kazana malzeme atamazsın.",
		halloween_all_deposits_cleared = "<VP>Tüm malzemelerin geri alındı!",
		halloween_all_materials_selected = "<VP>Tüm malzemelerin kazana hazır!",
		halloween_deposits_disabled_ui = "Kilitli",
		halloween_no_deposits_to_clear = "<R>Geri alacak bir şeyin yok.",
		halloween_no_materials_available = "<R>Sunabileceğin hiçbir malzeme kalmadı!",
		halloween_add_all = "EKLE",
		halloween_remove_all = "KALDIR",
		halloween_ritual = "Ritüel",
		halloween_distribution = "Dağıtım",
		halloween_cauldron_need_players = "<R>Ritüeli başlatmak için en az 2 katılımcı gerekiyor!",
		halloween_cauldron_cancelled = "<R>Yetersiz katılımcı nedeniyle ritüel iptal edildi!",
		halloween_insufficient_materials = "<R>İksir hazırlamak için yeterli malzemen yok.",
		halloween_material_limit = "<R>Bu malzeme için maksimum limite ulaştın!",
		halloween_potion_limit_reached = "<R>İksir limitine ulaştın! Kazana daha fazla malzeme ekleyemezsin.",
		halloween_materials_limited = "<ROSE>Malzemelerin, <B>%s</B> iksir kazanman için ayarlandı. Fazla malzemeler envanterinde kaldı.",
	
		-- Lemonade
		lemonade_welcome = "<j>Limonata Festivali'ne hoş geldin! Biraz serinlemeye ne dersin? Malzemeleri topla, limonatayı nasıl yapacağını keşfet ve ödülleri kap!",
		lemonade_ice = "<ch>Serinliği hissediyor musun? Sanırım bazı buzlar saklanmış! Serinliği çağır, limonatayı canlandır!",
		lemonade_sugar = "<ch>Ortamı tatlandırmaya ne dersin? Hadi, biraz şeker bul!",
		lemonade_lemon = "<ch>Sarı alarm! Bir limon, sepetinden kaçtı! Acele et, o olmadan limonata tatsız ve renksiz olur!",
		lemonade_water = "<ch>Limonatanın gizli kahramanı su, ortadan kayboldu. Hadi, suyu bul ve limonataya hayat ver!",
		lemonade_badge = "Hey, hava gerçekten çok sıcak. Bana 40 adet limonata getirirsen, bu Rozet senin olabilir!",
		lemonade_rip = "Eğer 30 adet limonata getirirsen, sana bu Mezar Taşı görünümünü verebilirim.",
		lemonade_balloon = "Selam! Balon ister misin? o zaman bana 10 adet limonata getir!",
		lemonade_cloud = "Bu Bulut kesinlikle yağmur yağdırmıyor. Onu ister misin? O zaman bana 20 adet limonata getirmelisin!",
		lemonade_found = "<v>[#] <j>Harika! Mükemmel bir limonataya bir adım daha yaklaştın!",
		lemonade_toomuch = "<v>[#] <r>Limonata yapmak için bundan fazlasıyla var. Önce birazını kullan istersen?",
		lemonade_toomuch_lemonade = "<v>[#] <r>Taşıyabileceğin maksimum limonata sayısına ulaştın.",
		lemonade_craft_hint = "<ROSE>Malzemeleri topa ve <b><u>/room #parkour0lemonade</u></b> odasına giderek limonata yap!",
		lemonade_reward_hint = "<ROSE>Şimdi <b><u>/room #parkour0village</u></b> odasına giderek limonataları özel ödüllerle takas edebilirsin.",
	
		-- Miscellaneous
		afk_popup = "\n<p align='center'><font size='30'><bv><b>AFK MODDASIN</b></bv>\nYENİDEN DOĞMAK İÇİN HAREKET ET. </font>\n\n<font size='30'><u><t>Hatırlatıcılar:</t></u></font>\n\n<font size='15'><r>Üzerinde kırmızı çizgi olan oyuncular yardım istemiyordur!\nParkurdaki diğer oyuncuları trollemek/engellemek YASAKTIR!<d>\n<cep><a href='event:discord'>Discord</a></cep>'umuza katıl!\nKodumuza katkıda bulunmak mı istiyorsun? <cep><a href='event:github'>Github depomuza</a></cep> bir bak\nSunacak iyi bir haritanız mı var? <cep><a href='event:map_submission'>Harita öneri başlığımıza</a></cep> gönderin!\nDaha fazla bilgi için<cep><a href='event:forum'>resmi başlığımıza</a></cep> bakın!\nBizi desteklemek için <cep><a href='event:donate'>bağış yap!</a></cep>",
		options = "<p align='center'><font size='20'>Parkur ayarları</font></p>\n\n<b>QWERTY</b> klavye kullan (Kapatıldığında <b>AZERTY</b> klavye kullanılır).\n\n<b>/mort</b>'un kısayolu <J><a href='event:keyboardmort:'><u><b>%s</b></u></a></J> tuşudur (<b>DELETE</b> tuşu olması için kapat.).\n\nBeceri bekleme sürelerini göster.\n\nArayüz butonlarını göster.\n\nKarşılama mesajı\n\nHarita bitirme duyurularını göster.\n\nYardım istemiyorum simgesini göster.\n\nTüm arayüzler (liderlik tablosu, yardım, market vb.) için kısayol tuşlarını devre dışı bırak.",
		cooldown = "<v>[#] <r>Bunu tekrar yapmadan önce birkaç saniye bekleyin",
		event_over = "<j>Etkinlik eşyalarınızın süresi doldu ve <v>%s coine dönüştürüldü.",
		power_options = "<font size='13' face='Lucida Console,Liberation Mono,Courier New'><b>QWERTY</b> Klavye\n\nTamamlanan harita sayısını <b>gizle</b>\n\n<b>Varsayılan tuşu</b> kullan",
		unlock_power = "<font size='5'>\n\n</font>Kilidi açmak için<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'><v>%s</v> harita tamamlayınız<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power = "<font size='5'>\n\n</font>Yükseltmek için<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'><v>%s</v> harita tamamlayınız<font size='5'>\n\n</font><v>%s</v>",
		unlock_power_rank = "<font size='5'>\n\n</font>Kilidi açmak için<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>sıralamanız <v>%s</v> olmalıdır<font size='5'>\n\n</font><v>%s</v>",
		upgrade_power_rank = "<font size='5'>\n\n</font>Yükseltmek için<font size='13' face='Lucida Console,Liberation Mono,Courier New'><p align='center'>sıralamanız <v>%s</v> olmalıdır<font size='5'>\n\n</font><v>%s</v>",
		maps_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Tamamlanmış Harita",
		overall_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Genel Sıralamanız",
		weekly_info = "<p align='center'><font size='13' face='Lucida Console,Liberation Mono,Courier New'><b><v>%s</v></b><font size='5'>\n\n</font>Bu Haftaki Sıralamanız",
		badges = "<font size='14' face='Lucida Console,Liberation Mono,Courier New,Verdana'>Rozetler (%s): <a href='event:_help:badge'><j>[?]</j></a>",
		private_maps = "<bl>Bu oyuncunun tamamladığı harita sayısı özeldir. <a href='event:_help:private_maps'><j>[?]</j></a></bl>\n",
		profile = "<font size='12' face='Lucida Console,Liberation Mono,Courier New,Verdana'>%s%s%s %s\n\nGenel skor tablosu konumu: <b><v>%s</v></b>\n\nHaftalık liderlik sıralaması: <b><v>%s</v></b>\n\n%s%s",
		map_count = "Tamamlanan harita sayısı: <b><v>%s</v> / <a href='event:_help:yellow_maps'><j>%s</j></a> / <a href='event:_help:red_maps'><r>%s</r></a></b>",
		title_count = "<b><j>«!»</j></b> Bitirilen haritalar: <b><a href='event:_help:map_count_title'><v>%s</v></a></b>\n\n<b><j>«!»</j></b> Toplanan kontrol noktaları: <b><a href='event:_help:checkpoint_count_title'><v>%s</v></a></b>",
		tribe_house_review = "<j>Kabile üyeleri burada inceleme modunu açmak için !review komutunu kullanabilir.",
		quest_stats = "\n\nTamamlanan görevler: <b><a href='event:_help:weekly_quest_completions'><j>%s</j></a> / <a href='event:_help:daily_quest_completions'><r>%s</r></a></b>\n\nGörev serisi: <b><a href='event:_help:weekly_quest_streak'><j>%s</j></a> / <a href='event:_help:daily_quest_streak'><r>%s</r></a></b>",
		help_badge = "Rozetler, bir oyuncunun elde edebileceği başarıdır. Açıklamalarını görmek için üzerlerine tıklayın.",
		help_private_maps = "Bu oyuncu tamamladığı harita sayısını herkese açık olarak paylaşmaktan hoşlanmıyor! İstersen sen de kendi profilinde bu bilgileri gizleyebilirsin.",
		help_yellow_maps = "Sarı haritalar son bir hafta içinde bitirdiklerinizdir.",
		help_red_maps = "Kırmızı haritalar son bir saat içinde bitirdiklerinizdir.",
		help_map_count_title = "Parkur haritalarını tamamlayarak <b>Transformice</b> ünvanları kazanabilirsin!",
		help_checkpoint_count_title = "Parkur haritalarında bütün kontrol noktalarını toplayarak <b>Transformice</b> ünvanları kazanabilirsin!",
		help_weekly_quest_completions = "Sarı renkteki görev tamamlama sayısı, toplam tamamlanan haftalık görev sayısını gösterir.",
		help_daily_quest_completions = "Kırmızı renkteki görev tamamlama sayısı, toplam tamamlanan günlük görev sayısını gösterir.",
		help_weekly_quest_streak = "Sarı renkteki görev serisi, haftalık bir görevin tamamlandığı mevcut üst üste hafta sayısını gösterir.",
		help_daily_quest_streak = "Kırmızı renkteki görev serisi, günlük bir görevin tamamlandığı mevcut üst üste gün sayısını gösterir.",
		help_badge_1 = "Bu oyuncu geçmişte parkur ekibindeydi.",
		help_badge_2 = "Bu oyuncu genel liderlik tablosunun 1. sayfasında yer alıyor.",
		help_badge_3 = "Bu oyuncu genel liderlik tablosunun 2. sayfasında yer alıyor.",
		help_badge_4 = "Bu oyuncu genel liderlik tablosunun 3. sayfasında yer alıyor.",
		help_badge_5 = "Bu oyuncu genel liderlik tablosunun 4. sayfasında yer alıyor.",
		help_badge_6 = "Bu oyuncu genel liderlik tablosunun 5. sayfasında yer alıyor.",
		help_badge_7 = "Bu oyuncu haftalık liderlik tablosunun sonunda podyuma çıktı.",
		help_badge_8 = "Bu oyuncu bir saatte 30 harita tamamlamış!",
		help_badge_9 = "Bu oyuncu bir saatte 35 harita tamamlamış!",
		help_badge_10 = "Bu oyuncu bir saatte 40 harita tamamlamış!",
		help_badge_11 = "Bu oyuncu bir saatte 45 harita tamamlamış!",
		help_badge_12 = "Bu oyuncu bir saatte 50 harita tamamlamış!",
		help_badge_13 = "Bu oyuncu bir saatte 55 harita tamamlamış!",
		help_badge_14 = "Bu oyuncu bir saatte 60 harita tamamlamış!",
		help_badge_15 = "Bu oyuncu bir saatte 65 harita tamamlamış!",
		help_badge_16 = "Bu oyuncu bir saatte 70 harita tamamlamış!",
		help_badge_17 = "Bu oyuncu, resmi parkour discord sunucusunda discord hesabını doğruladı (<b>!discord</b> yazın).",
		help_badge_18 = "Bu oyuncu 1 haritayı en kısa sürede tamamladı.",
		help_badge_19 = "Bu oyuncu 5 haritayı en kısa sürede tamamladı.",
		help_badge_20 = "Bu oyuncu 10 haritayı en kısa sürede tamamladı.",
		help_badge_21 = "Bu oyuncu 15 haritayı en kısa sürede tamamladı.",
		help_badge_22 = "Bu oyuncu 20 haritayı en kısa sürede tamamladı.",
		help_badge_23 = "Bu oyuncu 25 haritayı en kısa sürede tamamladı.",
		help_badge_24 = "Bu oyuncu 30 haritayı en kısa sürede tamamladı.",
		help_badge_25 = "Bu oyuncu 35 haritayı en kısa sürede tamamladı.",
		help_badge_26 = "Bu oyuncu 40 haritayı en kısa sürede tamamladı.",
		help_badge_27 = "Bu oyuncu 45 haritayı en kısa sürede tamamladı.",
		help_badge_28 = "Bu oyuncu 50 haritayı en kısa sürede tamamladı.",
		help_badge_29 = "Bu oyuncu 55 haritayı en kısa sürede tamamladı.",
		help_badge_30 = "Bu oyuncu 70 haritayı en kısa sürede tamamladı.",
		help_badge_31 = "Bu oyuncu Limonata Festivalinde bu rozeti satın aldı.",
		help_badge_32 = "Bu oyuncu Cadılar Bayramında bu rozeti satın aldı.",
		make_public = "herkese açık",
		make_private = "kişiye özel",
		moderators = "Moderatörler",
		mappers = "Haritacılar",
		managers = "Ekip Yöneticileri",
		administrators = "Yöneticiler",
		close = "Kapat",
		cant_load_bot_profile = "<v>[#] <r>#Parkour'un düzgün çalışması için dahil edildiğinden bu botun profilini göremezsiniz.",
		cant_load_profile = "<v>[#] <r>Oyuncu <b>%s</b> çevrimdışı gözüküyor veya böyle bir kullanıcı yok.",
		like_map = "Bu haritayı beğendin mi?",
		yes = "Evet",
		no = "Hayır",
		idk = "Bilmiyorum",
		vote_map = "<font color='#ffffff' size='13'><b>Bu haritayı beğendin mi? <font size='14'><a href='event:mapPollYes'><PT>Evet</a> <a href='event:mapPollidk'><N>Bilmiyorum</a> <a href='event:mapPollNo'><R>Hayır</a>",
		unknown = "Bilinmiyor",
		hidden_player = "Anonim Oyuncu",
		powers = "Beceriler",
		press = "<vp>%s Tuşuna Bas",
		click = "<vp>Sol tık",
		ranking_pos = "Sıralama #%s",
		completed_maps = "<p align='center'><BV><B>Tamamlanan haritalar: %s</B></p></BV>",
		leaderboard = "Lider sıralaması",
		position = "<V><p align='center'>Sıralama",
		username = "<V><p align='center'>Kullanıcı adı",
		community = "<V><p align='center'>Topluluk",
		completed = "<V><p align='center'>Tamamlanan haritalar",
		overall_lb = "Genel",
		weekly_lb = "Haftalık",
		new_lang = "<v>[#] <d>Diliniz Türkçe olarak ayarlandı",
		room = "Oda",
		time = "Süre",
		coins = "Coinler",
		buy = "Satın Al",
		sell = "Sat",
		refund = "İade Et",
		refund_info = "<p align='right'><font size='10'><b><g>Eşyalar için harcanan coinlerin %70'ini iade eder.",
		equip = "Kullan",
		equipped = "<font size = '10'>Kullanıldı</font>",
		saving = "<p align='right'>Kaydediliyor...",
		new_image = "<J>Görünüşünüz değiştirildi. Normal haline döndürmek için !image yazabilirsiniz.",
		smol_best = "<j>Yeni smol oda lideri: %s, %s harita tamamladı!",
		event = "Etkinlik",
		settings = "Ayarlar",
		npc_thanks = "<j>Teşekkürler!",
	
		-- Power names
		balloon = "Balon",
		masterBalloon = "Balon II",
		bubble = "Balon III",
		fly = "Uçma",
		snowball = "Kar Topu",
		speed = "Hız",
		teleport = "Işınlanma",
		smallbox = "Küçük Kutu",
		cloud = "Bulut",
		rip = "Mezar Taşı",
		choco = "Çikolata Tahta",
		bigBox = "Büyük Kutu",
		trampoline = "Trambolin",
		toilet = "Tuvalet",
		pig = "Domuzcuk",
		sink = "Lavabo",
		bathtub = "Küvet",
		campfire = "Kamp Ateşi",
		chair = "Sandalye",
		link = "Ruh ikizi",
		shop_power = "Market Becerisi",
		ladder = "Merdiven",
	}
	--[[ End of file translations/parkour/tr.lua ]]--
	--[[ End of directory translations/parkour ]]--
	--[[ File modes/parkour/timers.lua ]]--
	local addNewTimer
	
	do
	local timers = {}
	local aliveTimers = false
	
	function addNewTimer(delay, fnc, arg1, arg2, arg3, arg4, arg5, arg6, arg7)
		aliveTimers = true
		local list = timers[delay]
		local elm = {os.time() + delay, fnc, arg1, arg2, arg3, arg4, arg5, arg6, arg7}
		if list then
			list._count = list._count + 1
			list[list._count] = elm
		else
			timers[delay] = {
				_count = 1,
				_pointer = 1,
				[1] = elm
			}
		end
	end
	
	onEvent("Loop", function()
		if aliveTimers then
			aliveTimers = false
			local now = os.time()
			local timer, newPointer
			for delay, list in next, timers do
				newPointer = list._pointer
				for index = newPointer, list._count do
					timer = list[index]
	
					if now >= timer[1] then
						timer[2](timer[3], timer[4], timer[5], timer[6], timer[7], timer[8], timer[9])
						newPointer = index + 1
					else
						break
					end
				end
				list._pointer = newPointer
				if newPointer <= list._count then
					aliveTimers = true
				end
			end
		end
	end)
	
	onEvent("NewGame", function()
		if aliveTimers then
			local timer, count
			for delay, list in next, timers do
				count = list._count
				for index = list._pointer, count do
					timer = list[index]
					timer[2](timer[3], timer[4], timer[5], timer[6], timer[7], timer[8])
				end
	
				if list._count > count then
					for index = count + 1, list._count do
						timer = list[index]
						timer[2](timer[3], timer[4], timer[5], timer[6], timer[7], timer[8])
					end
				end
			end
			timers = {}
			aliveTimers = false
		end
	end)
	end
	--[[ End of file modes/parkour/timers.lua ]]--
	--[[ File modes/parkour/maps.lua ]]--
	--[[
		The map quantity is HUGE (over 300). We need a system that:
		- Picks a random map quickly
		- Does NOT repeat maps unless the whole rotation has played
		- Is able to switch the map list quickly (add/remove maps)
	
		This system uses sections:
		Every section is a pointer to the index of a map, depending
		on the maps per section quantity. If it is 10, section 0
		points to the maps 1-10, section 1 to the maps 11-20 and so
		on.
	
		The sections do NOT point to the map, but to the index.
		This way we can update the maps easily.
	
		We shuffle these sections when they're calculated, and keep
		a pointer to the next section, which we increase every time
		we want to select a map. Every section has an internal
		counter too, and it works the same way.
	
		When a section is selected, if the maps it contains weren't
		shuffled, they will be shuffled at that moment. When all
		the maps are played, the sections will reshuffle and their
		maps will be flagged as unshuffled.
		This way we can do small shuffles without the need of
		shuffling a big array with a lot of elements. Due to the
		runtime limitations in transformice lua, this is way better
	]]
	
	local global_poll = false
	local first_data_load = true
	local maps_per_section = math.random(10, 20)
	local maps = {
		polls = {_count = 0},
	}
	local current_difficulty = 0
	local inreview_map = false
	local maplist_index = 0
	local next_map
	local mapIsAboutToChange
	local map_images
	local map_features = {}
	local chair_img
	
	for i=1,5 do
		maps[i] = {
			sections = {
				_count = 0,
				_pointer = 0,
				_map_pointer = 1,
			},
			list = {7171137},
			count = 1,
			odds = 100,
			odd_mult = 1,
		}
	end
	
	maps[2].odd_mult = 2
	maps[4].odd_mult = 2
	
	local is_invalid = false
	local count_stats = true
	local map_change_cd = 0
	
	current_map = nil
	
	local chair_pos
	local levels
	local review_mode
	local smol_completions = submode == "smol" and { _max = 0, _maxName = nil }
	local isAieMap
	
	local function selectMap(sections, list, count)
		if sections._map_pointer > maps_per_section then
			-- All maps played, reset sections
			sections._map_pointer = 1
			sections._pointer = 0
			sections._count = 0
		end
	
		if sections._count == 0 then
			-- No sections, calculate them
			local quantity = math.ceil(count / maps_per_section)
	
			local section, start, limit
			for i = 1, quantity do
				start = maps_per_section * (i - 1)
				limit = math.min(maps_per_section * i, count)
	
				section = {}
				for j = 1, limit - start do
					section[j] = j + start
				end
	
				sections[i] = section
			end
	
			-- shuffle sections
			local current, swap
			for index = 1, quantity do
				swap = math.random(index, quantity)
	
				current = sections[index]
				sections[index] = sections[swap]
				sections[swap] = current
			end
	
			sections._count = quantity
		end
	
		-- make pointer go through 1 to _count
		-- 0 -> 1, _count -> 1, x -> x + 1
		sections._pointer = sections._pointer % sections._count + 1
	
		local section = sections[sections._pointer]
		if not section._count then -- the section has not been shuffled!
			section._count = #section
	
			local current, swap
			for index = 1, section._count do
				swap = math.random(index, section._count)
	
				current = section[index]
				section[index] = section[swap]
				section[swap] = current
			end
	
		elseif (section._pointer == sections._count -- is it the las section?
				and section._count < maps_per_section -- does it have less maps than a regular section?
				and sections._map_pointer > section._count) then -- have all the maps from this section been played?
			sections._map_pointer = sections._map_pointer + 1 -- increase map pointer
			return selectMap(sections, list, count) -- and select another map
		end
	
		local map = section[sections._map_pointer]
	
		if sections._pointer == sections._count then
			-- if it is the last section, the next map pointer has to be increased
			sections._map_pointer = sections._map_pointer + 1
		end
	
		maplist_index = map
		return list[map]
	end
	
	local function newMap(difficulty, max_difficulty)
		count_stats = not review_mode
		map_change_cd = os.time() + 20000
	
		if next_map then
			current_map = next_map
			tfm.exec.newGame(next_map)
			next_map = nil
			return
		end
	
		local map
	
		difficulty = difficulty or 1
		max_difficulty = max_difficulty or 3
	
		if difficulty ~= max_difficulty then
			local chosen = math.random(maps[max_difficulty].odds)
			for i=difficulty, max_difficulty do
				if chosen <= maps[i].odds then
					difficulty = i
					break
				end
			end
		end
	
		map = selectMap(maps[difficulty].sections, maps[difficulty].list, maps[difficulty].count)
	
		current_map = map
		tfm.exec.newGame(map, math.random(3000000) <= 1000000)
	end
	
	local invalidMap
	do
	local firstCall = true
	invalidMap = function(arg)
		levels = nil
		if tfm_mode == "village" then return end
		is_invalid = os.time() + 3000
		if firstCall then
			firstCall = nil
			return
		end
		tfm.exec.chatMessage("<r>" .. room.currentMap)
		translatedChatMessage("corrupt_map")
		translatedChatMessage("corrupt_map_" .. arg)
	end
	end
	
	local function getTagProperties(tag)
		local properties = {}
		for name, value in string.gmatch(tag, '(%S+)%s*=%s*"([^"]*)"') do
			properties[name] = tonumber(value) or value
		end
		return properties
	end
	
	local function renderMapImages(player)
		if chair_img and chair_pos and submode ~= "smol" then
			tfm.exec.addImage(chair_img, chair_pos[3], chair_pos[1], chair_pos[2] + 10, player, 1, 1, 0, 1, 0.5, 0.5)
		end
	
		if not map_images then return end
		for index = 1, map_images._len do
			local image = map_images[index]
			tfm.exec.addImage(image[4], image[1], image[2], image[3], player, 1, 1, 0, 1, 0, 0, false)
		end
	end
	
	local function parseMapImages(params, images, limit, target)
		if params then
			local match, addImage, tonumber = string.match, tfm.exec.addImage, tonumber
			local sub = string.sub
	
			local count = 0
			local testId, image, x, y
	
			for parts in string.gmatch(params, '[^;]+') do
				image, x, y = match(parts, "^([^,]+),([^,]+),([^,]+)$")
	
				if x and y and image and (#image == 11 or #image == 15) then
					if sub(image, -4) ~= ".png" then
						image = "img@" .. image
					end
	
					testId = addImage(image, "!0", x, y, "Tigrounette")
					if testId then
						images[1 + #images] = {
							target,
							tonumber(x) or 0,
							tonumber(y) or 0,
							image
						}
					end
				end
	
				count = 1 + count
	
				if count > limit then
					break
				end
			end
		end
	end
	
	onEvent("GameDataLoaded", function(data)
		if data.maps then
			local in_file = { data.maps, data.maps2, data.maps3, data.maps4, data.maps5 }
			local memory, sections
	
			for i=1, 5 do
				if in_file[i] then
					memory = maps[i]
					memory.list = in_file[i]
					memory.count = #in_file[i]
					memory.odds = memory.count * memory.odd_mult
	
					if memory.count == 0 then
						memory.list = {7171137}
						memory.count = 1
					end
	
					sections = memory.sections
					if sections._count ~= 0 then
						if sections._count ~= math.ceil(memory.count / maps_per_section) then
							sections._map_pointer = maps_per_section + 1 -- reset everything
	
						elseif sections._count == needed then
							local section = sections[sections._count]
							local modulo = memory.count % maps_per_section
	
							if modulo == 0 then
								modulo = maps_per_section
							end
	
							if section._count ~= 0 and section._count ~= modulo then
								sections._map_pointer = maps_per_section + 1
							end
						end
					end
				end
			end
	
			for i=2, 5 do
				memory = maps[i]
				memory.odds = memory.odds + maps[i - 1].odds
			end
	
			if first_data_load then
				newMap()
				first_data_load = false
			end
		end
	
		if data.map_polls then
			maps.polls = data.map_polls
	
			-- even if we are modifying the file object, internally it's an array
			-- so _count will be ignored
			maps.polls._count = #data.map_polls
		end
	end)
	
	onEvent("NewGame", function()
		local map_code_num = tonumber(tostring(room.currentMap):sub(2))
	
		map_images = nil
		map_features = {}
		current_difficulty = 0
	
		for i=1, 5 do
			if table_find(maps[i].list, map_code_num) then
				current_difficulty = i
				break
			end
		end
	
		inreview_map = current_difficulty == 0 and room.xmlMapInfo and room.xmlMapInfo.permCode == 42
	
		-- When a map is loaded, this function reads the XML to know where the
		-- checkpoints are
	
		levels = nil
		if not room.xmlMapInfo or not room.xmlMapInfo.xml or tonumber(room.currentMap) or tonumber(room.xmlMapInfo.mapCode) ~= map_code_num then
			if not room.xmlMapInfo then
				return
			end
			return invalidMap("vanilla")
		end
		local info = room.xmlMapInfo
		local xml = info.xml
	
		local hole = string.match(xml, '<T%s+.-/>')
		if hole then
			return invalidMap("hole")
		end
	
		local count = 1
		local mouse_start = string.match(xml, '<DS%s+(.-)%s*/>')
	
		if not mouse_start then
			return invalidMap("mouse_start")
		end
	
		isAieMap = xml:find('aie="')
		levels = {}
	
		local properties = getTagProperties(mouse_start)
		levels[count] = {
			x = properties.X, y = properties.Y,
			size = tonumber(properties.size) or 1,
			cheese = properties.cheese and properties.cheese ~= 0,
			uncheese = properties.cheese == 0,
		}
	
		for tag in string.gmatch(xml, '<O%s+(.-)%s*/>') do
			properties = getTagProperties(tag)
	
			if properties.C == 22 then
				count = count + 1
				levels[count] = {
					x = properties.X, y = properties.Y,
					stop = properties.stop, size = tonumber(properties.size),
					cheese = properties.cheese and properties.cheese ~= 0,
					uncheese = properties.cheese == 0,
				}
			end
		end
	
		local props = string.match(xml, '<P( .-)/>')
		local map_width = 800
	
		if props then
			map_width = tonumber(string.match(props, ' L="([^"]+)"'))
			map_width = math.floor(math.max(0, map_width or 800) + 0.5)
		end
	
		chair_pos = nil
		for tag in string.gmatch(xml, '<P%s+(.-)%s*/>') do
			properties = getTagProperties(tag)
	
			if properties.T == 19 and properties.C == "329cd2" then
				local foreground = properties.P and (properties.P == "1" or properties.P:sub(1, 2) == "1,")
	
				chair_pos = { properties.X, properties.Y - 40, foreground and "!999" or "_999" }
				count = count + 1
				levels[count] = {
					x = properties.X, y = properties.Y - 40,
					size = 1
				}
				break
			end
		end
	
		if submode == "smol" then
			local level
			for i = 1, count do
				level = levels[i]
				if level.size then
					level.size = level.size / 2
				else
					level.size = levels[i - 1].size
				end
			end
		else
			local level
			for i = 1, count do
				level = levels[i]
				if not level.size then
					level.size = levels[i - 1].size
				end
			end
		end
	
		if info.author ~= "#Module" then
			if not chair_pos or count < 3 then -- start, at least one nail and end chair
				return invalidMap(not chair_pos and "needing_chair" or "missing_checkpoints")
			end
		end
	
		if room.mirroredMap then
			for index = 1, count do
				levels[index].x = map_width - levels[index].x
			end
	
			chair_pos[1] = map_width - chair_pos[1]
		end
	
		if chair_img and submode ~= "smol" then
			tfm.exec.addImage(chair_img, chair_pos[3], chair_pos[1], chair_pos[2] + 10, nil, 1, 1, 0, 1, 0.5, 0.5)
		end
	
		if string.find(xml, '<S [^>]*T="19"') then
			map_features.acid = true
		end
	
		if string.find(xml, ' friction="', 1, true) or string.find(xml, '<S [^>]*T="20"') then
			map_features.honey = true
		end
	
		if string.find(xml, ' name="', 1, true) and string.find(xml, ' target="', 1, true) then
			map_features.galaxy = true
		end
	
		if string.find(xml, ' archAcc="', 1, true) or string.find(xml, ' archCheeseMax="', 1, true) or string.find(xml, ' archMax="', 1, true) then
			map_features.water = true
		end
	
		if string.find(xml, ' dodue=""', 1, true) then
			map_features.cheese = true
		end
	
		if string.find(xml, ' aie="', 1, true) then
			map_features.aie = true
		end
	
		if string.find(xml, ' mgoc="-1"', 1, true) then
			map_features.mgoc = true
		end
	
		tfm.exec.setGameTime(1080)
	
		if (count_stats
			and not is_tribe
			and not review_mode
			and info.permCode ~= 41 and info.permCode ~= 50
			and info.author ~= "#Module") then
			invalidMap("no_perm")
			return
		end
		is_invalid = false
	
		global_poll = false
		local map = tonumber((string.gsub(room.currentMap, "@", "", 1)))
		for index = 1, maps.polls._count do
			if maps.polls[index] == map then
				global_poll = true
				-- poll starts in modes/parkour/ui.lua
				break
			end
		end
	
		if review_mode or info.permCode == 41 or info.permCode == 42 then
			if not xml:find(' d="', 1, true) and not xml:find(' D="', 1, true) then
				return
			end
	
			if info.author == "#Module" then
				return
			end
	
			if not props then
				return
			end
	
			local background = string.match(props, ' D="([^"]+)"')
			local foreground = string.match(props, ' d="([^"]+)"')
		
			if background or foreground then
				local images = {}
	
				parseMapImages(background, images, 60, "_0")
				parseMapImages(foreground, images, 60, "!0")
	
				if #images > 0 then
					images._len = #images
					map_images = images
					renderMapImages()
				end
			end
		end
	end)
	
	onEvent("Loop", function(elapsed, remaining)
		if review_mode then return end
	
		mapIsAboutToChange = remaining < 1500
	
		-- Changes the map when needed
		if (is_invalid and os.time() >= is_invalid) or remaining < 500 then
			newMap()
		end
	end)
	
	newCmd({ name = "setchair",
		rank = "admin",
		min_args = 1,
		fn = function(playerName, args, cmd)
		if args[1] == "none" then
			chair_img = nil
		else
			chair_img = args[1]
		end
		chatlogCmd(cmd, playerName, args)
	end })
	
	newCmd({ name = "map",
		fn = function(player, args, cmd)
			local tribe_cond = is_tribe and room.playerList[player].tribeName == string.sub(room.name, 3)
			local normal_cond = perms[player] and perms[player].change_map
			local smol_cond = smol_completions and smol_completions._maxName == player
			if not tribe_cond and not normal_cond and not smol_cond then return end
	
			if args._len > 0 then
				if not tribe_cond and not (perms[player] and perms[player].load_custom_map) then
					return tfm.exec.chatMessage("<v>[#] <r>You can't load a custom map.", player)
				end
	
				if args[1]:sub(1, 1):lower() == 'd' then
					local difficulty = math.max(1, math.min(5, math.floor(tonumber(args[1]:sub(2)))))
					count_stats = false
					newMap(difficulty, difficulty)
				else
					local map = tonumber(args[1]) or tonumber(string.sub(args[1], 2))
					if not map or map < 1000 then
						translatedChatMessage("invalid_syntax", player)
						return
					end
					count_stats = false
					current_map = map
					tfm.exec.newGame(args[1], args[2] and string.lower(args[2]) == "flipped")
				end
			elseif os.time() < map_change_cd and not review_mode then
				tfm.exec.chatMessage("<v>[#] <r>You need to wait a few seconds before changing the map.", player)
			else
				newMap()
			end
	
			chatlogCmd(cmd, player, args, ranks.mapper)
	
			if not tribe_cond and normal_cond then
				-- logged when using staff powers
				if review_mode and perms[player].enable_review then
					-- legitimate review mode
					return
				end
				logCmd(cmd, player, args)
			end
		end })
	
	onEvent("NewPlayer", renderMapImages)
	
	onEvent("GameStart", function()
		tfm.exec.disableAutoNewGame(true)
		tfm.exec.disableAutoShaman(true)
		tfm.exec.disableAfkDeath(true)
		tfm.exec.disableAutoTimeLeft(true)
		tfm.exec.setAutoMapFlipMode(false)
	end)
	--[[ End of file modes/parkour/maps.lua ]]--
	--[[ File modes/parkour/join-system.lua ]]--
	local room_max_players = 12
	local relock_ts
	
	onEvent("PacketReceived", function(channel, id, packet)
		if channel ~= "bots" then return end
	
		if id == packets.bots.join then
			if packet == room.shortName and actual_player_count >= room.moduleMaxPlayers then
				tfm.exec.setRoomMaxPlayers(actual_player_count + 10)
				relock_ts = 15000 + os.time()
			end
		elseif id == packets.bots.change_lock then
			local roomName, limit = string.match(packet, "^([^\000]+)\000([^\000]+)$")
			if roomName == room.shortName then
				limit = tonumber(limit)
				if not limit then return end
				tfm.exec.setRoomMaxPlayers(limit)
			end
		end
	end)
	
	onEvent("Loop", function()
		if relock_ts and os.time() > relock_ts then
			tfm.exec.setRoomMaxPlayers(room_max_players)
		end
	end)
	--[[ End of file modes/parkour/join-system.lua ]]--
	--[[ File modes/parkour/shop.lua ]]--
	local default_skins_by_cat = {1, 2, 7, 28, 46, 57, 90, 1, 34}
	local default_skins = {}
	
	do
		for i=1, #default_skins_by_cat do
			default_skins[default_skins_by_cat[i]] = true
		end
	end
	
	local function findValueTbl(arr, key, val)
		for i=1, #arr do
			if arr[i][key] == val then
				return arr[i]
			end
		end
	end
	
	-- items here are reused in event tab of shop_items, ids are indices
	local shop_currencies = {
		coins = {
			img = "18b2a0bc298.png",
			id = 0,
		},
		-- Christmas
		gifts = {
			coin_scale = 0.5,
			price = 1,
			img = "18c73e40d6d.png",
			id = 1,
			limit = 100,
		},
		-- Lemonade
		lemonade = {
			coin_img = "img@198008a0320",
			price = 5,
			img = "img@198008a0cb4",
			id = 2,
			limit = 100,
		},
		ice = {
			price = 1,
			img = "img@197ed411401",
			id = 3,
			limit = 10,
		},
		sugar = {
			price = 1,
			img = "img@197ed41077c",
			id = 4,
			limit = 10,
		},
		water = {
			price = 1,
			img = "img@197ed410214",
			id = 5,
			limit = 10,
		},
		lemon = {
			price = 1,
			img = "img@197ed3a7e0a",
			id = 6,
			limit = 10,
		},
		-- Halloween Materials
		bone = {
			price = 1,
			img = "199afb51582.png",
			id = 7,
			limit = 100,
		},
		spider_silk = {
			price = 1,
			img = "199afb45ff4.png",
			id = 8,
			limit = 100,
		},
		bat_wing = {
			price = 2,
			img = "199afb4823a.png",
			id = 9,
			limit = 100,
		},
		ghost_dust = {
			price = 2,
			img = "199afb4f2ba.png",
			id = 10,
			limit = 100,
		},
		pumpkin_seed = {
			price = 3,
			img = "199afb4d0bf.png",
			id = 11,
			limit = 100,
		},
		crystal_shard = {
			price = 3,
			img = "199afb4a9ed.png",
			id = 12,
			limit = 100,
		},
		halloween_potion = {
			coin_scale = 0.5,
			price = 15,
			img = "199c9e183ac.png",
			id = 13,
			limit = 200,
		},
	}
	local shop_tabs = { [0]="event", "smallbox", "bigBox", "trampoline", "balloon", "choco", "cloud", "rip", "powers", "snowball" }
	local shop_tab_to_power = { 6, 10, 11, 4, 9, 7, 8, 3, 3 }
	local shop_items = {
		[0] = { -- Event
		},
		{ -- smallbox
		},
		{ -- bigbox
		},
		{ -- trampoline
		},
		{ -- balloon
		},
		{ -- plank
		},
		{ -- cloud
		},
		{ -- tombstone
		},
		{ -- shop power
			{
				price = 0,
				img = "173db111ba4.png",
				id = 1,
				shop_scale = 0.6,
			},
			{
				price = 0,
				img = "1507c1da0e8.png",
				id = 2,
				shop_scale = 0.6,
				hidden = true,
			},
			{
				price = 10,
				img = "16d67f42439.png",
				uses = 10,
				id = 6,
			},
			{
				price = 20,
				img = "173dee98c61.png",
				id = 4,
				uses = 10,
				shop_scale = 0.7,
			},
			{
				price = 50,
				img = "img@1943409e46e",
				id = 5,
				uses = 10,
			},
			{
				price = 100,
				img = "149c068e42f.png",
				id = 3,
				uses = 10,
				shop_scale = 0.8,
			},
			{
				price = 200,
				img = "img@199beb124bf",
				id = 7,
				uses = 10,
			},
			{
				price = 300,
				img = "img@199beb0acb7",
				id = 8,
				uses = 10,
			},
		},
		{ -- snowball
		},
	}
	
	local shop_migrate_ids = {
	['2.2'] = 132,
	['2.3'] = 191,
	['2.4'] = 50,
	['2.5'] = 40,
	['28.2'] = 6,
	['28.3'] = 75,
	['28.4'] = 39,
	['28.5'] = 54,
	['28.6'] = 19,
	['28.7'] = 204,
	['28.8'] = 173,
	['28.9'] = 55,
	['28.11'] = 71,
	['34.1'] = 68,
	['34.2'] = 94,
	['34.3'] = 212,
	['34.4'] = 148,
	['34.5'] = 104,
	['34.6'] = 110,
	['34.7'] = 72,
	['34.8'] = 51,
	['34.9'] = 97,
	['34.11'] = 123,
	['34.12'] = 65,
	['34.13'] = 70,
	['57.1'] = 4,
	['57.2'] = 199,
	['57.3'] = 178,
	['57.4'] = 63,
	['57.5'] = 69,
	['57.6'] = 145,
	['57.7'] = 11,
	['57.8'] = 29,
	['57.9'] = 27,
	['57.11'] = 209,
	['57.12'] = 208,
	['57.13'] = 102,
	['57.14'] = 115,
	['57.15'] = 207,
	['90.1'] = 198,
	['90.2'] = 206,
	['90.3'] = 205,
	['90.4'] = 38,
	['90.5'] = 14,
	['90.6'] = 18,
	['90.7'] = 193,
	['100.1'] = 182,
	['100.2'] = 109,
	['100.3'] = 103,
	['109'] = 83,
	['116'] = 56,
	['138'] = 23,
	['140'] = 127,
	['142'] = 82,
	['147'] = 32,
	['154'] = 16,
	['157'] = 98,
	['162'] = 121,
	['164'] = 36,
	['165'] = 43,
	['172'] = 159,
	['180'] = 139,
	['181'] = 85,
	['200.1'] = 5,
	['203'] = 118,
	['212'] = 114,
	['219'] = 113,
	['222'] = 35,
	['228'] = 84,
	['229'] = 122,
	['230'] = 124,
	['241'] = 211,
	['244'] = 78,
	['246'] = 117,
	['248'] = 45,
	['249'] = 74,
	['250'] = 183,
	['251'] = 26,
	['253'] = 175,
	['256'] = 162,
	['257'] = 172,
	['260'] = 203,
	['261'] = 151,
	['263'] = 201,
	['273'] = 105,
	['274'] = 196,
	['275'] = 189,
	['279'] = 157,
	['280'] = 138,
	['281'] = 194,
	['309'] = 192,
	['313'] = 177,
	['314'] = 180,
	['317'] = 52,
	['319'] = 116,
	['324'] = 176,
	['325'] = 188,
	['327'] = 66,
	['333'] = 171,
	['336'] = 181,
	['347'] = 190,
	['350'] = 164,
	['351'] = 25,
	['355'] = 22,
	['358'] = 186,
	['360'] = 202,
	['361'] = 152,
	['701'] = 89,
	['702'] = 80,
	['703'] = 101,
	['704'] = 210,
	['705'] = 91,
	['706'] = 136,
	['707'] = 96,
	['708'] = 111,
	['709'] = 81,
	['710'] = 129,
	['711'] = 120,
	['712'] = 170,
	['713'] = 59,
	['714'] = 119,
	['715'] = 112,
	['716'] = 58,
	['717'] = 53,
	['718'] = 135,
	['719'] = 169,
	['720'] = 168,
	['721'] = 47,
	['722'] = 41,
	['723'] = 73,
	['724'] = 155,
	['1028'] = 3,
	['2800.1'] = 76,
	['2801'] = 88,
	['2805'] = 106,
	['2806'] = 93,
	['2807'] = 165,
	['2820'] = 87,
	['2823'] = 79,
	['2824'] = 99,
	['2825'] = 8,
	['2827'] = 187,
	['2833'] = 48,
	['2838'] = 13,
	['2840'] = 12,
	['2841'] = 30,
	['2842'] = 61,
	['2844'] = 107,
	['2855'] = 141,
	['2857'] = 137,
	['2859'] = 134,
	['2863'] = 60,
	['2864'] = 92,
	['2866'] = 142,
	['2867'] = 184,
	['2868'] = 143,
	['2869'] = 49,
	['2870'] = 44,
	['2871'] = 108
	}
	
	local shop_skins = {
	-- Defaults
	[1] = {
		price = 0,
		shop_img = '18b59d0c458.png',
		shop_scale = 0.5,
		tab = 1
	},
	[2] = {
		price = 0,
		shop_img = '18b59d0c458.png',
		tab = 2
	},
	[7] = {
		price = 0,
		shop_img = '18b2b460ab3.png',
		tab = 3
	},
	[28] = {
		price = 0,
		shop_img = '18b31269b0a.png',
		shop_img_fnc = function(player, file)
			if file.c >= 400 then
				return "173db16a824.png"
			end
		end,
		tab = 4
	},
	[34] = {
		price = 0,
		shop_img = '173db111ba4.png',
		shop_scale = 0.4,
		tab = 9
	},
	[46] = {
		price = 0,
		shop_img = '173db2812bc.png',
		tab = 5
	},
	[57] = {
		price = 0,
		shop_img = '173db14a1d6.png',
		tab = 6
	},
	[90] = {
		price = 0,
		shop_img = '173db33602c.png',
		shop_scale = 0.65,
		tab = 7
	},
	
	-- Christmas
	[3] = {
		currency = 'gifts',
		img = 'img@193c20b2a55',
		price = 30,
		shop_img = 'img@193c1e22110',
		shop_scale = 0.7,
		tab = 7
	},
	[4] = {
		currency = 'gifts',
		img = 'img@193b7a44117',
		price = 30,
		shop_scale = 0.7,
		tab = 6,
		y = 0.7
	},
	[5] = {
		currency = 'gifts',
		img = 'img@193c1beb7b2',
		price = 30,
		tab = 2
	},
	[2007] = {
		currency = 'gifts',
		img = 'img@19b2f3f55d0',
		price = 60,
		tab = 6,
		shop_scale = 0.7,
		y = 0.35
	},
	[2008] = {
		currency = 'gifts',
		img = 'img@19b2f3f71a3',
		price = 60,
		tab = 6,
		shop_scale = 0.7
	},
	[2009] = {
		currency = 'gifts',
		img = 'img@198299bd98f',
		price = 60,
		tab = 2,
	},
	
	
	-- Lemonade
	[213] = {
		currency = 'lemonade',
		img = 'img@197ed06bf10',
		price = 10,
		tab = 4
	},
	[214] = {
		currency = 'lemonade',
		img = 'img@197ed06d073',
		price = 20,
		shop_scale = 0.7,
		tab = 6
	},
	[215] = {
		currency = 'lemonade',
		img = 'img@197ecff508b',
		price = 30,
		shop_scale = 0.7,
		tab = 7,
		y = 0.55
	},
	
	-- Halloween
	[2001] = {
		currency = 'halloween_potion',
		img = 'img@19a03dc061c',
		price = 20,
		shop_scale = 0.7,
		tab = 6,
	},
	[2002] = {
		currency = 'halloween_potion',
		img = 'img@19a03e34014',
		price = 10,
		tab = 7,
	},
	[2003] = {
		currency = 'halloween_potion',
		img = 'img@19a03db56c4',
		price = 10,
		tab = 2,
	},
	[2004] = {
		currency = 'halloween_potion',
		img = 'img@19a03db742d',
		price = 5,
		tab = 2,
	},
	[2005] = {
		currency = 'halloween_potion',
		img = 'img@19a03db81d5',
		price = 5,
		tab = 4,
	},
	[2006] = {
		currency = 'halloween_potion',
		img = 'img@19a03f68aa1',
		shop_img = 'img@19a04a02e1e',
		price = 20,
		tab = 3,
		y = 0.3,
	},
	
	-- Lemonade 2026
	[2010] = {
		currency = 'lemonade',
		img = 'img@19f7dc847db',
		shop_img = 'img@19f7dd06c32',
		price = 60,
		tab = 5,
	},
	[2011] = {
		currency = 'lemonade',
		img = 'img@19f7dc8559a',
		shop_img = 'img@19f7dd29ee3',
		price = 60,
		tab = 3,
		y = 0.45,
	},
	[2012] = {
		currency = 'lemonade',
		img = 'img@19f7dc88896',
		shop_img = 'img@19f7dc88896',
		price = 60,
		tab = 4,
	},
	[2013] = {
		currency = 'lemonade',
		img = 'img@19f7dc8750c',
		shop_img = 'img@19f7dc8750c',
		price = 60,
		tab = 2,
		shop_scale = 0.9,
	},
	
	-- Halloween 2026
	[2014] = {
		currency = 'halloween_potion',
		img = '1a12b1849e9.png',
		shop_img = 'img@1a14ce2ecec',
		price = 15,
		tab = 3,
		y = 0.6,
	},
	[2015] = {
		currency = 'halloween_potion',
		img = '1a12b186158.png',
		price = 15,
		tab = 4,
		y = 0.5,
	},
	[2016] = {
		currency = 'halloween_potion',
		img = '1a12b1878ca.png',
		price = 15,
		tab = 2,
		shop_scale = 0.9,
	},
	[2017] = {
		currency = 'halloween_potion',
		img = '1a12b1918e3.png',
		price = 15,
		tab = 1,
		scale = 0.5,
		shop_scale = 0.5,
	},
	}
	local file_skins = {}
	local shop_state = {}
	local room_skins = {}
	
	local spawnSkinObj2
	
	do
		local event_items = shop_items[0]
	
		for _, currency in next, shop_currencies do
			if currency.id ~= 0 then
				event_items[currency.id] = currency
			end
		end
	
		local sort, max = table.sort, math.max
		local in_shop, last_id = {}, 0
		local should_save = false
		local room_skins_last_id = 9000
	
		local function prepareSkins()
			local tab
			for i=0, 9 do
				shop_items[i]._len = #shop_items[i]
			end
			for id, skin in next, shop_skins do
				skin.id = id
				skin.price = skin.price or -1
				skin.so = skin.so or default_skins_by_cat[skin.tab] or 0
				tab = shop_items[skin.tab]
				tab._len = tab._len + 1
				tab[tab._len] = skin
				in_shop[id] = true
				last_id = max(last_id, id)
			end
			shop_state.last_id = last_id
		end
	
		local function shopSorter(a, b)
			if default_skins_by_cat[a.tab] == a.id then
				return true
			end
			if default_skins_by_cat[b.tab] == b.id then
				return false
			end
			if a.currency and not b.currency then
				return false
			end
			if not a.currency and b.currency then
				return true
			end
			return a.price < b.price
		end
	
		local function reorderShop()
			for i=1, 7 do
				sort(shop_items[i], shopSorter)
			end
			sort(shop_items[9], shopSorter)
		end
	
		local function prepareFileSkins(skins, map, start, last)
			local tab, id, skin
			for i=start, last do
				id = map[i]
				if id and not in_shop[id] then
					skin = skins[id]
					tab = shop_items[skin.tab]
					tab._len = tab._len + 1
					tab[tab._len] = skin
					in_shop[id] = true
				end
			end
		end
	
		prepareSkins()
		reorderShop()
	
		onEvent("GameDataLoaded", function(data)
			if data.shop then
				-- data changed
				if SplitRW.shouldParse(data.shop, shop_state) then
					-- reset state, we need to re-parse everything
					shop_state = {
						items = shop_state.items, -- reuse existing tables
						ts = data.shop.ts,
						last_id = data.shop.last_id,
					}
				elseif shop_state.parsed then
					-- there's no change and everything is already parsed
					-- we are ready to make changes
					if should_save then
						should_save = false
	
						local last_id = shop_state.last_id
						for key, skin in next, room_skins do
							last_id = last_id + 1
							skin.id = last_id
							in_shop[skin.id] = true -- all room_skins are added in shop
							SplitRW.update(shop_state, skin, "shop")
						end
	
						-- This is fine since everything is saved in file_skins now
						room_skins = {}
						room_skins_last_id = 9000
	
						local updated = SplitRW.dump(shop_state)
						if not updated then
							return
						end
	
						data.shop.skins = updated
						data.shop.last_id = last_id
						data.shop.ts = os.time()
	
						eventSavingFile(nil, data, "shop")
	
						for player in next, in_room do
							if ranks.admin[player] then
								sendChatFmt("<rose>Room skins have been saved, new shop last_id is %s", player, last_id)
							end
						end
					end
					return
				end
	
				file_skins = SplitRW.parse(data.shop.skins, shop_state, 300, "shop")
	
				prepareFileSkins(file_skins, shop_state.indexMap, shop_state.prev, shop_state.index - 1)
				reorderShop()
	
				if shop_state.parsed then
					translatedChatMessage("shop_loaded")
				end
			end
		end)
	
		local actions, pactions = {}, {}
	
		pactions.show = true
		function actions.show(player, args)
			local target, pdata = args.target, args.pdata
			sendChatFmt(
				"[Skins %s]\n" ..
				"\tcoins = %s\n" ..
				"\tec = %s\n" ..
				"\tskins = %s\n" ..
				"\tcskins = %s\n" ..
				"\tpowers = %s\n" ..
				"\tpowuse = %s\n" ..
				"\tcpower = %s\n" ..
				"\townshop = %s\n" ..
				"\ttester = %s",
				player, target,
				tostring(pdata.coins), table.concat(pdata.ec, ' '),
				table.concat(pdata.skins, ' '), table.concat(pdata.cskins, ' '),
				table.concat(pdata.powers, ' '), table.concat(pdata.powuse, ' '),
				tostring(pdata.cpower), tostring(pdata.ownshop), tostring(pdata:tester())
			)
			return true
		end
	
		pactions.default = true
		function actions.default(player, args)
			local target, pdata = args.target, args.pdata
			sendChatFmt("(before) %s.cskins = %s", player, target, table.concat(pdata.cskins, ' '))
			pdata:resetEquipped()
			savePlayerData(target)
			sendChatFmt("(default) %s.cskins = %s", player, target, table.concat(pdata.cskins, ' '))
		end
	
		function actions.ownshop(player)
			local pdata = players_file[player]
			if pdata then
				pdata.ownshop = not pdata.ownshop or nil
				savePlayerData(player)
				sendChatFmt("%s.ownshop = %s", player, player, tostring(pdata.ownshop))
			end
			return true
		end
	
		pactions.tester = true
		function actions.tester(player, args)
			local target, pdata = args.target, args.pdata
			pdata:setTester(not pdata:tester())
			sendChatFmt("%s.tester = %s", player, target, tostring(pdata:tester()))
		end
	
		function actions.new(player, args)
			if not shop_state.parsed then
				sendChatFmt("<r>Shop is not loaded yet", player)
				return true
			end
	
			if args._len < 3 then
				sendChatFmt("Usage: !%s %s [category] [image] ([scale] [x] [y] [shop_scale])", player, args[0], args[1])
				return true
			end
	
			local category = tonumber(args[2])
			if not category and args[2] then
				category = args[2]:lower()
				if category == "bigbox" then
					category = "bigBox"
				end
				category = table_find(shop_tabs, category)
			end
	
			category = category and math.floor(category)
			if not category or category < 1 or category > 9 or category == 8 then
				sendChatFmt("<r>Category must be 1-9 except 8", player)
				return true
			end
	
			local image = args[3]
			local testId = tfm.exec.addImage(image, "!1", 0, 0, "Tigrounette")
			if not testId then
				sendChatFmt("<r>Invalid image", player)
				return true
			end
	
			local skin = {
				tab = category,
				price = -1,
				hidden = true,
			}
	
			room_skins_last_id = room_skins_last_id + 1
			skin.id = room_skins_last_id
			room_skins[skin.id] = skin
	
			local objId = default_skins_by_cat[category]
			local scale = tonumber(args[4])
			local x = tonumber(args[5])
			local y = tonumber(args[6])
			local shopScale = tonumber(args[7]) or scale
	
			skin.so = objId
			skin.img = image
			skin.scale = scale
			skin.x = x
			skin.y = y
			skin.shop_scale = shopScale
	
			local tab = shop_items[category]
			tab._len = tab._len + 1
			table.insert(tab, 2, skin)
			sendChatFmt("<j>Room skin %s has been added to tab %s", player, skin.id, category)
	
			local pdata = players_file[player]
			pdata:setTester(true)
			pdata:equip(category, skin.id)
		end
	
		local key_fn = {
			img = tostring,
			price = tonumber,
			scale = tonumber,
			hidden = function(x) return x == "true" or x == "yes" or x == "1" end,
			shop_img = function(x) return x ~= "-" and x or nil end,
			shop_scale = tonumber,
			x = tonumber,
			y = tonumber,
			so = tonumber,
		}
		local key_list = {}
		for key in next, key_fn do
			key_list[#key_list + 1] = key
		end
		key_list = table_concat(key_list, ' ')
		function actions.edit(player, args)
			if not shop_state.parsed then
				sendChatFmt("<r>Shop is not loaded yet", player)
				return true
			end
	
			if args._len < 4 then
				sendChatFmt("Usage: !%s %s [id] [key] [value]", player, args[0], args[1])
				return true
			end
	
			local id = tonumber(args[2])
			local file_skin = file_skins[id]
			local skin = file_skin or room_skins[id]
			if not skin then
				if shop_skins[id] then
					sendChatFmt("<r>Cannot edit this skin", player)
				else
					sendChatFmt("<r>Skin not found", player)
				end
				return true
			end
	
			local key = args[3]:lower()
			local fn = key_fn[key]
			if not fn then
				sendChatFmt("<r>Invalid key, available keys: %s", player, key_list)
				return true
			end
	
			local value = args[4]
			skin[key] = fn(value)
	
			if file_skin then
				SplitRW.update(shop_state, skin, "shop")
			end
	
			sendChatFmt("skin_%s.%s = %s", player, id, key, tostring(skin[key]))
		end
	
		function actions.delete(player, args)
			if args._len < 2 then
				sendChatFmt("Usage: !%s %s [id]", player, args[0], args[1])
				return true
			end
	
			local id = tonumber(args[2])
			local skin = room_skins[id]
			if not skin then
				sendChatFmt("<r>Skin not found", player)
				return true
			end
	
			-- Remove from shop_items
			local tab = shop_items[skin.tab]
			if tab then
				for i=1, tab._len do
					if tab[i].id == id then
						table.remove(tab, i)
						tab._len = tab._len - 1
						break
					end
				end
			end
	
			room_skins[id] = nil
			sendChatFmt("skins[%s] = nil", player, id)
		end
	
		function actions.save(player, args)
			if not shop_state.parsed then
				sendChatFmt("<r>Shop is not loaded yet", player)
				return true
			end
	
			should_save = true
			sendChatFmt("Room skins will be saved soon", player)
		end
	
		function actions.preview(player, args)
			if not review_mode then
				sendChatFmt("<r>Only available in review mode", player)
				return true
			end
	
			if args._len < 2 then
				sendChatFmt("Usage: !%s %s [id] ([seconds] [x] [y])", player, args[0], args[1])
				return true
			end
	
			local id = tonumber(args[2])
			if not id then
				sendChatFmt("<r>Invalid id", player)
				return true
			end
	
			local time = (tonumber(args[3]) or 10) * 1000
			local skin = shop_skins[id] or file_skins[id] or room_skins[id]
			if not skin then
				sendChatFmt("<r>Skin not found", player)
				return true
			end
	
			local x, y = tonumber(args[4]), tonumber(args[5])
			if not x or not y then
				local pos = room.playerList[player]
				if not pos then return end
				x, y = x or pos.x, y or pos.y + 20
			end	
	
			spawnSkinObj2(time, nil, skin.id, skin.tab, x, y)
		end
	
		local inspect_kind = { shop = shop_skins, file = file_skins, room = room_skins }
		function actions.inspect(player, args)
			local id = tonumber(args[2])
			local kind = args[3] and args[3]:lower()
			local skin
			if kind then
				if inspect_kind[kind] then
					skin = inspect_kind[kind][id]
				else
					sendChatFmt("<r>Invalid kind, available: shop file room", player)
					return true
				end
			else
				skin = shop_skins[id] or file_skins[id] or room_skins[id]
			end
			if not skin then
				sendChatFmt("Skin not found", player)
				return true
			end
			sendChatFmt(
				"Skin %d\n" ..
				"\ttab = %s\n" ..
				"\timg = %s\n" ..
				"\tprice = %s\n" ..
				"\tscale = %s\n" ..
				"\thidden = %s\n" ..
				"\tshop_img = %s\n" ..
				"\tshop_scale = %s\n" ..
				"\tx = %s\n" ..
				"\ty = %s\n" ..
				"\tso = %s",
				player,
				tostring(skin.id),
				tostring(skin.tab),
				tostring(skin.img),
				tostring(skin.price),
				tostring(skin.scale),
				tostring(skin.hidden),
				tostring(skin.shop_img),
				tostring(skin.shop_scale),
				tostring(skin.x),
				tostring(skin.y),
				tostring(skin.so)
			)
			return true
		end
	
		function actions.list(player, args)
			local type = args[2] and args[2]:lower()
	
			if type and type ~= "shop" and type ~= "file" and type ~= "room" then
				sendChatFmt("<r>Invalid type, available: shop file room", player)
				return true
			end
	
			local list, count
	
			if not type or type == "shop" then
				list, count = {}, 0
				for id in next, shop_skins do
					count = 1 + count
					list[count] = id
				end
	
				sendChatFmt("Shop Skin list:", player)
				printList(list, 20, count, player)
			end
	
			if not type or type == "file" then
				list, count = {}, 0
				for id in next, file_skins do
					count = 1 + count
					list[count] = id
				end
	
				sendChatFmt("File Skin list:", player)
				printList(list, 20, count, player)
			end
	
			if not type or type == "room" then
				list, count = {}, 0
				for id in next, room_skins do
					count = 1 + count
					list[count] = id
				end
	
				sendChatFmt("Room Skin list:", player)
				printList(list, 20, count, player)
			end
	
			return true
		end
	
		pactions.equip = true
		function actions.equip(player, args)
			if args._len < 4 then
				sendChatFmt("Usage: !%s %s %s [tab] [id]", player, args[0], args[1], args[2])
				return true
			end
	
			local target, pdata = args.target, args.pdata
			local index = tonumber(args[3])
			local id = tonumber(args[4])
	
			if not index or not id then
				sendChatFmt("<r>Invalid tab or id", player)
				return true
			end
	
			if args.action == "unequip" then
				if not pdata:unequip(index, id) then
					sendChatFmt("<r>Invalid index", player)
					return true
				end
			else
				if args.action == "set" then
					pdata:setTester(true)
				end
	
				if not pdata:equip(index, id) then
					sendChatFmt("<r>Invalid index", player)
					return -- log anyway because tester mode is enabled
				end
			end
	
			if args.action ~= "set" then
				savePlayerData(target)
			end
	
			sendChatFmt("Done.", player)
		end
		pactions.unequip = true
		actions.unequip = actions.equip
		pactions.set = true
		actions.set = actions.equip
		
		pactions.add = true
		function actions.add(player, args)
			if args.action == "add" then
				if args._len < 3 then
					sendChatFmt("Usage: !%s %s %s [id]", player, args[0], args[1], args[2])
					return true
				end
			else
				if args._len < 4 then
					sendChatFmt("Usage: !%s %s %s [id] [use]", player, args[0], args[1], args[2])
					return true
				end
			end
	
			local target, pdata = args.target, args.pdata
			local id = tonumber(args[3])
			if not id then
				sendChatFmt("<r>Invalid id", player)
				return true
			end
	
			local powerUse
	
			if args.action == "addpower" then
				powerUse = tonumber(args[4])
	
				if not powerUse or powerUse < 0 then
					sendChatFmt("<r>Invalid power use", player)
					return true
				end
			end
	
			if not pdata:addItem(id, powerUse and 8, powerUse) then
				sendChatFmt("<r>Player already have the skin %s", player, id)
				return true
			end
	
			savePlayerData(target)
			sendChatFmt("Done.", player)
		end
		pactions.addpower = true
		actions.addpower = actions.add
	
		pactions.remove = true
		function actions.remove(player, args)
			if args._len < 4 then
				sendChatFmt("Usage: !%s %s %s [id] [tab]", player, args[0], args[1], args[2])
				return true
			end
	
			local target, pdata = args.target, args.pdata
			local id = tonumber(args[3])
	
			if not id then
				sendChatFmt("<r>Invalid id", player)
				return true
			end
	
			local tab = tonumber(args[4])
			if not tab then
				sendChatFmt("<r>Invalid tab", player)
				return true
			end
	
			if not pdata:removeItem(id, tab) then
				sendChatFmt("<r>Player doesn't have that skin", player)
				return true
			end
	
			savePlayerData(target)
			sendChatFmt("Done.", player)
		end
	
		local actions_list = {}
		for action in next, actions do
			actions_list[#actions_list + 1] = action
		end
		actions_list = table_concat(actions_list, ' ')
	
		newCmd({ name = {"skins", "coins"},
			rank = "admin",
			min_args = 1,
			fn = function(player, args, cmd)
				local action = args[1]:lower()
				local target = args[2]
	
				if not actions[action] then
					if args._len == 1 then
						if in_room[args[1]] then
							action = "show"
							target = args[1]
						end
					else
						action = args[2]:lower()
						target = args[1]
					end
				end
	
				if not actions[action] then
					return sendChatFmt("Invalid action. Available: %s", player, actions_list)
				end
	
				if pactions[action] then
					if not target then
						return sendChatFmt("<r>You must specify the target player.", player)
					end
	
					local pdata = players_file[target]
	
					if not in_room[target] or not pdata then
						return sendChatFmt("<r>%s is not here.", player, tostring(target))
					end
	
					args.target = target
					args.pdata = pdata
				end
	
				args.action = action
	
				if actions[action](player, args) then
					return
				end
	
				chatlogCmd(cmd, player, args)
			end
		})
	end
	--[[ End of file modes/parkour/shop.lua ]]--
	--[[ File modes/parkour/game.lua ]]--
	local min_save = 1
	local grace_period = 5000
	
	local check_position = 6
	local player_count = 0
	local prev_player_count = 0
	local victory_count = 0
	
	local enough_player_till
	local force_stats_count_debug = force_stats_count_debug
	local stats_room = tfm_mode ~= "village" and not is_tribe and submode ~= "smol"
	local stats_enabled = force_stats_count_debug
	
	local nohelp_room = string.find(room.lowerName, 'nohelp', 1, true) and true
	local disable_powers = nohelp_room
	
	local less_time = false
	local victory = {_last_level = {}}
	local online = {}
	local hidden = {}
	local bonusOffset = 0
	local players_level = {}
	local times = {
		map_start = 0,
		generated = {},
		checkpoint = {},
		movement = {}
	}
	local cp_img = {
		[true] = "17797d878fa.png", -- soulmate
		[false] = "17797d860b6.png", -- no soulmate
	}
	local no_help, ghost, golem = {}, {}, {}
	local activeEvents = {}
	local spec_mode = {}
	local checkpoints = {}
	review_mode = false
	local cp_available = {}
	local map_name
	local map_gravity = 10
	local cooldownMultiplier = 1
	
	local leaderboard, weekleaderboard, roomleaderboard, coinleaderboard = {}, {}, {}, {}
	local save_queue
	
	local death_count, skip_death_count = {}, {}
	local less_life_quest = {}
	
	local bans = {}
	
	local difficulty_color = { 'vp', 'j', 'ch2', 'ce', 'vi' }
	local AfkInterface
	local checkCooldown
	local bindKeyboard
	local showStats
	
	local lastOpenedMap
	local lastPlayerLeft
	local lastUniquePlayerCount = room.uniquePlayers
	
	-- anniversary on march 6
	local is_anniversary, is_before_anniversary, is_after_anniversary
	do
		local now = os.time()
		local date_current = os.date("*t", now / 1000)
	
		local function anniversaryTime(day)
			return os.time({ year=date_current.year, month=3, day=6+day, hour=0 })
		end
	
		local date_anniversary = os.date("*t", anniversaryTime(0) / 1000)
		local wday = date_anniversary.wday - 1
	
		if wday == 0 then
			wday = 7
		end
	
		local week_before = anniversaryTime(1 - wday - 7)
		local anniversary_week = anniversaryTime(1 - wday)
		local week_after = anniversaryTime(7 + 1 - wday)
		local week_after_end = anniversaryTime(7 + 1 - wday + 3)
	
		is_before_anniversary = now >= week_before and now < anniversary_week
		is_anniversary = now >= anniversary_week and now < week_after
		is_after_anniversary = now >= week_after and now < week_after_end
	end
	
	do
		local newGame = tfm.exec.newGame
		tfm.exec.newGame = function(code, reversed)
			code = tostring(code)
			lastOpenedMap = code:sub(1, 1) == '@' and code:sub(2) or code
			newGame(code, reversed)
		end
	
		if tfm_mode ~= 'village' then
			local respawnPlayer = tfm.exec.respawnPlayer
			tfm.exec.respawnPlayer = function(player)
				local info = room.playerList[player]
				if info and info.look:find('327;', 1, true) == 1 then
					tfm.exec.setPlayerLook(player, info.look:gsub('327;', '1;'))
					translatedChatMessage("bad_outfit", player)
				end
				return respawnPlayer(player)
			end
		end
	end
	
	local killPlayer
	do
		local kill = tfm.exec.killPlayer
		killPlayer = function(player, dont_count)
			if dont_count and not victory[player] then
				local p = room.playerList[player]
				if p and not p.isDead then
					skip_death_count[player] = true
				end
			end
	
			kill(player)
		end
	end
	
	local function changePlayerSize(name, size)
		size = tonumber(size)
		if name and size and victory[name] and size > 1 then
			size = 1
		end
		return tfm.exec.changePlayerSize(name, size)
	end
	
	local function updatePlayerCollision(player, allowGolem)
		if ghost[player] then
			tfm.exec.setPlayerCollision(player, 0)
		elseif golem[player] then
			tfm.exec.setPlayerCollision(player, -1, 1 + 512, 2 + 4 + 16 + 256)
		elseif allowGolem then
			tfm.exec.setPlayerCollision(player, -1, 1 + 256, 2 + 4 + 16 + 512)
		else
			-- default is 2 + 4 + 16
			tfm.exec.setPlayerCollision(player, 1)
		end
	end
	
	local function addCheckpointImage(player, x, y)
		if not x then
			local level = levels[ players_level[player] + 1 ]
			if not level then return end
			x, y = level.x, level.y
		end
	
		local data = room.playerList[player]
		local img = cp_img[data and data.spouseId and true or false]
		checkpoints[player] = tfm.exec.addImage(img, "!1", x - 15, y - 15, player)
	end
	
	local function updateStatsCount(left)
		-- force_stats_count_debug never changes
		if force_stats_count_debug then return end
	
		if stats_room and count_stats and not review_mode then
			if room.uniquePlayers >= min_save and player_count >= min_save then
				stats_enabled = true
				enough_player_till = nil -- no need for grace period anymore
			elseif enough_player_till then
				stats_enabled = true
			elseif left and stats_enabled then
				enough_player_till = os.time() + grace_period
			else
				stats_enabled = false
			end
		else
			stats_enabled = false
		end
	end
	
	local function rewardSkin(player, id)
		local skin = shop_skins[id] or file_skins[id]
		if not skin then return end
		local pdata = players_file[player]
		if not pdata or not pdata:addItem(id) then return end
		local power = shop_tabs[skin.tab]
		if not power then return end
		for _player in next, in_room do
			translatedChatMessage("unlocked_skin", _player, player, translatedMessage(power, _player))
		end
		return true
	end
	
	function showStats()
		-- Shows if stats count or not
	
		if not map_name then return end
	
		local text = stats_enabled and
			(
				enough_player_till and
				string.format(
					"<fc>Stats count for %ss",
					math.max(0, math.ceil((enough_player_till - os.time()) / 1000))
				) or
				"<v>Stats count"
			) or
			(
				review_mode and
				"<bv>Review Mode" or
				"<r>Stats don't count"
			)
		local colortag = difficulty_color[current_difficulty]
	
		ui.setMapName(string.format(
			"%s%s<g>   |   %s",
			map_name,
			inreview_map and ' - <bv>In-Review' or
			colortag and string.format(
				' - <%s>%s',
				colortag,
				('★'):rep(current_difficulty)
			)
			or '',
			text
		))
	end
	
	local function setSpecScore(player, current, mode)
		if mode == true then
			tfm.exec.setPlayerScore(player, 0, false)
		else -- nil or 2
			tfm.exec.setPlayerScore(player, players_level[player] or 1, false)
	
			if current == true then
				player_count = player_count + 1
	
				if victory[player] then
					victory_count = victory_count + 1
				end
	
				updateStatsCount()
			end
		end
	end
	
	local function enableSpecMode(player, mode)
		local current = spec_mode[player]
	
		mode = mode or nil
	
		if current == mode then return end
	
		spec_mode[player] = mode
	
		if mode then
			killPlayer(player, not times.generated[player])
			setSpecScore(player, current, mode)
	
			-- include in stats count
			if mode == 2 then return end
	
			player_count = player_count - 1
			if victory[player] then
				victory_count = victory_count - 1
			end
	
			updateStatsCount(true)
		else
			setSpecScore(player, current, mode)
	
			if (not levels) or (not players_level[player]) then return end
	
			local level = levels[ players_level[player] ]
	
			cp_available[player] = os.time() + 750
			tfm.exec.respawnPlayer(player)
			tfm.exec.movePlayer(player, level.x, level.y)
		end
	end
	
	local function checkBan(player, data, id)
		if not id then
			id = room.playerList[player]
			if not id or not in_room[player] then
				return
			end
			id = id.id
		end
	
		if data.banned and (data.banned == 2 or os.time() < data.banned) then
			bans[id] = data.lastsanction
	
			enableSpecMode(player, true)
	
			if data.banned == 2 then
				translatedChatMessage("permbanned", player)
			else
				local minutes = math.floor((data.banned - os.time()) / 1000 / 60)
				translatedChatMessage("tempbanned", player, minutes)
			end
		elseif bans[id] then
			if not data.lastsanction or bans[id] > data.lastsanction then
				enableSpecMode(player, true)
			else
				bans[id] = nil
				enableSpecMode(player, false)
				return
			end
		elseif id == 0 then
			enableSpecMode(player, true)
		else
			return
		end
	
		if AfkInterface.open[player] then
			AfkInterface:remove(player)
		end
	end
	
	local function checkTitleAndNextFieldValue(player, title, sumValue, _playerData, _playerID)
		local field = _playerData[title.field]
	
		if field < title.requirement then
			local newValue = field + sumValue
	
			if newValue >= title.requirement then
				system.giveEventGift(player, title.code)
	
				sendPacket("common", 9, _playerID .. "\000" .. player .. "\000" .. title.code)
			end
	
			return newValue
		else
			return field
		end
	end
	
	onEvent("NewPlayer", function(player, init)
		-- Auto kick duplicate souris accounts
		if player:sub(1, 1) == "*" then
			if not init and lastUniquePlayerCount == room.uniquePlayers then
				tfm.exec.kickPlayer(player)
			end
		end
		lastUniquePlayerCount = room.uniquePlayers
	
		ui.removeTextArea(987, nil)
		spec_mode[player] = nil
	
		player_count = player_count + 1
		actual_player_count = actual_player_count + 1
	
		if not room.isTribeHouse and actual_player_count > room.moduleMaxPlayers then
			sendPacket(
				"common",
				packets.rooms.lock_fixed,
				room.shortName .. "\000" ..
				actual_player_count .. "\000" ..
				room.moduleMaxPlayers .. "\000" ..
				(lastPlayerLeft or "-") .. "\000" ..
				player
			)
			tfm.exec.setRoomMaxPlayers(room.moduleMaxPlayers)
		end
	
		cp_available[player] = 0
		times.movement[player] = os.time()
	
		for key = 0, 3 do
			bindKeyboard(player, key, true, true)
			if key == 3 then
				bindKeyboard(player, key, false, true)
			end
		end
	
		if levels and player:sub(1, 1) ~= "*" then
			tfm.exec.respawnPlayer(player)
	
			if victory[player] then
				victory_count = victory_count + 1
			end
	
			local level
			if players_level[player] then
				level = levels[ players_level[player] ]
				if level then
					tfm.exec.movePlayer(player, level.x, level.y)
				end
			else
				level = levels[1]
				players_level[player] = 1
				tfm.exec.movePlayer(player, levels[1].x, levels[1].y)
			end
	
			changePlayerSize(player, level.size)
			tfm.exec.setPlayerScore(player, players_level[player], false)
	
			if level.cheese then
				tfm.exec.giveCheese(player)
			elseif level.uncheese then
				tfm.exec.removeCheese(player)
			end
	
			local next_level = levels[ players_level[player] + 1 ]
	
			if next_level then
				addCheckpointImage(player, next_level.x, next_level.y)
				tfm.exec.addBonus(0, next_level.x, next_level.y, bonusOffset + players_level[player] + 1, 0, false, player)
			end
		end
	
		updateStatsCount()
		showStats()
	end)
	
	onEvent("Keyboard", function(player, key)
		if key >= 0 and key <= 2 then
			local now = os.time()
			if players_level[player] == 1 and not times.generated[player] then
				times.generated[player] = now
				times.checkpoint[player] = now
			end
			times.movement[player] = now
	
			if AfkInterface.open[player] then
				enableSpecMode(player, false)
				AfkInterface:remove(player)
			end
		end
	end)
	
	onEvent("PlayerLeft", function(player)
		lastUniquePlayerCount = room.uniquePlayers
	
		if smol_completions then
			smol_completions[player] = nil
		end
	
		if smol_completions and smol_completions._maxName == player then
			smol_completions._max = 0
			smol_completions._maxName = nil
	
			for name, score in next, smol_completions do
				if name ~= '_maxName' and score > smol_completions._max then
					smol_completions._max = score
					smol_completions._maxName = name
				end
			end
	
			if smol_completions._maxName then
				translatedChatMessage("smol_best", nil, smol_completions._maxName, smol_completions._max)
			end
		end
	
		players_file[player] = nil
		times.movement[player] = nil
		lastPlayerLeft = player
		actual_player_count = actual_player_count - 1
	
		local mode = spec_mode[player]
		spec_mode[player] = nil
	
		if mode == true then return end
	
		player_count = player_count - 1
	
		if victory[player] then
			victory_count = victory_count - 1
		end
	
		updateStatsCount(true)
	end)
	
	onEvent("PlayerDied", function(player)
		if not victory[player] then
			if not skip_death_count[player] and times.generated[player] then
				local new_count = 1 + (death_count[player] or 0)
				local life = less_life_quest[player]
	
				if life then
					for i=1, #life do
						if life[i] == new_count then
							translatedChatMessage("quest_life_over", player, new_count)
	
							if i == #life then
								less_life_quest[player] = nil
							end
	
							break
						end
					end
				end
	
				death_count[player] = new_count
			end
	
			skip_death_count[player] = false
		end
	
		local info = room.playerList[player]
	
		if not info then return end
		if bans[info.id] then return end
		if (not levels) or (not players_level[player]) then return end
	
		local level = levels[ players_level[player] ]
		tfm.exec.linkMice(player, player, false)
	
		if not spec_mode[player] then
			cp_available[player] = os.time() + 750
			tfm.exec.respawnPlayer(player)
			if level then
				tfm.exec.movePlayer(player, level.x, level.y)
			end
		end
	end)
	
	onEvent("PlayerWon", function(player, time, reltime)
		if not levels then return end
	
		local info = room.playerList[player]
		if not info or bans[info.id] or victory[player] then return end
	
		local file = players_file[player]
		if not file then return end
	
		if time and time < 3000 then return end
	
		eventPlayerCompleted(player, info, file)
	end)
	
	onEvent("PlayerCompleted", function(player, info, file)
		if smol_completions and player:sub(1, 1) ~= "*" then
			smol_completions[player] = 1 + (smol_completions[player] or 0)
	
			if smol_completions[player] > smol_completions._max then
				smol_completions._max = smol_completions[player]
	
				if smol_completions._maxName ~= player then
					smol_completions._maxName = player
					translatedChatMessage("smol_best", nil, player, smol_completions._max)
				end
			end
		end
	
		victory_count = victory_count + 1
		victory._last_level[player] = false
		tfm.exec.linkMice(player, player, false)
	
		if victory_count == player_count and not less_time then
			tfm.exec.setGameTime(5)
			less_time = true
			return
		end
	end)
	
	onEvent("PlayerRespawn", function(player)
		cp_available[player] = os.time() + 750
	
		if not room.playerList[player] then return end
		if bans[room.playerList[player].id] then return tfm.exec.killPlayer(player) end
		if (not levels) or (not players_level[player]) then return end
	
		tfm.exec.linkMice(player, player, false)
		updatePlayerCollision(player)
	
		local level = levels[ players_level[player] ]
		if not level then return end
		tfm.exec.movePlayer(player, level.x, level.y)
	
		if level.cheese then
			tfm.exec.giveCheese(player)
		elseif level.uncheese then
			tfm.exec.removeCheese(player)
		end
	end)
	
	onEvent("NewGame", function()
		tfm.exec.disablePhysicalConsumables(true)
		tfm.exec.disableMinimalistMode(true)
	
		death_count, skip_death_count = {}, {}
		roomleaderboard = {}
		check_position = 6
		victory_count = 0
		victory = {_last_level = {}}
		players_level = {}
		times.generated = {}
		times.map_start = os.time()
		bonusOffset = bonusOffset == 0 and 500 or 0
	
	  local info = room.xmlMapInfo
	  local xml = info and info.xml
	  local code = tostring(room.currentMap)
	  local smolified = info and info.author == '#Module'
		local original_author = xml and xml:match('%s+PKAUTHOR="(.-)"%s*')
	
		if original_author and original_author ~= '#Module' then
			info.author = original_author:gsub('<', ''):gsub('&', '')
		end
	
	  code = code:sub(1, 1) == '@' and code:sub(2) or code
	
	  -- xmlMapInfo doesn't reset if the map doesn't have an xml
	  if xml and tostring(info.mapCode) == code and not smolified then
			map_name = ("<J>%s <BL>- %s"):format(info.author:gsub('#0000$', ''), room.currentMap)
			map_gravity = tonumber(xml:match('G=".-,(.-)"')) or 10
		end
	
		-- prevent /np abuse
		if code ~= lastOpenedMap then
			count_stats = false
		end
	
		less_time = false
	
		local start_x, start_y
		if levels then
			start_x, start_y = levels[2].x, levels[2].y
			tfm.exec.addBonus(0, start_x, start_y, bonusOffset + 2, 0, false)
	
			for player in next, in_room do
				if checkpoints[player] then
					tfm.exec.removeImage(checkpoints[player])
				end
				addCheckpointImage(player, start_x, start_y)
			end
	
			local size = levels[1].size
			for player in next, in_room do
				players_level[player] = 1
				changePlayerSize(player, size)
				if spec_mode[player] ~= true then
					tfm.exec.setPlayerScore(player, 1, false)
				end
				tfm.exec.linkMice(player, player, false)
				tfm.exec.movePlayer(player, levels[1].x, levels[1].y)
	
				if levels[1].cheese then
					tfm.exec.giveCheese(player)
				elseif levels[1].uncheese then
					tfm.exec.removeCheese(player)
				end
			end
		end
	
		for player in next, spec_mode do
			killPlayer(player, true)
		end
	
		updateStatsCount()
		showStats()
	end)
	
	onEvent("Loop", function()
		if not levels then return end
	
		if prev_player_count ~= player_count then
			if player_count == victory_count and not less_time then
				tfm.exec.setGameTime(5)
				less_time = true
			end
	
			if player_count < min_save then
				local required = 4 - player_count
				local to_remove = {}
	
				for name in next, AfkInterface.open do
					enableSpecMode(name, false)
					to_remove[required] = name
					required = required - 1
	
					if required == 0 then break end
				end
	
				for i=1, #to_remove do
					AfkInterface:remove(to_remove[i])
				end
	
				updateStatsCount()
			end
	
			if not enough_player_till then
				showStats()
			end
	
			prev_player_count = player_count
		end
	
		if enough_player_till then
			if os.time() > enough_player_till then
				enough_player_till = nil
				updateStatsCount()
			end
	
			showStats()
		end
	
		if check_position > 0 then
			check_position = check_position - 1
		else
			for player, to_give in next, victory._last_level do
				if not victory[player] and to_give then
					eventPlayerWon(player)
				end
			end
	
			local now = os.time()
			local info
			for player in next, in_room do
				info = room.playerList[player]
				if info then
					if spec_mode[player] or bans[info.id] then
						killPlayer(player, not times.generated[player])
					elseif (player_count > 4
							and not review_mode
							and not victory[player]
							and now >= times.movement[player] + 120000) then -- 2 mins afk
						enableSpecMode(player, true)
						AfkInterface:show(player)
					end
				end
			end
		end
	end)
	
	onEvent("PlayerBonusGrabbed", function(player, bonus)
		if not levels then return end
		local checkpointIndex = bonus - bonusOffset
		local level = levels[checkpointIndex]
		if not level then return end
		if not players_level[player] then return end
		if checkpointIndex ~= players_level[player] + 1 then return end
		if os.time() < cp_available[player] then return tfm.exec.addBonus(0, level.x, level.y, bonus, 0, false, player) end
	
		local taken = (os.time() - (times.checkpoint[player] or times.map_start)) / 1000
		times.checkpoint[player] = os.time()
		players_level[player] = checkpointIndex
	
		if level.size ~= levels[ checkpointIndex - 1 ].size then
			-- need to change the size
			changePlayerSize(player, level.size)
		end
	
		if level.cheese then
			tfm.exec.giveCheese(player)
		elseif level.uncheese then
			tfm.exec.removeCheese(player)
		end
	
		if not victory[player] then
			tfm.exec.setPlayerScore(player, checkpointIndex, false)
		end
		tfm.exec.removeImage(checkpoints[player])
		tfm.exec.linkMice(player, player, false)
	
		if checkpointIndex == #levels then
			translatedChatMessage("reached_level", player, checkpointIndex-1, taken)
			if not victory[player] then -- !cp
				victory._last_level[player] = true
				tfm.exec.giveCheese(player)
				tfm.exec.playerVictory(player)
				tfm.exec.respawnPlayer(player)
				tfm.exec.movePlayer(player, level.x, level.y)
				return
			end
		else
			translatedChatMessage("reached_level", player, checkpointIndex-1, taken)
	
			local next_level = levels[checkpointIndex + 1]
			addCheckpointImage(player, next_level.x, next_level.y)
	
			tfm.exec.addBonus(0, next_level.x, next_level.y, bonus + 1, 0, false, player)
		end
	
		if level.stop then
			tfm.exec.movePlayer(player, 0, 0, true, 1, 1, false)
			killPlayer(player, true)
		end
	end)
	
	newCmd({ name = "review",
		fn = function(player, args)
			local tribe_cond = is_tribe and room.playerList[player].tribeName == string.sub(room.name, 3)
			local normal_cond = (perms[player] and
								perms[player].enable_review and
								(string.find(room.lowerName, "review") or
								ranks.admin[player]))
			if not tribe_cond and not normal_cond then
				return tfm.exec.chatMessage("<v>[#] <r>You can't toggle review mode in this room.", player)
			end
	
			if review_mode and disable_powers then
				disable_powers = false
				translatedChatMessage("powers_enabled")
			end
	
			count_stats = false
			review_mode = not review_mode
			cooldownMultiplier = 1
	
			if review_mode then
				translatedChatMessage("review_enabled")
			else
				translatedChatMessage("review_disabled")
				tfm.exec.setRoomMaxPlayers(room_max_players)
				tfm.exec.chatMessage("<v>[#] <d>Room limit is restored to " .. room_max_players, player)
			end
	
			updateStatsCount()
			showStats()
			chatlogCmd(cmd, player, args, ranks.mapper)
		end })
	
	newCmd({ name = "cp",
		fn = function(player, args)
			if not levels then return end
			local checkpoint = tonumber(args[1])
			if not checkpoint then
				if players_level[args[1]] then
					checkpoint = players_level[args[1]]
				else
					return translatedChatMessage("invalid_syntax", player)
				end
			end
	
			if checkpoint == 0 then
				checkpoint = #levels
			end
			
			if checkpoint < 0 and checkpoint >= #levels*-1 then
				checkpoint = #levels + checkpoint 
			end
	
			if not levels[checkpoint] then return end
	
			if not review_mode then
				if not victory[player] then return end
			end
			if not players_level[player] then return end
	
			tfm.exec.removeBonus(players_level[player] + 1, player)
			cp_available[player] = os.time() + 750
			players_level[player] = checkpoint
			changePlayerSize(player, levels[checkpoint].size)
			times.checkpoint[player] = os.time()
			tfm.exec.killPlayer(player)
			if not victory[player] then
				tfm.exec.setPlayerScore(player, checkpoint, false)
			end
	
			if levels[checkpoint].cheese then
				tfm.exec.giveCheese(player)
			elseif levels[checkpoint].uncheese then
				tfm.exec.removeCheese(player)
			end
	
			local next_level = levels[checkpoint + 1]
			if checkpoints[player] then
				tfm.exec.removeImage(checkpoints[player])
			end
			if next_level then
				addCheckpointImage(player, next_level.x, next_level.y)
				tfm.exec.addBonus(0, next_level.x, next_level.y, bonusOffset + checkpoint + 1, 0, false, player)
			else
				victory._last_level[player] = true
			end
		end })
	
	newCmd({ name = "counts",
		rank = "mod",
		fn = function(player, args, cmd)
			sendChatFmt("victory: %s\nplaying: %s\ntotal: %s\nunique: %s", player, victory_count, player_count, actual_player_count, room.uniquePlayers)
		end })
	
	newCmd({ name = "spec",
		perm = "spectate",
		fn = function(player, args, cmd)
			local target = args[1]
	
			if target and target ~= "-1" then
				if not perms[player].set_spectate and not review_mode then return end
				if not in_room[target] or not players_file[target] then
					return sendChatFmt("<r>Player is not here.", player)
				end
	
				enableSpecMode(target, not spec_mode[target])
				chatlogCmd(cmd, player, args, ranks.mapper)
				logCmd(cmd, player, args)
			else
				local mode = target == "-1" or not spec_mode[player] and 2
				enableSpecMode(player, mode)
	
				if players_file[player] then
					players_file[player].spec = mode
					savePlayerData(player)
				end
			end
		end })
	
	newCmd({ name = "time",
		min_args = 1,
		fn = function(player, args, cmd)
			if not perms[player] then return end
			if not perms[player].set_map_time then
				if perms[player].set_map_time_review then
					if not review_mode then
						return tfm.exec.chatMessage("<v>[#] <r>You can only change the map time with review mode enabled.", player)
					end
				else return end
			end
	
			local time = tonumber(args[1])
			if not time then
				return translatedChatMessage("invalid_syntax", player)
			end
	
			tfm.exec.setGameTime(time)
			chatlogCmd(cmd, player, args, ranks.mapper)
		end })
	
	newCmd({ name = "redo",
		fn = function(player, args)
			if not review_mode then return end
			if not players_level[player] then return end
	
			tfm.exec.removeBonus(players_level[player] + 1, player)
			cp_available[player] = os.time() + 750
			players_level[player] = 1
			changePlayerSize(player, levels[1].size)
			times.generated[player] = nil
			times.checkpoint[player] = nil
	
			if victory[player] then
				victory[player] = nil
				victory_count = victory_count - 1
			end
	
			tfm.exec.setPlayerScore(player, 1, false)
			tfm.exec.killPlayer(player)
			tfm.exec.respawnPlayer(player)
	
			if levels[1].cheese then
				tfm.exec.giveCheese(player)
			elseif levels[1].uncheese then
				tfm.exec.removeCheese(player)
			end
	
			local x, y = levels[2].x, levels[2].y
			if checkpoints[player] then
				tfm.exec.removeImage(checkpoints[player])
			end
			addCheckpointImage(player, x, y)
			tfm.exec.addBonus(0, x, y, bonusOffset + 2, 0, false, player)
		end })
	
	newCmd({ name = "leader",
		fn = function(player)
			if smol_completions and smol_completions._maxName then
				sendChatFmt("<d>Room leader is %s with %s maps.", player, smol_completions._maxName, smol_completions._max)
			else
				sendChatFmt("<d>There is no room leader.", player)
			end
		end })
	
	newCmd({ name = "info",
		fn = function(player, args, cmd)
			local features = {}
	
			for feature in next, map_features do
				features[1 + #features] = feature
			end
	
			sendChatFmt(
				"<BV>%s\nDiff: %s\nFeatures: %s",
				player,
				tostring(map_name),
				current_difficulty,
				table.concat(features, ' ')
			)
		end })
	
	onEvent("PlayerDataParsed", function(player, data)
		local spec = data.spec
	
		if spec then
			enableSpecMode(player, spec)
			tfm.exec.chatMessage("<v>[#] <d>Your spec mode has been carried to this room since it's enabled.", player)
		end
	
		checkBan(player, data)
	end)
	
	onEvent("PlayerDataUpdated", function(player, data)
		checkBan(player, data)
	end)
	
	onEvent("GameStart", function()
		tfm.exec.disablePhysicalConsumables(true)
		tfm.exec.setRoomMaxPlayers(room_max_players)
		tfm.exec.setRoomPassword("")
		tfm.exec.disableAutoScore(true)
	end)
	--[[ End of file modes/parkour/game.lua ]]--
	--[[ File modes/parkour/files.lua ]]--
	local WEEKLY_RESET_INIT = 1722204000000
	local last_weekly_reset_ts
	local player_ranks
	local no_powers
	local unbind
	local bindNecessary
	local NewBadgeInterface
	local Quests, Milestones
	
	local badges, titles
	
	local dont_parse_data = {}
	
	local files = {
		init = 17, -- ranks, maps, maps2, maps3, maps4, maps5, map_polls
		leaderboard = 77, -- ranking, weekly
		sanction = 63, -- sanction
		shop = 54, -- shop
		npc = 51, -- npc, xml
	}
	local scheduleFile
	
	do
	local settings_length = 9
	
	local file_queue = { files.init, files.shop, files.leaderboard, files.sanction }
	local file_schedule
	local total_files = #file_queue
	local file_index = 1
	local next_file_load
	
	function scheduleFile(name)
		if not files[name] then return end
		if file_schedule then
			file_schedule[name] = true
		else
			file_schedule = {[name] = true}
		end
		return true
	end
	
	badges = { -- badge id, small image, big image
		[1] = { -- former staff
			{ 1, "1745f43783e.png", "1745f432e33.png"},
		},
		[2] = { -- leaderboard
			{ 2, "17435b0098c.png", "1745a88ffce.png"}, -- 1
			{ 3, "17435b03030.png", "1745a892d25.png"}, -- 2
			{ 4, "17435b06052.png", "1745a89eb17.png"}, -- 3
			{ 5, "17435af7df1.png", "1745a89bc52.png"}, -- 4
			{ 6, "17435afd7c2.png", "1745a899776.png"}, -- 5
		},
		[3] = { -- weekly podium
			{ 7, "1745a660504.png", "1745a6bfa2c.png"},
		},
		[4] = { -- hour records
			{ 8, "1745a5547a9.png", "1745afa8577.png"}, -- 30
			{ 9, "1745a53f4c9.png", "1745afac029.png"}, -- 35
			{10, "1745a5506b3.png", "1745afaf043.png"}, -- 40
			{11, "1745a54a1e3.png", "1745afb4333.png"}, -- 45
			{12, "1745a541bdd.png", "1745afc2c32.png"}, -- 50
			{13, "1745a54869e.png", "1745afc5c2e.png"}, -- 55
			{14, "img@19fbafba2e9", "img@19fbafb9def"}, -- 60
			{15, "img@19fbafbacec", "img@19fbafba7b4"}, -- 65
			{16, "img@19fbafbbcac", "img@19fbafbb1ce"}, -- 70
		},
		[5] = { -- discord
			-- filePriority = true, -- always takes the value from the file
	
			{17, "1746ef93af1.png", "1746ef8f813.png"},
		},
		[6] = { -- records
			-- filePriority = true,
	
			{18, "1755b8540b8.png", "1755b851704.png"}, -- 1
			{19, "1755b858a36.png", "1755b85628e.png"}, -- 5
			{20, "1755b85f345.png", "1755b85cc7e.png"}, -- 10
			{21, "1755b865284.png", "1755b861ef0.png"}, -- 15
			{22, "1755baac7c8.png", "1755baa9e31.png"}, -- 20
			{23, "1755bab889c.png", "1755bab5995.png"}, -- 25
			{24, "1755babf3c0.png", "1755babbd2d.png"}, -- 30
			{25, "1755bac4ab9.png", "1755bac1ed3.png"}, -- 35
			{26, "1755bacbdd6.png", "1755bac996d.png"}, -- 40
			{27, "img@19fbaf8e63a", "img@19fbaf51523"}, -- 45
			{28, "img@19fbaf8d35c", "img@19fbaf51cbd"}, -- 50
			{29, "img@19fbaf8dacf", "img@19fbaf521e0"}, -- 55
			{30, "img@19fbaf8dfab", "img@19fbaf526c6"}, -- 60
		},
		[7] = { -- Lemonade Event
			{31, "img@197eae1e011", "img@197eae1cec8"},
		},
		[8] = { -- Halloween Event
			{32, "img@19a0404cea1", "img@19a04047b46"},
		},
	}
	titles = {
		piglet = {
			code = "T_496",
			requirement = 6000,
			field = "tc" -- map count
		},
		checkpoint = {
			code = "T_497",
			requirement = 3000,
			field = "cc" -- checkpoint count
		},
		press_m = {
			code = "T_498",
			requirement = 1500,
			field = "tc"
		}
	}
	
	local pdataFunctions = {}
	pdataFunctions.__index = pdataFunctions
	
	local data_migrations = {
		["0.0"] = function(player, data)
			data.parkour = data.modules.parkour
			data.drawbattle = data.modules.drawbattle
	
			data.modules = nil
	
			data.parkour.v = "0.1" -- version
			data.parkour.c = data.parkour.cm -- completed maps
	
			data.parkour.cm = nil
		end,
		["0.1"] = function(player, data)
			data.parkour.v = "0.2"
			data.parkour.ckpart = 1 -- particles for checkpoints (1 -> true, 0 -> false)
			data.parkour.mort = 1 -- /mort hotkey
			data.parkour.pcool = 1 -- power cooldowns
			data.parkour.pbut = 1 -- powers button
			data.parkour.keyboard = (room.playerList[player] or room).community == "fr" and 0 or 1 -- 1 -> qwerty, 0 -> azerty
		end,
		["0.2"] = function(player, data)
			data.parkour.v = "0.3"
			data.parkour.killed = 0
		end,
		["0.3"] = function(player, data)
			data.parkour.v = "0.4"
			data.parkour.hbut = 1 -- help button
	
			data.parkour.congrats = 1 -- congratulations message
		end,
	
		["0.4"] = function(player, data)
	
	
			data.parkour.v = "0.5"
			data.parkour.troll = 0
		end,
		["0.5"] = function(player, data)
			data.parkour.v = "0.6"
			data.parkour.week_c = 0 -- completed maps this week
			data.parkour.week_r = last_weekly_reset_ts -- last week reset
			data.parkour.hour_c = 0 -- completed maps this hour
			data.parkour.hour_r = os.time() + 60 * 60 * 1000 -- next hour reset
			data.parkour.help = 0 -- doesn't want help?
		end,
		["0.6"] = function(player, data)
			data.parkour.v = "0.7"
			data.parkour.keys = {}
			data.parkour.badges = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
		end,
		["0.7"] = function(player, data)
			data.parkour.v = "0.8"
			data.parkour.badges[13] = 0
			data.parkour.badges[14] = 0
		end,
		["0.8"] = function(player, data)
			data.parkour.v = "0.9"
	
			local old_badges = data.parkour.badges
			local new_badges = {0, 0, 0, 0, 0, 0}
	
			local limit
			for i = 1, 5 do
				if i == 2 then
					limit = 5
				elseif i == 4 then
					limit = 6
				else
					limit = 1
				end
	
				for j = limit, 1, -1 do
					if old_badges[ badges[i][j][1] ] == 1 then
						new_badges[i] = j
						break
					end
				end
			end
	
			data.parkour.badges = new_badges
		end,
		["0.9"] = function(player, data)
			data.v = 0 -- better
	
			data.c = data.parkour.c -- completed maps
			data.killed = data.parkour.killed -- sanction end
			data.kill = data.parkour.troll -- last sanction duration
			data.keys = data.parkour.keys -- power keys
			data.week = {data.parkour.week_c, data.parkour.week_r} -- maps this week
			data.hour_r = os.time()
			data.hour = {} -- maps in the last hour
			data.badges = data.parkour.badges -- badges
			data.settings = {
				data.parkour.ckpart, -- particle checkpoints (1) or flags (0)
				data.parkour.mort, -- M (1) or DEL (0) or /mort
				data.parkour.pcool, -- show power cooldowns
				data.parkour.pbut, -- show powers button
				data.parkour.keyboard, -- qwerty (1) or azerty (0)
				data.parkour.hbut, -- show help button
				data.parkour.congrats, -- show congratulations messages
				data.parkour.help -- show no help line
			}
			-- data.commu = "en"
			-- data.room = "en-#parkour1"
			-- data.langue = "en"
			-- data.spec = nil
			-- data.banned = nil
			-- data.private_maps = nil
			-- data.hidden = nil
	
			data.parkour = nil
			data.drawbattle = nil
		end,
		[0] = function(player, data)
			data.v = 1
	
			data.report = true
			-- data.namecolor = nil
		end,
		[1] = function(player, data)
			data.v = 2
	
			for index = 1, 8 do
				if not data.settings[index] then
					if index == 5 then -- keyboard
						data.settings[index] = (room.playerList[player] or room).community == "fr" and 0 or 1
					elseif index >= 1 and index <= 7 then
						data.settings[index] = 1
					else
						data.settings[index] = 0
					end
				end
			end
		end,
		[2] = function(player, data)
			data.v = 3
	
			data.tc = 0 -- map counter for titles
			data.cc = 0 -- checkpoint counter for titles
		end,
		[3] = function(player, data)
			data.v = 4
	
			data.settings[2] = (data.settings[2] == 1 and 77 or 46)
		end,
		[4] = function(player, data)
			data.v = 5
	
			data.bancount = 0
			data.lastsanction = nil
			data.bannedby = nil
			--data.playerid = tfm.get.room.playerList[player].id
		end,
		[5] = function(player, data)
			data.v = 6
	
			data.coins = math.floor(data.c * 0.10)
			data.skins = { ["1"] = 1, ["2"] = 1, ["7"] = 1, ["28"] = 1, ["46"] = 1 }
	
			-- small box, big box, trampoline, balloon, choco, cloud, rip
			data.cskins = { 1, 2, 7, 28, 46 }
		end,
		[6] = function(player, data)
			data.v = 7
			data.quests = {}
			--data.killedby
		end,
		[7] = function(player, data)
			data.v = 8
			data.namecolor = nil
			data.settings[4] = 1
			data.settings[6] = 1
	
			local skins = {}
	
			for key in next, data.skins do
				if not default_skins[tonumber(key)] then
					skins[1 + #skins] = tonumber(key)
				end
			end
	
			data.skins = skins
			--data.gifts = nil
		end,
		[8] = function(player, data)
			data.v = 9
			data.cskins[6] = 57
			data.cskins[7] = 90
		end,
		[9] = function(player, data)
			data.v = 10
			data.cskins[8] = 1
			data.powers = {}
		end,
		[10] = function(player, data)
			data.v = 11
			data.cskins[9] = 34
			--data.ownshop = nil
			--data.claim = nil
		end,
		[11] = function(player, data)
			data.v = 12
			data.cpower = data.cskins[8] -- currently equipped shop power
	
			-- reset equipped skins
			data.cskins = {}
			data.cslen = {0,0,0,0,0,0,0,0,0}
	
			local powers = data.powers
			local powuse = {}
	
			for i=1, #powers do
				powuse[i] = math.floor(((powers[i] * 100) % 100) + 0.5)
				powers[i] = math.floor(powers[i])
			end
	
			data.powuse = powuse
			data.ec = {data.gifts or 0} -- event coins
			data.ec[1] = data.ec[1] % 30 -- subtract gifts "spent"
			if data.ec[1] == 0 then data.ec[1] = nil end
			data.gifts = nil
	
			-- migrate skin ids
			local migrate_id
			for i=1, #data.skins do
				migrate_id = shop_migrate_ids[tostring(data.skins[i])]
				if migrate_id then
					data.skins[i] = migrate_id
				end
			end
		end,
		[12] = function(player, data)
			data.v = 13
	
			local old_quests = data.quests
			local new_quests = {
				0, -- daily skip ts
				0, -- weekly skip ts
				0, -- daily streak ts
				0, -- weekly streak ts
				0, -- daily completions
				0, -- weekly completions
				0, -- daily streak
				0, -- weekly streak
			}
			local quest, offset
	
			for i=1, 8 do
				quest = old_quests and old_quests[i]
				offset = 8 + 5 * (i - 1)
	
				if quest then
					new_quests[1 + offset] = quest.id -- quest type/id
					new_quests[2 + offset] = quest.ts or 0 -- completion timestamp
					new_quests[3 + offset] = quest.tg -- target
					new_quests[4 + offset] = quest.pg -- current progress
					new_quests[5 + offset] = quest.pr or 0 -- extra (e.g. power id)
	
					if quest.skp then
						new_quests[i > 4 and 2 or 1] = quest.skp
					end
				else
					new_quests[1 + offset] = 0
					new_quests[2 + offset] = 0
					new_quests[3 + offset] = 0
					new_quests[4 + offset] = 0
					new_quests[5 + offset] = 0
				end
			end
	
			data.quests = new_quests
			data.dc = { 0, 0, 0, 0, 0 } -- completions for each diff
		end,
		[13] = function(player, data)
			data.v = 14
	
			-- refund items at their previous prices
			local potion = shop_currencies.halloween_potion
			local skin
			for id=2014, 2017 do
				skin = shop_skins[id]
				if pdataFunctions.removeItem(data, id, skin.tab) then
					pdataFunctions.updateItem(data, potion.id, 0, 10)
				end
			end
		end,
	}
	
	do
		local _cache = {
			powers = newSessionTable(players_file),
			skins = newSessionTable(players_file),
			cskins = newSessionTable(players_file),
		}
		local testskins = newSessionTable(players_file)
	
		local function refreshCache(file, key, start)
			local cache = start and _cache[key][file]
	
			if not cache then
				-- requests partial refresh & cache doesn't exist, no need for refresh
				if start then
					return
				end
	
				cache = {}
				start = 1
				_cache[key][file] = cache
			end
	
			local list = file[key]
			for i=start, #list do
				cache[list[i]] = i
			end
	
			return cache
		end
	
		local function removeCachedIndex(file, key, index)
			local cache = _cache[key][file]
			local list = file[key]
	
			if cache then
				cache[list[index]] = nil
			end
	
			table.remove(list, index)
			refreshCache(file, key, index)
		end
	
		local currency_price = {}
		local event_run, event_run_ready
	
		for _, currency in next, shop_currencies do
			currency_price[currency.id] = currency.price or 0
		end
	
		-- events that use ec currencies set `ev` on their own table: the date they end (yymmdd)
		-- returns the running one, nil if none
		local function getEventRun()
			if event_run_ready then
				return event_run
			end
	
			event_run_ready = true
	
			for _, evt in next, activeEvents do
				if evt.ev and (not event_run or evt.ev < event_run) then
					event_run = evt.ev -- smallest wins so it's stable if several are forced on
				end
			end
	
			return event_run
		end
	
		-- converts all ec into coins when the stored run is missing or has ended
		-- returns the amount of coins given, nil if the stored run is still valid
		function pdataFunctions.syncEventRun(file)
			local run = getEventRun()
			local ev = file.ev
	
			if ev then
				if ev == run then
					return
				end
	
				-- stored run is still going, this room is just older than it
				-- (started before the event began), so don't touch anything
				local today = tonumber(os.date("%Y")) % 100 * 10000
					+ tonumber(os.date("%m")) * 100
					+ tonumber(os.date("%d"))
	
				if ev >= today then
					return
				end
			end
	
			local coins = 0
			for id=1, #file.ec do
				coins = coins + (file.ec[id] or 0) * (currency_price[id] or 0)
			end
	
			if #file.ec > 0 then
				file.ec = {}
			end
			file.ev = run
			file.coins = file.coins + coins
	
			return coins
		end
	
		function pdataFunctions.tester(file)
			return testskins[file] and true or false
		end
	
		function pdataFunctions.setTester(file, state)
			if state then
				if not testskins[file] then
					testskins[file] = {}
				end
			else
				testskins[file] = nil
			end
		end
	
		-- category can be nil, 8 or 0
		function pdataFunctions.findItem(file, id, category)
			if category == 0 then
				if not file.ec[id] or file.ec[id] <= 0 then
					return nil, "ec"
				end
				return id, "ec"
			end
	
			local power = category == 8
			local key = power and "powers" or "skins"
			if power and id == 1 or not power and default_skins[id] or file.ownshop or testskins[file] then
				return 0, key
			end
	
			local cache = _cache[key][file] or refreshCache(file, key)
			if cache[id] or power then
				return cache[id], key
			end
	
			key = "cskins"
			cache = _cache[key][file] or refreshCache(file, key)
			return cache[id], key
		end
	
		function pdataFunctions.addItem(file, id, category, amount)
			if file:findItem(id, category) then
				return
			end
	
			if category == 0 then
				if amount <= 0 then return end
				file.ec[id] = amount
				-- fill the gaps
				for i=1, id do
					if not file.ec[i] then
						file.ec[i] = 0
					end
				end
				return true
			end
	
			local key = category == 8 and "powers" or "skins"
	
			table.insert(file[key], id)
			refreshCache(file, key, #file[key])
	
			if category == 8 then
				table.insert(file.powuse, amount or 0)
			end
			return true
		end
	
		function pdataFunctions.removeItem(file, id, category)
			if category == 0 then
				return file:updateItem(id, 0, -file:getItemAmount(id, 0))
			end
	
			local index, key = file:findItem(id, category)
			if not index or index == 0 then
				return
			end
	
			if key == "cskins" then
				local sum = 0
	
				for i=1, 9 do
					sum = sum + file.cslen[i]
					if index <= sum then
						-- category doesn't match
						if category ~= i then return end
						break
					end
				end
	
				-- update cslen
				file.cslen[category] = file.cslen[category] - 1
			end
	
			removeCachedIndex(file, key, index)
	
			if category == 8 then
				table.remove(file.powuse, index)
			end
	
			return true
		end
	
		function pdataFunctions.getItemAmount(file, id, category)
			if category == 0 then return file.ec[id] or 0 end
			if category ~= 8 then return 0 end
	
			local cache = _cache.powers[file] or refreshCache(file, "powers")
			local uses = cache[id] and file.powuse[cache[id]]
			return uses or 0
		end
	
		function pdataFunctions.updateItem(file, id, category, useChange)
			local index = file:findItem(id, category)
			if index == 0 then return end
			if not index then
				return file:addItem(id, category, useChange)
			end
	
			if not useChange then return end
	
			local uses = file:getItemAmount(id, category)
	
			if category == 0 then
				file.ec[id] = math.max(0, uses + useChange)
				if file.ec[id] == 0 and id == #file.ec then
					-- remove fillers
					for i=id, 1, -1 do
						if file.ec[i] ~= 0 then break end
						file.ec[i] = nil
					end
				end
				return true
			end
	
			-- shop items other than powers has no amount field
			-- powers with 0 amount cant be updated
			if category ~= 8 or uses == 0 then return end
	
			uses = uses + useChange
			if uses > 1000000 then
				return
			end
	
			if uses > 0 then
				file.powuse[index] = uses
			else
				removeCachedIndex(file, "powers", index)
				table.remove(file.powuse, index)
				file:equip(8, 1)
			end
	
			return true
		end
	
		function pdataFunctions.resetEquipped(file)
			-- add back to skins
			if not file.ownshop then
				local len = #file.cskins
				local skinsOffset = #file.skins + 1
				local skinsIndex = skinsOffset
				local id
	
				for i=1, len do
					id = file.cskins[i]
					if not default_skins[id] then
						file.skins[skinsIndex] = id
						skinsIndex = skinsIndex + 1
					end
				end
	
				refreshCache(file, "skins", skinsOffset)
			end
	
			-- reset current skins
			file.cskins = {}
			_cache.cskins[file] = nil
	
			for i=1, 9 do
				file.cslen[i] = 0
			end
		end
	
		function pdataFunctions.reachedSkinLimit(file)
			return #file.skins + #file.cskins >= 100
		end
	
		function pdataFunctions.isEquipped(file, category, id)
			if testskins[file] and testskins[file][category] then
				return testskins[file][category] == id
			end
	
			if category == 8 then
				return file.cpower == id
			end
	
			-- if the category is not in cskins, it means it is equipped with the default skin
			if file.cslen[category] == 0 then
				return default_skins_by_cat[category] == id
			end
	
			local cache = _cache.cskins[file] or refreshCache(file, "cskins")
			return cache[id]
		end
	
		function pdataFunctions.getEquipped(file, category)
			if testskins[file] and testskins[file][category] then
				return testskins[file][category]
			end
	
			if category == 8 then
				return file.cpower
			end
	
			if file.cslen[category] == 0 then
				return default_skins_by_cat[category]
			end
	
			local first = 1
			for i=1, category - 1 do
				first = first + file.cslen[i]
			end
	
			local last = first + file.cslen[category] - 1
			local index = math.random(first, last)
	
			return file.cskins[index]
		end
	
		function pdataFunctions.unequip(file, category, id)
			if testskins[file] and testskins[file][category] == id then
				testskins[file][category] = nil
				return true
			end
	
			if category == 8 then
				file.cpower = default_skins_by_cat[category]
				return true
			end
	
			if not file:isEquipped(category, id) or file.cslen[category] == 0 then
				return
			end
	
			-- isEquipped makes sure we have a fresh cache
			local cache = _cache.cskins[file]
	
			-- remove from cskins
			local index = cache[id]
			removeCachedIndex(file, "cskins", index)
	
			-- update cslen
			file.cslen[category] = file.cslen[category] - 1
	
			-- add to skins
			if not default_skins[id] and not file.ownshop then
				file.skins[#file.skins + 1] = id
				refreshCache(file, "skins", #file.skins)
			end
	
			return true
		end
	
		function pdataFunctions.equip(file, category, id)
			if file:isEquipped(category, id) then
				return
			end
	
			if testskins[file] then
				testskins[file][category] = id
				return true
			end
	
			if category == 8 then
				file.cpower = id
				return true
			end
	
			if default_skins_by_cat[category] ~= id then
				local cache = _cache.skins[file] or refreshCache(file, "skins")
				local index = cache[id]
				if index then
					-- remove from skins
					removeCachedIndex(file, "skins", index)
				elseif not file.ownshop then
					return -- can't equip a skin that is not owned
				end
			end
	
			-- add to cskins
			local first = 1
			for i=1, category - 1 do
				first = first + file.cslen[i]
			end
	
			table.insert(file.cskins, first, id)
			refreshCache(file, "cskins", first)
	
			-- update cslen
			file.cslen[category] = file.cslen[category] + 1
			return true
		end
	
		local function quest_fn(field, daily, weekly)
			return function(file, index, new_value, add)
				local offset
	
				if field then
					offset = 8 + field + 5 * (index - 1)
				else
					offset = index > 4 and weekly or daily
				end
	
				if new_value then
					if add then
						file.quests[offset] = new_value + file.quests[offset]
					else
						file.quests[offset] = new_value
					end
				end
	
				return file.quests[offset]
			end
		end
	
		pdataFunctions.quest_skipped = quest_fn(nil, 1, 2)
		pdataFunctions.quest_streak_ts = quest_fn(nil, 3, 4)
		pdataFunctions.quest_completions = quest_fn(nil, 5, 6)
		pdataFunctions.quest_streak = quest_fn(nil, 7, 8)
	
		pdataFunctions.quest_id = quest_fn(1)
		pdataFunctions.quest_ts = quest_fn(2)
		pdataFunctions.quest_target = quest_fn(3)
		pdataFunctions.quest_progress = quest_fn(4)
		pdataFunctions.quest_extra = quest_fn(5)
	end
	
	function savePlayerData(player, immediate)
		if not players_file[player] then return end
		if not immediate then
			save_queue = save_queue or {}
			save_queue[player] = true
			return
		end
	
		eventPlayerDataUpdated(player, players_file[player])
		system.savePlayerData(
			player,
			json.encode(players_file[player])
		)
	end
	
	local function updateData(player, data)
		-- migrations can use file functions (e.g. removeItem)
		setmetatable(data, pdataFunctions)
	
		if not data.v and not data.parkour then
			if data.modules then
				data.parkour = {v = "0.0"}
			else
				data.parkour = {
					v = "0.1", -- version
					c = 0 -- completed maps
				}
			end
		end
	
		local migration = data_migrations[data.v or data.parkour.v or "0.0"]
		while migration do
			migration(player, data)
			migration = data_migrations[data.v or data.parkour.v]
		end
	end
	
	onEvent("PlayerDataLoaded", function(player, data)
		if channels[player] then return end
		if in_room[player] then return end
		if player:sub(1, 1) == "*" then return end
	
		if dont_parse_data[player] then
			dont_parse_data[player] = nil
			local isHidden = data:find('"hidden":true')
			local commu = data:match('"commu":"(.-)"') or "xx"
	
			if isHidden then
				hidden[player] = commu
			else
				online[player] = commu
			end
	
			return
		end
	
		if data == "" then
			data = {}
		else
			local done
			done, data = pcall(json.decode, data)
	
			if not done then
				data = {}
			end
		end
	
		if data.v ~= data_version then
			updateData(player, data)
		end
	
		local commu = data.commu or "xx"
		if not data.hidden then
			online[player] = commu
		else
			hidden[player] = commu
		end
	
		data.settings.__len = settings_length
		setmetatable(data, pdataFunctions)
		eventOutPlayerDataParsed(player, data)
	end)
	
	onEvent("PlayerDataLoaded", function(player, data)
		if channels[player] then return end
		if not in_room[player] then return end
		if player:sub(1, 1) == "*" then return end
	
		if dont_parse_data[player] then
			dont_parse_data[player] = nil
			local isHidden = data:find('"hidden":true')
			local commu = data:match('"commu":"(.-)"') or room.community
	
			if isHidden then
				hidden[player] = commu
			else
				online[player] = commu
			end
	
			return
		end
	
		if data == "" then
			data = {}
		else
			local done
			done, data = pcall(json.decode, data)
	
			if not done then
				print(data)
				translatedChatMessage("corrupt_data", player)
				return
			end
		end
	
		if data.v ~= data_version then
			updateData(player, data)
		end
	
		if ranks.hidden[player] then
			data.hidden = true
		end
	
		local commu = data.commu or room.community
		if not data.hidden then
			online[player] = commu
		else
			hidden[player] = commu
		end
	
		if players_file[player] then
			return
		end
	
		players_file[player] = data
		data.room = room.name
		data.settings.__len = settings_length
		data.badges.__len = #badges
		setmetatable(data, pdataFunctions)
	
		local playerObj = room.playerList[player]
	
		if playerObj then
			data.commu = playerObj.community
			data.playerid = playerObj.id
		end
	
		local event_coins = data:syncEventRun()
		if event_coins and event_coins > 0 then
			translatedChatMessage("event_over", player, event_coins)
		end
	
		Quests.trigger_load(player, data)
		savePlayerData(player)
		eventPlayerDataParsed(player, data)
	end)
	
	onEvent("SavingFile", function(id, data, name)
		id = id or tostring(files[name])
		local new_data = filemanagers[id]:dump(data)
		if not new_data then return end
		system.saveFile(new_data, id)
	end)
	
	onEvent("FileLoaded", function(id, data)
		data = filemanagers[id]:load(data)
		eventGameDataLoaded(data, id)
	end)
	
	onEvent("Loop", function()
		local now = os.time()
		if now >= next_file_load then
			local file_id
			if file_schedule then
				for name in next, file_schedule do
					file_id = files[name]
					file_schedule[name] = nil
					break
				end
				if not next(file_schedule) then
					file_schedule = nil
				end
			end
			if not file_id then
				file_id = file_queue[file_index]
				file_index = file_index % total_files + 1
			end
			system.loadFile(file_id)
			next_file_load = now + math.random(10500, 13000)
		end
	end)
	
	-- this event is called after every event
	-- we save here using 2nd parameter (immediate save)
	-- this is to avoid saving same player too many times in a single event
	onEvent("After", function()
		if not save_queue then return end
		for player in next, save_queue do
			savePlayerData(player, true)
		end
		save_queue = nil
	end)
	
	onEvent("GameStart", function()
		system.loadFile(file_queue[file_index])
		local ts = os.time()
	
		next_file_load = ts + math.random(10500, 15500)
		file_index = file_index % total_files + 1
	
		-- os.date is weird in tfm, *t accepts seconds, %d/%m/%Y accepts ms
		-- so we just don't use it here
		local a_week = 7 * 24 * 60 * 60 * 1000
		last_weekly_reset_ts = WEEKLY_RESET_INIT + a_week * math.floor((ts - WEEKLY_RESET_INIT) / a_week)
	end)
	
	onEvent("NewPlayer", function(player)
		players_file[player] = nil -- don't cache lol
	
		if player:sub(1, 1) == "*" then
			enableSpecMode(player, true)
		else
			system.loadPlayerData(player)
		end
	end)
	
	onEvent("PlayerDataParsed", function(player, data)
		if data.week[2] ~= last_weekly_reset_ts then
			-- TODO can remove this after aug 5 
			if not tonumber(data.week[2]) and last_weekly_reset_ts == WEEKLY_RESET_INIT then
				return
			end
	
			data.week[1] = 0
			data.week[2] = last_weekly_reset_ts
			savePlayerData(player)
		end
	end)
	
	onEvent("PacketReceived", function(channel, id, packet)
		if channel ~= "bots" then return end
	
		if id == packets.bots.remote_command then
			local targetPlayer, targetRoom, command, executer = string.match(packet, "([^\000]+)\000([^\000]+)\000([^\000]+)\000([^\000]*)")
	
			if not in_room[targetPlayer] and targetRoom ~= room.name then
				return
			end
	
			executer = executer == "" and "Parkour#0568" or executer
			eventChatCommand(executer, command)
	
		elseif id == packets.bots.update_pdata then
			local player, fields = string.match(packet, "([^\000]+)\000([^\000]+)")
			local pdata = players_file[player]
			if not in_room[player] or not pdata then
				return
			end
	
			local key, value, done, parsed
			for fieldPair in fields:gmatch('([^\001]+)') do
				key, value = fieldPair:match('([^\002]+)\002([^\002]+)')
				done, parsed = pcall(json.decode, value)
				if not done then
					sendPacket(
						"common", packets.rooms.update_error,
						player .. "\000" .. key .. "\000" .. value
					)
					return
				end
	
				if key == "badges" then
					local p_badges = pdata.badges
					for index = 1, #parsed do
						if parsed[index] ~= p_badges[index] then
							NewBadgeInterface:show(
								player, index, math.max(parsed[index] or 1, 1)
							)
						end
					end
				end
	
				pdata[key] = parsed
	
				if key == "killed" then
					checkKill(player)
				end
			end
	
			savePlayerData(player)
		end
	end)
	end
	--[[ End of file modes/parkour/files.lua ]]--
	--[[ File modes/parkour/ranks.lua ]]--
	ranks = {
		admin = {_count = 0},
		bot = {_count = 0},
		manager = {_count = 0},
		mod = {_count = 0},
		mapper = {_count = 0},
		trainee = {_count = 0},
		translator = {_count = 0},
		hidden = {_count = 0}
	}
	local ranks_id = {
		admin = 2 ^ 0,
		manager = 2 ^ 1,
		mod = 2 ^ 2,
		mapper = 2 ^ 3,
		trainee = 2 ^ 4,
		translator = 2 ^ 5,
		bot = 2 ^ 6,
		hidden = 2 ^ 7
	}
	
	do
	local ranks_permissions = {
		admin = {
			set_name_color = true,
			give_command = true,
			view_creators = true,
		}, -- will get every permission
		bot = {
		}, -- will get every permission
		manager = {
			force_stats = true,
			set_room_limit = true,
			set_map_time = true,
			hide = true,
			handle_map_polls = true,
			see_map_polls = true,
			see_hidden_staff = true,
			manage_maps = true,
		},
		mod = {
			view_creators = true,
			ping = true,
			ban = true,
			unban = true,
			spectate = true,
			set_spectate = true,
			get_player_room = true,
			load_custom_map = true,
			kill = true,
			see_private_maps = true,
			use_tracker = true,
			hide = true,
			see_hidden_staff = true,
			view_sanctions = true,
			skip_map = true,
		},
		mapper = {
			change_map = true,
			load_custom_map = true,
			enable_review = true,
			hide = true,
			spectate = true,
			start_round_poll = true,
			see_map_polls = true,
			set_map_time_review = true,
			see_hidden_mapper = true,
			set_room_limit_review = true,
		},
		trainee = {
			ping = true,
			ban = true,
			kill = true,
			spectate = true,
			get_player_room = true,
			see_private_maps = true,
			use_tracker = true,
			see_hidden_staff = true,
			view_sanctions = true,
		},
		translator = {
			hide = true
		},
		hidden = {}
	}
	player_ranks = {}
	perms = {}
	
	for rank, perms in next, ranks_permissions do
		if rank ~= "admin" and rank ~= "bot" then
			for perm_name, allowed in next, perms do
				ranks_permissions.admin[perm_name] = allowed
				ranks_permissions.bot[perm_name] = allowed
			end
		end
	end
	
	onEvent("GameDataLoaded", function(data)
		if data.ranks then
			ranks, perms, player_ranks = {
				admin = {_count = 0},
				bot = {_count = 0},
				manager = {_count = 0},
				mod = {_count = 0},
				mapper = {_count = 0},
				trainee = {_count = 0},
				translator = {_count = 0},
				hidden = {_count = 0}
			}, {}, {}
			local player_perms, _player_ranks
			for player, rank in next, data.ranks do
				player_perms, _player_ranks = {}, {}
				for name, id in next, ranks_id do
					if bit32.band(rank, id) > 0 then
						_player_ranks[name] = true
						ranks[name][player] = true
						ranks[name]._count = ranks[name]._count + 1
						ranks[name][ ranks[name]._count ] = player
						for perm, enabled in next, ranks_permissions[name] do
							player_perms[perm] = enabled
						end
					end
				end
				player_ranks[player] = _player_ranks
				perms[player] = player_perms
			end
		end
	end)
	end
	--[[ End of file modes/parkour/ranks.lua ]]--
	--[[ File modes/parkour/powers.lua ]]--
	local max_leaderboard_rows
	local keyboard
	
	no_powers = {}
	local used_powers = {_count = 0}
	local power_collisions = {_id=0}
	local first_player = nil
	
	local keys
	local powers
	local checkKill
	local getPowerUpgrade
	local powerContact = {}
	local click_teleport = {}
	local function canClickTeleport(player)
		return player == "Idekas" or player == "Idekas#0000"
	end
	
	do
	local facing = {}
	local cooldowns = {}
	local secondary_power_effects = {}
	local obj_whitelist = {_count = 0, _index = 1}
	local keybindings = {}
	local cooldownSlots = {}
	local booster = {}
	local golem_message_ts = 0
	
	-- Keep track of the times the key has been binded and wrap system.bindKeyboard
	function bindKeyboard(player, key, down, active)
		if not keybindings[player] then
			if not active then return end
	
			keybindings[player] = {
				[key] = {
					[down] = 0,
					[not down] = 0
				}
			}
		end
	
		local keyInfo = keybindings[player][key]
		if not keyInfo then
			if not active then return end
	
			keyInfo = {
				[down] = 1,
				[not down] = 0
			}
			keybindings[player][key] = keyInfo
		elseif active then
			keyInfo[down] = keyInfo[down] + 1
		else
			keyInfo[down] = keyInfo[down] - 1
		end
	
		if keyInfo[down] < 0 then
			keyInfo[down] = 0
			return
		end
	
		if keyInfo[down] == 1 then
			system.bindKeyboard(player, key, down, true)
		elseif keyInfo[down] == 0 then
			system.bindKeyboard(player, key, down, false)
		end
	end
	
	local function addShamanObject(id, x, y, ...)
		obj_whitelist._count = obj_whitelist._count + 1
		obj_whitelist[obj_whitelist._count] = {id, x, y}
		local obj = tfm.exec.addShamanObject(id, x, y, ...)
		-- If failed to spawn, remove from whitelist
		if not obj then
			obj_whitelist[obj_whitelist._count] = nil
			obj_whitelist._count = obj_whitelist._count - 1
		end
		return obj
	end
	
	local function clearCooldownSlot(player, index)
		if not cooldownSlots[player] then return end
		tfm.exec.removeImage(cooldownSlots[player][index], true)
		cooldownSlots[player][index] = nil
	end
	
	function checkCooldown(player, name, long, img, scale, show)
		if cooldowns[player] then
			if cooldowns[player][name] and os.time() < cooldowns[player][name] then
				return false
			end
			cooldowns[player][name] = os.time() + long
		else
			cooldowns[player] = {
				[name] = os.time() + long
			}
		end
	
		if show then
			if not cooldownSlots[player] then
				cooldownSlots[player] = {}
			end
	
			local slotIndex = #cooldownSlots[player] + 1
			cooldownSlots[player][slotIndex] = tfm.exec.addImage(img, ":1", slotIndex * 30, 384, player, scale, scale, 0, 1, 0.5, 0.5)
			addNewTimer(long, clearCooldownSlot, player, slotIndex)
		end
	
		return true
	end
	
	local function despawnableObject(when, id, ...)
		if not id then return end
		local obj = addShamanObject(id, ...)
		if obj then
			addNewTimer(when, tfm.exec.removeObject, obj)
		end
		return obj
	end
	
	function spawnSkinObj2(when, so, skin, tab, ...)
		skin = skin and (shop_skins[skin] or file_skins[skin] or room_skins[skin])
		so = so or skin and skin.so or default_skins_by_cat[tab]
		if not so then return end
	
		local obj = despawnableObject(when, so, ...)
		if not obj then return end
		if not skin or not skin.img then return obj end
		tfm.exec.addImage(
			skin.img,
			"#"..obj,
			0, 0, nil,
			skin.scale or 1, skin.scale or 1, 0, 1,
			skin.x or 0.5, skin.y or 0.52
		)
		return obj
	end
	
	local function spawnSkinObj(when, player, tab, ...)
		local skin = players_file[player] and players_file[player]:getEquipped(tab)
		return spawnSkinObj2(when, nil, skin, tab, ...)
	end
	
	local function fixHourCount(data)
		local reset = data.hour_r
		local hour = data.hour
		local count = #hour
		local save = false
	
		local now = os.time()
		if now - reset >= 3600000 then -- 1 hour
			save = true
	
			local index
			local absolute
			for i = 1, count do
				absolute = hour[i] * 10000 + reset
	
				if now - absolute >= 3600000 then
					hour[i] = nil
				else
					index = i + 1 -- avoid hour check as they're younger than 1 hour
					-- change offset
					hour[i] = math.floor((absolute - now) / 10000)
					break
				end
			end
	
			if index then
				for i = index, count do
					hour[i] = math.floor(
						(hour[i] * 10000 + reset - now) / 10000
					)
				end
			end
	
			data.hour_r = now
			reset = now
		else
			for i = 1, count do
				if now - (hour[i] * 10000 + reset) >= 3600000 then
					hour[i] = nil
				else
					break
				end
			end
		end
	
		-- Normalize indexes
		local offset = 0
		for i = 1, count do
			if hour[i] then
				if offset == 0 then
					break
				end
	
				hour[i - offset] = hour[i]
			else
				offset = offset + 1
			end
		end
	
		for i = count - offset + 1, count do
			hour[i] = nil
		end
	
		return save or offset > 0
	end
	
	local shop_powers = {}
	shop_powers[1] = {
		name = "snowball",
		cooldown_img = "17127e6674c.png",
		cooldown = 12500,
	
		cond = function(player, key, down, x, y)
			return not isAieMap
		end,
	
		fnc = function(self, player, key, down, x, y)
			local right = facing[player]
			return spawnSkinObj(5000, player, 9, x + (right and 20 or -20), y, right and 0 or 180, right and 10 or -10, 0, false, {
				contactListener = true,
			})
		end
	}
	shop_powers[2] = {
		name = "snowmouse",
		cooldown_img = "1507c1da0e8.png",
		cooldown_scale = 0.36,
		cooldown = 15000,
	
		fnc = function(self, player, key, down, x, y)
			local id = allocateId("textarea", 1000, 10000)
			local antiGrav = map_gravity <= 0
			local img = tfm.exec.addImage("1507c1da0e8.png", "_101", x, y - 10, nil, 0.8, 0.8 * (antiGrav and -1 or 1), 0, 1, 0.5, antiGrav and -0.5 or 0.5)
			local img2 = tfm.exec.addImage("img@194284eba8d", "!101", x, y - 10, nil, 0.5, 0.5, math.random(400) / 100, 1, 0.5, 0.5)
	
			local g1 = allocateId("ground", 1000, 10000)
			local g2 = allocateId("ground", 1000, 10000)
			local g3 = allocateId("ground", 1000, 10000)
			local j1 = allocateId("joint", 1000, 10000)
			local j2 = allocateId("joint", 1000, 10000)
			local j3 = allocateId("joint", 1000, 10000)
	
			tfm.exec.addPhysicObject(g1, x, y, {
				type = 14,
				miceCollision = false,
				groundCollision = false,
			})
			tfm.exec.addPhysicObject(g2, x, y - 20, {
				type = 14,
				miceCollision = false,
				groundCollision = false,
				dynamic = true,
				mass = 1,
				foreground = true,
			})
			tfm.exec.addPhysicObject(g3, x, y - 40, {
				type = 14,
				miceCollision = false,
				groundCollision = false,
				dynamic = true,
				mass = 1,
			})
	
			tfm.exec.addImage("img@194284eba8d", "+" .. g2, 0, 0, nil, 0.5, 0.5, math.random(400) / 100, 1, 0.5, 0.5)
	
			tfm.exec.addJoint(j1, g2, g1, {type = 1, axis = "0,1"})
			tfm.exec.addJoint(j2, g3, g1, {
				type = 3, forceMotor = 50, speedMotor = 1,
				point1 = x .. "," .. (y - 30),
			})
			tfm.exec.addJoint(j3, g3, g2, {type = 0})
	
			ui.addTextArea(id, "<a href='event:freeze'>\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n", nil, x - 32, y - 26, 64, 56, 0, 0, 0)
			addNewTimer(self.cooldown, self.despawn, id, img, img2, g1, g2, g3)
		end,
	
		despawn = function(id, img, img2, g1, g2, g3)
			ui.removeTextArea(id)
			tfm.exec.removeImage(img)
			tfm.exec.removeImage(img2)
			tfm.exec.removePhysicObject(g1)
			tfm.exec.removePhysicObject(g2)
			tfm.exec.removePhysicObject(g3)
		end
	}
	shop_powers[3] = {
		name = "ghost",
		cooldown_img = "149c068e42f.png",
		cooldown_scale = 0.5,
		cooldown = 2 * 60 * 1000,
		noChairCooldown = true,
	
		cond = function(player, key, down, x, y)
			return not ghost[player] and not golem[player]
		end,
	
		fnc = function(self, player, key, down, x, y)
			local scale = facing[player] and 1 or -1
			ghost[player] = tfm.exec.addImage("16ddff86413.png", "%" .. player, 0, 0, nil, scale, 1, 0, 1, scale * 0.5, 0.5)
			tfm.exec.setPlayerGravityScale(player, 0, 0)
			updatePlayerCollision(player)
			bindKeyboard(player, 1, true, true)
			bindKeyboard(player, 3, true, true)
		end
	}
	shop_powers[4] = {
		name = "campfire",
		cooldown_img = "173dee98c61.png",
		cooldown_scale = 0.4,
		cooldown = 30000,
	
		fnc = function(self, player, key, down, x, y)
			local id = allocateId("textarea", 1000, 10000)
			local antiGrav = map_gravity <= 0
			local img = tfm.exec.addImage("17426539be5.png", "_101", x, y, nil, 1, antiGrav and -1 or 1, 0, 1, 0.5, antiGrav and -0.5 or 0.5)
			ui.addTextArea(id, "<a href='event:emote:11'>\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n", nil, x - 32, y - 26, 64, 56, 0, 0, 0)
			addNewTimer(self.cooldown, self.despawn, img, id)
		end,
	
		despawn = function(img, id)
			tfm.exec.removeImage(img)
			ui.removeTextArea(id)
		end
	}
	shop_powers[5] = {
		name = "booster",
		cooldown_img = "img@1943409e46e",
		cooldown_scale = 0.5,
		cooldown = 10 * 1000,
		despawn_time = 30 * 1000,
	
		fnc = function(self, player, key, down, x, y, vx, vy)
			local right = facing[player]
			local id = allocateId("bonus", 1000, 10000)
			local angle = vx and vy and (vx ~= 0 or vy ~= 0) and math.atan2(vy, vx) or (right and 0 or math.pi)
			x = x + (right and 20 or -20)
			local img = {}
			local boost = {angle,x,y,img}
			booster[id] = boost
			for target in next, in_room do
				img[target] = tfm.exec.addImage("img@1943409e46e", "!99", x, y, target, 1, 1, angle, 1, 0.5, 0.5)
				tfm.exec.addBonus(0, boost[2], boost[3], id, 0, false, target)
			end
			addNewTimer(self.despawn_time, self.despawn, id)
		end,
	
		despawn = function(id)
			local boost = booster[id]
			if not boost then return end
			local img = boost[4]
			for target in next, in_room do
				tfm.exec.removeImage(img[target])
			end
			tfm.exec.removeBonus(id)
			booster[id] = nil
		end
	}
	shop_powers[6] = {
		name = "arrow",
		cooldown_img = "16d67f42439.png",
		cooldown_scale = 0.7,
		cooldown = 5000,
	
		fnc = function(self, player, key, down, x, y)
			despawnableObject(5000, 0, x, y + 5)
		end
	}
	shop_powers[7] = {
		name = "golem",
		cooldown_img = "img@199beb124bf",
		cooldown_scale = 0.5,
		cooldown = 2 * 60 * 1000,
		despawn_time = 30 * 1000,
	
		cond = function(player, key, down, x, y)
			local skinID = players_file[player]:getEquipped(7)
			local skin = skinID and (shop_skins[skinID] or file_skins[skinID] or room_skins[skinID])
			return skin and not ghost[player] and not golem[player]
		end,
	
		fnc = function(self, player, key, down, x, y)
			local skinID = players_file[player]:getEquipped(7)
			local skin = skinID and (shop_skins[skinID] or file_skins[skinID] or room_skins[skinID])
			if not skin then return end
			local imgID = tfm.exec.addImage(
				skin.img or "img@196c5a94386",
				"$" .. player,
				0, 0, nil,
				skin.scale or 1, skin.scale or 1, 0, 1,
				skin.x or 0.5, skin.y or 0.52,
				true
			)
			golem[player] = true
			updatePlayerCollision(player)
			addNewTimer(self.despawn_time - 1000, self.fadeOutImage, imgID)
			addNewTimer(self.despawn_time, self.despawn, player)
	
			if golem_message_ts < os.time() then
				golem_message_ts = os.time() + 5 * 60 * 1000
				translatedChatMessage("golem_around", nil)
			end
		end,
	
		fadeOutImage = function(imgID)
			tfm.exec.removeImage(imgID, true)
		end,
	
		despawn = function(player)
			golem[player] = nil
			updatePlayerCollision(player)
		end
	}
	shop_powers[8] = {
		name = "golem_balloon",
		cooldown_img = "img@199beb0acb7",
		cooldown_scale = 0.5,
		cooldown = 2 * 60 * 1000,
		despawn_time = 30 * 1000,
	
		cond = function(player, key, down, x, y)
			local skinID = players_file[player]:getEquipped(7)
			local skin = skinID and (shop_skins[skinID] or file_skins[skinID] or room_skins[skinID])
			return skin and not ghost[player] and not golem[player]
		end,
	
		fnc = function(self, player, key, down, x, y)
			local skinID = players_file[player]:getEquipped(4)
			local skin = skinID and (shop_skins[skinID] or file_skins[skinID] or room_skins[skinID])
			if not skin then return end
			local imgID = tfm.exec.addImage(
				skin.img or skin.shop_img or "1752b1aa57c.png",
				"$" .. player,
				0, 0, nil,
				skin.scale or 1, skin.scale or 1, 0, 1,
				skin.x or 0.5, skin.y or 0.5,
				true
			)
			golem[player] = true
			updatePlayerCollision(player)
			addNewTimer(self.despawn_time - 1000, self.fadeOutImage, imgID)
			addNewTimer(self.despawn_time, self.despawn, player)
			tfm.exec.setPlayerGravityScale(player, 0.5, 0.5)
	
			if golem_message_ts < os.time() then
				golem_message_ts = os.time() + 5 * 60 * 1000
				translatedChatMessage("golem_around", nil)
			end
		end,
	
		fadeOutImage = function(imgID)
			tfm.exec.removeImage(imgID, true)
		end,
	
		despawn = function(player)
			golem[player] = nil
			updatePlayerCollision(player)
			tfm.exec.setPlayerGravityScale(player, 1, 1)
		end
	}
	
	-- in small x: positive -> towards the sides, negative -> towards the center
	powers = {
		{
			name = "fly", maps = 5,
			id = 1,
			isVisual = true,
	
			small = "173db50edf6.png", big = "173db512e9c.png", -- icons
			lockedSmall = "173db51091f.png", lockedBig = "173db5151fd.png",
			smallX = 0, smallY = -10,
			bigX = 0, bigY = -10,
	
			cooldown = nil,
			default = {5, 4}, -- SPACE
	
			fnc = function(player, key, down, x, y)
				if ghost[player] then
					tfm.exec.movePlayer(player, 0, 0, true, 0, 0, false)
				else
					tfm.exec.movePlayer(player, 0, 0, true, nil, -50 * (map_gravity == 0 and 0 or (map_gravity > 0 and 1 or -1)), false)
				end
			end
		},
		{
			name = "speed", maps = 10,
			id = 2,
			isVisual = true,
	
			small = "173db21af6a.png", big = "173db214773.png",
			lockedSmall = "173db21d270.png", lockedBig = "173db217990.png",
			smallX = 0, smallY = 0,
			bigX = 0, bigY = 0,
	
			cooldown_img = "17127e682ff.png",
	
			cooldown = 1000,
			default = {4, 1}, -- SHIFT
	
			fnc = function(player, key, down, x, y)
				tfm.exec.movePlayer(player, 0, 0, true, facing[player] and 60 or -60, 0, true)
			end
		},
		{
			name = "shop_power", maps = 15,
			id = 3,
	
			small = "173db1165c1.png", big = "173db111ba4.png",
			lockedSmall = "173db118b89.png", lockedBig = "173db114395.png",
			smallX = 0, smallY = 0,
			bigX = 0, bigY = 0,
	
			cooldown_img = "17127e6674c.png",
	
			proxyFor = function(player)
				local power_id = players_file[player]:getEquipped(8)
				local power = shop_powers[power_id]
				return power
			end,
			default = {2, 4}, -- E
	
			fnc = function(player, key, down, x, y, vx, vy)
				local file = players_file[player]
				local id = file:getEquipped(8)
				local power = shop_powers[id]
				if not power then return end
				if not review_mode then
					local updated = file:updateItem(id, 8, -1)
					if updated then
						savePlayerData(player)
					end
				end
				return power:fnc(player, key, down, x, y, vx, vy)
			end
		},
		{
			name = "balloon", maps = 20,
			id = 4,
	
			small = "173db033fb8.png", big = "173db02a545.png",
			lockedSmall = "173db039519.png", lockedBig = "173db035f01.png",
			smallX = 0, smallY = -10,
			bigX = 0, bigY = 0,
	
			cooldown_img = "17127e5b2d5.png",
	
			cooldown = 10000,
			default = {2, 2}, -- Q, A
	
			physics_default = {
				contactListener = true,
			},
	
			physics_antigrav = {
				fixedYSpeed = 0.8,
				contactListener = true,
			},
	
			physics_nograv = {
				fixedYSpeed = 0.1,
				contactListener = true,
			},
	
			fnc = function(player, key, down, x, y)
				local antiGrav = map_gravity <= 0
				return spawnSkinObj(2000, player, 4, x, y + 10 * (antiGrav and -1 or 1), antiGrav and 180 or 0, 0, 0, false, antiGrav and (map_gravity == 0 and powers.balloon.physics_nograv or powers.balloon.physics_antigrav) or powers.balloon.physics_default)
			end,
	
			upgrades = {
				{
					name = "masterBalloon", maps = 200,
					id = 4,
	
					small = "173db167a26.png", big = "173db165783.png",
					smallX = 0, smallY = 10,
					bigX = 0, bigY = 10,
	
					cooldown_img = "17127e5b2d5.png",
	
					fnc = function(player, key, down, x, y)
						local antiGrav = map_gravity <= 0
						return spawnSkinObj(3000, player, 4, x, y + 10 * (antiGrav and -1 or 1), antiGrav and 180 or 0, 0, 0, false, antiGrav and (map_gravity == 0 and powers.balloon.physics_nograv or powers.balloon.physics_antigrav) or powers.balloon.physics_default)
					end
				},
				{
					name = "bubble", maps = 400,
					id = 4,
	
					small = "173db16a824.png", big = "173db175547.png",
					smallX = 0, smallY = 0,
					bigX = 0, bigY = 0,
	
					cooldown_img = "17127e5b2d5.png",
	
					fnc = function(player, key, down, x, y)
						local skinID = players_file[player]:getEquipped(4)
						local antiGrav = map_gravity <= 0
						return spawnSkinObj2(4000, skinID == 28 and 59 or nil, skinID, 4, x, y + 10 * (antiGrav and -1 or 1), antiGrav and 180 or 0, 0, 0, false, antiGrav and (map_gravity == 0 and powers.balloon.physics_nograv or powers.balloon.physics_antigrav) or powers.balloon.physics_default)
					end
				},
			}
		},
		{
			name = "teleport", maps = 35,
			id = 5,
			isVisual = true,
	
			small = "173db226b7a.png", big = "173db21f2b7.png",
			lockedSmall = "173db22ee81.png", lockedBig = "173db223336.png",
			smallX = 10, smallY = 0,
			bigX = 0, bigY = 0,
	
			cooldown_img = "17127e73965.png",
	
			cooldown = 10000,
			click = {},
	
			fnc = tfm.exec.movePlayer
		},
		{
			name = "smallbox", maps = 50,
			id = 6,
	
			small = "173db0ecb64.png", big = "173db0cd7fb.png",
			lockedSmall = "173db0d3c0b.png", lockedBig = "173db0d172b.png",
			smallX = 10, smallY = 0,
			bigX = 0, bigY = 0,
	
			cooldown_img = "17127e77dbe.jpg",
	
			cooldown = 10000,
			default = {4, 3}, -- Z, W
	
			fnc = function(player, key, down, x, y)
				local antiGrav = map_gravity <= 0
				return spawnSkinObj(3000, player, 1, x, y + 10 * (antiGrav and -1 or 1), antiGrav and 180 or 0, 0, 0, false, {
					contactListener = true,
				})
			end
		},
		{
			name = "cloud", maps = 100,
			id = 7,
	
			small = "173db14a1d6.png", big = "173db145497.png",
			lockedSmall = "173db15baf3.png", lockedBig = "173db15868b.png",
			smallX = 0, smallY = 10,
			bigX = 0, bigY = 20,
	
			cooldown_img = "17127e5f927.png",
	
			cooldown = 10000,
			default = {4, 4}, -- X
	
			fnc = function(player, key, down, x, y)
				local antiGrav = map_gravity <= 0
				return spawnSkinObj(2000, player, 6, x, y + 10 * (antiGrav and -1 or 1), antiGrav and 180 or 0, 0, 0, false, {
					contactListener = true,
				})
			end
		},
		{
			name = "rip", maps = 700,
			id = 8,
	
			small = "173db33e169.png", big = "173db33602c.png",
			lockedSmall = "173db3407b0.png", lockedBig = "173db33ac9c.png",
			smallX = 0, smallY = 0,
			bigX = 0, bigY = 0,
	
			cooldown_img = "17127e69ea4.png",
	
			cooldown = 10000,
			default = {4, 6}, -- V
	
			fnc = function(player, key, down, x, y)
				local antiGrav = map_gravity <= 0
				return spawnSkinObj(4000, player, 7, x, y + 10 * (antiGrav and -1 or 1), antiGrav and 180 or 0, 0, 0, false, {
					contactListener = true,
				})
			end
		},
		{
			name = "choco", maps = 1500,
			id = 9,
	
			small = "173db2812bc.png", big = "173db27b241.png",
			lockedSmall = "173db2853a0.png", lockedBig = "173db27dba6.png",
			smallX = 0, smallY = 0,
			bigX = 0, bigY = 0,
	
			cooldown_img = "17127fc6b27.png",
	
			cooldown = 25000,
			default = {5, 1}, -- CTRL
	
			fnc = function(player, key, down, x, y)
				return spawnSkinObj(4000, player, 5, x + 20 * (facing[player] and 1 or -1), y - 30, 90, 0, 0, false, {
					contactListener = true,
				})
			end
		},
		{
			name = "bigBox", maps = 2500,
			id = 10,
	
			small = "173db0ecb64.png", big = "173db0cd7fb.png",
			lockedSmall = "173db0d3c0b.png", lockedBig = "173db0d172b.png",
			smallX = 0, smallY = 0,
			bigX = 0, bigY = 0,
	
			cooldown_img = "17127e77dbe.jpg",
	
			cooldown = 25000,
			default = {4, 7}, -- B
	
			fnc = function(player, key, down, x, y)
				local antiGrav = map_gravity <= 0
				return spawnSkinObj(4000, player, 2, x, y + 10 * (antiGrav and -1 or 1), antiGrav and 180 or 0, 0, 0, false, {
					contactListener = true,
				})
			end
		},
		{
			name = "trampoline", maps = 4000,
			id = 11,
	
			small = "173db3307ed.png", big = "173db3288d3.png",
			lockedSmall = "173db3335b7.png", lockedBig = "173db32e496.png",
			smallX = 0, smallY = 0,
			bigX = 0, bigY = 0,
	
			cooldown_img = "171cd9f5188.png",
	
			cooldown = 25000,
			default = {4, 8}, -- N
	
			fnc = function(player, key, down, x, y)
				local antiGrav = map_gravity <= 0
				return spawnSkinObj(4000, player, 3, x, y + 10 * (antiGrav and -1 or 1), antiGrav and 180 or 0, 0, 0, false, {
					contactListener = true,
				})
			end
		},
		{
			name = "pig", maps = 5000,
			id = 12,
	
			small = "173deea75bd.png", big = "173deea2cc0.png",
			lockedSmall = "173deea9a02.png", lockedBig = "173deea4edc.png",
			smallX = 0, smallY = 20,
			bigX = 0, bigY = 15,
	
			cooldown_img = "1741cfb9868.png",
	
			cooldown = 30000,
			default = {3, 9}, -- K
	
			piggies = {
				"17404198506.png", -- angry
				"174042180f2.png", -- crying
				"174042d5ba0.png", -- love
				"174042eda4f.png", -- blushed
				"174043b0085.png", -- clown
				"1740455e72a.png", -- glasses
				"1740455bd82.png", -- smoking
				"17404561700.png", -- glasses blushed
				"1745e9316ae.png", -- roasted
			},
	
			circlesPhysics = {
				type = 14,
				friction = 0.3,
				contactListener = true,
			},
			crownImg = "17797e8de0d.png",
	
			fnc = function(player, key, down, x, y)
				local id1 = allocateId("ground", 1000, 10000)
				local id2 = allocateId("ground", 1000, 10000)
				local sprite = powers.pig.piggies[math.random(#powers.pig.piggies)]
				local yScale = map_gravity <= 0 and -1 or 1
				local img = tfm.exec.addImage(sprite, "_101", x + 5, y + 5, nil, 1, yScale, 0, 1, 0.5, 0.5 * yScale)
	
				tfm.exec.addPhysicObject(id1, x + 13, y, powers.pig.circlesPhysics)
				tfm.exec.addPhysicObject(id2, x - 5, y + 2, powers.pig.circlesPhysics)
				power_collisions[id1] = {}
				power_collisions[id2] = power_collisions[id1]
	
				secondary_power_effects[id1] = true
				addNewTimer(5000, powers.pig.explode, id1, id2, img, x, y)
				if yScale == 1 and powers.pig.crownImg then
					addNewTimer(
						5000,
						tfm.exec.removeImage,
						tfm.exec.addImage(powers.pig.crownImg, "_102", x - 30, y - 28)
					)
				end
				return id1
			end,
	
			explode = function(id1, id2, img, x, y)
				if not secondary_power_effects[id1] then return end
	
				tfm.exec.removePhysicObject(id1)
				tfm.exec.removePhysicObject(id2)
				tfm.exec.removeImage(img)
	
				for confetti = 1, 10 do
					tfm.exec.displayParticle(math.random(21, 24), x, y, math.random(-10, 10), math.random(-10, 10))
				end
				tfm.exec.explosion(x, y, 10, 100, true)
			end
		},
		{
			name = "link", maps = 6000,
			id = 13,
			noChairCooldown = true,
	
			small = "18a1f4da09f.png", big = "18a1f4d198c.png",
			lockedSmall = "18a1f563110.png", lockedBig = "18a1f4e3528.png",
			smallX = 0, smallY = 10,
			bigX = 0, bigY = 20,
	
			cooldown_img = "18a1f569408.png",
	
			cooldown = 60000,
			default = {2, 8}, -- U
	
			cond = function(player, key, down, x, y)
				local soulmate = tfm.get.room.playerList[player].spouseName
				soulmate = soulmate and capitalize(soulmate)
	
				if not soulmate or not in_room[soulmate] then return false end
	
				local soulmateInfo = tfm.get.room.playerList[soulmate]
				local distance = math.sqrt(math.pow(x - soulmateInfo.x, 2) + math.pow(y - soulmateInfo.y, 2))
	
				local soulmate_check = not soulmateInfo.isDead and distance < 200
	
				return soulmate_check
			end,
	
			fnc = function(player, key, down, x, y)
				local soulmate = tfm.get.room.playerList[player].spouseName
				tfm.exec.linkMice(player, soulmate, true)
			end
		},
		{
			name = "sink", ranking = 70,
			id = 14,
	
			small = "173deeb1e05.png", big = "173deeac174.png",
			lockedSmall = "173deeb3dac.png", lockedBig = "173deeaf781.png",
			smallX = 0, smallY = 10,
			bigX = 5, bigY = 10,
	
			cooldown_img = "1741cfd281e.png",
	
			cooldown = 30000,
			default = {4, 5}, -- C
	
			fnc = function(player, key, down, x, y)
				local id = allocateId("ground", 1000, 10000)
				local img = tfm.exec.addImage("17426b19d76.png", "_101", x - 20, y - 10)
				tfm.exec.addPhysicObject(id, x, y + 13, {
					type = 14,
					friction = 0.3,
					width = 30,
					contactListener = true,
				})
	
				addNewTimer(5000, powers.sink.despawn, id, img)
				return id
			end,
	
			despawn = function(id, img)
				tfm.exec.removePhysicObject(id)
				tfm.exec.removeImage(img)
			end,
	
			upgrades = {
				{
					name = "toilet", ranking = 56,
					id = 14,
	
					small = "173db3f2c95.png", big = "173db3f0d81.png",
					smallX = 0, smallY = -10,
					bigX = 10, bigY = 0,
	
					cooldown_img = "171cd9e02d3.png",
	
					fnc = function(player, key, down, x, y)
						local id = allocateId("ground", 1000, 10000)
						local img = tfm.exec.addImage("171cd3eddf1.png", "_101", x - 20, y - 20)
						tfm.exec.addPhysicObject(id, x, y + 13, {
							type = 14,
							friction = 0.3,
							width = 30
						})
						secondary_power_effects[id] = true
						addNewTimer(5000, powers.toilet.water, img, id, x, y)
					end,
	
					water = function(img, id, x, y)
						if not secondary_power_effects[id] then return end
	
						tfm.exec.removeImage(img)
	
						local obj = addShamanObject(63, x, y)
						tfm.exec.addPhysicObject(id, x, y - 20, {
							type = 9,
							width = 30,
							height = 60,
							miceCollision = false,
							groundCollision = false,
							foreground = true
						})
	
						addNewTimer(5000, powers.toilet.despawn, id, obj)
					end,
	
					despawn = function(id, obj)
						tfm.exec.removePhysicObject(id)
						tfm.exec.removeObject(obj)
					end
				},
				{
					name = "bathtub", ranking = 42,
					id = 14,
	
					small = "173deeb8924.png", big = "173deeb6576.png",
					smallX = 0, smallY = 5,
					bigX = 5, bigY = 10,
	
					cooldown_img = "1741cfd8396.png",
	
					fnc = function(player, key, down, x, y)
						local id = allocateId("ground", 1000, 10000)
						local img = tfm.exec.addImage("17426f98ce6.png", "!1", x - 48, y - 65)
						tfm.exec.addPhysicObject(id, x, y + 13, {
							type = 14,
							friction = 0.3,
							width = 80
						})
						secondary_power_effects[id] = true
						addNewTimer(5000, powers.bathtub.water, img, id, x, y)
					end,
	
					water = function(img, id, x, y)
						if not secondary_power_effects[id] then return end
	
						tfm.exec.removeImage(img)
	
						tfm.exec.addPhysicObject(id, x, y - 40, {
							type = 9,
							width = 90,
							height = 80,
							miceCollision = false,
							groundCollision = false,
							foreground = true
						})
	
						addNewTimer(5000, powers.bathtub.despawn, id)
					end,
	
					despawn = function(id, obj)
						tfm.exec.removePhysicObject(id)
					end
				},
			}
		},
		{
			name = "ladder", ranking = 28,
			id = 15,
	
			small = "img@19461bc077d", big = "img@19461bc077d",
			lockedSmall = "img@19530ca5bbe", lockedBig = "img@19530ca5bbe",
			smallScale = 0.75,
			smallX = 15, smallY = 10,
			bigX = 20, bigY = 0,
	
			cooldown_img = "img@19461bc077d",
			cooldown_scale = 0.4,
	
			cooldown = 30000,
			default = {3, 8}, -- J
	
			fnc = function(player, key, down, x, y)
				local id = allocateId("textarea", 1000, 10000)
				tfm.exec.addPhysicObject(id, x, y, {
					height = 100,
					width = 30,
					type = 9,
					miceCollision = false,
				})
				local img = tfm.exec.addImage("img@19461bc077d", "+" .. id, 0, 0, nil, 1, 1, 0, 1, 0.5, 0.5)
				addNewTimer(5000, powers.ladder.despawn, img, id)
			end,
	
			despawn = function(img, id)
				tfm.exec.removeImage(img)
				tfm.exec.removePhysicObject(id)
			end
		},
		{
			name = "chair", ranking = 14,
			id = 16,
	
			small = "1745a769e88.png", big = "1745a765105.png",
			lockedSmall = "1745a76c506.png", lockedBig = "1745a7675e6.png",
			smallX = 0, smallY = 10,
			bigX = 10, bigY = 10,
	
			cooldown_img = "17459a21979.png",
	
			cooldown = 15000,
			default = {3, 6}, -- G
	
			fnc = function(player, key, down, x, y)
				local id = allocateId("ground", 1000, 10000)
				local yScale = map_gravity <= 0 and -1 or 1
				local img = tfm.exec.addImage("17459a230e9.png", "_101", x - 1, y + 10, nil, 1, yScale, 0, 1, 0.5, 0.5 * yScale)
				tfm.exec.addPhysicObject(id, x - 5, y + 10 + 10 * yScale, {
					type = 14,
					friction = 0.3,
					width = 32,
					contactListener = true,
				})
	
				addNewTimer(14000, powers.chair.despawn, id, img)
				return id
			end,
	
			despawn = function(id, img)
				tfm.exec.removePhysicObject(id)
				tfm.exec.removeImage(img)
			end
		},
	}
	
	keys = {
		triggers = {}
	}
	
	function getPowerUpgrade(completed, pos, power, strict, with_review)
		if with_review then
			if not power.upgrades then return power end
			return power.upgrades[#power.upgrades]
		end
	
		if strict then
			if power.ranking and power.ranking < pos then return end
			if not power.ranking and completed < power.maps then return end
		end
	
		if not power.upgrades then return power end
	
		local upgrade
		for index = #power.upgrades, 1, -1 do
			upgrade = power.upgrades[index]
			if upgrade.ranking then
				if upgrade.ranking >= pos then
					return upgrade
				end
			elseif (completed or 0) >= upgrade.maps then
				return upgrade
			end
		end
	
		return power
	end
	
	function bindNecessary(player)
		if not keys[player] or not players_file[player] or keys.triggers[player] then return end
	
		local triggers = {}
		local completed = players_file[player].c
		local pos = leaderboard[player] or max_leaderboard_rows + 1
		local variation_index = players_file[player].settings[5] + 1
	
		local player_keys = keys[player]
		local power, key
		for index = 1, #powers do
			power = getPowerUpgrade(completed, pos, powers[index], true, review_mode or is_anniversary)
	
			if power and (power.isVisual or submode ~= "smol") then
				if power.click then
					system.bindMouse(player, true)
				end
	
				if powers[index].key or player_keys[index] then
					if player_keys[index] then
						key = player_keys[index]
					elseif powers[index].key[1] then -- variation qwerty/azerty
						key = keyboard.bindings[ powers[index].key[variation_index] ]
					else
						key = keyboard.bindings[ powers[index].key ]
					end
	
					if triggers[key] then
						triggers[key]._count = triggers[key]._count + 1
						triggers[key][ triggers[key]._count ] = power
					elseif key then
						triggers[key] = {_count = 1, [1] = power}
						bindKeyboard(player, key, true, true)
	
						if power.click then
							bindKeyboard(player, key, false, true)
						end
					end
				end
			end
		end
	
		bindKeyboard(player, 0, true, true)
		bindKeyboard(player, 2, true, true)
		bindKeyboard(player, 113, true, true)
	
		keys.triggers[player] = triggers
	end
	
	function unbind(player)
		if not keys.triggers[player] then return end
	
		bindKeyboard(player, 0, true, false)
		bindKeyboard(player, 2, true, false)
		bindKeyboard(player, 113, true, false)
		for key in next, keys.triggers[player] do
			bindKeyboard(player, key, true, false)
		end
		system.bindMouse(player, click_teleport[player] == true)
	
		keys.triggers[player] = nil
	end
	
	function checkKill(player)
		local data = players_file[player]
		if not data then return end
	
		local had_powers = not no_powers[player]
		no_powers[player] = data.killed > os.time() or nil
		if no_powers[player] then
			translatedChatMessage("kill_minutes", player, math.ceil((data.killed - os.time()) / 1000 / 60))
		end
	
		if victory[player] then
			if had_powers then
				unbind(player)
			end
			if not no_powers[player] then
				bindNecessary(player)
			end
		end
	end
	
	local function addTracklist(power, player, x, y, id)
		if not power.isVisual then
			local item = {player, power.name, x, y, id or 0, power_collisions._id}
			used_powers._count = used_powers._count + 1
			used_powers[ used_powers._count ] = item
	
			local keep = used_powers.keep
			if keep then
				keep._count = keep._count + 1
				keep[ keep._count ] = item
			end
	
			if id and not power_collisions[id] then
				power_collisions[id] = {}
			end
		end
	end
	
	do
	local function usePower(player, _power, key, down, x, y, chairCd, onlyVisual, vx, vy)
		local power = _power.proxyFor and _power.proxyFor(player) or _power
	
		if key == -1 then -- mouse click
			if power.click and not power.click[player] and keys[player][power.id] then
				return
			end
		else
			if power.click then
				power.click[player] = down
				return
			end
		end
	
		if not down then return end
		if onlyVisual and not power.isVisual then return end
		if chairCd and not power.isVisual and not power.noChairCooldown then return end
		if power.cond and not power.cond(player, key, down, x, y) then return end
	
		if power.cooldown and not checkCooldown(
			player, power.name, power.cooldown * cooldownMultiplier,
			power.cooldown_img, power.cooldown_scale,
			players_file[player].settings[3] == 1
		) then return end
	
		local id
	
		if key == -1 then -- mouse click
			id = _power.fnc(player, x, y)
		else
			id = _power.fnc(player, key, down, x, y, vx, vy)
		end
	
		addTracklist(power, player, x, y, id)
	
		if stats_enabled then
			Quests.trigger_power(player, power.id)
		end
	end
	
	onEvent("ContactListener", function(player, id, pos)
		local col = power_collisions[id]
		if col and not col[player] then
			col[player] = no_help[player] or true
			powerContact[player] = true
		end
	end)
	
	onEvent("Keyboard", function(player, key, down, x, y, vx, vy)
		if victory[player] then return end
		if key == 32 then
			updatePlayerCollision(player, down)
			return
		end
	end)
	
	onEvent("Keyboard", function(player, key, down, x, y, vx, vy)
		if not victory[player] or not players_file[player] or not keys.triggers[player] then return end
		if spec_mode[player] then return end
	
		if key == 0 or key == 2 then
			facing[player] = key == 2
			if ghost[player] then
				if ghost[player] ~= -1 then
					tfm.exec.removeImage(ghost[player])
				end
				local scale = facing[player] and 1 or -1
				ghost[player] = tfm.exec.addImage("16ddff86413.png", "%" .. player, 0, 0, nil, scale, 1, 0, 1, scale * 0.5, 0.5)
			end
			return
		end
	
		if key == 1 or key == 3 then
			if ghost[player] then
				tfm.exec.movePlayer(player, 0, 0, true, nil, (key - 2) * 50, false)
			end
			return
		end
	
		if key == 113 then
			if not checkCooldown(player, "badgeSmiley", 5000) then return end
			local pbg = players_file[player] and players_file[player].badges
			if not pbg then return end
	
			local available = {}
			for index=1, #badges do
				if badges[index] and pbg[index] and pbg[index] > 0 then
					available[1 + #available] = index
				end
			end
	
			if #available == 0 then return end
	
			local index = available[math.random(#available)]
			local badge = badges[index][pbg[index]]
	
			addNewTimer(
				3000,
				tfm.exec.removeImage,
				tfm.exec.addImage(badge[2], '$'..player, 0, -40, nil, 1, 1, 0, 1, 0.5, 0.5, false)
			)
			return
		end
	
		if mapIsAboutToChange then return end
	
		local power = keys.triggers[player][key]
		if power then
			local chairCd = victory[player] > os.time() and
				chair_pos and ((x - chair_pos[1]) ^ 2 + (y - chair_pos[2]) ^ 2) <= 10000
			local onlyVisual = disable_powers or submode == "smol"
			for index = 1, power._count do
				if power[index] then
					usePower(player, power[index], key, down, x, y, chairCd, onlyVisual, vx, vy)
				end
			end
		end
	end)
	
	onEvent("Mouse", function(player, x, y)
		if click_teleport[player] and canClickTeleport(player) then
			tfm.exec.movePlayer(player, x, y, false, 0, 0, false)
			return
		end
		if not victory[player] or not players_file[player] then return end
		if mapIsAboutToChange then return end
	
		local power = powers.teleport
		local chairCd = victory[player] > os.time() and
			chair_pos and ((x - chair_pos[1]) ^ 2 + (y - chair_pos[2]) ^ 2) <= 10000
		local onlyVisual = disable_powers or submode == "smol"
		if players_file[player].c >= power.maps or review_mode then
			usePower(player, power, -1, true, x, y, chairCd, onlyVisual)
		end
	end)
	
	newCmd({ name = "teleport",
		fn = function(player)
			if not canClickTeleport(player) or not players_file[player] then return end
			click_teleport[player] = not click_teleport[player]
			if click_teleport[player] then
				system.bindMouse(player, true)
			else
				unbind(player)
				if not no_powers[player] then bindNecessary(player) end
			end
			tfm.exec.chatMessage("<VP>Teletransporte por clic: " .. (click_teleport[player] and "activado" or "desactivado") .. ".", player)
		end
	})
	
	onEvent("PlayerLeft", function(player)
		click_teleport[player] = nil
	end)
	end
	
	onEvent("GameStart", function()
		local upgrade
		for index = 1, #powers do
			powers[ powers[index].name ] = powers[index]
	
			if powers[index].upgrades then
				for _index = 1, #powers[index].upgrades do
					upgrade = powers[index].upgrades[_index]
					powers[ upgrade.name ] = upgrade
	
					upgrade.cooldown_x = powers[index].cooldown_x
					upgrade.cooldown_y = powers[index].cooldown_y
					upgrade.cooldown = powers[index].cooldown
				end
			end
		end
	end)
	
	onEvent("PlayerLeft", function(player)
		keys.triggers[player] = nil
		keybindings[player] = nil
		powers.teleport.click[player] = nil
		ghost[player] = nil
		golem[player] = nil
		cooldownSlots[player] = nil
	end)
	
	onEvent("PlayerDataParsed", function(player, data)
		keys[player] = {}
		for index = 1, #data.keys do
			if data.keys[index] > 0 then
				keys[player][index] = data.keys[index]
			end
		end
	
		checkKill(player)
	
		if fixHourCount(data) then
			savePlayerData(player)
		end
	end)
	
	onEvent("PlayerDataUpdated", function(player, data)
		checkKill(player)
	
		if fixHourCount(data) then
			savePlayerData(player)
		end
	end)
	
	onEvent("PlayerCompleted", function(player, info, file)
		local id = info.id
	
		if stats_enabled then
			local earned_coins = (is_anniversary and 2 or 1) * (inreview_map and 3 or current_difficulty)
	
			file.c = file.c + 1
			file.coins = file.coins + earned_coins
	
			if file.dc[current_difficulty] then
				file.dc[current_difficulty] = 1 + file.dc[current_difficulty]
			end
	
			file.tc = math.max(
				checkTitleAndNextFieldValue(player, titles.press_m, 1, file, id),
				checkTitleAndNextFieldValue(player, titles.piglet, 1, file, id)
			)
	
			file.cc = checkTitleAndNextFieldValue(player, titles.checkpoint, #levels - 1 --[[total checkpoints but spawn]], file, id)
	
			file.hour[#file.hour + 1] = math.floor((os.time() - file.hour_r) / 10000) -- convert to ms and count every 10s
			file.week[1] = file.week[1] + 1
	
			local hour_count = #file.hour
	
			if hour_count >= 30 and hour_count % 5 == 0 then
				if hour_count >= 35 then
					sendPacket("common", packets.rooms.hourly_record,
						room.shortName .. "\000" ..
						id .. "\000" ..
						player .. "\000" ..
						hour_count .. "\000" ..
						(room.uniquePlayers or 1) .. "\000" ..
						room.currentMap .. "\000" ..
						(room.xmlMapInfo and room.xmlMapInfo.permCode or -1) .. "\000" ..
						file.c
					)
				end
	
				local badge = math.ceil((hour_count - 29) / 5)
				if badge <= #badges[4] then
					if file.badges[4] == 0 or file.badges[4] < badge then
						file.badges[4] = badge
						NewBadgeInterface:show(player, 4, badge)
					end
				end
			end
	
			if first_player == nil then
				first_player = player
			end
	
			Quests.trigger_completion(player, file)
			savePlayerData(player)
		end
	
		if not no_powers[player] then
			bindNecessary(player)
		end
	end)
	
	onEvent("NewGame", function()
		local now = os.time()
		first_player = nil
		power_collisions = {_id=1+power_collisions._id}
	
		powerContact = {}
	
		local to_remove, count = {}, 0
		for player in next, no_powers do
			if not players_file[player] or players_file[player].killed <= now then
				count = count + 1
				to_remove[count] = player
			end
		end
	
		for index = 1, count do
			no_powers[to_remove[index]] = nil
		end
	
		booster = {}
		facing = {}
		cooldowns = {}
		secondary_power_effects = {}
		obj_whitelist = {_count = 0, _index = 1}
	
		setmetatable(room.objectList, {
			__newindex = function(self, key, value)
				if self[key] == value then return end
	
				rawset(self, key, value)
	
				local index = obj_whitelist._index
				local obj = obj_whitelist[index]
				if obj then
					if obj[1] ~= value.type or obj[2] ~= value.x or obj[3] ~= value.y then
						tfm.exec.removeObject(key)
					else
						obj_whitelist._index = index + 1
					end
				else
					tfm.exec.removeObject(key)
				end
			end
		})
	
		for player in next, ghost do
			bindKeyboard(player, 1, true, false)
			bindKeyboard(player, 3, true, false)
		end
		ghost, golem = {}, {}
	
		local file
		for player in next, in_room do
			file = players_file[player]
			if file and fixHourCount(file) then
				savePlayerData(player)
			end
			unbind(player)
			updatePlayerCollision(player)
		end
	end)
	
	onEvent("NewPlayer", function(player)
		for player2 in next, in_room do
			updatePlayerCollision(player2)
	
			if ghost[player2] then
				tfm.exec.setPlayerGravityScale(player2, 0, 0)
			end
		end
	
		-- skip souris
		if player:sub(1, 1) == "*" then return end
	
		bindKeyboard(player, 32, true, true)
		bindKeyboard(player, 32, false, true)
	end)
	
	onEvent("PlayerDied", function(player)
		if ghost[player] then
			ghost[player] = nil
			bindKeyboard(player, 1, true, false)
			bindKeyboard(player, 3, true, false)
		end
		golem[player] = nil
		updatePlayerCollision(player)
	end)
	
	newCmd({ name = "disablepowers",
		rank = "mapper",
		fn = function(player, args, cmd)
			if not ranks.admin[player] and not review_mode then
				return tfm.exec.chatMessage("<v>[#] <r>Enable review mode first.", player) 
			end
			if disable_powers then
				return tfm.exec.chatMessage("<v>[#] <r>Powers are already disabled.", player) 
			end
			disable_powers = true
			translatedChatMessage("powers_disabled")
			chatlogCmd(cmd, player, args, ranks.mapper)
		end })
	
	newCmd({ name = "enablepowers",
		rank = "mapper",
		fn = function(player, args, cmd)
			if not ranks.admin[player] and not review_mode then
				return tfm.exec.chatMessage("<r>[#] Enable review mode first.", player) 
			end
			if not disable_powers then
				return tfm.exec.chatMessage("<v>[#] <r>Powers are already enabled.", player) 
			end
			disable_powers = false
			translatedChatMessage("powers_enabled")
			chatlogCmd(cmd, player, args, ranks.mapper)
		end })
	
	newCmd({ name = "cooldown",
		rank = "mapper",
		fn = function(player, args, cmd)
			if not ranks.admin[player] and not review_mode then
				return tfm.exec.chatMessage("<v>[#] <r>Enable review mode first.", player) 
			end
			cooldownMultiplier = tonumber(args[1]) or 1
			tfm.exec.chatMessage("<v>[#] <d>Cooldown multiplier = " .. cooldownMultiplier, player)
			chatlogCmd(cmd, player, args, ranks.mapper)
		end })
	
	newCmd({ name = "unlink",
		fn = function(player, args, cmd)
			if args._len > 0 then
				if not ranks.admin[player] then return end
				tfm.exec.linkMice(args[1], args[2] or args[1], false)
				return
			end
			tfm.exec.linkMice(player, player, false)
		end })
	
	onEvent("PlayerBonusGrabbed", function(player, bonus)
		local boost = booster[bonus]
		if not boost then return end
		tfm.exec.removeBonus(bonus, player)
		local spawnTime = times.generated[player] and (os.time() - times.generated[player]) or 0
		if no_help[player] or spawnTime < 5000 then
			addNewTimer(spawnTime < 5000 and 5000 or 1000, tfm.exec.addBonus, 0, boost[2], boost[3], bonus, 0, false, player)
			return
		end
		if boost[4][player] then
			tfm.exec.removeImage(boost[4][player], true)
		end
		local vx, vy = math.cos(boost[1]), math.sin(boost[1])
		tfm.exec.movePlayer(player, 0, 0, true, vx * 120, vy * 120, true)
	end)
	
	end
	--[[ End of file modes/parkour/powers.lua ]]--
	--[[ File modes/parkour/leaderboard.lua ]]--
	local loaded_leaderboard = false
	do
	max_leaderboard_rows = 73
	local max_weekleaderboard_rows = 31
	-- {id, name, completed_maps, community}
	weeklyfile = {}
	local default_leaderboard_user = {0, nil, 0, "xx"}
	
	local function leaderboardSort(a, b)
		return a[3] > b[3]
	end
	
	local function roomLeaderboardSort(a, b)
		return a[3] < b[3]
	end
	
	local remove, sort = table.remove, table.sort
	
	local function checkPlayersPosition(lb, max_lb_rows)
		local totalRankedPlayers = #lb or 0
		local cachedPlayers = {}
	
		local playerId, position
	
		local toRemove, counterRemoved = {}, 0
		for player = 1, totalRankedPlayers do
			position = lb[player]
			playerId = position[1]
	
			if bans[playerId] then
				counterRemoved = counterRemoved + 1
				toRemove[counterRemoved] = player
			else
				cachedPlayers[playerId] = position
			end
		end
	
		for index = counterRemoved, 1, -1 do
			remove(lb, toRemove[index])
		end
		toRemove = nil
	
		totalRankedPlayers = totalRankedPlayers - counterRemoved
	
		local cacheData
		local playerFile, playerData, completedMaps, name
	
		for player in next, in_room do
			playerFile = players_file[player]
	
			if playerFile then
				if lb == leaderboard then
					completedMaps = playerFile.c
				elseif lb == weekleaderboard then
					completedMaps = playerFile.week[1]
				elseif lb == coinleaderboard then
					completedMaps = playerFile.coins
				end
				playerData = room.playerList[player]
				if playerData then
					playerId = playerData.id
	
					if not bans[playerId] then
						cacheData = cachedPlayers[playerId]
						name = player
						if cacheData then
							cacheData[2] = name
							cacheData[3] = completedMaps
							cacheData[4] = playerData.community
						else
							totalRankedPlayers = totalRankedPlayers + 1
							lb[totalRankedPlayers] = {
								playerId,
								name,
								completedMaps,
								playerData.community
							}
						end
					end
				end
			end
		end
	
		sort(lb, leaderboardSort)
	
		for index = max_lb_rows + 1, totalRankedPlayers do
			lb[index] = nil
		end
	
		if lb == leaderboard then
			local name, badges, badge
			for pos = 1, #lb do
				name = lb[pos][2]
				lb[name] = pos
	
				if pos <= 70 and players_file[name] then
					badges = players_file[name].badges
					badge = math.ceil(pos / 14)
	
					if badges[2] == 0 or badges[2] > badge then
						badges[2] = badge
						NewBadgeInterface:show(name, 2, badge)
						savePlayerData(name)
					end
				end
			end
		else
			for index = 1, #lb do
				lb[lb[index][2]] = index
			end
		end
	end
	
	onEvent("GameDataLoaded", function(data)
		local split_state
	
		if data.ranking then
			if not loaded_leaderboard then
				loaded_leaderboard = true
	
				translatedChatMessage("leaderboard_loaded")
			end
	
			split_state = {}
			leaderboard = SplitRW.parse(
				data.ranking,
				split_state,
				100,
				"leaderboard"
			)
	
			checkPlayersPosition(leaderboard, max_leaderboard_rows)
	
			SplitRW.updateAll(split_state, "leaderboard")
			data.ranking = SplitRW.dump(split_state)
		end
	
		if data.coinranking then
			split_state = {}
			coinleaderboard = SplitRW.parse(
				data.coinranking,
				split_state,
				100,
				"leaderboard"
			)
	
			checkPlayersPosition(coinleaderboard, max_leaderboard_rows)
	
			SplitRW.updateAll(split_state, "leaderboard")
			data.coinranking = SplitRW.dump(split_state)
		end
	
		if data.weekly then
			split_state = {}
			weeklyfile = data.weekly
			weekleaderboard = SplitRW.parse(
				data.weekly.ranks,
				split_state,
				100,
				"leaderboard"
			)
	
			local ts = os.time() --+ 60 * 60 * 1000
			local file_reset = tonumber(data.weekly.ts) or WEEKLY_RESET_INIT
			local a_day = 24 * 60 * 60 * 1000
			local a_week = 7 * a_day
	
			local new_reset = WEEKLY_RESET_INIT + a_week * math.floor((ts - WEEKLY_RESET_INIT) / a_week)
			if ts - file_reset >= a_week then
				if #weekleaderboard > 2 and weekleaderboard[1][3] > 30 then
					local unlocks_at = ts + a_day
					data.weekly.wl[tostring(weekleaderboard[1][1])] = unlocks_at
					data.weekly.wl[tostring(weekleaderboard[2][1])] = unlocks_at
					data.weekly.wl[tostring(weekleaderboard[3][1])] = unlocks_at
				end
	
				if #weekleaderboard > 2 then
					sendPacket(
						"common", 4,
						os.date("%d/%m/%Y", file_reset) .. "\000" .. os.date("%d/%m/%Y", ts - a_day) ..
						"\000" .. weekleaderboard[1][4] .. "\000" .. weekleaderboard[1][2] .. "\000" .. weekleaderboard[1][3] ..
						"\000" .. weekleaderboard[2][4] .. "\000" .. weekleaderboard[2][2] .. "\000" .. weekleaderboard[2][3] ..
						"\000" .. weekleaderboard[3][4] .. "\000" .. weekleaderboard[3][2] .. "\000" .. weekleaderboard[3][3]
					)
				end
	
				data.weekly.ts = tostring(new_reset)
				split_state = {
					items = {},
					all = {},
					count = 0,
					parsed = true,
				}
				weekleaderboard = split_state.items
			end
	
			if last_weekly_reset_ts ~= new_reset then
				last_weekly_reset_ts = new_reset
	
				for player, data in next, players_file do
					if data.week[2] ~= new_reset then
						data.week = {0, new_reset}
					end
				end
	
				tfm.exec.chatMessage("<j>The weekly leaderboard has been reset.")
			end
	
			checkPlayersPosition(weekleaderboard, max_weekleaderboard_rows)
	
			SplitRW.updateAll(split_state, "leaderboard")
			data.weekly.ranks = SplitRW.dump(split_state)
		end
	end)
	
	onEvent("LeaderboardUpdate", function(player, time)
		local playerData = room.playerList[player]
		local completedTime = tonumber(time)
	
		if playerData then
			local playerId = playerData.id
			local playerCommunity = playerData.community
			local playerCount = #roomleaderboard
	
			roomleaderboard[playerCount + 1] = {
				playerId,
				player,
				completedTime,
				playerCommunity
			}
	
			sort(roomleaderboard, roomLeaderboardSort)
	
			if playerCount == 99 then
				roomleaderboard[99] = nil
			end
		end
	end)
	end
	--[[ End of file modes/parkour/leaderboard.lua ]]--
	--[[ File modes/parkour/chat-ui.lua ]]--
	-- Stuff related to the chat (not keyboard nor interface)
	
	local fastest = {}
	
	local GameInterface
	local setNameColor
	
	do
	local fetching_player_room = {}
	local roompw = {}
	local init_time = os.time()
	local visitors = { _len=0 }
	local next_easter_egg = os.time() + math.random(30, 60) * 60 * 1000
	
	local function checkRoomRequest(player, data)
		local fetch = fetching_player_room[player]
		if fetch then
			if data.commu then
				tfm.exec.chatMessage("<v>[#] <d>" .. player .. "<n>'s community: <d>" .. data.commu, fetch[1])
			end
			if data.room then
				tfm.exec.chatMessage("<v>[#] <d>" .. player .. "<n>'s room: <d>" .. data.room, fetch[1])
			end
			fetching_player_room[player] = nil
		end
	end
	
	onEvent("NewGame", function()
		fastest = {}
	
		if is_tribe then
			translatedChatMessage("tribe_house")
			translatedChatMessage("tribe_house_review")
		elseif room.uniquePlayers < min_save then
			translatedChatMessage("min_players", nil, room.uniquePlayers, min_save)
		end
	
		less_life_quest = {}
	
		for player in next, in_room do
			if player:sub(1, 1) ~= "*" then
				Quests.trigger_map(player)
			end
		end
	end)
	
	onEvent("NewPlayer", function(player)
		if levels then
			if is_tribe then
				translatedChatMessage("tribe_house", player)
				translatedChatMessage("tribe_house_review", player)
			elseif room.uniquePlayers < min_save then
				translatedChatMessage("min_players", player, room.uniquePlayers, min_save)
			end
		end
		
		if not visitors[player] and visitors._len < 50 then
			visitors[player] = os.time()
			visitors._len = visitors._len + 1
			visitors[visitors._len] = player
		end
	
		if roompw and roompw.password then
			tfm.exec.setRoomPassword(roompw.password)
		end
	end)
	
	onEvent("PlayerLeft", function(player)
		if roompw and roompw.password then
			tfm.exec.setRoomPassword(roompw.password)
		end
	end)
	
	onEvent("PlayerCompleted", function(player, info, file)
		local id = info.id
	
		victory[player] = os.time() + 10000 * (1 + math.max(0, file.bancount or 0))
	
		-- If the player joined the room after the map started,
		-- eventPlayerWon's time is wrong. Also, eventPlayerWon's time sometimes bug.
		local taken = (os.time() - (times.generated[player] or times.map_start)) / 1000
		local first = not fastest.record
		local contact = powerContact[player]
	
		if first or taken < fastest.record then
			local old = fastest.player
	
			fastest.record = taken
			fastest.player = player
			fastest.submitted = nil
	
			if old and in_room[old] then
				setNameColor(old)
			end
		end
	
		if stats_enabled then
			local map = tonumber((string.gsub(room.currentMap, "@", "", 1)))
			local packedTime = taken * 1000
			local flags = (first and 1 or 0) + (contact and 2 or 0) + (disable_powers and 4 or 0) + (fastest.player == player and 8 or 0)
	
			if taken < 30 then
				sendPacket("common", packets.rooms.suspicious,
					player .. "\000" ..
					id .. "\000" ..
					file.c .. "\000" ..
					packedTime .. "\000" ..
					map .. "\000" ..
					room.shortName .. "\000" ..
					room.uniquePlayers .. "\000" ..
					flags
				)
			else
				sendPacket("victory", -1,
					player .. "\001" ..
					id .. "\001" ..
					file.c .. "\001" ..
					packedTime .. "\001" ..
					map .. "\001" ..
					room.shortName .. "\001" ..
					room.uniquePlayers .. "\001" ..
					flags .. "\000"
				)
			end
		end
	
		setNameColor(player) -- just in case PlayerRespawn triggers first
	
		if file.settings[7] == 0 then
			translatedChatMessage("finished", player, player, taken)
		end
	
		for _player in next, in_room do
			if players_file[_player] and players_file[_player].settings[7] == 1 then
				translatedChatMessage("finished", _player, player, taken)
			end
		end
	
		eventLeaderboardUpdate(player, taken)
	
		if is_tribe then
			translatedChatMessage("tribe_house", player)
	
		elseif not stats_enabled and (room.uniquePlayers < min_save or player_count < min_save) then
			translatedChatMessage(
				"min_players",
				player,
				math.min(room.uniquePlayers, player_count),
				min_save
			)
	
		elseif stats_enabled then
			local power
			for index = 1, #powers do
				power = powers[index]
	
				if file.c == power.maps then
					for _player in next, in_room do
						translatedChatMessage("unlocked_power", _player, player, translatedMessage(power.name, _player))
					end
					break
				end
			end
		end
	end)
	
	do
		local function fn(player, args)
			local link = links[args[0]]
			if not link then return end
			tfm.exec.chatMessage("<rose>" .. link, player)
		end
	
		for name in next, links do
			newCmd({ name = name, fn = fn })
		end
	
		onEvent("RawTextAreaCallback", function(id, player, callback)
			if links[callback] then
				tfm.exec.chatMessage("<rose>" .. links[callback], player)
			end
		end)
	end
	
	newCmd({ name = "verify",
		fn = function(player, args)
			if args._len < 1 or #args[1] > 60 or args[1]:sub(1, 3) ~= "tfm" then
				return translatedChatMessage("invalid_syntax", player)
			end
			if not checkCooldown(player, "verify", 120 * 1000) then
				return translatedChatMessage("cooldown", player)
			end
			sendPacket("common", packets.rooms.verify, player .. "\000" .. args[1])
			translatedChatMessage("verify_sent", player)
		end
	})
	
	newCmd({ name = "pause",
		rank = "admin",
		log = true,
		fn = function(player, args)
			local total = tonumber(args[1]) or 31
			local finish = os.time() + (total - usedRuntime)
			while os.time() < finish do end
			tfm.exec.chatMessage("<v>[#] <d>used " .. (total - usedRuntime) .. "ms of runtime", player)
		end })
	
	newCmd({ name = "runtime",
		rank = "admin",
		fn = function(player, args)
			tfm.exec.chatMessage("<v>[#] <d>used " .. usedRuntime .. "ms for cycle " .. (cycleId - startCycle) .. " and spent total of " .. totalRuntime .. "ms", player)
		end })
	
	newCmd({ name = "give",
		perm = "give_command",
		min_args = 2,
		fn = function(player, args, cmd)
			local target = capitalize(args[1])
			if not string.find(target, "#", 1, true) then
				target = target .. "#0000"
			end
	
			local file = players_file[target]
			if not file or not room.playerList[target] then
				return tfm.exec.chatMessage("<v>[#] <r>wtf u doin <b>" .. target .. "</b> is not here??¿¿¿", player)
			end
	
			local thing = string.lower(args[2])
			if thing == "maps" then
				if args._len < 4 then
					return tfm.exec.chatMessage("<v>[#] <r>u gotta specify an action and a quantity noob", player)
				end
	
				local action, quantity = string.lower(args[3]), tonumber(args[4])
				if not quantity then
					return tfm.exec.chatMessage("<v>[#] <r>" .. args[4] .. " doesnt look like a number; did u fail math?", player)
				end
	
				if action == "add" then
					file.c = file.c + quantity
				elseif action == "sub" then
					file.c = file.c - quantity
				elseif action == "set" then
					file.c = quantity
				elseif action == "migrate" then
					file.c = file.c + quantity
					file.migrated = true
				else
					return tfm.exec.chatMessage("<v>[#] <r>" .. action .. " doesnt look like an action wtf", player)
				end
	
				tfm.exec.chatMessage("<v>[#] <d>" .. target .. "'s new map count: " .. file.c, player)
	
			elseif thing == "badge" then
				if args._len < 4 then
					return tfm.exec.chatMessage("<v>[#] <r>u gotta specify a badge group and badge id", player)
				end
	
				local group, badge = tonumber(args[3]), tonumber(args[4])
				if not group then
					return tfm.exec.chatMessage("<v>[#] <r>" .. args[3] .. " doesnt look like a badge group?", player)
				elseif not badge then
					return tfm.exec.chatMessage("<v>[#] <r>" .. args[4] .. " doesnt look like a badge id?", player)
				elseif not badges[group] then
					return tfm.exec.chatMessage(
						"<v>[#] <r>there are " .. #badges .. " badge groups but u want to give the n° " .. badge .. "?", player
					)
				elseif badge ~= 0 and not badges[group][badge] then
					return tfm.exec.chatMessage(
						"<v>[#] <r>that group has ids 0-" .. #badges[group] .. " but u want " .. badge .. "?", player
					)
				elseif badges[group].filePriority then
					return tfm.exec.chatMessage("<v>[#] <r>that badge group can only be affected by bots", player)
				end
	
				if args[5] == "best" then
					if file.badges[group] >= badge then
						return tfm.exec.chatMessage("<v>[#] <r>current badge is the same or better", player)
					end
				end
	
				file.badges[group] = badge
				if badge > 0 then
					NewBadgeInterface:show(target, group, badge)
				end
	
				tfm.exec.chatMessage("<v>[#] <d>badge group " .. group .. " affected on player " .. target, player)
	
			elseif thing == "migration" then
				file.migrated = true
				tfm.exec.chatMessage("<v>[#] <d>given migration flag to " .. target, player)
	
			elseif thing == "coins" then
				if args._len < 3 then
					return translatedChatMessage("invalid_syntax", player)
				end
	
				local coin_count = args[3]
				if not tonumber(coin_count) then
					tfm.exec.chatMessage("<v>[#] <d> doesnt look like a number", player)
					return
				end
	
				file.coins = file.coins + coin_count
				tfm.exec.chatMessage("<v>[#] <d>" .. target .. "'s new coin count: " .. file.coins, player)
	
			elseif thing == "ec" then
				if args._len < 4 then
					return sendChatFmt("!give %s ec [index] [amount]", player, target)
				end
	
				local index = tonumber(args[3])
				if not index or index < 1 then
					return sendChatFmt("<r>index must be a positive integer", player)
				end
	
				local amount = tonumber(args[4])
				if not amount then
					return sendChatFmt("<r>amount must be an integer", player)
				end
	
				local old_value = file.ec[index] or 0
				if file:updateItem(index, 0, amount) then
					local new_value = file.ec[index]
					sendChatFmt("%s.ec[%s] = %s + %s = %s", player, target, index, tostring(old_value), amount, tostring(new_value))
				else
					sendChatFmt("<r>failed to give event coin, make sure index is valid", player)
				end
	
			elseif thing == "namecolor" then
				if not perms[player].set_name_color then
					return tfm.exec.chatMessage("<v>[#] <r>u cant set a player's namecolor", player)
				end
	
				if args._len > 2 then
					if string.lower(args[3]) == "nil" then
						tfm.exec.chatMessage("<v>[#] <d>removed custom namecolor from " .. target, player)
						file.namecolor = nil
					else
						local color = string.match(args[3], "^#?(%x%x%x%x%x%x)$")
						color = color and tonumber(color, 16)
						if not color then
							return tfm.exec.chatMessage("<v>[#] <r>" .. args[3] .. " doesnt look like a color", player)
						end
	
						file.namecolor = color
						tfm.exec.chatMessage(
							string.format("<v>[#] <d>set name color of %s to <font color='#%06x'>#%06x</font>", target, color, color),
							player
						)
					end
	
					setNameColor(target)
	
				else
					ui.showColorPicker(room.playerList[target].id, player, file.namecolor, target .. "'s namecolor")
					return
				end
	
			else
				return tfm.exec.chatMessage("<v>[#] <r>idk wtf is <b>" .. thing .. "</b>", player)
			end
	
			savePlayerData(target)
			chatlogCmd(cmd, player, args)
			logCmd(cmd, player, args)
		end })
	
	newCmd({ name = {"creators", "visitors"},
		perm = "view_creators",
		fn = function(player, args)
			local startIndex = math.max(1, tonumber(args[1]) or 1)
			local endIndex = math.min(startIndex + 9, visitors._len)
		
			local creatorsEndIndex = startIndex - 1
	
			for i=startIndex, endIndex do
				if visitors[visitors[i]] < init_time + 1000 then
					creatorsEndIndex = i
				end
			end
	
			tfm.exec.chatMessage(
				("<v>[#] <j>Visitors %s-%s/%s: <ch>%s <bl>%s"):format(
					startIndex, endIndex, visitors._len,
					table.concat(visitors, " ", startIndex, creatorsEndIndex),
					table.concat(visitors, " ", creatorsEndIndex + 1, endIndex)
				), player
			)
		end })
	
	newCmd({ name = "pw?",
		rank = "admin",
		fn = function(player, args)
			tfm.exec.chatMessage("<v>[#] <d>owner: <bl>" .. tostring(roompw.owner), player)
			tfm.exec.chatMessage("<v>[#] <d>password: <bl>" .. tostring(roompw.password), player)
		end })
	
	newCmd({ name = "pw",
		perm = "enable_review",
		fn = function(player, args)
			if not review_mode and not ranks.admin[player] then
				return tfm.exec.chatMessage("<v>[#] <r>You can't set the password of a room without review mode.", player)
			end
	
			if roompw.owner and roompw.owner ~= player and not ranks.admin[player] then
				return tfm.exec.chatMessage("<v>[#] <r>You can't set the password of this room. Ask " .. roompw.owner .. " to do so.", player)
			end
	
			local password = table.concat(args, " ")
			tfm.exec.setRoomPassword(password)
	
			if password == "" then
				roompw.owner = nil
				roompw.password = nil
				return tfm.exec.chatMessage("<v>[#] <d>Room password disabled by " .. player .. ".")
			end
			tfm.exec.chatMessage("<v>[#] <d>Room password changed by " .. player .. ".")
			tfm.exec.chatMessage("<v>[#] <d>You set the room password to: " .. password, player)
	
			if not roompw.owner then
				roompw.owner = player
			end
			roompw.password = password
		end })
	
	newCmd({ name = "roomlimit",
		min_args = 1,
		fn = function(player, args, cmd)
			if not perms[player] or not perms[player].set_room_limit and not perms[player].set_room_limit_review then return end
	
			local limit = tonumber(args[1])
			if not limit then
				return translatedChatMessage("invalid_syntax", player)
			end
	
			local review_only = not perms[player].set_room_limit and perms[player].set_room_limit_review
			if review_only and not review_mode then
				return tfm.exec.chatMessage("<r>Enable review mode first.", player)
			end
	
			tfm.exec.setRoomMaxPlayers(limit)
			tfm.exec.chatMessage("<v>[#] <d>Set room max players to " .. limit .. ".", player)
	
			chatlogCmd(cmd, player, args)
			logCmd(cmd, player, args)
		end })
	
	newCmd({ name = {"langue", "lang"},
		fn = function(player, args, cmd)
			if args._len == 0 then
				tfm.exec.chatMessage("<v>[#] <d>Available languages:", player)
				for name, data in next, translations do
					if name ~= "pt" then
						tfm.exec.chatMessage("<d>" .. name .. " - " .. data.fullname, player)
					end
				end
				tfm.exec.chatMessage("<d>Type <b>!langue ID</b> to switch your language.", player)
			elseif players_file[player] then
				local lang = string.lower(args[1])
				if translations[lang] then
					player_langs[player] = translations[lang]
					players_file[player].langue = lang
					translatedChatMessage("new_lang", player)
	
					savePlayerData(player)
				else
					tfm.exec.chatMessage("<v>[#] <r>Unknown language: <b>" .. lang .. "</b>", player)
				end
			end
		end })
	
	newCmd({ name = "forcestats",
		perm = "force_stats",
		log = true,
		chatlog = true,
		fn = function(player, args)
			if args[1] and args[1] ~= room.currentMap then
				return
			end
	
			count_stats = true
			tfm.exec.chatMessage("<v>[#] <d>count_stats set to true", player)
			args[1] = room.currentMap
			args[2] = room.xmlMapInfo and room.xmlMapInfo.permCode or -1
			updateStatsCount()
			showStats()
		end })
	
	newCmd({ name = "room",
		fn = function(player, args, cmd)
			if args._len == 0 or capitalize(args[1]) == player then
				tfm.exec.chatMessage("<v>[#] <d>" .. room.name, player)
				return
			end
	
			if not perms[player] or not perms[player].get_player_room then return end
	
			local fetching = capitalize(args[1])
			if in_room[fetching] then
				tfm.exec.chatMessage("<v>[#] <d>" .. fetching .. " is here ._.", player)
				return
			end
	
			fetching_player_room[fetching] = { player, os.time() + 1000 }
			system.loadPlayerData(fetching)
			logCmd(cmd, player, args)
		end })
	
	onEvent("ColorPicked", function(id, player, color)
		if not perms[player] or not perms[player].set_name_color then return end
		if color == -1 then return end
	
		for name, data in next, room.playerList do
			if data.id == id then
				local file = players_file[name]
				if not file then
					return tfm.exec.chatMessage("<v>[#] <r>" .. name .. " has left the room :(", player)
				end
				eventChatCommand(player, string.format("give %s namecolor #%06x", name, color))
				return
			end
		end
	end)
	
	onEvent("ParsedTextAreaCallback", function(id, player, action, args)
		if action == "_help" then
			tfm.exec.chatMessage("<v>[#] <d>" .. translatedMessage("help_" .. args, player), player)
		elseif action == "msg" then
			tfm.exec.chatMessage("<j>" .. args, player)
		elseif action == "room" then
			if args == "nohelp" then
				tfm.exec.chatMessage("<v>[#] <d>*#parkour0nohelp", player)
			else
				tfm.exec.chatMessage("<v>[#] <d>" .. room.name, player)
			end
		end
	end)
	
	onEvent("OutPlayerDataParsed", checkRoomRequest)
	
	onEvent("PlayerDataParsed", function(player, data)
		if data.langue and translations[data.langue] then
			player_langs[player] = translations[data.langue]
		end
	
		checkRoomRequest(player, data)
		Quests.trigger_map(player)
	
		if data.settings[6] == 1 then
			translatedChatMessage("welcome", player)
			tfm.exec.chatMessage("<rose>" .. links.discord, player)
			--translatedChatMessage("forum_topic", player, links.forum)
			translatedChatMessage("report", player)
			--translatedChatMessage("donate", player)
	
			local now = os.time()
			for key, t in next, app_times do
				if now < t then
					translatedChatMessage(key, player, links[key])
				end
			end
		
			if is_before_anniversary then
				translatedChatMessage("anniversary", player)
			elseif is_anniversary then
				translatedChatMessage("anniversary_start", player)
			elseif is_after_anniversary then
				translatedChatMessage("anniversary_end", player)
			end
	
			if disable_powers then
				translatedChatMessage("powers_disabled", player)
			end
		end
	end)
	
	onEvent("Loop", function()
		local now = os.time()
	
		local to_remove, count = {}, 0
		for player, data in next, fetching_player_room do
			if now >= data[2] then
				count = count + 1
				to_remove[count] = player
				tfm.exec.chatMessage("<v>[#] <d>" .. player .. "<n> is offline.", data[1])
			end
		end
	
		for idx = 1, count do
			fetching_player_room[to_remove[idx]] = nil
		end
	
		if now >= next_easter_egg then
			next_easter_egg = now + math.random(30, 60) * 60 * 1000
	
			if os.date("%d/%m/%Y", now + 60 * 60 * 1000) == "28/02/2021" then
				translatedChatMessage("easter_egg_" .. math.random(0, 13))
			end
		end
	end)
	
	onEvent("PacketReceived", function(channel, id, packet)
		if channel ~= "bots" then return end
	
		if id == 4 then -- !announce
			tfm.exec.chatMessage("<vi>[#parkour] <d>" .. packet)
		elseif id == 5 then -- !cannounce
			local commu, msg = string.match(packet, "^([^\000]+)\000(.+)$")
			if commu == room.community then
				tfm.exec.chatMessage("<vi>[" .. commu .. "] [#parkour] <d>" .. msg)
			end
		elseif id == 6 then -- pw request
			if packet == room.shortName then
				if roompw.password then
					sendPacket("common", 5, room.shortName .. "\000" .. roompw.password .. "\000" .. roompw.owner)
				else
					sendPacket("common", 5, room.shortName .. "\000")
				end
			end
		elseif id == 7 then -- remote room announcement
			local targetRoom, targetPlayer, msg = string.match(
				packet,
				"^([^\000]+)\000([^\000]+)\000(.+)$"
			)
			-- an announcement might target a room, a player or both
			if room.name == targetRoom then
				-- targets a room
				tfm.exec.chatMessage(msg)
	
			elseif players_file[targetPlayer] then
				-- targets a player (regardless of the room)
				tfm.exec.chatMessage(msg, targetPlayer)
			end
		elseif id == packets.bots.player_list then
			if packet ~= "" and room.name ~= packet and room.community ~= packet then
				return
			end
	
			local names, ids, n = {}, {}, 0
			local pl = room.playerList
	
			for name in next, in_room do
				n = 1 + n
				names[n] = name
				ids[n] = pl[name] and pl[name].id or 0
			end
	
			sendPacket(
				"common",
				packets.rooms.player_list,
				room.shortName .. "\000" ..
				room.uniquePlayers .. "\000" ..
				table.concat(names, "\001") .. "\000" ..
				table.concat(ids, "\001")
			)
		elseif id == packets.bots.creators then
			if packet ~= "" and room.name ~= packet and room.community ~= packet then
				return
			end
	
			local names, n = {}, 0
			local pl = room.playerList
			local name
	
			for i=1, math.min(visitors._len, 12) do
				name = visitors[i]
	
				if visitors[name] < init_time + 1000 then
					n = 1 + n
					names[n] = name
				end
			end
	
			sendPacket(
				"common",
				packets.rooms.creators,
				room.shortName .. "\000" ..
				table.concat(names, "\001")
			)
		end
	end)
	end
	--[[ End of file modes/parkour/chat-ui.lua ]]--
	--[[ Directory modes/parkour/objects ]]--
	--[[ File modes/parkour/objects/Button.lua ]]--
	local Button
	do
		local callbacks = {}
		local lastId = -1
	
		Button = {}
		Button.__index = Button
	
		function Button.new()
			lastId = lastId + 1
			return setmetatable({
				callback = "component_button_" .. lastId
			}, Button)
		end
	
		function Button:setText(text)
			if type(text) == "function" then
				self.text_fnc = text
			else
				self.text_str = text .. "\n"
			end
			return self
		end
	
		function Button:setTranslation(translation)
			self.translation = translation
			return self
		end
	
		function Button:canUpdate(enabled)
			self.update = enabled
			return self
		end
	
		function Button:onClick(callback)
			self.clickCallback = callback
			return self
		end
	
		function Button:onUpdate(callback)
			self.updateCallback = callback
			return self
		end
	
		function Button:setPosition(x, y)
			self.x = x
			self.y = y
			return self
		end
	
		function Button:setSize(width, height)
			self.width = width
			self.height = height
			return self
		end
	
		function Button:setImage(image, width, height)
			self.image = image
	
			if not width or not height then
				return self
			end
	
			local xr = math.ceil(width / 91.25)
			local yr = math.ceil(height / 71.25)
	
			self.imageOnly = true
			self.text_str = "<font face='Verdana' size='60'>" .. string.rep(string.rep("\t", xr) .. "\n", yr)
			self.width = width + 10
			self.height = height + 10
	
			image.target = image.target or "~10"
	
			return self
		end
	
		function Button:asTemplate(interface)
			local enabled_prefix = "<a href='event:" .. self.callback .. "'><p align='center'>" 
			local disabled_prefix = "<p align='center'>"
			local imageOnly = self.imageOnly
			local textarea = {
				image = self.image,
	
				x = self.x, y = self.y,
				width = self.width, height = self.height,
	
				canUpdate = self.update,
				text = "",
				color = {0x314e57, 0x314e57, 1},
				onUpdate = self.updateCallback,
	
				enabled = {},
				disable = function(self, player)
					self.enabled[player] = false
					if imageOnly then return end
					ui.addTextArea(
						self.id,
						self.text_str,
						player,
	
						self.x, self.y,
						self.width, self.height,
	
						0x2a424b, 0x2a424b, self.alpha,
						interface.fixed
					)
				end,
				enable = function(self, player)
					self.enabled[player] = true
					if imageOnly then return end
					ui.addTextArea(
						self.id,
						self.text_str,
						player,
	
						self.x, self.y,
						self.width, self.height,
	
						self.background, self.border, self.alpha,
						interface.fixed
					)
				end
			}
			local text = {
				image = self.image,
	
				x = self.x, y = self.y,
				width = self.width, height = self.height + 2,
	
				canUpdate = self.update,
				text = function(txt, player, arg1, arg2, arg3, arg4)
					if textarea.enabled[player] == nil then
						textarea.enabled[player] = true
					end
	
					local prefix = textarea.enabled[player] and enabled_prefix or disabled_prefix
					if self.translation then
						return prefix .. translatedMessage(self.translation, player) .. "\n"
					elseif self.text_fnc then
						return prefix .. self.text_fnc(textarea, player, arg1, arg2, arg3, arg4) .. "\n"
					else
						return prefix .. self.text_str
					end
				end,
				alpha = 0,
	
				disable = function(self, player)
					return textarea:disable(player)
				end,
				enable = function(self, player)
					return textarea:enable(player)
				end
			}
			callbacks[self.callback] = {
				fnc = self.clickCallback,
				class = textarea
			}
	
			if self.image then
				self.image.button = textarea
				self.image.x = self.image.x or (self.x + 5)
				self.image.y = self.image.y or (self.y + 5)
				interface:addImage(self.image)
			end
	
			if self.imageOnly then
				textarea.color = nil
				textarea.alpha = 0
				interface:addTextArea(textarea):addTextArea(text)
				return
			end
	
			interface:addTextArea({
				x = self.x - 1, y = self.y - 1,
				width = self.width, height = self.height,
	
				canUpdate = self.update,
				color = {0x7a8d93, 0x7a8d93, 1}
			}):addTextArea({
				x = self.x + 1, y = self.y + 1,
				width = self.width, height = self.height,
	
				canUpdate = self.update,
				color = {0x0e1619, 0x0e1619, 1}
			}):addTextArea(textarea):addTextArea(text)
		end
	
		onEvent("RawTextAreaCallback", function(id, player, cb)
			local callback = callbacks[cb]
			if callback and callback.class.enabled[player] and callback.class.parent.open[player] then
				callback.fnc(callback.class, player)
			end
		end)
	end
	--[[ End of file modes/parkour/objects/Button.lua ]]--
	--[[ File modes/parkour/objects/Interface.lua ]]--
	local Interface
	do
		local all_interfaces = {}
	
		Interface = {}
		Interface.__index = Interface
	
		function Interface.new(x, y, width, height, fixed)
			local self = setmetatable({
				x = x, y = y,
				width = width, height = height,
				fixed = fixed,
	
				textarea_count = 0,
				textareas = {},
	
				image_count = 0,
				images = {},
	
				args = {},
				defaultArgs = {},
	
				open = {},
	
				elements = {},
	
				updateCallback = nil,
				removeCallback = nil,
				showCheck = nil,
	
				checkArguments = false
			}, Interface)
			all_interfaces[#all_interfaces + 1] = self
			return self
		end
	
		function Interface:setShowCheck(callback)
			self.showCheck = callback
			return self
		end
	
		function Interface:setDefaultArgs(...)
			self.defaultArgs = {...}
			return self
		end
	
		function Interface:avoidDoubleUpdates()
			self.checkArguments = true
			return self
		end
	
		function Interface:loadTemplate(template)
			template(self)
			return self
		end
	
		function Interface:loadComponent(component)
			component:asTemplate(self)
			return self
		end
	
		function Interface:onUpdate(callback)
			self.updateCallback = callback
			return self
		end
	
		function Interface:onRemove(callback)
			self.removeCallback = callback
			return self
		end
	
		function Interface:addTextArea(data)
			if data.name then
				self.elements[data.name] = data
			end
	
			data.id = allocateId("textarea")
	
			data.parent = self
			data.x = (data.x or 0) + self.x
			data.y = (data.y or 0) + self.y
			data.width = data.width or self.width
			data.height = data.height or self.height
	
			if not data.text then
				data.text_str = ""
			elseif type(data.text) == "function" then
				data.text_fnc = data.text
			else
				data.text_str = tostring(data.text)
			end
	
			if data.color then
				data.background = data.color[1]
				data.border = data.color[2]
				data.alpha = data.color[3]
			end
	
			self.textarea_count = self.textarea_count + 1
			self.textareas[self.textarea_count] = data
	
			return self
		end
	
		function Interface:addImage(data)
			if data.name then
				self.elements[data.name] = data
			end
	
			data.players = {}
	
			data.parent = self
			data.x = (data.x or 0) + self.x
			data.y = (data.y or 0) + self.y
	
			assert(data.image, "an image should have the image id")
			assert(data.target, "an image should have the image target")
	
			if type(data.image) == "function" then
				data.image_fnc = data.image
			else
				data.image_str = data.image
			end
			if type(data.target) == "function" then
				data.target_fnc = data.target
			else
				data.target_str = data.target
			end
	
			self.image_count = self.image_count + 1
			self.images[self.image_count] = data
	
			return self
		end
	
		function Interface:showDefault(player, arg1, arg2, arg3, arg4)
			return self:show(
				player,
				arg1 or self.defaultArgs[1],
				arg2 or self.defaultArgs[2],
				arg3 or self.defaultArgs[3],
				arg4 or self.defaultArgs[4]
			)
		end
	
		-- only to be called by show and update functions
		function Interface:_renderImages(player, isUpdate, arg1, arg2, arg3, arg4)
			local data
			for index = 1, self.image_count do
				data = self.images[index]
	
				if not isUpdate or data.canUpdate then
					if data.players[player] then
						tfm.exec.removeImage(data.players[player])
					end
	
					data.players[player] = tfm.exec.addImage(
						data.image_str and data.image_str or
						data:image_fnc(player, arg1, arg2, arg3, arg4),
	
						data.target_str and data.target_str or
						data:target_fnc(player, arg1, arg2, arg3, arg4),
	
						data.x, data.y,
						player,
	
						data.scaleX, data.scaleY, data.rotation, data.alpha,
						data.anchorX, data.anchorY, data.fadeIn
					)
	
					if data.onUpdate then
						data:onUpdate(player, arg1, arg2, arg3, arg4)
					end
				end
			end
		end
	
		function Interface:show(player, arg1, arg2, arg3, arg4)
			if self.showCheck and not self:showCheck(player, arg1, arg2, arg3, arg4) then return end
			if self.open[player] then return end
	
			local args
			if self.args[player] then
				args = self.args[player]
			else
				args = {}
				self.args[player] = args
			end
			args[1] = arg1
			args[2] = arg2
			args[3] = arg3
			args[4] = arg4
	
			local data
			for index = 1, self.textarea_count do
				data = self.textareas[index]
	
				ui.addTextArea(
					data.id,
	
					data.translation and translatedMessage(data.translation, player) or
					data.text_str and data.text_str or
					data:text_fnc(player, arg1, arg2, arg3, arg4),
	
					player,
	
					data.x, data.y,
					data.width, data.height,
	
					data.background, data.border, data.alpha,
	
					self.fixed
				)
	
				if data.onUpdate then
					data:onUpdate(player, arg1, arg2, arg3, arg4)
				end
			end
	
			self:_renderImages(player, false, arg1, arg2, arg3, arg4)
	
			if self.updateCallback then
				self:updateCallback(player, arg1, arg2, arg3, arg4)
			end
			self.open[player] = true
			-- it is at the end to let updateCallback know if it is an update or a show
		end
	
		function Interface:updatePartial(player, index, value)
			if not self.open[player] then return end
			self:update(
				player,
				index == 1 and value or self.args[player][1],
				index == 2 and value or self.args[player][2],
				index == 3 and value or self.args[player][3],
				index == 4 and value or self.args[player][4]
			)
		end
	
		function Interface:update(player, arg1, arg2, arg3, arg4)
			if not self.open[player] then return end
	
			local args = self.args[player]
			if self.checkArguments then
				if args[1] == arg1 and args[2] == arg2 and args[3] == arg3 and args[4] == arg4 then
					return
				end
			end
			args[1] = arg1
			args[2] = arg2
			args[3] = arg3
			args[4] = arg4
	
			local data
			for index = 1, self.textarea_count do
				data = self.textareas[index]
	
				if data.canUpdate then
					ui.updateTextArea(
						data.id,
	
						data.translation and translatedMessage(data.translation, player) or
						data.text_str and data.text_str or
						data:text_fnc(player, arg1, arg2, arg3, arg4),
	
						player
					)
	
					if data.onUpdate then
						data:onUpdate(player, arg1, arg2, arg3, arg4)
					end
				end
			end
	
			self:_renderImages(player, true, arg1, arg2, arg3, arg4)
	
			if self.updateCallback then
				self:updateCallback(player, arg1, arg2, arg3, arg4)
			end
		end
	
		function Interface:remove(player)
			self.open[player] = nil
	
			for index = 1, self.textarea_count do
				ui.removeTextArea(self.textareas[index].id, player)
			end
	
			local data
			for index = 1, self.image_count do
				data = self.images[index].players
	
				if data[player] then
					tfm.exec.removeImage(data[player])
					data[player] = nil
				end
			end
	
			if self.removeCallback then
				self:removeCallback(player)
			end
		end
	
		onEvent("PlayerLeft", function(player)
			for index = 1, #all_interfaces do
				all_interfaces[index].open[player] = nil
			end
		end)
	end
	--[[ End of file modes/parkour/objects/Interface.lua ]]--
	--[[ File modes/parkour/objects/Toggle.lua ]]--
	local Toggle
	do
		local callbacks = {}
		local lastId = -1
	
		Toggle = {}
		Toggle.__index = Toggle
	
		function Toggle.new(x, y, default, name)
			lastId = lastId + 1
			return setmetatable({
				x = x,
				y = y,
				default = default,
	
				name = name,
	
				toggleCallback = nil,
				updateCallback = nil,
				callback = "component_toggle_" .. lastId
			}, Toggle)
		end
	
		function Toggle:onToggle(callback)
			self.toggleCallback = callback
			return self
		end
	
		function Toggle:onUpdate(callback)
			self.updateCallback = callback
			return self
		end
	
		function Toggle:asTemplate(interface)
			local click = {
				x = self.x - 7, y = self.y - 7,
				width = 30, height = 20,
				text = "<a href='event:" .. self.callback .. "'>\n\n\n",
				alpha = 0
			}
			local switch = {
				name = self.name,
				default = self.default,
	
				y = self.y + 3,
				width = 1, height = 1,
	
				state = {},
				toggle = function(txt, player)
					local states = txt.state
					if states[player] == nil then
						states[player] = self.default
					end
					states[player] = not states[player]
	
					txt:checkState(player)
				end,
				onToggle = function(txt, player)
					txt:toggle(player)
	
					if self.toggleCallback then
						self.toggleCallback(txt, player, txt.state[player])
					end
				end,
				checkState = function(txt, player)
					local states = txt.state
	
					if states[player] then -- on
						ui.addTextArea(
							txt.id, "", player,
							interface.x + self.x + 16, txt.y,
							txt.width, txt.height,
							0x9bc346, 0x9bc346, 1,
							interface.fixed
						)
					else
						ui.addTextArea(
							txt.id, "", player,
							interface.x + self.x + 3, txt.y,
							txt.width, txt.height,
							0xb84c36, 0xb84c36, 1,
							interface.fixed
						)
					end
	
					ui.updateTextArea(click.id, click.text, player)
				end,
				onUpdate = function(txt, player)
					txt:checkState(player)
					if self.updateCallback then
						self.updateCallback(txt, player)
					end
				end
			}
			callbacks[self.callback] = {
				fnc = switch.onToggle,
				class = switch
			}
	
			if self.default then -- on
				switch.x = self.x + 16
				switch.color = {0x9bc346, 0x9bc346, 1}
			else -- off
				switch.x = self.x + 3
				switch.color = {0xb84c36, 0xb84c36, 1}
			end
	
			interface:addTextArea({
				x = self.x, y = self.y,
				width = 20, height = 7,
				color = {0x232a35, 0x232a35, 1}
			}):addTextArea(switch):addTextArea(click)
		end
	
		onEvent("RawTextAreaCallback", function(id, player, cb)
			local callback = callbacks[cb]
			if callback and callback.class.parent.open[player] then
				if not checkCooldown(player, "simpleToggle", 500) then return end
	
				callback.fnc(callback.class, player)
			end
		end)
	end
	--[[ End of file modes/parkour/objects/Toggle.lua ]]--
	--[[ File modes/parkour/objects/WindowBackground.lua ]]--
	local WindowBackground = function(self)
		self:addTextArea({
			color = {0x78462b, 0x78462b, 1}
		}):addTextArea({
			y = self.height / 4,
			height = self.height / 2,
			color = {0x9d7043, 0x9d7043, 1}
		}):addTextArea({
			x = self.width / 4,
			width = self.width / 2,
			color = {0x9d7043, 0x9d7043, 1}
		}):addTextArea({
			width = 20, height = 20,
			color = {0xbeb17d, 0xbeb17d, 1}
		}):addTextArea({
			x = self.width - 20,
			width = 20, height = 20,
			color = {0xbeb17d, 0xbeb17d, 1}
		}):addTextArea({
			y = self.height - 20,
			width = 20, height = 20,
			color = {0xbeb17d, 0xbeb17d, 1}
		}):addTextArea({
			x = self.width - 20,
			y = self.height - 20,
			width = 20, height = 20,
			color = {0xbeb17d, 0xbeb17d, 1}
		}):addTextArea({
			x = 3, y = 3,
			width = self.width - 6, height = self.height - 6,
			color = {0x1c3a3e, 0x232a35, 1}
		})
	end
	--[[ End of file modes/parkour/objects/WindowBackground.lua ]]--
	--[[ End of directory modes/parkour/objects ]]--
	--[[ Directory modes/parkour/interfaces/requirements ]]--
	--[[ File modes/parkour/interfaces/requirements/keyboard.lua ]]--
	keyboard = {}
	local Keyboard
	do
		local selection = {}
		keyboard.keys = {
			[1] = {
				"|", "1", "2", "3", "4", "5", "6", "7", "8", "9", "0", "-", "=", "BACKSPACE"
			},
	
			[2] = {
				"Tab",
				{"A", "Q"},
				{"Z", "W"},
				"E", "R", "T", "Y", "U", "I", "O", "P",
				{"^", "["},
				{"$", "]"}
			},
	
			[3] = {
				"Caps\nLock",
				{"Q", "A"},
				"S", "D", "F", "G", "H", "J", "K", "L",
				{"M", ";"},
				{"%", "'"},
				{"*", "\\"}
			},
	
			[4] = {
				"Shift", ">",
				{"W", "Z"},
				"X", "C", "V", "B", "N",
				{"?", "M"},
				{".", ","},
				{"/", "."},
				{"!", "/"},
				"RShift"
			},
	
			[5] = {
				"Ctrl", "LWin", "Alt", "SPACE", "Alt Gr", "RWin", "OPT", "RCtrl"
			}
		}
		keyboard.bindings = {
			BACKSPACE = 8, [8] = "BACKSPACE",
			Tab = 9, [9] = "Tab",
			Shift = 16, [16] = "Shift",
			Ctrl = 17, [17] = "Ctrl",
			Alt = 18, [18] = "Alt",
			["Caps\nLock"] = 20, [20] = "Caps\nLock",
			SPACE = 32, [32] = "SPACE",
			["0"] = 48, [48] = "0",
			["1"] = 49, [49] = "1",
			["2"] = 50, [50] = "2",
			["3"] = 51, [51] = "3",
			["4"] = 52, [52] = "4",
			["5"] = 53, [53] = "5",
			["6"] = 54, [54] = "6",
			["7"] = 55, [55] = "7",
			["8"] = 56, [56] = "8",
			["9"] = 57, [57] = "9",
			A = 65, [65] = "A",
			B = 66, [66] = "B",
			C = 67, [67] = "C",
			D = 68, [68] = "D",
			E = 69, [69] = "E",
			F = 70, [70] = "F",
			G = 71, [71] = "G",
			H = 72, [72] = "H",
			I = 73, [73] = "I",
			J = 74, [74] = "J",
			K = 75, [75] = "K",
			L = 76, [76] = "L",
			M = 77, [77] = "M",
			N = 78, [78] = "N",
			O = 79, [79] = "O",
			P = 80, [80] = "P",
			Q = 81, [81] = "Q",
			R = 82, [82] = "R",
			S = 83, [83] = "S",
			T = 84, [84] = "T",
			U = 85, [85] = "U",
			V = 86, [86] = "V",
			W = 87, [87] = "W",
			X = 88, [88] = "X",
			Y = 89, [89] = "Y",
			Z = 90, [90] = "Z",
			LWin = 91, [91] = "LWin",
			RWin = 92, [92] = "RWin",
			[";"] = 186, [186] = ";",
			[","] = 188, [188] = ",",
			["."] = 190, [190] = ".",
			["/"] = 191, [191] = "/",
			["["] = 219, [219] = "[",
			["\\"] = 220, [220] = "\\",
			["]"] = 221, [221] = "]",
			["'"] = 222, [222] = "'"
		}
	
		Keyboard = Interface.new(65, 170, 665, 215, true)
			:addTextArea({
				name = "enter_key",
	
				x = 610, y = 45,
				width = 55, height = 80,
	
				text = "<a href='event:keyboard:enter'>ENTER\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n",
	
				border = 0x1c3a3e
			})
			:addTextArea({
				x = 587, y = 88,
				width = 35, height = 37,
	
				color = {0x1c3a3e, 0x1c3a3e, 1}
			})
	
			-- Layer 1
			:addTextArea({
				x = 0, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 45, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 90, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 135, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 180, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 225, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 270, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 315, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 360, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 405, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 450, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 495, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 540, y = 0,
				width = 35, height = 35
			})
			:addTextArea({
				x = 585, y = 0,
				width = 80, height = 35
			})
	
			-- Layer 2
			:addTextArea({
				x = 0, y = 45,
				width = 60, height = 35
			})
			:addTextArea({
				x = 70, y = 45,
				width = 35, height = 35
			})
			:addTextArea({
				x = 115, y = 45,
				width = 35, height = 35
			})
			:addTextArea({
				x = 160, y = 45,
				width = 35, height = 35
			})
			:addTextArea({
				x = 205, y = 45,
				width = 35, height = 35
			})
			:addTextArea({
				x = 250, y = 45,
				width = 35, height = 35
			})
			:addTextArea({
				x = 295, y = 45,
				width = 35, height = 35
			})
			:addTextArea({
				x = 340, y = 45,
				width = 35, height = 35
			})
			:addTextArea({
				x = 385, y = 45,
				width = 35, height = 35
			})
			:addTextArea({
				x = 430, y = 45,
				width = 35, height = 35
			})
			:addTextArea({
				x = 475, y = 45,
				width = 35, height = 35
			})
			:addTextArea({
				x = 520, y = 45,
				width = 35, height = 35
			})
			:addTextArea({
				x = 565, y = 45,
				width = 35, height = 35
			})
	
			-- Layer 3
			:addTextArea({
				x = 0, y = 90,
				width = 80, height = 35
			})
			:addTextArea({
				x = 90, y = 90,
				width = 35, height = 35
			})
			:addTextArea({
				x = 135, y = 90,
				width = 35, height = 35
			})
			:addTextArea({
				x = 180, y = 90,
				width = 35, height = 35
			})
			:addTextArea({
				x = 225, y = 90,
				width = 35, height = 35
			})
			:addTextArea({
				x = 270, y = 90,
				width = 35, height = 35
			})
			:addTextArea({
				x = 315, y = 90,
				width = 35, height = 35
			})
			:addTextArea({
				x = 360, y = 90,
				width = 35, height = 35
			})
			:addTextArea({
				x = 405, y = 90,
				width = 35, height = 35
			})
			:addTextArea({
				x = 450, y = 90,
				width = 35, height = 35
			})
			:addTextArea({
				x = 495, y = 90,
				width = 35, height = 35
			})
			:addTextArea({
				x = 540, y = 90,
				width = 35, height = 35
			})
			:addTextArea({
				x = 585, y = 90,
				width = 35, height = 35
			})
	
			-- Layer 4
			:addTextArea({
				x = 0, y = 135,
				width = 45, height = 35
			})
			:addTextArea({
				x = 55, y = 135,
				width = 35, height = 35
			})
			:addTextArea({
				x = 100, y = 135,
				width = 35, height = 35
			})
			:addTextArea({
				x = 145, y = 135,
				width = 35, height = 35
			})
			:addTextArea({
				x = 190, y = 135,
				width = 35, height = 35
			})
			:addTextArea({
				x = 235, y = 135,
				width = 35, height = 35
			})
			:addTextArea({
				x = 280, y = 135,
				width = 35, height = 35
			})
			:addTextArea({
				x = 325, y = 135,
				width = 35, height = 35
			})
			:addTextArea({
				x = 370, y = 135,
				width = 35, height = 35
			})
			:addTextArea({
				x = 415, y = 135,
				width = 35, height = 35
			})
			:addTextArea({
				x = 460, y = 135,
				width = 35, height = 35
			})
			:addTextArea({
				x = 505, y = 135,
				width = 35, height = 35
			})
			:addTextArea({
				x = 550, y = 135,
				width = 115, height = 35
			})
	
			-- Layer 5
			:addTextArea({
				x = 0, y = 180,
				width = 65, height = 35
			})
			:addTextArea({
				x = 75, y = 180,
				width = 45, height = 35
			})
			:addTextArea({
				x = 130, y = 180,
				width = 45, height = 35
			})
			:addTextArea({
				x = 185, y = 180,
				width = 240, height = 35
			})
			:addTextArea({
				x = 435, y = 180,
				width = 45, height = 35
			})
			:addTextArea({
				x = 490, y = 180,
				width = 45, height = 35
			})
			:addTextArea({
				x = 545, y = 180,
				width = 45, height = 35
			})
			:addTextArea({
				x = 600, y = 180,
				width = 65, height = 35
			})
			:onUpdate(function(self, player, qwerty, numkey, keyname)
				local txt
				if selection[player] then
					txt = selection[player]
					ui.addTextArea(
						txt.id,
						txt.text_str and txt.text_str or
						txt:text_fnc(player, qwerty),
						player,
						txt.x, txt.y,
						txt.width, txt.height,
						txt.background, txt.border, txt.alpha,
						true
					)
					selection[player] = nil
				end
	
				if numkey then
					local text_id = self.elements.enter_key.id + numkey
	
					for index = 1, self.textarea_count do
						txt = self.textareas[index]
						if txt.id == text_id then
							selection[player] = txt
							break
						end
					end
				elseif keyname then
					for index = 1, self.textarea_count do
						txt = self.textareas[index]
						if txt.key == keyname then
							selection[player] = txt
							break
						end
					end
				end
	
				if not selection[player] then return end
	
				ui.addTextArea(
					txt.id,
					txt.text_str and txt.text_str or
					txt:text_fnc(player, qwerty),
					player,
					txt.x, txt.y,
					txt.width, txt.height,
					0x232a35, 0x1c3a3e, 1,
					true
				)
			end)
	
		local newlines = string.rep("\n", 10)
		local key = 2
		local txt
		for i = 1, #keyboard.keys do
			for j = 1, #keyboard.keys[i] do
				key = key + 1
				txt = Keyboard.textareas[key]
	
				txt.border = 0x1c3a3e
	
				if keyboard.keys[i][j][1] then -- variation
					txt.canUpdate = true
					txt.text_str = nil
	
					txt.text_fnc = function(self, player, qwerty)
						self.key = keyboard.keys[i][j][qwerty and 2 or 1]
						return "<a href=\"event:keyboard:" .. self.key .. "\">" .. self.key .. newlines
					end
				else
					txt.key = keyboard.keys[i][j]
					txt.text_str = "<a href=\"event:keyboard:" .. txt.key .. "\">" .. txt.key .. newlines
				end
			end
		end
	end
	--[[ End of file modes/parkour/interfaces/requirements/keyboard.lua ]]--
	--[[ End of directory modes/parkour/interfaces/requirements ]]--
	--[[ Directory modes/parkour/interfaces ]]--
	--[[ File modes/parkour/interfaces/afk.lua ]]--
	AfkInterface = Interface.new(100, 50, 600, 300, true)
		:loadTemplate(WindowBackground)
		:addTextArea({
			x = 0, y = 0,
			width = 600, height = 300,
			alpha = 0,
			translation = "afk_popup"
		})
	--[[ End of file modes/parkour/interfaces/afk.lua ]]--
	--[[ File modes/parkour/interfaces/completedquest.lua ]]--
	local CompletedQuestsInterface
	
	do
		CompletedQuestsInterface = Interface.new(480, 350, 300, 40, true)
			:loadTemplate(WindowBackground)
	        :setShowCheck(function(self, player, isWeekly, data)
				if not data then
					return false
				end
				return true
			end)
	
			:addImage({
	            image = "18b29f6977c.png",
				target = "~9",
				x = 10, y = 0
			})
	
	        :addTextArea({
	            x = 10, y = 26,
	            width = 30, height = 20,
	            alpha = 0,
	            canUpdate = true,
	            text = function(self, player, isWeekly, data)
	                return string.format("<p align='center'><b>%s</b></p>", data)
	            end
	        })
	
	        :addTextArea({
	            x = 50, y = 4,
	            width = 250, height = 40,
	            alpha = 0,
	            canUpdate = true,
	            text = function(self, player, isWeekly, data)
	                local text = isWeekly and translatedMessage("weekly_q", player) or translatedMessage("daily_q", player)
	                text = text:lower()
	
	                return translatedMessage("quest_completed", player, text)
	            end
	        })
	end
	--[[ End of file modes/parkour/interfaces/completedquest.lua ]]--
	--[[ File modes/parkour/interfaces/game.lua ]]--
	do
		local settings_img = "1713705576b.png"
		local powers_img = "17136ef539e.png"
		local help_img = "17136f9eefd.png"
		local shop_img = "18b597a932a.png"
		local quests_img = "18c3b94e9a4.png"
		local report_img = "img@1996c1e72c9"
	
		GameInterface = Interface.new(0, 0, 800, 400, true)
			:addImage({
				image = settings_img,
				target = ":1",
				x = 772, y = 32
			})
			:addTextArea({
				text = "<a href='event:settings'><font size='50'>  </font></a>",
				x = 767, y = 32,
				height = 30, width = 32,
				alpha = 0
			})
	
			:addImage({
				image = shop_img,
				target = ":1",
				x = 744, y = 32
			})
	
			:addTextArea({
				text = "<a href='event:shop_button'><font size='50'>  </font></a>",
				x = 739, y = 32,
				height = 30, width = 32,
				alpha = 0
			})
	
			:addImage({
				image = quests_img,
				target = ":1",
				x = 714, y = 32
			})
	
			:addTextArea({
				text = "<a href='event:quests_button'><font size='50'>  </font></a>",
				x = 709, y = 32,
				height = 30, width = 32,
				alpha = 0
			})
	
			:addImage({
				image = powers_img,
				target = ":1",
				x = 684, y = 32
			})
			:addTextArea({
				text = "<a href='event:powers'><font size='50'>  </font></a>",
				x = 679, y = 32,
				height = 30, width = 32,
				alpha = 0
			})
	
			:addImage({
				image = help_img,
				target = ":1",
				x = 654, y = 32
			})
			:addTextArea({
				text = "<a href='event:help_button'><font size='50'>  </font></a>",
				x = 649, y = 32,
				height = 30, width = 32,
				alpha = 0
			})
	
			:addImage({
				image = report_img,
				target = ":1",
				x = 629, y = 35
			})
			:addTextArea({
				text = "<a href='event:report_button'><font size='50'>  </font></a>",
				x = 624, y = 32,
				height = 30, width = 32,
				alpha = 0
			})
	end
	--[[ End of file modes/parkour/interfaces/game.lua ]]--
	--[[ File modes/parkour/interfaces/halloween.lua ]]--
	local function HalloweenInterface(halloween)
	  local cauldron = {}
	  local CLEAR_ALL_BUTTON = allocateId("textarea", 40000)
	  local ADD_ALL_BUTTON = allocateId("textarea", 40000)
	  local READY_BUTTON = allocateId("textarea", 40000)
	
	  local materials = halloween.materials
	  local material_count = halloween.materialTypes
	  local deposits = {}
	  local isOpen = {}
	
	  local cauldronTAs = {}
	  local matCountTAs = {}
	  local images = {}
	
	  for i=1, material_count do
	    cauldronTAs[i] = allocateId("textarea", 40000)
	    matCountTAs[i] = allocateId("textarea", 40000)
	    deposits[i] = {}
	  end
	
	  function cauldron.show(player)
	    local file = players_file[player]
	    if not file then return end
	
	    isOpen[player] = true
	
	    local currentTime = os.time()
	    local remaining = halloween.cauldron.endTime - currentTime
	    local remainingSeconds = math.floor(remaining / 1000)
	    local mm = math.floor(remainingSeconds / 60)
	    local ss = remainingSeconds % 60
	    local timeLabel = string.format("<p align='center'><font size='13'><B><N>%s: %02d:%02d</B></font></p>", translatedMessage("halloween_ritual", player), mm, ss)
	    ui.addTextArea(halloween.cauldron.labels.timerTA, timeLabel, player, 300, 25, 200, 18, 0, 0, 0, false)
	
	    images[player] = {
	      [1] = tfm.exec.addImage("199c8c59d72.png", "!10", 25, 54, player, 1, 1, 0, 1, 0, 0, true),
	    }
	
	    local count, row, col, x, y, material
	    for i=1, material_count do
	      material = materials[i]
	      count = file:getItemAmount(material.ec, 0)
	      x = 90 + (i - 1) * 110
	      y = 60
	
	      images[player][1 + i] = tfm.exec.addImage(material.image, "!10", x, y, player, 1, 1, 0, 1, 0, 0, true)
	      ui.addTextArea(matCountTAs[i], "<p align='center'><font color='#ffffff' size='15'><B>" .. count .. "</B></font></p>", player, x + 20, y + 2, 60, 30, 0, 0, 0, false)
	
	      row = math.floor((i - 1) / 3)
	      col = (i - 1) % 3
	      x = 350 + col * 40
	      y = 260 + row * 25
	
	      images[player][1 + material_count + i] = tfm.exec.addImage(material.image, "!10", x, y, player, 0.5, 0.5, 0, 1, 0, 0, true)
	      ui.addTextArea(cauldronTAs[i], "<p align='left'><font size='10'><B>0</B></font></p>", player, x + 15, y, 30, 30, 0, 0, 0, false)
	    end
	    local last_index = 1 + material_count * 2
	
	    ui.addTextArea(ADD_ALL_BUTTON, "<p align='center'><a href='event:cauldron_add_all'><font size='12' color='#ffffff'><B>" .. translatedMessage("halloween_add_all", player) .. "</B></font></a>", player, 90, 127, 120, 30, 0, 0, 0, false)
	    images[player][last_index + 1] = tfm.exec.addImage("199c8c5ece8.png", "!10", 50, 100, player, 1, 1, 0, 1, 0, 0, true)
	
	    ui.addTextArea(CLEAR_ALL_BUTTON, "<p align='center'><a href='event:cauldron_clear_all'><font size='12' color='#ffffff'><B>" .. translatedMessage("halloween_remove_all", player) .. "</B></font></a>", player, 640, 127, 120, 30, 0, 0, 0, false)
	    images[player][last_index + 2] = tfm.exec.addImage("199c8c6076f.png", "!10", 600, 100, player, 1, 1, 0, 1, 0, 0, true)
	
	    local readyText = halloween.cauldron.ready[player] and translatedMessage("halloween_cancel", player) or translatedMessage("halloween_ready", player)
	    local readyColor = halloween.cauldron.ready[player] and "#32CD32" or "#ffffff"
	    ui.addTextArea(READY_BUTTON, "<p align='center'><a href='event:cauldron_ready'><font size='12' color='" .. readyColor .. "'><B>" .. readyText .. "</B></font></a>", player, 365, 117, 80, 30, 0, 0, 0, false)
	    images[player][last_index + 3] = tfm.exec.addImage("19a07dad74e.png", "!10", 332, 110, player, 1, 1, 0, 1, 0, 0, true)
	
	    images[player]._len = last_index + 3
	  end
	
	  function cauldron.hide(player)
	    isOpen[player] = nil
	
	    ui.removeTextArea(halloween.cauldron.labels.potTA, player)
	    --ui.removeTextArea(halloween.cauldron.labels.timerTA, player)
	
	    for i=1, material_count do
	      ui.removeTextArea(cauldronTAs[i], player)
	    end
	
	    ui.removeTextArea(CLEAR_ALL_BUTTON, player)
	    ui.removeTextArea(ADD_ALL_BUTTON, player)
	    ui.removeTextArea(READY_BUTTON, player)
	
	    local img = images[player]
	    if img then
	      for i=1, img._len do
	        tfm.exec.removeImage(img[i])
	      end
	      images[player] = nil
	    end
	
	    for i=1, material_count do
	      ui.removeTextArea(matCountTAs[i], player)
	    end
	  end
	  
	  local function hasDeposits(player)
	    for i=1, material_count do
	      if deposits[i][player] then
	        return true
	      end
	    end
	  end
	
	  local function hasAvailableMaterials(player)
	    local file = players_file[player]
	    if not file then return false end
	
	    for i=1, material_count do
	      if file:getItemAmount(materials[i].ec, 0) > 0 then
	        return true
	      end
	    end
	    return false
	  end
	
	  function cauldron.clearAll(player)
	    if not checkCooldown(player, "cauldron_clear", 1000) or not hasDeposits(player) then
	      return
	    end
	
	    if halloween.cauldron.active then
	      local remaining = halloween.cauldron.endTime - os.time()
	      if math.floor(remaining / 1000) <= 10 then
	        translatedChatMessage("halloween_deposits_disabled", player)
	        return
	      end
	    end
	
	    halloween.cauldron.depositCount = halloween.cauldron.depositCount - 1
	    if halloween.cauldron.ready[player] then
	      halloween.cauldron.readyCount = halloween.cauldron.readyCount - 1
	      halloween.cauldron.ready[player] = nil
	    end
	
	    for i=1, material_count do
	      deposits[i][player] = nil
	    end
	
	    cauldron.updateCauldronDisplay()
	    translatedChatMessage("halloween_all_deposits_cleared", player)
	  end
	
	  function cauldron.clearAllDeposits()
	    for i=1, material_count do
	      deposits[i] = {}
	    end
	  end
	
	  local function calculatePotionValue(_deposits)
	    local total, max, amount, rarity = 0, 1200
	    for i=1, material_count do
	      amount = _deposits[i]
	      if amount then
	        rarity = materials[i].rarity
	        total = total + (amount * rarity)
	      end
	    end
	    return total * 100 / max
	  end
	
	  local function adjustDepositsForPotionLimit(currentPotion, _deposits, potionFromDeposits)
	    potionFromDeposits = math.floor(potionFromDeposits)
	    if potionFromDeposits < 1 then
	      return
	    end
	    
	    local maxGain = 200 - currentPotion
	    if currentPotion >= 200 or maxGain < 1 then
	      return
	    end
	    
	    local totalVal = 0
	    for i = 1, material_count do
	      if _deposits[i] then
	        totalVal = totalVal + _deposits[i] * materials[i].rarity
	      end
	    end
	    
	    local refund = 0
	    for i = 1, material_count do
	      if _deposits[i] then
	        local amt = _deposits[i]
	        local r = materials[i].rarity
	        local contribution = amt * r
	        
	        local newVal = totalVal - contribution
	        local newPotions = math.floor(newVal / 12)
	        local currentPotions = math.floor(totalVal / 12)
	        
	        if newPotions == currentPotions and newPotions >= 1 then
	          totalVal = newVal
	          refund = refund + amt
	          _deposits[i] = nil
	        elseif newPotions < currentPotions then
	          local targetPotions = math.min(currentPotions, maxGain)
	          local targetVal = targetPotions * 12
	          local excess = totalVal - targetVal
	          
	          if excess > 0 then
	            local toRemove = math.min(amt, math.floor(excess / r))
	            if toRemove > 0 then
	              _deposits[i] = amt - toRemove
	              totalVal = totalVal - toRemove * r
	              refund = refund + toRemove
	            end
	          end
	        end
	      end
	    end
	    
	    local finalPotions = math.floor(totalVal / 12)
	    if finalPotions < 1 then
	      return nil
	    end
	    
	    return math.min(finalPotions, maxGain), refund
	  end
	
	  function cauldron.disableDeposits()
	    local disabledText
	    for player in next, isOpen do
	      disabledText = "<p align='center'><font size='12' color='#ffffff'><B>" .. translatedMessage("halloween_deposits_disabled_ui", player) .. "</B></font></p>"
	      ui.updateTextArea(ADD_ALL_BUTTON, disabledText, player)
	      ui.updateTextArea(CLEAR_ALL_BUTTON, disabledText, player)
	    end
	  end
	
	  function cauldron.addAll(player)
	    if not checkCooldown(player, "cauldron_add", 1000) or hasDeposits(player) or not hasAvailableMaterials(player) then
	      return
	    end
	
	    if halloween.cauldron.active then
	      local remaining = halloween.cauldron.endTime - os.time()
	      if math.floor(remaining / 1000) <= 10 then
	        translatedChatMessage("halloween_deposits_disabled", player)
	        return
	      end
	    end
	  
	  local file = players_file[player]
	  if not file then return end
	  
	    local _deposits = {}
	    for i=1, material_count do
	      _deposits[i] = file:getItemAmount(materials[i].ec, 0)
	      if _deposits[i] == 0 then _deposits[i] = nil end
	    end
	
	    local potionFromDeposits = calculatePotionValue(_deposits)
	    if potionFromDeposits < 1 then
	      translatedChatMessage("halloween_insufficient_materials", player)
	      return
	    end
	
	    local currentPotion = file:getItemAmount(13, 0)
	    local potionGain, refundAmount = adjustDepositsForPotionLimit(currentPotion, _deposits, potionFromDeposits)
	    if not potionGain then
	      translatedChatMessage("halloween_potion_limit_reached", player)
	      return
	    end
	
	    for i=1, material_count do
	      if _deposits[i] then
	        deposits[i][player] = _deposits[i]
	      end
	    end
	
	    halloween.cauldron.depositCount = halloween.cauldron.depositCount + 1
	
	    cauldron.updateCauldronDisplay()
	
	    if refundAmount and refundAmount > 0 then
	      translatedChatMessage("halloween_materials_limited", player, potionGain)
	    else
	      translatedChatMessage("halloween_all_materials_selected", player)
	    end
	  end
	
	  function cauldron.updateCauldronDisplay()
	    local sum
	    for i=1, material_count do
	      sum = 0
	      for _, count in next, deposits[i] do
	        sum = sum + count
	      end
	      ui.updateTextArea(cauldronTAs[i], "<p align='left'><font size='10'><B>" .. sum .. "</B></font></p>")
	    end
	  end
	  
	  function cauldron.getAllDeposits()
	    return deposits
	  end
	
	  function cauldron.clearPlayerDeposits(player)
	    for i=1, material_count do
	      deposits[i][player] = nil
	    end
	  end
	
	  function cauldron.hasDeposits(player)
	    return hasDeposits(player)
	  end
	
	  function cauldron.updateReadyButton(player)
	    if not isOpen[player] then return end
	    local readyText = halloween.cauldron.ready[player] and translatedMessage("halloween_cancel", player) or translatedMessage("halloween_ready", player)
	    local readyColor = halloween.cauldron.ready[player] and "#32CD32" or "#ffffff"
	    ui.updateTextArea(READY_BUTTON, "<p align='center'><a href='event:cauldron_ready'><font size='12' color='" .. readyColor .. "'><B>" .. readyText .. "</B></font></a>", player)
	  end
	
	  return cauldron
	end
	--[[ End of file modes/parkour/interfaces/halloween.lua ]]--
	--[[ File modes/parkour/interfaces/help.lua ]]--
	local HelpInterface
	do
		local texts = { -- name, max chars
			{"help", nil},
			{"staff", 700},
			{"contribute", nil},
			{"changelog", nil},
			{"rules", 800},
			{"rules2", 800},
			{"rules3", 800},
			{"rules4", 800},
			{"rules5", 800},
		}
		local extra_chars = {
			ru = 250,
			he = 250
		}
		local page_info = {}
		local scroll_info = {}
		local images = {}
	
		for lang, translation in next, translations do
			page_info[ lang ] = {}
	
			for index = 1, #texts do
				local info = texts[index]
				local text = translation["help_" .. info[1]] or translations.en["help_" .. info[1]]
				local data = {}
	
				if #text > 1300 and info[2] then
					text = "\n" .. text
	
					local breakpoint = info[2] + (extra_chars[lang] or 0)
	
					for slice = 1, #text, breakpoint do
						local page = string.sub(text, slice, slice + 1999)
						local newline = string.find(page, "\n")
	
						if newline then
							repeat
								newline = newline + 1
							until string.find(page, "\n", newline) ~= 1
	
							page = string.sub(page, newline)
							data[(slice - 1) / breakpoint + 1] = page
						else
							break
						end
					end
	
					if not data[2] then
						data = data[1]
					end
				else
					data = text
				end
	
				if data[1] then
					data.scrollable = true
				end
				page_info[ lang ][ info[1] ] = data
			end
		end
	
		local closeButton = Button.new()
		HelpInterface = Interface.new(50, 50, 700, 330, true)
			:setDefaultArgs("help")
			:loadTemplate(WindowBackground)
	
			:onUpdate(function(self, player)
				if not self.open[player] then -- first update (show)
					bindKeyboard(player, 1, true, true)
					bindKeyboard(player, 3, true, true)
					scroll_info[player] = 1
				end
			end)
			:onRemove(function(self, player)
				bindKeyboard(player, 1, true, false)
				bindKeyboard(player, 3, true, false)
				scroll_info[player] = nil
	
				if images[player] then
					for i = 1, 2 do
						tfm.exec.removeImage(images[player][i])
					end
					images[player] = nil
				end
			end)
	
			-- Tabs
			:loadComponent( -- Help
				Button.new():setTranslation("help")
	
				:onClick(function(self, player, page)
					if not checkCooldown(player, "helpbuttons", 1500) then return end
					scroll_info[player] = 1
					self.parent:update(player, "help")
				end)
	
				:canUpdate(true):onUpdate(function(self, player, page)
					if page == "help" then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(10, 15):setSize(80, 18)
			)
			:loadComponent( -- Staff
				Button.new():setTranslation("staff")
	
				:onClick(function(self, player, page)
					if not checkCooldown(player, "helpbuttons", 1500) then return end
					scroll_info[player] = 1
					self.parent:update(player, "staff")
				end)
	
				:canUpdate(true):onUpdate(function(self, player, page)
					if page == "staff" then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(10, 50):setSize(80, 18)
			)
			:loadComponent( -- Contribute
				Button.new():setTranslation("contribute")
	
				:onClick(function(self, player, page)
					if not checkCooldown(player, "helpbuttons", 1500) then return end
					scroll_info[player] = 1
					self.parent:update(player, "contribute")
				end)
	
				:canUpdate(true):onUpdate(function(self, player, page)
					if page == "contribute" then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(10, 85):setSize(80, 18)
			)
			:loadComponent( -- Changelog
				Button.new():setTranslation("changelog")
	
				:onClick(function(self, player, page)
					if not checkCooldown(player, "helpbuttons", 1500) then return end
					scroll_info[player] = 1
					self.parent:update(player, "changelog")
				end)
	
				:canUpdate(true):onUpdate(function(self, player, page)
					if page == "changelog" then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(10, 120):setSize(80, 18)
			)
			:loadComponent( -- Rules
				Button.new():setTranslation("rules")
	
				:onClick(function(self, player, page)
					if not checkCooldown(player, "helpbuttons", 1500) then return end
					scroll_info[player] = 1
					self.parent:update(player, "rules")
				end)
	
				:canUpdate(true):onUpdate(function(self, player, page)
					if page == "rules" then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(10, 155):setSize(80, 18)
			)
			:loadComponent( -- Rules Page 2
				Button.new():setTranslation("report_troll")
	
				:onClick(function(self, player, page)
					if not checkCooldown(player, "helpbuttons", 1500) then return end
					scroll_info[player] = 1
					self.parent:update(player, "rules2")
				end)
	
				:canUpdate(true):onUpdate(function(self, player, page)
					if page == "rules2" then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(20, 190):setSize(70, 18)
			)
			:loadComponent( -- Rules Page 3
				Button.new():setTranslation("tab_misc")
	
				:onClick(function(self, player, page)
					if not checkCooldown(player, "helpbuttons", 1500) then return end
					scroll_info[player] = 1
					self.parent:update(player, "rules3")
				end)
	
				:canUpdate(true):onUpdate(function(self, player, page)
					if page == "rules3" then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(20, 225):setSize(70, 18)
			)
			:loadComponent( -- Rules Page 4
				Button.new():setTranslation("report_hack")
	
				:onClick(function(self, player, page)
					if not checkCooldown(player, "helpbuttons", 1500) then return end
					scroll_info[player] = 1
					self.parent:update(player, "rules4")
				end)
	
				:canUpdate(true):onUpdate(function(self, player, page)
					if page == "rules4" then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(20, 260):setSize(70, 18)
			)
			:loadComponent( -- Rules Page 5
				Button.new():setTranslation("tab_ban")
	
				:onClick(function(self, player, page)
					if not checkCooldown(player, "helpbuttons", 1500) then return end
					scroll_info[player] = 1
					self.parent:update(player, "rules5")
				end)
	
				:canUpdate(true):onUpdate(function(self, player, page)
					if page == "rules5" then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(20, 295):setSize(70, 18)
			)
	
			:addTextArea({
				x = 100, y = 0,
				width = 0, height = 330,
				canUpdate = true,
				text = function(self, player, page)
					local info = page_info[ player_langs[player].name ][ page ]
					local img = images[player]
					local parent = self.parent
	
					if info.scrollable then
						if not img then
							img = {
								[1] = tfm.exec.addImage(
									"1719e0e550a.png", "~10",
									HelpInterface.x + 685,
									HelpInterface.y + 50,
									player
								) -- scroll frame
							}
							images[player] = img
						end
	
						local scroll = scroll_info[player]
	
						if img[2] then
							tfm.exec.removeImage(img[2])
						end
						img[2] = tfm.exec.addImage(
							"1719e173ac6.png", "~10",
							HelpInterface.x + 685,
							HelpInterface.y + 50 + (125 / (#info - 1)) * (scroll - 1),
							player
						)
	
						local desiredWidth = 570
						if self.width ~= desiredWidth then
							self.width = desiredWidth
							ui.addTextArea(
								self.id, "", player,
								self.x, self.y, self.width, self.height,
								self.background, self.border, self.alpha,
								parent.fixed
							)
	
							local txt
							for index = 1, parent.textarea_count do
								txt = parent.textareas[index]
	
								if txt.isScrollArrow then
									txt.text_str = txt.text
								end
							end
						end
	
						return info[scroll]
					end
	
					if img then
						for i = 1, 2 do
							tfm.exec.removeImage(img[i])
						end
						images[player] = nil
					end
	
					local desiredWidth = 580
					if self.width ~= desiredWidth then
						self.width = desiredWidth
						ui.addTextArea(
							self.id, "", player,
							self.x, self.y, self.width, self.height,
							self.background, self.border, self.alpha,
							parent.fixed
						)
	
						local txt
						for index = 1, parent.textarea_count do
							txt = parent.textareas[index]
	
							if txt.isScrollArrow then
								txt.text_str = ""
							end
						end
					end
	
					return info
				end,
				alpha = 0
			})
	
			-- Scroll buttons
			:addTextArea({
				isScrollArrow = true,
	
				canUpdate = true,
				x = 680, y = 25,
				width = 20, height = 20,
				text = "<a href='event:help_scroll_up'>/\\",
				alpha = 0
			})
			:addTextArea({
				isScrollArrow = true,
	
				canUpdate = true,
				x = 680, y = 305,
				width = 20, height = 20,
				text = "<a href='event:help_scroll_down'>\\/\n",
				alpha = 0
			})
	
			-- Close button
			:addTextArea({
				text = "<a href='event:close_help'><font color='#b84c36' size='15'><b>X</b></font></a>",
				alpha = 0,
				x = 680, y = 0,
				width = 20, height = 20
			})
	
		local function scrollHelp(player, up)
			if not HelpInterface.open[player] then return end
	
			local page = HelpInterface.args[player][1]
			local info = page_info[ player_langs[player].name ][ page ]
			if not info.scrollable then return end
	
			if up then -- up
				scroll_info[player] = math.max(scroll_info[player] - 1, 1)
			else -- down
				scroll_info[player] = math.min(scroll_info[player] + 1, #info)
			end
			HelpInterface:update(player, page)
		end
	
		onEvent("RawTextAreaCallback", function(id, player, cb)
			if cb == "close_help" then
			if not checkCooldown(player, "close_help", 1000) then return end
				HelpInterface:remove(player)
				return
			end
			if not checkCooldown(player, "helpscroll", 2000) then return end
			if cb == "help_scroll_up" then
				scrollHelp(player, true)
			elseif cb == "help_scroll_down" then
				scrollHelp(player, false)
			end
		end)
	
		onEvent("Keyboard", function(player, key, down)
			if not checkCooldown(player, "helpscroll", 2000) then return end
			if key ~= 1 and key ~= 3 then return end
			if not down then return end
			scrollHelp(player, key == 1)
		end)
	end
	--[[ End of file modes/parkour/interfaces/help.lua ]]--
	--[[ File modes/parkour/interfaces/leaderboard.lua ]]--
	local LeaderboardInterface
	do
		local community_images = {}
		local communities = {
			xx = "1651b327097.png",
			ar = "1651b32290a.png",
			bg = "1651b300203.png",
			br = "1651b3019c0.png",
			cn = "1651b3031bf.png",
			cz = "1651b304972.png",
			de = "1651b306152.png",
			ee = "1651b307973.png",
			en = "1723dc10ec2.png",
			e2 = "1723dc10ec2.png",
			es = "1651b309222.png",
			fi = "1651b30aa94.png",
			fr = "1651b30c284.png",
			gb = "1651b30da90.png",
			hr = "1651b30f25d.png",
			hu = "1651b310a3b.png",
			id = "1651b3121ec.png",
			he = "1651b3139ed.png",
			it = "1651b3151ac.png",
			jp = "1651b31696a.png",
			lt = "1651b31811c.png",
			lv = "1651b319906.png",
			nl = "1651b31b0dc.png",
			ph = "1651b31c891.png",
			pl = "1651b31e0cf.png",
			pt = "17459ce7e29.png",
			ro = "1651b31f950.png",
			ru = "1651b321113.png",
			tr = "1651b3240e8.png",
			vk = "1651b3258b3.png"
		}
		local separator = string.rep("¯", 50)
	
		LeaderboardInterface = Interface.new(168, 46, 465, 330, true)
			:avoidDoubleUpdates()
			:loadTemplate(WindowBackground)
			:setShowCheck(function(self, player, data, page, weekly)
				if not loaded_leaderboard and data ~= roomleaderboard then
					self:show(player, roomleaderboard, 0, 3)
					return false
				end
				if not data then
					self:show(player, leaderboard, 0, 2)
					return false
				end
				return true
			end)
	
			-- Titles
			:addTextArea({
				text = function(self, player)
					return string.format(
						"<p align='center'><font size='28'><B><D>%s</D></B></font>\n<font color='#32585E'>%s</font></p>",
						translatedMessage("leaderboard", player),
						separator
					)
				end,
				alpha = 0
			}):addTextArea({
				x = 12, y = 54,
				width = 50, height = 20,
				translation = "position",
				alpha = 0
			}):addTextArea({
				x = 78, y = 54,
				width = 176, height = 20,
				translation = "username",
				alpha = 0
			}):addTextArea({
				x = 267, y = 54,
				width = 70, height = 20,
				translation = "community",
				alpha = 0
			}):addTextArea({
				x = 350, y = 54,
				width = 105, height = 20,
				canUpdate = true,
				text = function(self, player, data, page, weekly)
					local header
	
					if weekly == 3 then
						header = translatedMessage("time", player)
					elseif weekly == 4 then
						header = translatedMessage("coins", player)
					else
						header = translatedMessage("completed", player)
					end
	
					return "<V><p align='center'>" .. header
				end,
				alpha = 0
			})
	
			-- Position
			:addTextArea({
				x = 15, y = 84,
				width = 50, height = 200,
	
				canUpdate = true,
				text = function(self, player, data, page, weekly)
					local positions = {}
					for index = 1, 14 do
						positions[index] = 14 * page + index
					end
					return "<font size='12'><p align='center'><v>#" .. table.concat(positions, "\n#")
				end,
				color = {0x203F43, 0x193E46, 1}
			})
	
			-- Player names
			:addTextArea({
				x = 78, y = 84,
				width = 176, height = 200,
	
				canUpdate = true,
				text = function(self, player, data, page, weekly)
					local hide_names = weekly == 4 and not ranks.admin[player]
					local names = {}
					local row, name, unknown, anonymous
					for index = 1, 14 do
						row = data[14 * page + index]
	
						if not row then
							if not unknown then
								unknown = translatedMessage("unknown", player)
							end
							names[index] = unknown
						elseif hide_names then
							if not anonymous then
								anonymous = translatedMessage("hidden_player", player)
							end
							names[index] = anonymous
						else
							names[index] = '<a href="event:profile:' .. row[2] .. '">' .. row[2] .. '</a>'
						end
					end
	
					if page == 0 then
						names[1] = "<cs>" .. names[1] .. "</cs>"
						names[2] = "<n>" .. names[2] .. "</n>"
						names[3] = "<ce>" .. names[3] .. "</ce>"
					end
	
					return "<font size='12'><p align='center'><t>" .. table.concat(names, "\n")
				end,
				color = {0x203F43, 0x193E46, 1}
			})
	
			-- Community
			:addTextArea({
				x = 267, y = 84,
				width = 70, height = 200,
				color = {0x203F43, 0x193E46, 1}
			}):onUpdate(function(self, player, data, page, weekly)
				if not community_images[player] then
					community_images[player] = {}
				else
					for index = 1, 14 do
						tfm.exec.removeImage(community_images[player][index])
					end
				end
	
				local x = self.x + 292
				local nextY = self.y + 88
				local row, image
				for index = 1, 14 do
					row = data[14 * page + index]
	
					if not row then
						image = communities.xx
					else
						image = communities[row[4]] or communities.xx
					end
	
					community_images[player][index] = tfm.exec.addImage(image, "~10", x, nextY, player)
					nextY = nextY + 14
				end
			end):onRemove(function(self, player)
				for index = 1, 14 do
					tfm.exec.removeImage(community_images[player][index])
				end
			end)
			
			-- Map count
			:addTextArea({
				x = 350, y = 84,
				width = 100, height = 200,
	
				canUpdate = true,
				text = function(self, player, data, page, weekly)
					local maps = {}
					for index = 1, 14 do
						row = data[14 * page + index]
	
						if not row then
							maps[index] = 0
						else
							maps[index] = row[3]
						end
					end
					return "<font size='12'><p align='center'><vp>" .. table.concat(maps, "\n")
				end,
				color = {0x203F43, 0x193E46, 1}
			})
	
			:addTextArea({
				text = "<a href='event:leaderboard_button'><font color='#b84c36' size='15'><b>X</b></font></a>",
				alpha = 0,
				x = 440, y = 5,
				width = 20, height = 20
			})
	
			-- Pagination buttons
			:loadComponent( -- Left arrow
				Button.new():setText("&lt;")
	
				:onClick(function(self, player)
					local args = self.parent.args[player]
					self.parent:update(player, args[1], math.max(args[2] - 1, 0), args[3])
				end)
	
				:canUpdate(true):onUpdate(function(self, player, data, page)
					if page == 0 then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(17, 300):setSize(40, 20)
			):loadComponent( -- Right arrow
				Button.new():setText("&gt;")
	
				:onClick(function(self, player)
					local args = self.parent.args[player]
					local data = args[1]
					local page = args[2]
					local weekly = args[3]
					page = math.min(page + 1, weekly == 1 and 1 or (weekly == 2 or weekly == 4) and 4 or weekly == 3 and 6)
					self.parent:update(player, data, page, weekly)
				end)
	
				:canUpdate(true):onUpdate(function(self, player, data, page, weekly)
					if (page == 1 and weekly == 1) or (page == 4 and (weekly == 2 or weekly == 4)) or (page == 6 and weekly == 3) then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(412, 300):setSize(40, 20)
			)
	
			-- Leaderboard type
			:loadComponent( -- Overall button
				Button.new()
	
				:onClick(function(self, player)
					local args = self.parent.args[player]
					local lbtype = args[3]
					if lbtype == 2 then return end
					if not loaded_leaderboard then
						translatedChatMessage("leaderboard_not_loaded", player)
						return
					end
					self.parent:update(player, leaderboard, 0, 2)
				end):canUpdate(true)
				:onUpdate(function(self, player, data, page, weekly)
					if weekly == 2 then
						self:disable(player)
					else
						self:enable(player)
					end
				end):setPosition(140, 290)
				:setImage({
					image = function(self, player)
						if self.button.enabled[player] then
							return "img@199eabf6f71"
						else
							return "img@199eabf292b"
						end
					end,
					canUpdate = true,
				}, 30, 30)
			):loadComponent( -- Weekly button
				Button.new()
	
				:onClick(function(self, player)
					local args = self.parent.args[player]
					local lbtype = args[3]
					if lbtype == 1 then return end
					if not loaded_leaderboard then
						translatedChatMessage("leaderboard_not_loaded", player)
						return
					end
					self.parent:update(player, weekleaderboard, 0, 1)
				end)
	
				:canUpdate(true):onUpdate(function(self, player, data, page, weekly)
					if weekly == 1 then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(190, 290)
				:setImage({
					image = function(self, player)
						if self.button.enabled[player] then
							return "img@199eabf55f0"
						else
							return "img@199eabf32ef"
						end
					end,
					canUpdate = true,
				}, 30, 30)
			):loadComponent( -- Coin button
				Button.new()
	
				:onClick(function(self, player)
					local args = self.parent.args[player]
					local lbtype = args[3]
					if lbtype == 4 then return end
					if not loaded_leaderboard then
						translatedChatMessage("leaderboard_not_loaded", player)
						return
					end
					self.parent:update(player, coinleaderboard, 0, 4)
				end)
	
				:canUpdate(true):onUpdate(function(self, player, data, page, weekly)
					if weekly == 4 then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
				:setPosition(240, 290)
				:setImage({
					image = function(self, player)
						if self.button.enabled[player] then
							return "img@199eac6e20c"
						else
							return "img@199eac6d471"
						end
					end,
					canUpdate = true,
				}, 30, 30)
			):loadComponent( -- Room button
				Button.new()
	
				:onClick(function(self, player)
					local args = self.parent.args[player]
					local lbtype = args[3]
					if lbtype == 3 then return end
					self.parent:update(player, roomleaderboard, 0, 3)
				end)
	
				:canUpdate(true):onUpdate(function(self, player, data, page, weekly)
					if weekly == 3 then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(290, 290)
				:setImage({
					image = function(self, player)
						if self.button.enabled[player] then
							return "img@199eabf7749"
						else
							return "img@199eabf3fc7"
						end
					end,
					canUpdate = true,
				}, 30, 30)
			)
	end
	--[[ End of file modes/parkour/interfaces/leaderboard.lua ]]--
	--[[ File modes/parkour/interfaces/newbadge.lua ]]--
	do
		NewBadgeInterface = Interface.new(320, 100, 200, 200, true)
			:loadTemplate(WindowBackground)
	
			:setShowCheck(function(self, player, group, badge)
				if self.open[player] then
					self:update(player, group, badge)
					return false
				end
				return true
			end)
	
			:addImage({
				image = function(self, player, group, badge)
					return badges[group][badge][3]
				end,
				target = "~10",
				x = 100, y = 55,
				anchorX = 0.5, anchorY = 0.5,
				canUpdate = true,
			})
	
			:addTextArea({
				alpha = 0,
				x = 5, y = 110,
				width = 190,
				height = 60,
				canUpdate = true,
				text = function(self, player, group, badge)
					return "<v>" .. translatedMessage("help_badge_" .. badges[group][badge][1], player)
				end
			})
	
			:loadComponent(
				Button.new():setTranslation("close")
	
				:onClick(function(self, player)
					self.parent:remove(player)
				end)
	
				:setSize(180, 15):setPosition(10, 175)
			)
	end
	--[[ End of file modes/parkour/interfaces/newbadge.lua ]]--
	--[[ File modes/parkour/interfaces/npc.lua ]]--
	do
	local closeButton = Button.new()
	NPCInterface = Interface.new(200, 35, 400, 350, true)
		:loadTemplate(WindowBackground)
		:setShowCheck(function(self, player)
			return true
		end)
	
		:addTextArea({ -- Title
			x = 10, y = 5,
			width = 380, height = 30,
			canUpdate = true,
			text = function(self, player, data)
				return "<p align='center'><font size='20'><B><D>" .. data.name
			end,
			alpha = 0
		})
	
		:addTextArea({ -- Message Background
			x = 10, y = 45,
			width = 380, height = 40,
			alpha = 1,
			color = {0x314e57, 0x314e57},
			canUpdate = true,
			text = function(self, player, data, message)
				return '<p align="center">' ..  translatedMessage(message and message or data.message, player)
			end
		})
	
		:addTextArea({ -- Left Background
			x = 10, y = 105,
			width = 180, height = 200,
			alpha = 1,
			color = {0x314e57, 0x314e57}
		})
		:addImage({ -- Left Image
			image = function(self, player, data)
				return data.left_image
			end,
			target = "~10",
			x = 100, y = 195,
			anchorX = 0.5, anchorY = 0.5,
		})
		:addTextArea({ -- Left Amount
			x = 10, y = 105,
			width = 180, height = 20,
			alpha = 0,
			canUpdate = true,
			text = function(self, player, data)
				return "<p align='right'><font color='#ffffff' size='14' face='Verdana'><b>" .. (data.left_amount or "")
			end
		})
		:loadComponent(
			Button.new()
			:setText(function(self, player)
				local data = self.parent.args[player][1]
				local confirming = self.parent.args[player][3]
				if not data.left_button then return '' end
				if confirming == true then return translatedMessage('yes', player) end
				return translatedMessage(data.left_button, player)
			end)
			:onClick(function(self, player)
				if eventTradeNPC then
					local data = self.parent.args[player][1]
					local confirming = self.parent.args[player][3]
					if confirming ~= true then
						self.parent:update(player, data, nil, true)
						return
					end
					eventTradeNPC(player, data, true)
				end
			end)
			:canUpdate(true):onUpdate(function(self, player)
				local data = self.parent.args[player][1]
				if data.left_disabled then
					self:disable(player)
				else
					self:enable(player)
				end
			end)
			:setPosition(25, 285):setSize(150, 15)
		)
	
		:addTextArea({ -- Right Background
			x = 210, y = 105,
			width = 180, height = 200,
			alpha = 1,
			color = {0x314e57, 0x314e57}
		})
		:addImage({ -- Right Image
			canUpdate = true,
			image = function(self, player, data)
				return data.right_image
			end,
			target = "~10",
			x = 300, y = 195,
			anchorX = 0.5, anchorY = 0.5,
		})
		:addTextArea({ -- Right Amount
			x = 210, y = 105,
			width = 180, height = 20,
			alpha = 0,
			canUpdate = true,
			text = function(self, player, data)
				return "<p align='right'><font color='#ffffff' size='14' face='Verdana'><b>" .. (data.right_amount or "")
			end
		})
		:loadComponent(
			Button.new()
			:setText(function(self, player)
				local data = self.parent.args[player][1]
				if not data.right_button then return '' end
				local confirming = self.parent.args[player][3]
				if confirming == false then return translatedMessage('yes', player) end
				return translatedMessage(data.right_button, player)
			end)
			:onClick(function(self, player)
				if eventTradeNPC then
					local data = self.parent.args[player][1]
					local confirming = self.parent.args[player][3]
					if confirming ~= false then
						confirming = false
						self.parent:update(player, data, nil, false)
						return
					end
					eventTradeNPC(player, data, false)
				end
			end)
			:canUpdate(true):onUpdate(function(self, player)
				local data = self.parent.args[player][1]
				if data.right_disabled then
					self:disable(player)
				else
					self:enable(player)
				end
			end)
			:setPosition(225, 285):setSize(150, 15)
		)
	
		-- Close Button
		:loadComponent(
			Button.new():setTranslation("close")
			:onClick(function(self, player)
				self.parent:remove(player)
			end)
			:setPosition(100, 325):setSize(200, 15)
		)
	
		-- Left Button
		:loadComponent(
			Button.new():setText("&lt;&lt;")
			:onClick(function(self, player)
				local data = self.parent.args[player][1]
				if data.prev then
					self.parent:update(player, data.prev)
				end
			end)
			:canUpdate(true):onUpdate(function(self, player)
				local data = self.parent.args[player][1]
				if data.prev then
					self:enable(player)
				else
					self:disable(player)
				end
			end)
			:setPosition(10, 325):setSize(75, 15)
		)
	
		-- Right Button
		:loadComponent(
			Button.new():setText(">>")
			:onClick(function(self, player)
				local data = self.parent.args[player][1]
				if data.next then
					self.parent:update(player, data.next)
				end
			end)
			:canUpdate(true):onUpdate(function(self, player)
				local data = self.parent.args[player][1]
				if data.next then
					self:enable(player)
				else
					self:disable(player)
				end
			end)
			:setPosition(315, 325):setSize(75, 15)
		)
	end
	--[[ End of file modes/parkour/interfaces/npc.lua ]]--
	--[[ File modes/parkour/interfaces/options.lua ]]--
	local OptionsInterface = Interface.new(168, 46, 465, 330, true)
	OptionsInterface
		:loadTemplate(WindowBackground)
		:addTextArea({
			text = function(self, player)
				return translatedMessage("options", player)
					:format((keyboard.bindings[
						players_file[player].settings[2] == 46 and 77
						or players_file[player].settings[2]
					] or "?"):gsub('\n', ' '))
			end,
			alpha = 0
		})
		:loadComponent(
			Button.new():setTranslation("close")
			:onClick(function(self, player)
				self.parent:remove(player)
			end)
			:setPosition(10, 305):setSize(445, 15)
		)
		:onRemove(function(self, player)
			savePlayerData(player)
		end)
	
		:loadComponent(
			Toggle.new(435, 55, false)
			:onToggle(function(self, player, state) -- qwerty or azerty keyboard
				players_file[player].settings[5] = state and 1 or 0
	
				if victory[player] then
					unbind(player)
					if not no_powers[player] then
						bindNecessary(player)
					end
				end
			end)
			:onUpdate(function(self, player)
				local setting = players_file[player].settings[5] == 1
				if (self.state[player] and not setting) or (not self.state[player] and setting) then
					self:toggle(player)
				end
			end)
		)
		:loadComponent(
			Toggle.new(435, 81, false)
			:onToggle(function(self, player, state) -- Any or M or DEL for mort
				local previous_key = players_file[player].settings[2]
				local key = state and (previous_key ~= 46 and previous_key or 77) or 46
				players_file[player].settings[2] = key
	
				if state then
					bindKeyboard(player, key, true, true)
					bindKeyboard(player, 46, true, false)
				else
					bindKeyboard(player, previous_key, true, false)
					bindKeyboard(player, 46, true, true)
				end
	
				OptionsInterface:remove(player)
				OptionsInterface:show(player)
			end)
			:onUpdate(function(self, player)
				local setting = players_file[player].settings[2] ~= 46
				if (self.state[player] and not setting) or (not self.state[player] and setting) then
					self:toggle(player)
				end
			end)
		)
		:loadComponent(
			Toggle.new(435, 107, false)
			:onToggle(function(self, player, state) -- powers cooldown
				players_file[player].settings[3] = state and 1 or 0
			end)
			:onUpdate(function(self, player)
				local setting = players_file[player].settings[3] == 1
				if (self.state[player] and not setting) or (not self.state[player] and setting) then
					self:toggle(player)
				end
			end)
		)
		:loadComponent(
			Toggle.new(435, 133, false)
			:onToggle(function(self, player, state) -- interface buttons
				players_file[player].settings[4] = state and 1 or 0
	
				if state then
					GameInterface:show(player)
				else
					GameInterface:remove(player)
				end
			end)
			:onUpdate(function(self, player)
				local setting = players_file[player].settings[4] == 1
				if (self.state[player] and not setting) or (not self.state[player] and setting) then
					self:toggle(player)
				end
			end)
		)
		:loadComponent(
			Toggle.new(435, 159, false)
			:onToggle(function(self, player, state) -- welcome message
				players_file[player].settings[6] = state and 1 or 0
			end)
			:onUpdate(function(self, player)
				local setting = players_file[player].settings[6] == 1
				if (self.state[player] and not setting) or (not self.state[player] and setting) then
					self:toggle(player)
				end
			end)
		)
		:loadComponent(
			Toggle.new(435, 185, false)
			:onToggle(function(self, player, state) -- congrats messages
				players_file[player].settings[7] = state and 1 or 0
			end)
			:onUpdate(function(self, player)
				local setting = players_file[player].settings[7] == 1
				if (self.state[player] and not setting) or (not self.state[player] and setting) then
					self:toggle(player)
				end
			end)
		)
		:loadComponent(
			Toggle.new(435, 211, false)
			:onToggle(function(self, player, state) -- no help indicator
				players_file[player].settings[8] = state and 1 or 0
	
				if not state then
					if no_help[player] then
						tfm.exec.removeImage(no_help[player])
						no_help[player] = nil
					end
				else
					no_help[player] = tfm.exec.addImage("1722eeef19f.png", "$" .. player, -10, -35)
					translatedChatMessage("nohelp", player)
				end
			end)
			:onUpdate(function(self, player)
				local setting = players_file[player].settings[8] == 1
				if (self.state[player] and not setting) or (not self.state[player] and setting) then
					self:toggle(player)
				end
			end)
		)
		:loadComponent(
			Toggle.new(435, 237, false)
			:onToggle(function(self, player, state) -- disable ui hotkeys
				players_file[player].settings[9] = state and 1 or nil
			end)
			:onUpdate(function(self, player)
				local setting = players_file[player].settings[9] == 1
				if (self.state[player] and not setting) or (not self.state[player] and setting) then
					self:toggle(player)
				end
			end)
		)
	
	onEvent("ParsedTextAreaCallback", function(id, player, action, args)
		if not OptionsInterface.open[player] then return end
	
		if action == "keyboardmort" then
			if not checkCooldown(player, "changeKeys", 1000) then return end
	
			if Keyboard.open[player] then
				Keyboard:remove(player)
				return
			end
	
			local qwerty = players_file[player] and players_file[player].settings[5] == 1
	
			Keyboard:show(player, qwerty, numkey, keyname) -- numkey, keyname
		elseif Keyboard.open[player] and action == "keyboard" then
			if not checkCooldown(player, "changeKeys", 1000) then return end
	
			local binding = keyboard.bindings[args]
			if not binding then return end
			if not players_file[player] then return end
	
			local previous_key = players_file[player].settings[2]
			players_file[player].settings[2] = binding
	
			bindKeyboard(player, previous_key, true, false)
			bindKeyboard(player, binding, true, true)
	
			savePlayerData(player)
	
			Keyboard:remove(player)
	
			-- Update key
			OptionsInterface:remove(player)
			OptionsInterface:show(player)
		end
	end)
	--[[ End of file modes/parkour/interfaces/options.lua ]]--
	--[[ File modes/parkour/interfaces/poll.lua ]]--
	local polls
	do
		polls = {}
	
		local pollSizes = {
			tiny = {
				{200, 130, 400, 140, true},
				minOptions = 2,
				maxOptions = 2,
				optionY = 85
			},
	
			small = {
				{200, 100, 400, 200, true},
				minOptions = 2,
				maxOptions = 4,
				optionY = 85
			},
	
			medium = {
				{200, 80, 400, 260, true},
				minOptions = 2,
				maxOptions = 6,
				optionY = 85
			},
	
			big = {
				{200, 50, 400, 320, true},
				minOptions = 2,
				maxOptions = 8,
				optionY = 85
			}
		}
	
		local poll, offset
		for name, data in next, pollSizes do
			polls[name] = {}
	
			for options = data.minOptions, data.maxOptions do
				local text_fnc = function(self, player, translation, title)
					local text
					if translation then
						text = translatedMessage(title, player)
					else
						text = title
					end
					return "<font size='13'><v>[#parkour]</v> " .. text
				end
	
				result = Interface.new(table.unpack(data[1]))
				result.y = result.y - 15
	
				result.height = result.height + 30
				result:loadTemplate(WindowBackground)
					:addTextArea({
						alpha = 0, y = 0,
						text = text_fnc
					})
	
				poll = Interface.new(table.unpack(data[1]))
					:loadTemplate(WindowBackground)
					:addTextArea({
						alpha = 0, y = 0,
						text = text_fnc
					})
	
				offset = data.optionY + 30 * (data.maxOptions - options)
	
				for button = 1, options do
					local component = Button.new():setText(function(self, player, translation, title, buttons, results)
							local text
							if translation then
								text = translatedMessage(buttons[button], player)
							else
								text = buttons[button]
							end
	
							if results then
								local percentage = 100 * results[button] / results.total
								if percentage ~= percentage then -- NaN
									percentage = 0
								end
	
								return string.format(text .. " - %.2f%% (%s)", percentage, results[button])
							end
							return text
						end)
	
						:canUpdate(true):onUpdate(function(self, player, translation, title, buttons, results)
							if results then
								self:disable(player)
							else
								self:enable(player)
							end
						end)
	
						:onClick(function(self, player)
							if eventPollVote then
								eventPollVote(self.parent, player, button)
							end
						end)
	
						:setPosition(10, offset):setSize(poll.width - 20, 15)
	
					result:loadComponent(component)
					poll:loadComponent(component)
					offset = offset + 30
				end
	
				result:loadComponent(
					Button.new():setTranslation("close")
	
					:onClick(function(self, player)
						self.parent:remove(player)
					end)
	
					:setPosition(10, offset):setSize(poll.width - 20, 15)
				)
	
				poll.closer = result
				polls[name][options] = poll
			end
		end
	end
	--[[ End of file modes/parkour/interfaces/poll.lua ]]--
	--[[ File modes/parkour/interfaces/powers.lua ]]--
	local PowersInterface
	do
		local selection, power
		for index = 1, #powers do
			selection = 1
			power = powers[index]
			if power.default then
				power.key = keyboard.keys[ power.default[1] ][ power.default[2] ]
	
				for layer = 1, power.default[1] - 1 do
					selection = selection + #keyboard.keys[layer]
				end
	
				power.default = selection + power.default[2]
			end
		end
	
		local images = {}
	
		local function getPlayerPower(player, power)
			local upgrades = power.upgrades
			if upgrades then
				local completed = players_file[player].c
				local pos = leaderboard[player] or max_leaderboard_rows + 1
				for index = #upgrades, 1, -1 do
					if upgrades[index].ranking then
						if pos <= upgrades[index].ranking then
							return upgrades[index]
						end
					elseif upgrades[index].maps <= completed then
						return upgrades[index]
					end
				end
			end
			return power
		end
	
		local function rebindKeys(player, power, old, new)
			power = getPowerUpgrade(
				players_file[player].c,
				leaderboard[player] or max_leaderboard_rows + 1,
				powers[power], true
			)
			if not power then return end
	
			local triggers = keys.triggers[player]
			local oldPowers = triggers[old]
			if oldPowers then
				if oldPowers._count == 1 then
					triggers[old] = nil
					bindKeyboard(player, old, true, false)
				else
					for index = 1, oldPowers._count do
						if oldPowers[index] == power then
							oldPowers[index] = nil
							break
						end
					end
	
					local delete = true
					for index = 1, oldPowers._count do
						if oldPowers[index] then
							delete = false
							break
						end
					end
					if delete then
						triggers[old] = nil
						bindKeyboard(player, old, true, false)
					end
				end
			end
	
			if not new then return end
	
			if not triggers[new] then
				triggers[new] = {_count = 1, [1] = power}
				bindKeyboard(player, new, true, true)
			else
				triggers[new]._count = triggers[new]._count + 1
				triggers[new][ triggers[new]._count ] = power
			end
		end
	
		local defaultKeyToggle
		PowersInterface = Interface.new(55, 28, 685, 366, true)
			:setDefaultArgs(1)
	
			:addImage({
				image = "173d539e4a0.png",
				target = ":1",
				y = -5, x = -5
			})
	
			:addTextArea({
				text = function(self, player, power)
					return translatedMessage("maps_info", player, players_file[player].c)
				end,
				alpha = 0,
				x = 525, y = 5,
				width = 150, height = 50
			})
	
			:addTextArea({
				text = "<a href='event:powers'><font color='#b84c36' size='15'><b>X</b></font></a>",
				alpha = 0,
				x = 665, y = 0,
				width = 20, height = 20
			})
	
			:addTextArea({
				text = function(self, player, power)
					return translatedMessage("weekly_info", player, weekleaderboard[player] and ("#" .. weekleaderboard[player]) or "N/A")
				end,
				alpha = 0,
				x = 525, y = 45,
				width = 150, height = 50
			})
	
			:addTextArea({
				text = function(self, player, power)
					return translatedMessage("overall_info", player, leaderboard[player] and ("#" .. leaderboard[player]) or "N/A")
				end,
				alpha = 0,
				x = 520, y = 85,
				width = 160, height = 50
			})
	
			:addTextArea({
				canUpdate = true,
				text = function(self, player, power)
					local upgrades, completed = powers[power].upgrades, players_file[player].c
					local pos = leaderboard[player] or max_leaderboard_rows + 1
					local cond
					if powers[power].ranking then
						cond = pos <= powers[power].ranking
					else
						cond = completed >= powers[power].maps
					end
	
					if cond then
						if upgrades then
							for index = 1, #upgrades do
								if upgrades[index].ranking then
									if pos > upgrades[index].ranking then
										return translatedMessage(
											"upgrade_power_rank", player,
											"#" .. upgrades[index].ranking, translatedMessage(upgrades[index].name, player)
										)
									end
								elseif completed < upgrades[index].maps then
									return translatedMessage(
										"upgrade_power", player,
										upgrades[index].maps, translatedMessage(upgrades[index].name, player)
									)
								end
							end
						end
						return ""
					end
	
					if powers[power].ranking then
						return translatedMessage(
							"unlock_power_rank", player,
							"#" .. powers[power].ranking, translatedMessage(powers[power].name, player)
						)
					end
					return translatedMessage(
						"unlock_power", player,
						powers[power].maps, translatedMessage(powers[power].name, player)
					)
				end,
				alpha = 0,
				x = 5, y = 70,
				width = 185, height = 70
			})
	
			:addTextArea({
				canUpdate = true,
				text = function(self, player, power)
					local name = getPlayerPower(player, powers[power]).name
					return "<p align='center'><font size='20'><vp><b>" .. translatedMessage(name, player)
				end,
				alpha = 0,
				height = 50, width = 485,
				x = 100
			})
	
			:addTextArea({
				x = 37, y = 5,
				alpha = 0,
				width = 400,
				translation = "power_options",
				canUpdate = false
			})
			:loadComponent(
				Toggle.new(10, 10, false)
				:onToggle(function(self, player, state)
					if Keyboard.open[player] then
						local power = self.parent.args[player][1]
						if keys[player][power] then
							Keyboard:update(player, state, nil, keyboard.bindings[ keys[player][power] ])
						else
							Keyboard:update(player, state, powers[power].default)
						end
					elseif Keyboard.args[player] then
						Keyboard.args[player][1] = state
					end
	
					players_file[player].settings[5] = state and 1 or 0
	
					if victory[player] then
						unbind(player)
						if not no_powers[player] then
							bindNecessary(player)
						end
					end
	
					savePlayerData(player)
				end)
				:onUpdate(function(self, player)
					local state = not not self.state[player]
					local setting = players_file[player].settings[5] == 1
					if state ~= setting then
						self:toggle(player)
					end
				end)
			)
			:loadComponent(
				Toggle.new(10, 36, false)
				:onToggle(function(self, player, state)
					eventParsedTextAreaCallback(0, player, "prof_maps", state and "private" or "public")
				end)
				:onUpdate(function(self, player)
					local state = not not self.state[player]
					local setting = not not players_file[player].private_maps
					if state ~= setting then
						self:toggle(player)
					end
				end)
			)
			:loadComponent(
				Toggle.new(10, 62, false)
				:onToggle(function(self, player, state)
					if not state or not Keyboard.open[player] then
						self:toggle(player)
	
					else
						local power = PowersInterface.args[player][1]
						local pkeys = players_file[player].keys
	
						local key
						if powers[power].key and powers[power].key[1] then -- variation qwerty/azerty
							local setting = players_file[player].settings[5] + 1
							key = powers[power].key[setting]
						else
							key = powers[power].key
						end
						local old = keys[player][power]
						local new = keyboard.bindings[key]
	
						keys[player][power] = new
						pkeys[power] = 0
	
						for index = 1, power do
							if not pkeys[index] then
								pkeys[index] = 0
							end
						end
	
						savePlayerData(player)
	
						Keyboard:update(player, Keyboard.args[player][1], nil, key)
	
						if not keys.triggers[player] then return end
						rebindKeys(player, power, old, new)
					end
				end)
				:onUpdate(function(self, player)
					if not self.canUpdate then
						defaultKeyToggle = self
	
						local textareas = self.parent.textareas
						local clickable = textareas[ self.id - textareas[1].id + 2 ]
	
						self.canUpdate = true
						clickable.canUpdate = true
					end
	
					local power = PowersInterface.args[player][1]
					local key = players_file[player].keys[power]
	
					local state = key == 0 or not key
	
					if (not not self.state[player]) ~= state then
						self:toggle(player)
					end
				end)
			)
	
			:onUpdate(function(self, player, power)
				if not images[player] then
					images[player] = {}
				else
					for idx = 1, 4 do
						if images[player][idx] then
							tfm.exec.removeImage(images[player][idx])
						end
					end
				end
	
				local numkey = powers[power].default
				local keyname
				if keys[player][power] then
					numkey = nil
					keyname = keyboard.bindings[ keys[player][power] ]
				end
	
				if not Keyboard.open[player] then
					local qwerty = (self.open[player] and Keyboard.args[player][1] or
									players_file[player].settings[5] == 1)
	
					Keyboard:show(player, qwerty, numkey, keyname)
				else
					Keyboard:update(player, Keyboard.args[player][1], numkey, keyname)
				end
	
				local completed = players_file[player].c
				local pos = leaderboard[player] or max_leaderboard_rows + 1
				local img, cond
				if power > 1 then
					if powers[power - 1].ranking then
						cond = pos <= powers[power - 1].ranking
					else
						cond = completed >= powers[power - 1].maps
					end
	
					if cond then
						img = getPlayerPower(player, powers[power - 1])
					else
						img = powers[power - 1]
					end
					images[player][1] = tfm.exec.addImage(
						img[(not cond) and "lockedSmall" or "small"],
						":2", self.x + 240 - img.smallX, self.y + 50 + img.smallY, player,
						img.smallScale, img.smallScale
					)
				end
	
				if powers[power].ranking then
					cond = pos <= powers[power].ranking
				else
					cond = completed >= powers[power].maps
				end
	
				if cond then
					img = getPlayerPower(player, powers[power])
				else
					img = powers[power]
				end
				images[player][2] = tfm.exec.addImage(
					img[(not cond) and "lockedBig" or "big"],
					":3", self.x + 300 + img.bigX, self.y + 30 + img.bigY, player
				)
	
				if power < #powers then
					if powers[power + 1].ranking then
						cond = pos <= powers[power + 1].ranking
					else
						cond = completed >= powers[power + 1].maps
					end
	
					if cond then
						img = getPlayerPower(player, powers[power + 1])
					else
						img = powers[power + 1]
					end
					images[player][3] = tfm.exec.addImage(
						img[(not cond) and "lockedSmall" or "small"],
						":4", self.x + 380 + img.smallX, self.y + 50 + img.smallY, player,
						img.smallScale, img.smallScale
					)
				end
			end)
			:onRemove(function(self, player)
				Keyboard:remove(player)
	
				for idx = 1, 4 do
					if images[player][idx] then
						tfm.exec.removeImage(images[player][idx])
					end
				end
			end)
	
			:addImage({
				image = "173d9bf80a1.png",
				target = ":5",
				x = 195, y = 50
			})
			:addTextArea({
				canUpdate = true,
				x = 193, y = 47,
				text = function(self, player, power)
					if power > 1 then
						return "<a href='event:power:" .. (power - 1) .. "'>\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n"
					end
					return ""
				end,
				width = 26, height = 55,
				alpha = 0
			})
	
			:addImage({
				image = "173d9bfa12a.png",
				target = ":6",
				x = 460, y = 50
			})
			:addTextArea({
				canUpdate = true,
				x = 458, y = 47,
				text = function(self, player, power)
					if power < #powers then
						return "<a href='event:power:" .. (power + 1) .. "'>\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n\n"
					end
					return ""
				end,
				width = 26, height = 55,
				alpha = 0
			})
	
		onEvent("ParsedTextAreaCallback", function(id, player, action, args)
			if not PowersInterface.open[player] then return end
	
			if action == "power" then
				if not checkCooldown(player, "showpowers", 1000) then return end
				local page = tonumber(args)
	
				if page and page > 0 and page <= #powers then
					PowersInterface:update(player, page)
				end
			elseif Keyboard.open[player] and action == "keyboard" then
				if not checkCooldown(player, "changeKeys", 1000) then return end
				if not players_file[player] then return end
	
				local binding = keyboard.bindings[args]
				if binding then
					Keyboard:update(player, Keyboard.args[player][1], nil, args)
	
					if defaultKeyToggle and defaultKeyToggle.state[player] then
						defaultKeyToggle:toggle(player)
					end
	
					local power = PowersInterface.args[player][1]
					local old = keys[player][power]
					if old == binding then return end
	
					if not old then
						if powers[power].key and powers[power].key[1] then -- variation qwerty/azerty
							old = keyboard.bindings[ powers[power].key[ players_file[player].settings[5] + 1 ] ]
						else
							old = keyboard.bindings[ powers[power].key ]
						end
					end
	
					local pkeys = players_file[player].keys
					local count = 0
					for index = 1, #pkeys do
						if pkeys[index] == binding then
							count = count + 1
						end
					end
	
					if count >= 2 then
						return translatedChatMessage("max_power_keys", player, 2)
					end
	
					pkeys[power] = binding
					for index = 1, power do
						if not pkeys[index] then
							pkeys[index] = 0
						end
					end
	
					keys[player][power] = binding
					savePlayerData(player)
	
					if not keys.triggers[player] then return end
					rebindKeys(player, power, old, binding)
				end
			end
		end)
	end
	--[[ End of file modes/parkour/interfaces/powers.lua ]]--
	--[[ File modes/parkour/interfaces/profile.lua ]]--
	local Profile
	do
		local nameCache = {}
		local function formatName(name)
			if nameCache[name] then
				return nameCache[name]
			end
	
			nameCache[name] = string.gsub(
				string.gsub(name, "(#%d%d%d%d)", "<font size='15'><g>%1</g></font>"),
				"([Hh]t)tp", "%1<->tp"
			)
			return nameCache[name]
		end
	
		local staff = {
			{"admin", "172e0cf7ce5.png"},
			{"bot", "172e0cf7ce5.png"},
			{"mod", "173eeb6cd94.png"},
			{"mapper", "17323cc35d1.png"},
			{"translator", "173f3263916.png"}
		}
		local images = {}
		local badgeTAs = {}
	
		for i=1, #badges do
			badgeTAs[i] = allocateId("textarea", 20000)
		end
	
		Profile = Interface.new(200, 30, 400, 360, true)
			:setShowCheck(function(self, player, profile, data)
				local file = data or players_file[profile]
				return (file
						and file.v == data_version)
			end)
			:loadTemplate(WindowBackground)
	
			:addTextArea({
				x = 10, y = 270,
				width = 380,
				height = 80,
				color = {0x0C1A1E, 0x0C1A1E, 1},
			})
	
			:addTextArea({
				alpha = 0,
				x = 5, y = 5,
				width = 370,
				height = 100,
				canUpdate = true,
				text = function(self, player, profile)
					return "<font size='20' face='Verdana'><v><b>" .. formatName(profile)
				end
			})
			:addTextArea({
				x = 10, y = 45, height = 1, width = 380,
				border = 0x9d7043
			})
			:addTextArea({
				x = 5, y = 47, height = 1, width = 390,
				color = {0x1c3a3e, 0x1c3a3e, 1}
			})
	
			:onUpdate(function(self, player, profile, data)
				local container = images[player]
				if not container then
					container = {_count = 0}
					images[player] = container
				else
					for index = 1, container._count do
						tfm.exec.removeImage(container[index])
					end
					container._count = 0
				end
	
				local x = self.x + 355
				if not (data or players_file[profile]).hidden then
					for index = 1, #staff do
						if ranks[ staff[index][1] ][profile] then
							container._count = container._count + 1
							container[ container._count ] = tfm.exec.addImage(staff[index][2], "~1", x, self.y + 10, player)
							x = x - 25
						end
					end
				end
	
				x = self.x + 15
				local limit = x + 40 * 9
				local y = self.y + 275
				local pbg = (data or players_file[profile]).badges
				if pbg then
					local badge
					for index = 1, #badges do
						if pbg[index] and pbg[index] > 0 then
							badge = badges[index][pbg[index]]
	
							container._count = container._count + 1
							container[ container._count ] = tfm.exec.addImage(badge[2], "~1", x, y, player)
							ui.addTextArea(
								badgeTAs[index],
								"<a href='event:big_badge:" .. index .. ":" .. pbg[index] .. "'>\n\n\n\n\n\n",
								player, x, y, 30, 30,
								0, 0, 0, true
							)
	
							x = x + 40
							if x >= limit then
								x = self.x + 15
								y = y + 40
							end
						else
							ui.removeTextArea(badgeTAs[index], player)
						end
					end
				end
			end)
			:onRemove(function(self, player, profile)
				for index = 1, images[player]._count do
					tfm.exec.removeImage(images[player][index])
				end
				for index = 1, #badges do
					ui.removeTextArea(badgeTAs[index], player)
				end
				images[player]._count = 0
			end)
	
			:addTextArea({
				x = 5, y = 50,
				canUpdate = true,
				text = function(self, player, profile, data)
					local file = (data or players_file[profile])
					local displayStats = (not file.private_maps or player == profile or (perms[player] and perms[player].see_private_maps))
	
					return translatedMessage(
						"profile", player,
						file.private_maps and translatedMessage("private_maps", player) or "",
	
						displayStats and string.format(
							"<%s>★ %s</%s> <G>-</G> <%s>★★ %s</%s> <G>-</G> <%s>★★★ %s</%s>\n\n",
							difficulty_color[1], file.dc[1], difficulty_color[1],
							difficulty_color[2], file.dc[2], difficulty_color[2],
							difficulty_color[3], file.dc[3], difficulty_color[3]
						) or "",
	
						displayStats and translatedMessage("map_count", player, file.c, file.week[1], #file.hour) or "",
	
						profile == player and string.format(
							"<a href='event:prof_maps:%s'><j>[%s]</j></a>",
							file.private_maps and "public" or "private",
							translatedMessage(file.private_maps and "make_public" or "make_private", player)
						) or "",
	
						leaderboard[profile] and ("#" .. leaderboard[profile]) or "N/A",
	
						weekleaderboard[profile] and ("#" .. weekleaderboard[profile]) or "N/A",
	
						displayStats and translatedMessage("title_count", player, file.tc, file.cc) or "",
	
						displayStats and translatedMessage(
							"quest_stats",
							player,
							file:quest_completions(5), file:quest_completions(1),
							file:quest_streak(5), file:quest_streak(1)
						) or ""
					)
				end,
				alpha = 0, height = 200
			})
	
			:addTextArea({
				x = 5, y = 245,
				canUpdate = true,
				text = function(self, player, profile, data)
					local count = 0
					local pbg = (data or players_file[profile]).badges
					if pbg then
						for index = 1, #badges do
							if pbg[index] and pbg[index] > 0 then
								count = count + 1
							end
						end
					end
					return translatedMessage("badges", player, count)
				end,
				height = 20,
				alpha = 0
			})
	
			:addTextArea({
				text = "<a href='event:hideprofile'><font color='#b84c36' size='15'><b>X</b></font></a>",
				alpha = 0,
				x = 380, y = 0,
				width = 20, height = 20
			})
	
		onEvent("ParsedTextAreaCallback", function(id, player, action, args)
			if action == "big_badge" then
				if not checkCooldown(player, "big_badge", 2000) then return end
				local group, badge = args:match("(%d+):(%d+)")
				group = tonumber(group)
				badge = tonumber(badge)
				if not group or not badge or not badges[group] or not badges[group][badge] then
					return
				end
				NewBadgeInterface:show(player, group, badge)
			elseif action == "prof_maps" then
				if not checkCooldown(player, "mapsToggle", 500) then return end
				if not players_file[player] then return end
	
				if args == "public" then
					players_file[player].private_maps = nil
				else
					players_file[player].private_maps = true
				end
	
				savePlayerData(player)
	
				if Profile.open[player] then
					Profile:update(player, player)
				end
			end
		end)
	end
	--[[ End of file modes/parkour/interfaces/profile.lua ]]--
	--[[ File modes/parkour/interfaces/quests.lua ]]--
	local QuestsInterface
	
	do
		local closeButton = Button.new()
	
		QuestsInterface = Interface.new(200, 35, 400, 350, true)
			:loadTemplate(WindowBackground)
			:setShowCheck(function(self, player, page, data)
				if not data then
					data = players_file[player]
	
					if data then
						self:show(player, page or 1, data)
					end
	
					return false
				end
	
				return true
			end)
	
			:loadComponent( -- Close button
				closeButton:setText("")
				:onClick(function(self, player)
					self.parent:remove(player)
				end)
				:setPosition(50, 330):setSize(300, 10)
			)
			:addTextArea({
				x = 50, y = 326,
				width = 300, height = 15,
				text = function(self, player)
					return ("<a href='event:" .. closeButton.callback ..
							"'><p align='center'>".. translatedMessage("close", player))
				end,
				alpha = 0
			})
	
			:loadComponent( -- Daily button
				Button.new():setTranslation("daily_q") 
	
				:onClick(function(self, player, page)
					if not checkCooldown(player, "daily_quest_button", 3000) then return end
					if not players_file[player] then return end
	
					self.parent:update(player, 1, players_file[player])
				end)
	
				:canUpdate(true):onUpdate(function(self, player, page)
					if page == 1 then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(10, 15):setSize(120, 18)
			)
	
			:loadComponent( -- Weekly button
				Button.new():setTranslation("weekly_q")
	
				:onClick(function(self, player, page)
					if not checkCooldown(player, "weekly_quest_button", 3000) then return end
					if not players_file[player] then return end
	
					self.parent:update(player, 2, players_file[player])
				end)
	
				:canUpdate(true):onUpdate(function(self, player, page)
					if page == 2 then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(150, 15):setSize(110, 18)
			)
	
			:loadComponent( -- Milestone button
				Button.new():setTranslation("milestone_q")
	
				:onClick(function(self, player, page)
					if not checkCooldown(player, "milestone_quest_button", 3000) then return end
					if not players_file[player] then return end
	
					self.parent:update(player, 3, players_file[player])
				end)
	
				:canUpdate(true):onUpdate(function(self, player, page)
					if page == 3 then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(280, 15):setSize(110, 18)
			)
	
			:addTextArea({ -- Reset Time
				x = 10, y = 42,
				width = 120, height = 40,
				canUpdate = true,
				text = function(self, player, page)
					if page == 3 then return "" end
	
					local currentTime = os.time()
					local next_daily, next_weekly = Quests.get_next_reset()
	
					local day = 24 * 60 * 60 * 1000
					local hour = 1 * 60 * 60 * 1000
					local minute = 1 * 60 * 1000
	
					local daily_diff = next_daily - currentTime
					local weekly_diff = next_weekly - currentTime
	
					local weekly_days = math.floor(weekly_diff / day)
					local weekly_hours = math.floor((weekly_diff % day) / hour)
					local weekly_minutes = math.floor((weekly_diff % hour) / minute)
	
					local daily_hours = math.floor(daily_diff / hour)
					local daily_minutes = math.floor((daily_diff % hour) / minute)
	
					local daily_coming = string.format("%sh %sm", daily_hours, daily_minutes)
					local weekly_coming = string.format("%sd %sh %sm", weekly_days, weekly_hours, weekly_minutes)
	
					if page == 1 then
						return translatedMessage("next_reset", player, daily_coming)
					else
						return translatedMessage("next_reset", player, weekly_coming)
					end
				end,
				alpha = 0
			})
	
			:addTextArea({ -- Title
				x = 10, y = 40,
				width = 380, height = 30,
				canUpdate = true,
				text = function(self, player, page)
					if page == 1 then
						return translatedMessage("daily_quests", player)
					elseif page == 2 then
						return translatedMessage("weekly_quests", player)
					else
						return translatedMessage("milestone_quests", player)
					end
				end,
				alpha = 0
			})
	
		for i=1, 4 do
			QuestsInterface
			:addTextArea({ -- Background
				x = 10, y = 25 + 60 * i,
				width = 380, height = 40,
				alpha = 0,
				color = {0x314e57, 0x314e57}
			})
			:addImage({ -- Reward Image
				canUpdate = true,
				target = "~8",
				x = 25, y = 22 + 60 * i,
				image = function(self, player, page, data)
					if page == 3 then
						return "01010101010.png"
					end
					return "18b29f6977c.png"
				end,
			})
			:addTextArea({ -- Prize
				x = 15, y = 50 + 60 * i,
				width = 50, height = 20,
				alpha = 0,
				canUpdate = true,
				text = function(self, player, page, data)
					if page == 3 then
						return ""
					end
	
					local index = i + (page == 2 and 4 or 0)
					return string.format(
						"<p align='center'><font color='#ffffff' size='14' face='Verdana'><b>%s",
						Quests[data:quest_id(index)].prize(index > 4, data:quest_target(index), data:quest_extra(index))
					)
				end
			})
			:addTextArea({ -- Description
				x = 10, y = 25 + 60 * i,
				width = 340, height = 40,
				alpha = 0,
				canUpdate = true,
				text = function(self, player, page, data)
					if page == 3 then
						return "<textformat leftMargin='0'>" .. Milestones[i].description(player, data)
					end
	
					local index = i + (page == 2 and 4 or 0)
					return "<textformat leftMargin='70'>" .. Quests[data:quest_id(index)].description(player, data, index)
				end
			})
			:addImage({ -- Milestone Image
				canUpdate = true,
				image = function(self, player, page, data)
					if page ~= 3 then
						return "01010101010.png"
					end
	
					local completed = Milestones[i].completed(player, data)
					if completed == nil then return "01010101010.png" end
					return completed and "17797d878fa.png" or "17797d860b6.png"
				end,
	
				target = "~10",
				x = 370, y = 45 + 60 * i,
				anchorX = 0.5, anchorY = 0.5,
			})
			:addImage({ -- Skip Button Image
				canUpdate = true,
				image = function(self, player, page, data)
					if page == 3 then
						return "01010101010.png"
					end
	
					local index = i + (page == 2 and 4 or 0)
	
					-- completed
					if data:quest_ts(index) > 0 then
						return "18bdfe01bb3.png"
					end
	
					-- skipped
					if Quests.skipped(data, index) then
						return "img@199ac2e9c66"
					end
	
					return "18bab04d3a9.png"
				end,
	
				target = "~10",
				x = 360, y = 35 + 60 * i,
			})
			:addTextArea({ -- Skip Button
				x = 360, y = 35 + 60 * i,
				width = 20, height = 20,
				alpha = 0,
				canUpdate = true,
				text = function(self, player, page, data)
					if page == 3 then return "" end
	
					local index = i + (page == 2 and 4 or 0)
	
					-- skipped
					if Quests.skipped(data, index) then return "" end
	
					local ts = data:quest_ts(index)
	
					-- completed
					if ts > 0 then return "" end
	
					return string.format("<a href='event:change_quest:%s'><font size='50'>  </font></a>", index)
				end
			})
		end
	end
	--[[ End of file modes/parkour/interfaces/quests.lua ]]--
	--[[ File modes/parkour/interfaces/report.lua ]]--
	local ReportValidReasons = { "troll", "force", "hack", "bug" }
	local ReportInterface = Interface.new(168, 46, 500, 330, true)
		:loadTemplate(WindowBackground)
		:setShowCheck(function(player)
			return true
		end)
		:addTextArea({
			translation = 'report_window',
			x = 10,
			width = 480,
			alpha = 0,
		})
		:addTextArea({
			text = function(self, player, reason, selected)
				local list, count = {}, 0
	
				for name in next, in_room do
					if name ~= player then
						count = count + 1
						list[count] = '<a href="event:report:' .. name .. '">' .. name .. '</a>'
	
						if selected == name then
							list[count] = '<r>' .. list[count] .. '</r>'
						end
					end
				end
	
				list = table.concat(list, '\n')
	
				return '<v><p align="center">' .. list ..'</p></v>'
			end,
			y = 150,
			width = 240,
			height = 130,
			canUpdate = true,
			alpha = 0,
		})
		:addTextArea({
			text = function(self, player, reason)
				return translatedMessage("report_room", player) .. room.name
			end,
			x = 10,
			y = 275,
			width = 480,
			height = 20,
			alpha = 0,
			canUpdate = true,
		})
		:addTextArea({
			text = function(self, player, reason)
				if not reason then return translatedMessage("report_reason", player) end
				return translatedMessage("report_reason", player) .. translatedMessage("report_" .. reason .. "_desc", player)
			end,
			x = 250,
			y = 150,
			width = 240,
			height = 130,
			alpha = 0,
			canUpdate = true,
		})
		:loadComponent(
			Button.new()
				:setTranslation("close")
				:onClick(function(self, player)
					self.parent:remove(player)
				end)
				:setPosition(10, 305)
				:setSize(230, 15)
		)
		:loadComponent(
			Button.new()
				:setTranslation("report_send")
				:onClick(function(self, player)
					local reason = self.parent.args[player][1]
					local selected = self.parent.args[player][2]
					if not reason or not selected then return end
					eventChatCommand(player, "report " .. selected .. " " .. reason)
					self.parent:remove(player)
				end)
				:setPosition(260, 305)
				:setSize(230, 15)
				:canUpdate(true)
				:onUpdate(function(self, player, reason, selected)
					if reason and selected then
						self:enable(player)
					else
						self:disable(player)
					end
				end)
		)
	
	local reason_list = ReportValidReasons
	ReportValidReasons = {}
	
	local count = #reason_list
	local offset = 120
	
	for i=1, count do
		ReportValidReasons[reason_list[i]] = true
		ReportInterface:loadComponent(
			Button.new()
				:setText(function(self, player)
					local reason = self.parent.args[player][1]
					local text = translatedMessage("report_" .. reason_list[i], player)
					if reason == reason_list[i] then
						return '<r><b>' .. text .. '</b></r>'
					end
					return text
				end)
				:onClick(function(self, player)
					self.parent:updatePartial(player, 1, reason_list[i])
				end)
				:setPosition(20 + (offset * (i - 1)), 120)
				:setSize(100, 15)
				:canUpdate(true)
		)
	end
	
	onEvent("ParsedTextAreaCallback", function(id, player, action, args)
		if action == "report" then
			ReportInterface:updatePartial(player, 2, args)
		end
	end)
	--[[ End of file modes/parkour/interfaces/report.lua ]]--
	--[[ File modes/parkour/interfaces/shop.lua ]]--
	local ShopInterface
	do	
		local shop_images = {}
		local coin_images = {}
		local isSave = {}
		local priceTAs = {}
		local consumableTAs = {}
		local refundMode = newSessionTable()
		local confirmIndex = newSessionTable()
		local lastPageTab = newSessionTable()
	
		for i=1, 18 do
			priceTAs[i] = allocateId("textarea", 30000)
			consumableTAs[i] = allocateId("textarea", 30000)
		end
	
		local function filterShopItems(player, tab, ret)
			local tabItems = shop_items[tab]
			local pdata = players_file[player]
			if not tabItems or not pdata then return ret end
	
			local count = 0
			local item
			for i=1, tabItems._len do
				item = tabItems[i]
				if (not item.hidden and not room_skins[item.id]) or pdata:findItem(item.id, tab) then
					count = 1 + count
					ret[count] = item
				end
			end
			ret._len = count
			return ret
		end
	
		ShopInterface = Interface.new(0, 35, 800, 350, true)
			:loadTemplate(WindowBackground)
			:setShowCheck(function(self, player, page, tab, data)
				if not data then
					local pagetab = lastPageTab[player]
					if pagetab then
						tab = pagetab % 100
						page = math.floor(pagetab / 100)
					end
					confirmIndex[player] = nil
					self:show(player, page or 1, tab or 1, filterShopItems(player, tab or 1, { _len=0 }))
					return false
				end
				return true
			end)
	
			:addTextArea({ -- Title
				x = 240, y = 15,
				width = 340, height = 30,
				canUpdate = true,
				text = function(self, player, page, tab)
					return "<p align='center'><font size='20'><B><D>" .. translatedMessage(shop_tabs[tab], player)
				end,
				alpha = 0
			})
	
			-- Refund button
			:addTextArea({
				x = 660, y = 10,
				width = 100, height = 20,
				canUpdate = true,
				text = function(self, player, page, tab)
					return '<p align="right"><b>' .. translatedMessage('refund', player)
				end,
				alpha = 0
			})
			:addTextArea({
				x = 595, y = 30,
				width = 200, height = 30,
				canUpdate = true,
				translation = 'refund_info',
				alpha = 0
			})
			:loadComponent(
				Toggle.new(770, 15, false)
				:onToggle(function(self, player, state)
					local page = self.parent.args[player][1]
					local tab = self.parent.args[player][2]
					local data = self.parent.args[player][3]
					refundMode[player] = state
					confirmIndex[player] = nil
					self.parent:update(player, page, tab, data)
				end)
				:onUpdate(function(self, player)
					local refund = refundMode[player]
					if (self.state[player] and not refund) or (not self.state[player] and refund) then
						self:toggle(player)
					end
				end)
			)
	
			-- Config Button
			:loadComponent(
				Button.new():setTranslation("settings")
				:onClick(function(self, player)
					local tab = self.parent.args[player][2]
					local power_id = shop_tab_to_power[tab]
					if not power_id then return end
					eventChatCommand(player, "powers " .. power_id)
				end)
				:setPosition(92 + 40 * 13, 323):setSize(25*4, 18)
				:canUpdate(true):onUpdate(function(self, player)
					local tab = self.parent.args[player][2]
					local power_id = shop_tab_to_power[tab]
					if power_id then
						self:enable(player)
					else
						self:disable(player)
					end
				end)
			)
	
			-- Close button
			:loadComponent(
				Button.new():setTranslation("close")
				:onClick(function(self, player)
					self.parent:remove(player)
				end)
				:setPosition(732, 323):setSize(55, 18)
			)
	
			-- Parkour Coin
			:addImage({
				image = "18b29f6977c.png",
				target = "~20",
				x = 130, y = 15,
				canUpdate = true,
			})
	
			:addTextArea({
				x = 130, y = 15,
				width = 100, height = 30,
				canUpdate = true,
				text = function(self, player)
					return "<font size='18'><p align='right'>" .. (
						players_file[player].ownshop and "<rose>owner" or
						players_file[player]:tester() and "<rose>tester" or players_file[player].coins
					)
				end,
				alpha = 1,
				color = {0x204347, 0x204347}
			})
	
			-- Item Images
			:addTextArea({
				x = 130, y = 116,
				width = 10, height = 10,
				alpha = 0,
				canUpdate = true,
				text = function(self, player, page, tab, data)
				local images = shop_images[player] or {}
				shop_images[player] = images
				for index = 1, #images do
					tfm.exec.removeImage(images[index])
				end
	
				local x = self.x
				local y = self.y
				local item
				local firstImage
				local file = players_file[player]
	
				for index = 1, 18 do
					if page + index - 1 > data._len then
						break
					end
					item = data[page + index - 1]
					if item then
						images[index] = tfm.exec.addImage(item.shop_img_fnc and file and item.shop_img_fnc(player, file) or item.shop_img or item.img, "~20", x + 30, y + ((item.limit or item.uses) and 10 or 0), player, item.shop_scale, item.shop_scale, 0, 1, 0.5, 0.5)
						x = x + 75
	
						if index == 9 then
							y = self.y + 130
							x = self.x
						end
					end
				end
	
				return ""
			end})
	
			-- Item Prices
			:addTextArea({
				x = 110, y = 50,
				width = 10, height = 10,
				canUpdate = true,
				text = function(self, player, page, tab, data)
					local images = coin_images[player] or {}
					coin_images[player] = images
					for index = 1, #images do
						tfm.exec.removeImage(images[index])
					end
	
					local x = self.x + 25
					local y = self.y + 15
					local item
					local file = players_file[player]
					local color, currency, itemPrice, uses, text
	
					for index = 1, 18 do
						item = data[page + index - 1]
						if file and item and page + index - 1 <= data._len then
							itemPrice = item.price
							color = ''
	
							if refundMode[player] and tab ~= 8 and not item.currency and item.price > 0 then
								if tab ~= 0 then
									itemPrice = math.floor(itemPrice * 0.7)
								end
	
								if file:findItem(item.id, tab) then
									color = "<vp>"
								end
							end
	
							currency = shop_currencies[item.currency] or shop_currencies.coins
	
							if itemPrice >= 100000 then
								itemPrice = tostring(itemPrice / 1000) .. "K"
							elseif itemPrice < 0 then
								itemPrice = "-"
							end
	
							ui.addTextArea(
								priceTAs[index], "<b><p align='right'>"..color..itemPrice, player,
								x-5, y, 60, 15,
								0x14282b, 0x14282b, 1,
								true
							)
	
							if file:tester() or file.ownshop then
								-- show item id for testers
								ui.addTextArea(
									consumableTAs[index], "<b><p align='right'><rose>" .. tostring(item.id), player,
									x, y - 20, 55, 15,
									0, 0, 0,
									true
								)
							else
								if item.limit or item.uses then
									uses = file:getItemAmount(item.id, tab)
									if uses == 0 and item.uses then uses = '' end
									text = "<b><font size='10'><p align='right'>" .. uses
									if item.limit then
										text = text .. "/" .. item.limit
									end
									if item.uses then
										text = text .. "\n\n\n\n<j>x" .. item.uses
									end
									ui.addTextArea(
										consumableTAs[index], text, player,
										x, y + 20, 55, 70,
										0, 0, 0,
										true
									)
								else
									ui.removeTextArea(consumableTAs[index], player)
								end
							end
	
							images[index] = tfm.exec.addImage(currency.coin_img or currency.img, "~20", x+2, y+7, player, currency.coin_scale, currency.coin_scale, 0, 1, 0.5, 0.5)
	
							x = x + 75 
							if index == 9 then
								y = self.y + 145
								x = self.x + 25
							end
						else
							ui.removeTextArea(priceTAs[index], player)
							ui.removeTextArea(consumableTAs[index], player)
						end
					end
					return ""
				end,
				alpha = 0
			}):onRemove(function(self, player)
				if isSave[player] then
					savePlayerData(player)
					isSave[player] = nil
				end
	
				local page = self.args[player][1]
				local tab = self.args[player][2]
				if page and tab then
					lastPageTab[player] = page * 100 + tab
				end
	
				local shop_img = shop_images[player]
				local coin_img = coin_images[player]
				for index = 1, 18 do
					ui.removeTextArea(priceTAs[index], player)
					ui.removeTextArea(consumableTAs[index], player)
	
					if shop_img[index]	then
						tfm.exec.removeImage(shop_img[index])
					end
					if coin_img[index] then
						tfm.exec.removeImage(coin_img[index])
					end
				end
			end)
	
		-- Tab buttons
		local buttonx = 10
		local buttony = 56
	
		for tabButton = 0, #shop_tabs do
			ShopInterface:loadComponent(
				Button.new():setTranslation(shop_tabs[tabButton])
				:onClick(function(self, player)
					confirmIndex[player] = nil
					self.parent:update(player, 1, tabButton, filterShopItems(player, tabButton, self.parent.args[player][3]))
				end)
				:setPosition(buttonx, buttony + (tabButton - 1) * 32):setSize(100, 18)
			)
		end
	
		-- Page buttons
		local buttonx = 22 + 110
		local buttony = 155
	
		for pageNumber = 1, 12 do
			local startIndex = 18 * pageNumber - 17
			ShopInterface:loadComponent(
				Button.new():setText(function(self, player)
					local data = self.parent.args[player][3]
					if startIndex > data._len then return "" end
					return pageNumber
				end)
				:onClick(function(self, player)
					local page = self.parent.args[player][1]
					local tab = self.parent.args[player][2]
					local data = self.parent.args[player][3]
					if page == startIndex then return end
					self.parent:update(player, startIndex, tab, data)
				end)
				:setPosition(92 + 40 * pageNumber, 323):setSize(25, 18)
				:canUpdate(true):onUpdate(function(self, player)
					local page = self.parent.args[player][1]
					local data = self.parent.args[player][3]
					if page == startIndex or startIndex > data._len then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
			)
		end
	
		-- Item action buttons
		local buttonx = 22 + 110
		local buttony = 155
	
		for buyButton = 1, 18 do
			local component = Button.new()
			:setText(
				function(self, player, page, tab, data)
					local index = page + buyButton - 1
					local item = data[index]
					if index > data._len or not item then return "" end
					if confirmIndex[player] == item.id then
						return translatedMessage("yes", player)
					elseif refundMode[player] then
						if tab == 8 or not players_file[player]:findItem(item.id, tab) or item.price <= 0 or item.currency then
							return ""
						end
						return translatedMessage("refund", player)
					elseif tab == 0 then
						return ""
					elseif players_file[player]:isEquipped(tab, item.id) then
						return translatedMessage("equipped", player)
					elseif players_file[player]:findItem(item.id, tab) then
						return translatedMessage("equip", player)
					elseif item.price >= 0 and not item.currency then
						return translatedMessage("buy", player)
					else
						return ""
					end
				end)
			:onClick(function(self, player)
				local page = self.parent.args[player][1]
				local tab = self.parent.args[player][2]
				local data = self.parent.args[player][3]
				local index = page + buyButton - 1
				if index > data._len then return end
				local item_price = data[index].price
				local file = players_file[player]
				local itemID = data[index].id
	
				if file:findItem(itemID, tab) then
					if refundMode[player] then
						if data[index].currency or not item_price or item_price <= 0 or tab == 8 then return end
	
						if confirmIndex[player] ~= itemID then
							confirmIndex[player] = itemID
							self.parent:update(player, page, tab, data)
							return
						end
	
						confirmIndex[player] = nil
	
						if tab == 0 then
							if not file:updateItem(itemID, 0, -1) then
								return
							end
						elseif not file:removeItem(itemID, tab) then
							return
						end
	
						file.coins = file.coins + (tab == 0 and item_price or math.floor(item_price * 0.7))
						isSave[player] = true
						self.parent:update(player, page, tab, data)
						return
					end
	
					if tab == 0 then return end
	
					if file:isEquipped(tab, itemID) then
						if tab == 8 then return end
						file:unequip(tab, itemID)
					else
						if tab == 9 then
							file:equip(8, 1)
						end
						file:equip(tab, itemID)
					end
	
					isSave[player] = true
					self.parent:update(player, page, tab, data)
					return
				end
	
				if refundMode[player] or tab == 0 then return end
				if item_price < 0 then return end
				if file.coins < item_price then
					translatedChatMessage("insufficient_coins", player)
					return
				end
	
				if tab ~= 8 and file:reachedSkinLimit() then
					return
				end
	
				if confirmIndex[player] ~= itemID then
					confirmIndex[player] = itemID
					self.parent:update(player, page, tab, data)
					return
				end
	
				confirmIndex[player] = nil
	
				if not file:updateItem(itemID, tab, data[index].uses) then
					return
				end
	
				file.coins = file.coins - item_price
				isSave[player] = true
				self.parent:update(player, page, tab, data)
			end)
			:canUpdate(true)
			:onUpdate(function(self, player)
				local page = self.parent.args[player][1]
				local tab = self.parent.args[player][2]
				local data = self.parent.args[player][3]
				local index = page + buyButton - 1
				local itemID = data[index] and data[index].id
				local file = players_file[player]
				if index > data._len or not data[index] or tab == 8 and file:isEquipped(tab, itemID)
				or (refundMode[player] and (data[index].currency or data[index].price <= 0 or tab == 8))
				or (not refundMode[player] and tab == 0)
				or (refundMode[player] or data[index].currency or data[index].price < 0 or file.coins < data[index].price) and not file:findItem(itemID, tab) then
					self:disable(player)
				else
					self:enable(player)
				end 
			end)
			:setPosition(buttonx, buttony):setSize(55, 18)
	
			ShopInterface:loadComponent(component)
			buttonx = buttonx + 75
	
			if buyButton == 9 then
				buttony = 285
				buttonx = 22 + 110
			end
		end
	end
	--[[ End of file modes/parkour/interfaces/shop.lua ]]--
	--[[ File modes/parkour/interfaces/staff.lua ]]--
	local Staff
	do
		local nameCache = {}
		local function formatName(name)
			if nameCache[name] then
				return nameCache[name]
			end
	
			nameCache[name] = "<a href='event:msg:/w " .. name .. "'>" .. string.gsub(
				string.gsub(name, "(#%d%d%d%d)", "<font size='11'><g>%1</g></font>"),
				"([Hh]t)tp", "%1<->tp"
			) .. "</a>"
			return nameCache[name]
		end
		local tab = {}
		local images = {
			{},
			{},
			{}
		}
		local communities = {
			xx = "1651b327097.png",
			ar = "1651b32290a.png",
			bg = "1651b300203.png",
			br = "1651b3019c0.png",
			cn = "1651b3031bf.png",
			cz = "1651b304972.png",
			de = "1651b306152.png",
			ee = "1651b307973.png",
			en = "1723dc10ec2.png",
			e2 = "1723dc10ec2.png",
			es = "1651b309222.png",
			fi = "1651b30aa94.png",
			fr = "1651b30c284.png",
			gb = "1651b30da90.png",
			hr = "1651b30f25d.png",
			hu = "1651b310a3b.png",
			id = "1651b3121ec.png",
			he = "1651b3139ed.png",
			it = "1651b3151ac.png",
			jp = "1651b31696a.png",
			lt = "1651b31811c.png",
			lv = "1651b319906.png",
			nl = "1651b31b0dc.png",
			ph = "1651b31c891.png",
			pl = "1651b31e0cf.png",
			pt = "17459ce7e29.png",
			ro = "1651b31f950.png",
			ru = "1651b321113.png",
			tr = "1651b3240e8.png",
			vk = "1651b3258b3.png"
		}
		local community_list = {
			"xx", "en", "e2", "ar", "bg", "br", "cn", "cz", "de", "ee", "es", "fi", "fr", "gb", "hr",
			"hu", "id", "he", "it", "jp", "lt", "lv", "nl", "ph", "pl", "ro", "ru", "tr", "vk"
		}
	
		local function names(container, x, start)
			return function(self, player)
				local image_x, image_y = self.parent.x + x, self.parent.y + 56
				local imgs = images[container][player]
				local show_hidden = perms[player] and (
					perms[player].see_hidden_staff or
					tab[player] == 1 and perms[player].see_hidden_mapper
				)
	
				if not imgs then
					imgs = {_count = 0}
					images[container][player] = imgs
				else
					for index = 1, imgs._count do
						tfm.exec.removeImage(imgs[index])
					end
				end
	
				local rank = self.parent.sorted_members[
					tab[player] == 0 and "mod" or
					tab[player] == 1 and "mapper" or
					tab[player] == 2 and "manager" or
					"admin"
				]
				local names = {}
	
				local commu_list = {}
				local commu, member
				for index = 1 + start, math.min(17 + start, rank._count) do
					member = rank[index]
	
					if hidden[member] then -- hidden
						if not show_hidden then
							break
						end
						names[index - start] = "<r>" .. formatName(member) .. "</r>"
						commu = hidden[member]
					else
						names[index - start] = formatName(member)
						commu = online[member]
					end
	
					imgs[index - start] = tfm.exec.addImage(communities[ commu ], "~10", image_x, image_y, player)
					image_y = image_y + 12
					imgs._count = index - start
				end
	
				return "<font face='Lucida Console' size='12'><v>" .. table.concat(names, "\n")
			end
		end
	
		Staff = Interface.new(148, 50, 504, 300, true)
			:loadTemplate(WindowBackground)
	
			:loadComponent(
				Button.new():setTranslation("moderators")
	
				:onClick(function(self, player)
					tab[player] = 0
					self.parent:update(player)
				end)
	
				:canUpdate(true):onUpdate(function(self, player)
					if not tab[player] then tab[player] = 0 end
					if tab[player] == 0 then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(10, 10):setSize(111, 15)
			)
			:loadComponent(
				Button.new():setTranslation("mappers")
	
				:onClick(function(self, player)
					tab[player] = 1
					self.parent:update(player)
				end)
	
				:canUpdate(true):onUpdate(function(self, player)
					if tab[player] == 1 then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(134, 10):setSize(111, 15)
			)
			:loadComponent(
				Button.new():setTranslation("managers")
	
				:onClick(function(self, player)
					tab[player] = 2
					self.parent:update(player)
				end)
	
				:canUpdate(true):onUpdate(function(self, player)
					if tab[player] == 2 then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(258, 10):setSize(111, 15)
			)
			:loadComponent(
				Button.new():setTranslation("administrators")
	
				:onClick(function(self, player)
					tab[player] = 3
					self.parent:update(player)
				end)
	
				:canUpdate(true):onUpdate(function(self, player)
					if tab[player] == 3 then
						self:disable(player)
					else
						self:enable(player)
					end
				end)
	
				:setPosition(382, 10):setSize(111, 15)
			)
	
			:addTextArea({
				y = 35, x = 5,
				height = 230, width = 449,
				translation = "staff_power",
				alpha = 0
			})
	
			:addTextArea({
				y = 55, x = 22,
				height = 210, width = 145,
				canUpdate = true,
				text = names(1, 5, 0),
				alpha = 0
			})
	
			:addTextArea({
				y = 55, x = 187,
				height = 210, width = 145,
				canUpdate = true,
				text = names(2, 160, 17),
				alpha = 0
			})
	
			:addTextArea({
				y = 55, x = 352,
				height = 210, width = 145,
				canUpdate = true,
				text = names(3, 315, 34),
				alpha = 0
			})
	
			:onRemove(function(self, player)
				local cont
				for container = 1, 3 do
					cont = images[container][player]
					if cont then
						for index = 1, cont._count do
							tfm.exec.removeImage(cont[index])
						end
					end
				end
			end)
	
			:loadComponent(
				Button.new():setTranslation("close")
	
				:onClick(function(self, player)
					self.parent:remove(player)
				end)
	
				:setPosition(10, 275):setSize(484, 15)
			)
	
		Staff.sorted_members = {}
	end
	--[[ End of file modes/parkour/interfaces/staff.lua ]]--
	--[[ File modes/parkour/interfaces/tracker.lua ]]--
	local PowerTracker = {}
	do
		local pageIndex = {}
	
		local nameCache = {}
		local function formatName(name)
			if nameCache[name] then
				return nameCache[name]
			end
	
			nameCache[name] = string.gsub(
				string.gsub(name, "(#%d%d%d%d)", "<font size='10'><g>%1</g></font>"),
				"([Hh]t)tp", "%1<->tp"
			)
			return nameCache[name]
		end
	
		for i=1, 3 do
			PowerTracker[i] = Interface.new(-200 + 400 * (i - 1), 50, 400, 320, true)
				:addTextArea({
					color = {0x333333, 0x444444, 0.7}
				})
	
				:addTextArea({
					alpha = 0,
					text = "<p align='center'><font size='14'><cep><b>Power Tracker</b></cep></font></p>"
				})
	
				:addTextArea({
					canUpdate = true,
					y = 25, height = 260,
					alpha = 0,
	
					text = function(self, player, powers)
						local pieces, count = {}, 0
	
						local power
						local start = math.min(pageIndex[player] or powers._count, powers._count)
						if start == powers._count then
							pageIndex[player] = nil
						end
						for index = start, math.max(start - 12, 1), -1 do
							power = powers[index]
							count = count + 1
							if power == '-' then
								pieces[count] = '<p align="center"><R>------ NEW ROUND ------</R></p>'
							else
								pieces[count] = string.format(
									"%s<n> -> </n><a href='event:showpow:%s:%s:%s:%s'>%s [%s]</a>",
									formatName(power[1]),
									power[3], power[4], power[5], power[6], power[2], power[5]
								)
							end
						end
	
						return "<v>" .. table.concat(pieces, "\n")
					end
				})
	
				:loadComponent(
					Button.new():setText("&lt;")
	
					:onClick(function(self, player)
						if i == 1 or not checkCooldown(player, "settrackpos", 1000) then
							return
						end
						self.parent:remove(player)
						PowerTracker[1]:show(player, self.parent.args[player][1])
						players_file[player].tracki = 1
						savePlayerData(player)
					end)
	
					:setPosition(10, 295):setSize(30, 15)
				)
	
				:loadComponent(
					Button.new():setText("_")
	
					:onClick(function(self, player)
						if i == 2 or not checkCooldown(player, "settrackpos", 1000) then
							return
						end
						self.parent:remove(player)
						PowerTracker[2]:show(player, self.parent.args[player][1])
						players_file[player].tracki = 2
						savePlayerData(player)
					end)
	
					:setPosition(55, 295):setSize(30, 15)
				)
	
				:loadComponent(
					Button.new():setText(">")
	
					:onClick(function(self, player)
						if i == 3 or not checkCooldown(player, "settrackpos", 1000) then
							return
						end
						self.parent:remove(player)
						PowerTracker[3]:show(player, self.parent.args[player][1])
						players_file[player].tracki = 3
						savePlayerData(player)
					end)
	
					:setPosition(100, 295):setSize(30, 15)
				)
	
				:loadComponent(
					Button.new():setTranslation("close")
	
					:onClick(function(self, player)
						self.parent:remove(player)
					end)
	
					:setPosition(170, 295):setSize(60, 15)
				)
	
				:loadComponent(
					Button.new():setText("^")
	
					:onClick(function(self, player)
						local powers = self.parent.args[player][1]
						pageIndex[player] = math.min((pageIndex[player] or powers._count) + 18, powers._count)
						self.parent:update(player, powers)
					end)
	
					:setPosition(315, 295):setSize(30, 15)
				)
				:loadComponent(
					Button.new():setText("v")
	
					:onClick(function(self, player)
						local powers = self.parent.args[player][1]
						pageIndex[player] = math.max((pageIndex[player] or powers._count) - 18, 1)
						self.parent:update(player, powers)
					end)
	
					:setPosition(360, 295):setSize(30, 15)
				)
				
				:onRemove(function(self, player)
					pageIndex[player] = nil
				end)
		end
	end
	--[[ End of file modes/parkour/interfaces/tracker.lua ]]--
	--[[ End of directory modes/parkour/interfaces ]]--
	--[[ File modes/parkour/ui.lua ]]--
	-- Stuff related to the keyboard and game interface (not chat)
	
	local interfaces = {
		[72] = HelpInterface,
		[76] = LeaderboardInterface,
		[79] = OptionsInterface,
		[80] = PowersInterface,
		[190] = ShopInterface,
		[188] = QuestsInterface,
	}
	local interfaces_ordered = {_count = 0}
	local profile_request = {}
	local update_at = 0
	local previous_power_quantity = 0
	local online_staff = {
		next_request = 0,
		next_show = 0,
		requesters = {_count = 0}
	}
	local shown_ranks = {"trainee", "mod", "mapper", "manager", "admin"}
	local current_poll
	
	local function closeAllInterfaces(player)
		for index = 1, interfaces_ordered._count do
			if interfaces_ordered[index].open[player] then
				interfaces_ordered[index]:remove(player)
				break
			end
		end
	
		if Profile.open[player] then
			Profile:remove(player)
		end
		for i=1, 3 do
			if PowerTracker[i].open[player] then
				PowerTracker[i]:remove(player)
			end
		end
		if Staff.open[player] then
			Staff:remove(player)
		end
		if NPCInterface.open[player] then
			NPCInterface:remove(player)
		end
		if ReportInterface.open[player] then
			ReportInterface:remove(player)
		end
	end
	
	local function checkProfileRequest(player, data)
		local fetch = profile_request[player]
		if fetch then
			local requester = fetch[1]
			if Profile.open[requester] then
				Profile:update(requester, player, data)
			else
				closeAllInterfaces(requester)
				Profile:show(requester, player, data)
			end
			profile_request[player] = nil
		end
	end
	
	local function toggleInterface(interface, player, arg1, arg2, arg3, arg4)
		if not players_file[player] then return end
		if not checkCooldown(player, "interfaceTrigger", 500) then return end
	
		if not interface.open[player] then
			closeAllInterfaces(player)
	
			interface:showDefault(player, arg1, arg2, arg3, arg4)
		else
			interface:remove(player)
		end
	end
	
	function setNameColor(player)
	    local file = players_file[player]
			if not file then return end
			local map_author = room.xmlMapInfo and room.xmlMapInfo.author
			if map_author and not map_author:find('#') then
				map_author = map_author .. "#0000"
			end
	
	    tfm.exec.setNameColor(
	        player,
	
	        fastest.player == player and 0xFFFFFF -- fastest
	        or victory[player] and 0xFFFF00 -- has won
	
	        or file and not file.hidden and (
	            file.namecolor -- custom
	            or (ranks.admin[player] or ranks.bot[player]) and 0xE7342A -- admin / bot
	            or ranks.manager[player] and 0xD0A9F0 -- manager
	            or (ranks.mod[player] or ranks.trainee[player]) and 0xFFAAAA -- moderator
	            or ranks.mapper[player] and 0x25C059 -- mapper
	            or ranks.translator[player] and 0xE0B856 -- translator
	        )
	        
	        or player == map_author and 0x10FFF3 -- author of the map
	        or 0x148DE6 -- default
	    )
	end
	
	local function showPoll(player)
		if not current_poll then return end
	
		local interface = current_poll.interface
		local results
		if perms[player] and perms[player].start_round_poll then
			results = current_poll.results
			interface = interface.closer
		elseif current_poll.with_close then
			interface = interface.closer
		end
	
		if current_poll.interface.open[player] then
			interface:update(player, current_poll.translation, current_poll.title, current_poll.buttons, results)
		else
			interface:show(player, current_poll.translation, current_poll.title, current_poll.buttons, results)
		end
	end
	
	onEvent("GameStart", function()
		for key, interface in next, interfaces do
			interfaces_ordered._count = interfaces_ordered._count + 1
			interfaces_ordered[ interfaces_ordered._count ] = interface
		end
	end)
	
	onEvent("Keyboard", function(player, key, down, x, y)
		local interface = interfaces[key]
		if interface then
			if not players_file[player] then return end
			if players_file[player].settings[9] == 1 then return end
			toggleInterface(interface, player)
	
		elseif key == (players_file[player] and players_file[player].settings[2]) or key == 46 then
			if not checkCooldown(player, "keyMort", 1000) then return end
	
			tfm.exec.killPlayer(player)
	
		elseif key == 70 then
			if not players_file[player] then return end
			if not checkCooldown(player, "keyHelp", 3000) then return end
	
			local file = players_file[player]
	
			if file.settings[8] == 1 then
				file.settings[8] = 0
	
				if no_help[player] then
					tfm.exec.removeImage(no_help[player])
					no_help[player] = nil
				end
			else
				file.settings[8] = 1
	
				no_help[player] = tfm.exec.addImage("1722eeef19f.png", "$" .. player, -10, -35)
				translatedChatMessage("nohelp", player)
			end
	
			savePlayerData(player)
		end
	end)
	
	onEvent("TextAreaCallback", function(id, player, callback)
		if not checkCooldown(player, "tacallback", 1000) then return end
	
		if not players_file[player] then return end
	
		local position = string.find(callback, ":", 1, true)
		local action, args
		if not position then
			eventRawTextAreaCallback(id, player, callback)
		else
			eventParsedTextAreaCallback(id, player, string.sub(callback, 1, position - 1), string.sub(callback, position + 1))
		end
	end)
	
	do
		local cmds = {
			lb = LeaderboardInterface,
			help = HelpInterface,
			op = OptionsInterface,
			shop = ShopInterface,
			quests = QuestsInterface,
			powers = PowersInterface,
		}
		cmds.leaderboard = cmds.lb
		cmds.options = cmds.op
		cmds.settings = cmds.op
	
		local function fn(player, args)
			local page
			if args[0] == "powers" then
				page = math.min(#powers, math.max(1, math.floor(tonumber(args[1]) or 1)))
			end
	
			toggleInterface(cmds[args[0]], player, page)
		end
	
		for name in next, cmds do
			newCmd({ name = name, fn = fn })
		end
	end
	
	newCmd({ name = "poll",
		perm = "start_round_poll",
		min_args = 1,
		fn = function(player, args)
			local action = string.lower(args[1])
			if action == "start" then
				if current_poll then
					return tfm.exec.chatMessage(
						"<v>[#] <r>There is already an ongoing poll on this map. Use <b>!poll see</b> to see the results.", player
					)
				end
	
				current_poll = {
					interface = polls.small[3],
					voters = {},
					with_close = false,
					with_results = false,
					translation = true,
					title = "like_map",
					buttons = {"yes", "no", "idk"},
					results = {total = 0, [1] = 0, [2] = 0, [3] = 0}
				}
				for player in next, in_room do
					if victory[player] or (perms[player] and perms[player].start_round_poll) then
						showPoll(player)
					end
				end
	
			elseif action == "see" then
				if not current_poll then
					return tfm.exec.chatMessage(
						"<v>[#] <r>There is not an active poll on this map. Use <b>!poll start</b> to start a quick one.", player
					)
				end
	
				showPoll(player)
	
			elseif action == "stop" then
				if not current_poll then
					return tfm.exec.chatMessage(
						"<v>[#] <r>There is not an active poll on this map. Use <b>!poll start</b> to start a quick one.", player
					)
				end
	
				if global_poll then
					return tfm.exec.chatMessage(
						"<v>[#] <r>The current poll is automated. You can't stop it.", player
					)
				end
	
				local to_remove, count = {}, 0
				for player in next, current_poll.interface.open do
					count = count + 1
					to_remove[count] = player
				end
	
				for index = 1, count do
					current_poll.interface:remove(to_remove[index])
				end
	
				current_poll = nil
	
			else
				return tfm.exec.chatMessage("<v>[#] <r>Unknown action: <b>" .. action .. "</b>.", player)
			end
		end })
	
	newCmd({ name = "staff",
		fn = function(player)
			if Staff.open[player] then return end
	
			local now = os.time()
			if now >= online_staff.next_request then
				online_staff = {
					next_request = now + 60000,
					next_show = now + 1000,
					requesters = {_count = 1, [1] = player}
				}
				online = {}
				hidden = {}
	
				local requested = {}
				local member
				for _, rank in next, shown_ranks do
					for index = 1, ranks[rank]._count do
						member = ranks[rank][index]
	
						if not requested[member] then
							requested[member] = true
							dont_parse_data[member] = true
							system.loadPlayerData(member)
						end
					end
				end
	
			elseif online_staff.next_show ~= 0 then
				online_staff.requesters._count = online_staff.requesters._count + 1
				online_staff.requesters[ online_staff.requesters._count ] = player
	
			else
				closeAllInterfaces(player)
				Staff:show(player)
			end
		end })
	
	newCmd({ name = "hide",
		perm = "hide",
		fn = function(player)
			if ranks.hidden[player] then
				return tfm.exec.chatMessage("<v>[#] <r>You're a hidden staff. You can't use this command.", player)
			end
	
			if not players_file[player] then return end
	
			players_file[player].hidden = not players_file[player].hidden
	
			if players_file[player].hidden then
				tfm.exec.chatMessage("<v>[#] <d>You're now hidden. Your nickname will be blue and you won't appear in staff list.", player)
			else
				tfm.exec.chatMessage("<v>[#] <d>You're now visible. Everything's back to normal.", player)
			end
			setNameColor(player)
	
			savePlayerData(player)
		end })
	
	newCmd({ name = "track",
		perm = "use_tracker",
		fn = function(player)
			local i = math.max(1, math.min(3, players_file[player].tracki or 2))
	
			if PowerTracker[i].open[player] then return end
	
			closeAllInterfaces(player)
			PowerTracker[i]:show(player, used_powers)
		end })
	
	newCmd({ name = {"profile", "p"},
		fn = function(player, args)
			if not checkCooldown(player, "interfaceTrigger", 500) then return end
	
			if args._len == 0 then
				if Profile.open[player] then
					Profile:update(player, player)
				else
					closeAllInterfaces(player)
					Profile:show(player, player)
				end
	
			else
				local request = capitalize(args[1])
				if not string.find(request, "#", 1, true) then
					request = request .. "#0000"
				end
	
				if channels[request] then
					return translatedChatMessage("cant_load_bot_profile", player)
				end
	
				if players_file[request] then
					if Profile.open[player] then
						Profile:update(player, request)
					else
						closeAllInterfaces(player)
						Profile:show(player, request)
					end
				else
					profile_request[request] = {player, os.time() + 1000}
					system.loadPlayerData(request)
				end
			end
		end })
	
	onEvent("GameStart", function()
		tfm.exec.disableMinimalistMode(true)
	end)
	
	onEvent("PollVote", function(poll, player, button)
		if not current_poll or current_poll.voters[player] then return end
	
		if global_poll and count_stats then
			local info = room.playerList[player]
			local file = players_file[player]
			if info and file then
				sendPacket("common", packets.rooms.poll_answer,
					info.id .. "\000" ..
					math.min(300, math.floor(file.c / 100)) .. "\000" .. -- map count buckets up to 30k
					room.currentMap .. "\000" ..
					tostring(button) -- 1 = yes, 2 = no, 3 = idk
				)
			end
		end
	
		current_poll.voters[player] = true
		current_poll.results.total = current_poll.results.total + 1
		current_poll.results[button] = current_poll.results[button] + 1
	
		local closer = current_poll.interface.closer
		if current_poll.with_results then
			if not current_poll.with_close then
				current_poll.interface:remove(player)
				closer:show(player, current_poll.translation, current_poll.title, current_poll.buttons, current_poll.results)
			else
				closer:update(player, current_poll.translation, current_poll.title, current_poll.buttons, current_poll.results)
			end
	
			for voter in next, current_poll.voters do
				if voter ~= player and closer.open[voter] then
					closer:update(voter, current_poll.translation, current_poll.title, current_poll.buttons, current_poll.results)
				end
			end
	
		elseif current_poll.with_close then
			closer:remove(player)
		
		else
			current_poll.interface:remove(player)
		end
	
		for viewer in next, closer.open do
			if perms[viewer] and perms[viewer].start_round_poll then
				closer:update(viewer, current_poll.translation, current_poll.title, current_poll.buttons, current_poll.results)
			end
		end
	end)
	
	onEvent("RawTextAreaCallback", function(id, player, callback)
		if callback == "settings" then
			toggleInterface(OptionsInterface, player)
		elseif callback == "help_button" then
			toggleInterface(HelpInterface, player)
		elseif callback == "powers" then
			toggleInterface(PowersInterface, player)
		elseif callback == "hideprofile" then
			Profile:remove(player)
		elseif callback == "shop_button" then
			toggleInterface(ShopInterface, player)
		elseif callback == "quests_button" then
			toggleInterface(QuestsInterface, player)
		elseif callback == "leaderboard_button" then
			toggleInterface(LeaderboardInterface, player)
		elseif callback == "report_button" then
			toggleInterface(ReportInterface, player)
		elseif callback == "freeze" then
			if not victory[player] then return end
			tfm.exec.freezePlayer(player, true, true)
		end
	end)
	
	onEvent("ParsedTextAreaCallback", function(id, player, action, args)
		if action == "emote" then
			local emote = tonumber(args)
			if not emote then return end
	
			tfm.exec.playEmote(player, emote)
		elseif action == "profile" then
			if not checkCooldown(player, "clickprofile", 2000) then return end
			eventChatCommand(player, "profile " .. args)
		elseif action == "showpow" then
			if perms[player] and perms[player].use_tracker then
				if not checkCooldown(player, "showpow", 1000) then return end
				local x, y, id, pcid = args:match("(%d+):(%d+):(%d+):(%d+)")
				id = tonumber(id)
				pcid = tonumber(pcid)
				if not x or not y or not id or not pcid then return end
				addNewTimer(
					1000,
					tfm.exec.removeImage,
					tfm.exec.addImage("img@19aea039025", "!9999", x, y, player, 1, 1, 0, 1, 0.5, 0.5),
					true
				)
				local cols = power_collisions[id]
				if power_collisions._id == pcid and cols then
					local list, len = {}, 0
					for name, nohelp in next, cols do
						len = 1 + len
						list[len] = nohelp == true and name or ('<R>' .. name .. '</R>')
					end
					if len > 0 then
						sendChatFmt("Players that touched object-%s:", player, id)
						printList(list, 10, len, player)
					else
						sendChatFmt("No players has touched object-%s", player, id)
					end
				end
			end
		elseif action == "change_quest" then
			if not checkCooldown(player, "change_quest", 5000) then return end
	
			local data = players_file[player]
			if not data then return end
	
			local index = math.floor(tonumber(args) or 0)
	
			if Quests.skip(player, data, index) then
				QuestsInterface:update(player, index > 4 and 2 or 1, data)
			end
		end
	end)
	
	onEvent("NewPlayer", function(player)
		for key in next, interfaces do
			bindKeyboard(player, key, true, true)
		end
		bindKeyboard(player, 70, true, true) -- F key
	
		for _player, img in next, no_help do
			tfm.exec.addImage("1722eeef19f.png", "$" .. _player, -10, -35, player)
		end
	
		for _player in next, in_room do
			setNameColor(_player)
		end
	
		if (current_poll
			and not current_poll.voters[player]
			and (victory[player] or (perms[player] and perms[player].start_round_poll))) then
			showPoll(player)
		end
	end)
	
	onEvent("PlayerWon", function(player)
		if (current_poll
			and not current_poll.voters[player]) then
			showPoll(player)
		end
		
		if QuestsInterface.open[player] then
			QuestsInterface:remove(player)
		end
	end)
	
	onEvent("PlayerLeft", function(player)
		GameInterface.open[player] = nil
	end)
	
	onEvent("PlayerRespawn", function(player)
		if no_help[player] then
			no_help[player] = tfm.exec.addImage("1722eeef19f.png", "$" .. player, -10, -35)
		end
		setNameColor(player)
	end)
	
	onEvent("NewGame", function(player)
		used_powers.keep = {_count=0}
		used_powers._count = used_powers._count + 1
		used_powers[used_powers._count] = '-'
		no_help = {}
	
		if current_poll then
			local to_remove, count = {}, 0
			for player in next, current_poll.interface.open do
				count = count + 1
				to_remove[count] = player
			end
	
			for index = 1, count do
				current_poll.interface:remove(to_remove[index])
			end
	
			current_poll = nil
		end
	
		if global_poll then
			-- execute as bot as it has all the permissions
			eventChatCommand("Parkour#0568", "poll start")
		end
	
		for player in next, in_room do
			if players_file[player] and players_file[player].settings[8] == 1 then
				no_help[player] = tfm.exec.addImage("1722eeef19f.png", "$" .. player, -10, -35)
			end
			setNameColor(player)
		end
	end)
	
	onEvent("PlayerDataParsed", function(player, data)
		bindKeyboard(player, data.settings[2], true, true)
	
		if data.settings[8] == 1 then
			no_help[player] = tfm.exec.addImage("1722eeef19f.png", "$" .. player, -10, -35)
		end
	
		checkProfileRequest(player, data)
	
		setNameColor(player)
	
		if data.settings[4] == 1 then
			GameInterface:show(player)
		end
	end)
	
	onEvent("OutPlayerDataParsed", checkProfileRequest)
	
	onEvent("Loop", function(elapsed)
		local now = os.time()
	
		local to_remove, count = {}, 0
		for player, data in next, profile_request do
			if now >= data[2] then
				count = count + 1
				to_remove[count] = player
				translatedChatMessage("cant_load_profile", data[1], player)
			end
		end
	
		if used_powers.keep and elapsed >= 27000 then
			used_powers = used_powers.keep
		end
	
		if previous_power_quantity ~= used_powers._count then
			previous_power_quantity = used_powers._count
	
			for i=1, 3 do
				for player in next, PowerTracker[i].open do
					PowerTracker[i]:update(player, used_powers)
				end
			end
		end
	
		for idx = 1, count do
			profile_request[to_remove[idx]] = nil
		end
	
		if update_at >= now then
			local minutes = math.floor((update_at - now) / 60000)
			local seconds = math.floor((update_at - now) / 1000) % 60
			for player in next, in_room do
				ui.addTextArea(-1, translatedMessage("module_update", player, minutes, seconds), player, 0, 380, 800, 20, 1, 1, 0.7, true)
			end
		end
	
		if online_staff.next_show ~= 0 and now >= online_staff.next_show then
			online_staff.next_show = 0
	
			local room_commu = room.community
			local rank_lists = {}
			local commu, players, list
			local rank_name, rank, info
			local player, tbl, hide
			dont_parse_data = {}
			
			for i = 1, #shown_ranks do
				rank_name = shown_ranks[i]
				rank = ranks[rank_name]
	
				if rank_name == "trainee" then
					rank_name = "mod"
				end
	
				info = rank_lists[rank_name]
				if info then
					players, list, hide = info.players, info.list, info.hide
				else
					players, list, hide = {_count = 0}, {_count = 0}, {_count = 0}
					rank_lists[rank_name] = {
						players = players,
						list = list,
						hide = hide
					}
				end
	
				for index = 1, rank._count do
					player = rank[index]
					commu = online[player]
	
					if commu then
						if commu == room_commu then
							tbl = list
						else
							tbl = players
						end
					elseif hidden[player] then
						tbl = hide
						commu = true
					end
	
					if commu then
						tbl._count = tbl._count + 1
						tbl[ tbl._count ] = player
					end
				end
			end
	
			local offset
			for rank_name, data in next, rank_lists do
				tbl = {_count = data.list._count + data.players._count + data.hide._count}
	
				for i = 1, data.list._count do
					tbl[i] = data.list[i]
				end
	
				offset = data.list._count
				for i = 1, data.players._count do
					tbl[i + offset] = data.players[i]
				end
	
				offset = offset + data.players._count
				for i = 1, data.hide._count do
					tbl[i + offset] = data.hide[i]
				end
	
				Staff.sorted_members[rank_name] = tbl
			end
	
			local player
			for index = 1, online_staff.requesters._count do
				player = online_staff.requesters[index]
				closeAllInterfaces(player)
				Staff:show(player)
			end
		end
	end)
	
	onEvent("PacketReceived", function(channel, id, packet)
		if channel ~= "bots" then return end
	
		if id == 1 then -- game update
			update_at = tonumber(packet)
		end
	end)
	--[[ End of file modes/parkour/ui.lua ]]--
	--[[ File modes/parkour/quests.lua ]]--
	-- wrap in a function to circumvent "more than 200 local variables" error
	;(function()
	local floor, ceil, random, tonumber = math.floor, math.ceil, math.random, tonumber
	local os_time, table_remove = os.time, table.remove
	
	local a_day = 24 * 60 * 60 * 1000
	local a_week = 7 * a_day
	
	Quests = {}
	Milestones = {}
	
	local static_reset_delta = os_time()
	
	local function get_last_reset_delta()
		local ts = os_time() + static_reset_delta
		local delta = ts - WEEKLY_RESET_INIT
		local daily = WEEKLY_RESET_INIT + a_day * floor(delta / a_day)
		local weekly = WEEKLY_RESET_INIT + a_week * floor(delta / a_week)
		return daily, weekly
	end
	
	local function get_last_reset_actual()
		local ts = os_time()
		local delta = ts - WEEKLY_RESET_INIT
		local daily = WEEKLY_RESET_INIT + a_day * floor(delta / a_day)
		local weekly = WEEKLY_RESET_INIT + a_week * floor(delta / a_week)
		return daily, weekly
	end
	
	local get_last_reset = get_last_reset_actual
	
	local function get_recent_reset(is_weekly)
		local daily, weekly = get_last_reset()
	
		if is_weekly then
			return weekly - a_week, weekly
		end
	
		return daily - a_day, daily
	end
	
	function Quests.get_next_reset()
		local daily, weekly = get_last_reset()
		return daily + a_day, weekly + a_week
	end
	
	local function get_quest_map_code(data, index)
		local target = data:quest_target(index) or 0
		local difficulty = ceil(target / 1000)
		local diff_maps = maps[difficulty]
	
		if not diff_maps then
			return nil, difficulty
		end
	
		return diff_maps.list[1 + ((target - 1) % diff_maps.count)], difficulty
	end
	
	local function gen_life_quest(data)
		local new_life = {}
		local id, code, difficulty
	
		for i=1, 8 do
			if data:quest_ts(i) == 0 then
				id = data:quest_id(i)
	
				if id == 10 then
					if current_difficulty == data:quest_extra(i) then
						new_life[1 + #new_life] = 2 + current_difficulty
					end
				end
			end
		end
	
		if #new_life == 0 then return end
	
		table.sort(new_life)
	
		return new_life
	end
	
	local ALLOWED_POWERS = { 4, 6, 7, 8, 9, 10, 11, 12 }
	
	local function get_powers(map_count)
		local available = {}
	
	  for _, id in ipairs(ALLOWED_POWERS) do
			if map_count >= powers[id].maps then
				available[1 + #available] = id
			end
		end
	
		return available
	end
	
	local function get_available(data, reset_time, min, max)
		local excluded = {}
		local ts
	
		for i = min, max do
			ts = data:quest_ts(i)
	
			-- not completed (includes skipped quest) or done during this reset period
			if ts == 0 or ts > reset_time then
				excluded[data:quest_id(i)] = true
			end
		end
	
		local power_ids = get_powers(data.c)
	
		if data.settings[8] == 1 or #power_ids == 0 then
			excluded[6] = true
		end
	
		local quest_ids = {}
	
		for i = 1, #Quests do
			if not excluded[i] then
				quest_ids[1 + #quest_ids] = i
			end
		end
	
		return quest_ids, power_ids
	end
	
	local function assign_quest(data, slot, available, power_ids, weekly)
		local randomIndex = random(#available)
		local randomQuest = available[randomIndex]
		local quest = Quests[randomQuest]
		local extra
	
		if quest.extra then
			extra = quest.extra(weekly, power_ids)
			data:quest_extra(slot, extra)
		end
	
		data:quest_id(slot, randomQuest)
		data:quest_ts(slot, 0)
		data:quest_target(slot, quest.target(weekly, extra))
		data:quest_progress(slot, 0)
	
		table_remove(available, randomIndex)
	end
	
	local function fill_quests(data, weekly)
		local daily_reset, weekly_reset = get_last_reset()
		local reset_time = weekly and weekly_reset or daily_reset
	
		local min = weekly and 5 or 1
		local max = weekly and 8 or 4
	
		local available, power_ids = get_available(data, reset_time, min, max)
		local ts, ret
	
		for i = min, max do
			ts = data:quest_ts(i)
	
			-- init pdata or completed before last reset
			if data:quest_id(i) == 0 or ts > 0 and ts < reset_time then
				assign_quest(data, i, available, power_ids, weekly)
				ret = true
			end
		end
	
		return ret
	end
	
	function Quests.skipped(data, index)
		local daily_reset, weekly_reset = get_last_reset()
		local reset_time = index > 4 and weekly_reset or daily_reset
	
		return data:quest_skipped(index) >= reset_time
	end
	
	function Quests.skip(player, data, index)
		if index < 1 or index > 8 then return end
	
		-- completed
		if data:quest_ts(index) > 0 then return end
	
		local weekly = index > 4
		local daily_reset, weekly_reset = get_last_reset()
		local reset_time = weekly and weekly_reset or daily_reset
	
		if data:quest_skipped(index) >= reset_time then return end
	
		local min = weekly and 5 or 1
		local max = weekly and 8 or 4
	
		local available, power_ids = get_available(data, reset_time, min, max)
	
		assign_quest(data, index, available, power_ids, weekly)
		data:quest_skipped(index, os_time())
		savePlayerData(player)
		less_life_quest[player] = gen_life_quest(data)
	
		return true
	end
	
	local function check_reset(player, data, index)
		if fill_quests(data, index > 4) then
			translatedChatMessage(
				"quest_reset",
				player,
				translatedMessage(
					index > 4 and "weekly_q" or "daily_q",
					player
				):lower()
			)
		end
	
		local prev_reset, last_reset = get_recent_reset(index > 4)
		local streak_ts = data:quest_streak_ts(index)
		local streak = data:quest_streak(index)
	
		if streak_ts > 0 and streak > 0 then
			if streak_ts > prev_reset then
				if streak > 1 and streak_ts <= last_reset then
					translatedChatMessage(
						index > 4 and "quest_weekly_streak" or "quest_daily_streak",
						player, streak
					)
				end
			else
				if streak > 1 then
					translatedChatMessage(
						index > 4 and "quest_weekly_streak_reset" or "quest_daily_streak_reset",
						player, data:quest_streak(index)
					)
				end
	
				data:quest_streak(index, 0)
				savePlayerData(player)
			end
		end
	end
	
	function Quests.trigger_load(player, data)
		check_reset(player, data, 1)
		check_reset(player, data, 5)
	end
	
	function Quests.trigger_map(player)
		local data = players_file[player]
		if not data then return end
		if #maps[1].list == 1 then return end -- list not loaded yet
	
		less_life_quest[player] = gen_life_quest(data)
	
		for i=1, 8 do
			if data:quest_ts(i) == 0 and data:quest_id(i) == 5 then
				local code = get_quest_map_code(data, i)
	
				if code == tonumber(current_map) then
					return translatedChatMessage("quest_map", player, current_map)
				end
			end
		end
	end
	
	function Quests.trigger_power(player, power_id)
		local data = players_file[player]
		if not data then return end
	
		for i=1, 8 do
			-- quest not completed and has power quest for matching power
			if data:quest_ts(i) == 0 and data:quest_id(i) == 6 and data:quest_extra(i) == power_id then
				if Quests[6].progress_power(player, data, i) then
					savePlayerData(player)
				end
			end
		end
	end
	
	-- pdata is saved after this
	function Quests.trigger_completion(player, data)
		local quest
	
		for i = 1, 8 do
			-- quest not completed
			if data:quest_ts(i) == 0 then
				quest = Quests[data:quest_id(i)]
	
				if quest.progress_completion then
					quest.progress_completion(player, data, i)
				end
			end
		end
	end
	
	local function removeCompletedQuestUI(player)
		if CompletedQuestsInterface.open[player] then
			CompletedQuestsInterface:remove(player)
		end
	end
	
	local function completeQuest(player, data, index)
		if not room.playerList[player] then return end
	
		-- already completed
		if data:quest_ts(index) > 0 then return end
	
		if QuestsInterface.open[player] then
			QuestsInterface:remove(player)
		end
	
		local quest = Quests[data:quest_id(index)]
		if not quest then return end
	
		local prize = quest.prize(index > 4, data:quest_target(index), data:quest_extra(index))
		if not prize then return end
	
		local now = os_time()
		local prev_reset, last_reset = get_recent_reset(index > 4)
		local streak_ts = data:quest_streak_ts(index)
	
		if streak_ts == 0 or streak_ts > prev_reset and streak_ts <= last_reset then
			data:quest_streak(index, 1, true)
			data:quest_streak_ts(index, now)
		end
	
		data:quest_completions(index, 1, true)
		data:quest_ts(index, now)
		data.coins = data.coins + prize
	
		if not CompletedQuestsInterface.open[player] then
			CompletedQuestsInterface:show(player, index > 4, prize) 
			addNewTimer(5000, removeCompletedQuestUI, player)
		end
	end
	
	local fieldMapping = {
		id = "quest_id",
		ts = "quest_ts",
		skip = "quest_skipped",
		progress = "quest_progress",
		target = "quest_target",
		extra = "quest_extra",
		streak = "quest_streak",
		streak_ts = "quest_streak_ts",
		completions = "quest_completions",
	}
	local triggerMapping = {
		load = "trigger_load",
		map = "trigger_map",
		power = "trigger_power",
		completion = "trigger_completion",
	}
	
	newCmd({ name = {"aquest", "aq"},
		rank = "admin",
		fn = function(player, args, cmd)
			if not args[1] then
				return sendChatFmt("!aquest setreset/raw/view/edit/trigger/skip", player)
			end
	
			local action = args[1]:lower()
	
			if action == "setreset" then
				local value = args[2]
	
				if value == "revert" then
					get_last_reset = get_last_reset_actual
					sendChatFmt("Restored original reset timer", player)
					chatlogCmd(cmd, player, args)
					return
				elseif value == "1d" then
					value = 60 * 60 * 24 * 1000
				elseif value == "1w" then
					value = 60 * 60 * 24 * 1000 * 7
				else
					value = tonumber(value)
				end
	
				if not value then
					return sendChatFmt("!aquest setreset [+ms/-ms]/revert", player)
				end
	
				get_last_reset = get_last_reset_delta
				static_reset_delta = value
				sendChatFmt("static_reset_delta = %s", player, tostring(value))
				chatlogCmd(cmd, player, args)
	
				return
			end
	
			local target = args[2]
	
			if not target then
				return sendChatFmt("<r>You must specify the target player.", player)
			end
	
			local data = players_file[target]
	
			if not in_room[target] or not data then
				return sendChatFmt("<r>%s is not here.", player, tostring(target))
			end
	
			if action == "raw" then
				sendChatFmt(
					"Raw quest data for %s: %s",
					player,
					target,
					table.concat(data.quests, ' ')
				)
				return
			elseif action == "view" then
				sendChatFmt(
					"Quest data for %s:\ndaily skip: %s %s\nweekly skip: %s %s\ncompletions: %s %s\nstreak ts: %s %s\nstreak: %s %s",
					player,
					target,
					data:quest_skipped(1), Quests.skipped(data, 1) and "skipped" or "available",
					data:quest_skipped(5), Quests.skipped(data, 5) and "skipped" or "available",
					data:quest_completions(1), data:quest_completions(5),
					data:quest_streak_ts(1), data:quest_streak_ts(5),
					data:quest_streak(1), data:quest_streak(5)
				)
	
				local target, id
	
				for i = 1, 8 do
					id = data:quest_id(i)
					target = data:quest_target(i)
	
					if id == 5 or id == 9 then
						local mapCode = get_quest_map_code(data, i)
	
						if mapCode then
							target = target .. " (@" .. mapCode .. ")"
						end
					end
	
					sendChatFmt(
						"[%s %s] id:%s ts:%s pg:%s tg:%s extra:%s",
						player,
						i > 4 and "weekly" or "daily",
						i > 4 and (i - 4) or i,
	
						id,
						data:quest_ts(i),
						data:quest_progress(i),
						target,
						data:quest_extra(i)
					)
				end
				return
			elseif action == "edit" then
				local index = tonumber(args[3])
				local field = args[4]
				local value = tonumber(args[5])
				local fn = data[fieldMapping[field]]
	
				if not index or index < 1 or index > 8 or floor(index) ~= index or not fn or not value then
					return sendChatFmt("!aquest edit %s [1-8] id/ts/skip/progress/target/extra/streak/streak_ts/completions [value]", player, target)
				end
	
				if field == "id" and (value < 1 or value > #Quests or floor(value) ~= value) then
					return sendChatFmt("Invalid id, must be an integer between 1-%s", player, 1, #Quests)
				end
	
				local old_value = fn(data, index)
				local new_value = fn(data, index, value)
	
				sendChatFmt("%s.quests[%s].%s: %s -> %s", player, target, index, field, tostring(old_value), tostring(new_value))
			elseif action == "trigger" then
				local trigger = args[3]
				local powerId = tonumber(args[4])
				local fn = Quests[triggerMapping[trigger]]
	
				if not fn then
					return sendChatFmt("!aquest trigger %s load/map/power/completion ([power id])", player, target)
				end
	
				if trigger == "power" and not powerId then
					return sendChatFmt("Invalid power id, must be an integer", player)
				end
	
				fn(target, trigger == "power" and powerId or data)
				sendChatFmt("Triggered %s for %s with parameter of %s", player, trigger, target, tostring(powerId))
			elseif action == "skip" then
				local index = tonumber(args[3])
	
				if not index or index < 1 or index > 8 or floor(index) ~= index then
					return sendChatFmt("!aquest skip %s [1-8]", player, target)
				end
	
				local yes = Quests.skip(target, data, index)
	
				sendChatFmt("Attempted to skip %s's quest-%s: %s", player, target, index, yes and "success" or "failed")
			else
				return sendChatFmt("!aquest setreset/raw/view/edit/trigger/skip", player)
			end
	
			chatlogCmd(cmd, player, args)
		end
	})
	
	local function linear_progress(player, data, index)
		local target = data:quest_target(index)
		local new = 1 + data:quest_progress(index)
	
		data:quest_progress(index, new)
	
		if new >= target then
			completeQuest(player, data, index)
		end
	
		return true
	end
	
	local function graded_reward(weekly, target, dailyRate)
		local rate = weekly and (5 * dailyRate / 6) or dailyRate
		return 5 * ceil((target * rate) / 5)
	end
	
	local function graded_target(weekly, dMin, dMax)
		if weekly then
			return random(6 * dMin, 6 * dMax)
		end
		return random(dMin, dMax)
	end
	
	Quests[1] = { -- Complete n maps
		description = function(player, data, index)
			return translatedMessage("quest_1", player, data:quest_progress(index), data:quest_target(index))
		end,
	
		target = function(weekly)
			return graded_target(weekly, 5, 10)
		end,
	
		prize = function(weekly, target)
			return graded_reward(weekly, target, 4) -- 4 coins/map
		end,
	
		progress_completion = linear_progress,
	}
	
	Quests[2] = { -- Collect n checkpoints
		description = function(player, data, index)
			return translatedMessage("quest_2", player, data:quest_progress(index), data:quest_target(index))
		end,
	
		target = function(weekly)
			return graded_target(weekly, 30, 60)
		end,
	
		prize = function(weekly, target)
			return graded_reward(weekly, target, 0.7) -- 0.7 coins/cp
		end,
	
		progress_completion = function(player, data, index)
			local target = data:quest_target(index)
			local new = #levels - 1 + data:quest_progress(index)
	
			data:quest_progress(index, new)
	
			if new >= target then
				completeQuest(player, data, index)
			end
	
			return true
		end,
	}
	
	Quests[3] = { -- Get n firsts
		description = function(player, data, index)
			return translatedMessage("quest_3", player, data:quest_progress(index), data:quest_target(index))
		end,
	
		target = function(weekly)
			return graded_target(weekly, 5, 10)
		end,
	
		prize = function(weekly, target)
			return graded_reward(weekly, target, 9.5) -- 9.5 coins/first
		end,
	
		progress_completion = function(player, data, index)
			if first_player ~= player then return end
	
			local target = data:quest_target(index)
			local new = 1 + data:quest_progress(index)
	
			data:quest_progress(index, new)
	
			if new >= target then
				completeQuest(player, data, index)
			end
	
			return true
		end,
	}
	
	Quests[4] = { -- Complete under n seconds
		description = function(player, data, index)
			return translatedMessage("quest_4", player, data:quest_target(index))
		end,
	
		target = function(weekly)
			return weekly and 40 or 60
		end,
	
		prize = function(weekly, target)
			return weekly and 130 or 90
		end,
	
		progress_completion = function(player, data, index)
			local taken = (os_time() - (times.generated[player] or times.map_start)) / 1000
			local target = data:quest_target(index)
	
			if taken < target then
				completeQuest(player, data, index)
				return true
			end
		end,
	}
	
	Quests[5] = { -- Complete @x
		description = function(player, data, index)
			local mapCode = get_quest_map_code(data, index) or "N/A"
			return translatedMessage("quest_5", player, mapCode)
		end,
	
		target = function(weekly)
			return weekly and random(1000, 3000) or random(2000)
		end,
	
		prize = function(weekly, target)
			local difficulty = ceil(target / 1000)
			return (weekly and 100 or 50) * difficulty
		end,
	
		progress_completion = function(player, data, index)
			local mapCode = get_quest_map_code(data, index)
	
			if mapCode == tonumber(current_map) then
				completeQuest(player, data, index)
				return true
			end
		end,
	}
	
	Quests[6] = { -- Use power x, n times
		description = function(player, data, index)
			local power = powers[data:quest_extra(index)]
			if not power then return "N/A" end
	
			local powerName = translatedMessage(power.name, player)
			return translatedMessage("quest_6", player, powerName, data:quest_progress(index), data:quest_target(index))
		end,
	
		target = function(weekly)
			return graded_target(weekly, 4, 10)
		end,
	
		prize = function(weekly, target)
			return graded_reward(weekly, target, 1.5) -- 1.5 coins/use
		end,
	
		extra = function(weekly, power_ids)
			return power_ids[random(#power_ids)]
		end,
	
		progress_power = linear_progress,
	}
	
	Quests[7] = { -- Complete n maps in diff x
		description = function(player, data, index)
			local difficulty = data:quest_extra(index)
			local colortag = difficulty_color[difficulty] or 'fc'
			return translatedMessage(
				"quest_7",
				player,
				data:quest_progress(index),
				data:quest_target(index),
				colortag,
				('★'):rep(difficulty),
				colortag
			)
		end,
	
		target = function(weekly, difficulty)
			if difficulty == 1 then
				return graded_target(weekly, 8, 15)
			elseif difficulty == 2 then
				return graded_target(weekly, 5, 10)
			elseif difficulty == 3 then
				return graded_target(weekly, 3, 5)
			end
		end,
	
		prize = function(weekly, target, difficulty)
			local multiplier
	
			if difficulty == 1 then
				multiplier = 3
			elseif difficulty == 2 then
				multiplier = 5.5
			elseif difficulty == 3 then
				multiplier = 14
			end
	
			return graded_reward(weekly, target, multiplier)
		end,
	
		extra = function(weekly, power_ids)
			return weekly and random(1, 3) or random(1, 2)
		end,
	
		progress_completion = function(player, data, index)
			if current_difficulty ~= data:quest_extra(index) then return end
	
			local target = data:quest_target(index)
			local new = 1 + data:quest_progress(index)
	
			data:quest_progress(index, new)
	
			if new >= target then
				completeQuest(player, data, index)
			end
	
			return true
		end,
	}
	
	local feature_mapping = { 'acid', 'water', 'honey' }
	
	Quests[8] = { -- Complete n maps with x
		description = function(player, data, index)
			local feature = data:quest_extra(index)
			return translatedMessage(
				"quest_8",
				player,
				data:quest_progress(index),
				data:quest_target(index),
				translatedMessage("quest_8_" .. feature, player)
			)
		end,
	
		target = function(weekly)
			return graded_target(weekly, 2, 5)
		end,
	
		prize = function(weekly, target)
			return graded_reward(weekly, target, 8) -- 8 coins/map
		end,
	
		extra = function()
			return random(1, 3) -- feature index
		end,
	
		progress_completion = function(player, data, index)
			if not map_features[feature_mapping[data:quest_extra(index)]] then return end
	
			local target = data:quest_target(index)
			local new = 1 + data:quest_progress(index)
	
			data:quest_progress(index, new)
	
			if new >= target then
				completeQuest(player, data, index)
			end
	
			return true
		end,
	}
	
	Quests[9] = { -- Complete @x as first or without help
		description = function(player, data, index)
			local mapCode, difficulty = get_quest_map_code(data, index)
			mapCode = mapCode or "N/A"
			return translatedMessage("quest_9", player, mapCode)
		end,
	
		target = function(weekly)
			return weekly and random(1000, 3000) or random(2000)
		end,
	
		prize = function(weekly, target)
			local difficulty = ceil(target / 1000)
			return (weekly and 160 or 80) * difficulty
		end,
	
		progress_completion = function(player, data, index)
			if first_player ~= player and not nohelp_room then return end
	
			local mapCode, difficulty = get_quest_map_code(data, index)
	
			if mapCode == tonumber(current_map) then
				completeQuest(player, data, index)
				return true
			end
		end,
	}
	
	Quests[10] = { -- Complete n maps with n life in diff x
		description = function(player, data, index)
			local difficulty = data:quest_extra(index)
			local colortag = difficulty_color[difficulty] or 'fc'
			local life = 2 + difficulty
			return translatedMessage(
				"quest_10",
				player,
				data:quest_progress(index),
				data:quest_target(index),
				colortag,
				('★'):rep(difficulty),
				colortag,
				life
			)
		end,
	
		target = function(weekly, difficulty)
			if difficulty == 1 then
				return graded_target(weekly, 2, 5)
			elseif difficulty == 2 then
				return graded_target(weekly, 1, 2)
			elseif difficulty == 3 then
				return graded_target(weekly, 1, 1)
			end
		end,
	
		prize = function(weekly, target, difficulty)
			local multiplier
	
			if difficulty == 1 then
				multiplier = 20
			elseif difficulty == 2 then
				multiplier = 40
			elseif difficulty == 3 then
				multiplier = 70
			end
	
			return graded_reward(weekly, target, multiplier)
		end,
	
		extra = function(weekly)
			return weekly and 2 or 1 -- difficulty
		end,
	
		progress_completion = function(player, data, index)
			local difficulty = data:quest_extra(index)
			if current_difficulty ~= difficulty then return end
	
			local life = 2 + difficulty
			if death_count[player] and death_count[player] >= life then return end
	
			local target = data:quest_target(index)
			local new = 1 + data:quest_progress(index)
	
			data:quest_progress(index, new)
	
			if new >= target then
				completeQuest(player, data, index)
			end
	
			return true
		end,
	}
	
	Milestones[1] = {
		completed = function(player, data)
			return data.cc >= 3000
		end,
	
		description = function(player, data)
			return translatedMessage(
				"milestone_title_cp",
				player,
				math.min(data.cc, 3000),
				3000,
				translatedMessage("milestone_1", player)
			)
		end,
	}
	
	Milestones[2] = {
		completed = function(player, data)
			return data.tc >= 1500
		end,
	
		description = function(player, data)
			return translatedMessage(
				"milestone_title_map",
				player,
				math.min(data.tc, 1500),
				1500,
				translatedMessage("milestone_2", player)
			)
		end,
	}
	
	Milestones[3] = {
		completed = function(player, data)
			return data.tc >= 6000
		end,
	
		description = function(player, data)
			return translatedMessage(
				"milestone_title_map",
				player,
				math.min(data.tc, 6000),
				6000,
				translatedMessage("milestone_3", player)
			)
		end,
	}
	
	Milestones[4] = {
		completed = function(player, data)
			return
		end,
	
		description = function(player, data)
			return ""
		end,
	}
	end)();
	--[[ End of file modes/parkour/quests.lua ]]--
	--[[ Directory modes/parkour/events ]]--
	--[[ File modes/parkour/events/christmas.lua ]]--
	do
	  local day = tonumber(os.date("%d"))
	  local month = tonumber(os.date("%m"))
	  local is_christmas_time = (month == 12 and day >= 15) or (month == 1 and day <= 15) or force_christmas_debug
	
	  if is_christmas_time then
	    cp_img = {
	      [true] = "img@19af1ca9ec8", -- soulmate
	      [false] = "img@19af1cac163", -- no soulmate
	    }
	
	    powers[12].piggies = {
	      "img@19b2f18bd83", -- angry
	      "img@19b2f18570e", -- crying
	      "img@19b2f186f79", -- love
	      "img@19b2f183ee9", -- normal
	      "img@19b2f188e0b", -- glasses
	      "img@19b2f18a327", -- roasted
	    }
	    powers[12].cooldown_img = "img@19b2f344c4d"
	    powers[12].circlesPhysics = {
	      type = 14,
	      friction = 0.3,
	      width = 10,
	      height = 10,
	      contactListener = true,
	    }
	    powers[12].crownImg = nil
	
	    shop_skins[1].img = "18c72bad79e.png"
	    shop_skins[1].shop_img = "18c72bd8ad1.png"
	    shop_skins[2].img = "18c72ba3321.png"
	    shop_skins[2].shop_img = "18c72bd3975.png"
	    shop_skins[7].img = "18c72bb2589.png"
	    shop_skins[7].shop_img = "18c72bddd28.png"
	    shop_skins[28].img = "18c72bccb7c.png"
	    shop_skins[28].shop_img = "18b401ac8c7.png"
	    shop_skins[28].shop_img_fnc = nil
	    shop_skins[46].img = "18c72ba881a.png"
	    shop_skins[46].shop_img = "18c72bfa272.png"
	
	    findValueTbl(shop_items[8], "id", 2).hidden = false
	
	    local christmas = {
	      -- end date (yymmdd), see syncEventRun
	      -- the run that starts in december ends in january of the next year
	      ev = (tonumber(os.date("%Y")) % 100 + (month == 12 and 1 or 0)) * 10000 + 115,
	      bonusId = allocateId("bonus", 20000),
	      imageName = "18c73e40d6d.png",
	      imageTarget = "!999",
	      prizes = { 10, 50, 100, 250, 500, 750, 1000, 0 },
	      chances = { 8600, 1000, 200, 139, 49, 10, 1, 1 },
	    }
	    activeEvents.christmas = christmas
	
	    christmas.reset = function()
	      christmas.rounds = math.random(2, 4)
	      christmas.timestamp = os.time() + math.random(15, 30) * 60 * 1000
	    end
	
	    christmas.debug = function(player, cmd, quantity, args)
	      christmas.rounds = 0
	      christmas.timestamp = 0
	      tfm.exec.chatMessage("<J>Christmas gifts will appear next round", player)
	    end
	
	    christmas.createGift = function(player)
	      if not christmas.isGiftRound then
	        return
	      end
	
	      if christmas.collected[player] then
	        tfm.exec.addImage(
	          christmas.imageName, christmas.imageTarget,
	          christmas.gift_x, christmas.gift_y, player,
	          1, 1, 0, 0.5, 0.5, 0.5, true
	        )
	        return
	      end
	
	      christmas.images[player] = tfm.exec.addImage(
	        christmas.imageName, christmas.imageTarget,
	        christmas.gift_x, christmas.gift_y, player,
	        1, 1, 0, 1, 0.5, 0.5, true
	      )
	      tfm.exec.addBonus(0, christmas.gift_x, christmas.gift_y, christmas.bonusId, 0, false, player)
	      translatedChatMessage(christmas.msg, player)
	    end
	
	    christmas.resetRound = function()
	      christmas.isGiftRound = false
	    end
	
	    christmas.initRound = function()
	      christmas.rounds = christmas.rounds - 1
	
	      if christmas.rounds > 0 or christmas.timestamp > os.time() then
	        christmas.resetRound()
	        return
	      end
	
	      christmas.isGiftRound = true
	      christmas.collected = {}
	      christmas.images = {}
	      christmas.gift_x = math.random(50, 1580) 
	      christmas.gift_y = math.random(50, 700)
	      christmas.msg = "find_gift" .. math.random(1, 5)
	
	      for player in next, in_room do
	        christmas.createGift(player)
	      end
	
	      christmas.reset()
	    end
	
	    christmas.collectGift = function(player)
	      if not christmas.isGiftRound or christmas.collected[player] then
	        return
	      end
	
	      christmas.collected[player] = true
	
	      local randomValue = math.random(0, 100 * 100)
	      local totalChance = 0
	      local prize = 0
	
	      for i=1, #christmas.chances do
	        totalChance = totalChance + christmas.chances[i]
	
	        if randomValue <= totalChance then
	          prize = christmas.prizes[i]
	          break
	        end
	      end
	
	      local msg = math.random(1, 5)
	      if prize > 50 or prize == 0 then
	        translatedChatMessage("found_gift" .. msg, nil, player, prize)
	        sendPacket(
	          "common",
	          packets.rooms.christmas_gift,
	          room.shortName .. "\000" ..
	          player .. "\000" ..
	          prize .. "\000" ..
	          msg
	        )
	      else
	        translatedChatMessage("found_gift" .. msg, player, player, prize)
	      end
	
	      tfm.exec.removeBonus(christmas.bonusId, player)
	      tfm.exec.removeImage(christmas.images[player], true)
	      tfm.exec.addImage(
	        christmas.imageName, christmas.imageTarget,
	        christmas.gift_x, christmas.gift_y, player,
	        1, 1, 0, 0.5, 0.5, 0.5, true
	      )
	
	      return prize
	    end
	
	    christmas.reset()
	
	    onEvent("NewGame", function()
	      if stats_enabled then
	        christmas.initRound()
	      else
	        christmas.resetRound()
	      end
	    end)
	
	    onEvent("NewPlayer", function(player, init)
	      christmas.createGift(player)
	    end)
	
	    onEvent("PlayerBonusGrabbed", function(player, bonus)
	      if christmas.bonusId == bonus then
	        local prize = christmas.collectGift(player)
	        local pdata = players_file[player]
	        if pdata and prize then
	          pdata.coins = pdata.coins + prize
	          if pdata:getItemAmount(1, 0) ~= 100 then
	            pdata:updateItem(1, 0, 1)
	          end
	          if pdata:getItemAmount(1, 0) >= 30 then
	            translatedChatMessage("christmas_village", player)
	          end
	          savePlayerData(player)
	        end
	        return
	      end
	    end)
	  end
	end
	--[[ End of file modes/parkour/events/christmas.lua ]]--
	--[[ File modes/parkour/events/halloween.lua ]]--
	do
	  local function is_halloween_time()
	    if force_halloween_debug then return true end
	    local month = tonumber(os.date("%m"))
	    local day = tonumber(os.date("%d"))
	    return month == 10 and day >= 20 or month == 11 and day <= 20
	  end
	
	  if is_halloween_time() then
	    local chairs = {
	      "img@1a15cf3bfd0",
	      "img@1a15bbd740f",
	      "img@1a15bc745ba",
	      "img@1a15bd92cf6",
	      "img@1a15bf4b06f",
	    }
	
	    chair_img = chairs[math.random(#chairs)]
	    cp_img = {
	      [true] = "img@19a0879fecd", -- soulmate
	      [false] = "img@19a087a2182", -- no soulmate
	    }
	
	    local WAIT, COLLECT, DEPOSIT, DISTRIBUTING = 0, 1, 2, 3
	
	    local halloween = {
	      ev = tonumber(os.date("%Y")) % 100 * 10000 + 1120, -- end date (yymmdd), see syncEventRun
	      potionEcIndex = 13,
	      state = WAIT,
	      materialTypes = 6,
	      minPlayers = 2,
	      materials = {
	        { name = "halloween_bone", ec = 7, rarity = 1, weight = 30, image = "199f896d411.png" },
	        { name = "halloween_spider_silk", ec = 8, rarity = 1, weight = 25, image = "199f89752fb.png" },
	        { name = "halloween_bat_wing", ec = 9, rarity = 2, weight = 20, image = "199f896b77a.png" },
	        { name = "halloween_ghost_dust", ec = 10, rarity = 2, weight = 15, image = "199f89719a6.png" },
	        { name = "halloween_pumpkin_seed", ec = 11, rarity = 3, weight = 7, image = "199f8973539.png" },
	        { name = "halloween_crystal_shard", ec = 12, rarity = 3, weight = 3, image = "199f896f0ea.png" },
	      },
	      collect = { items = {}, bonus = {}, bonus_rev = {}, images = {}, collected={} },
	      cauldron = {
	        active = false,
	        endTime = 0,
	        duration = 300000,
	        ready = {},
	        readyCount = 0,
	        depositCount = 0,
	        labels = {
	          potTA = allocateId("textarea", 40000),
	          timerTA = allocateId("textarea", 40000),
	        },
	      },
	    }
	    activeEvents.halloween = halloween
	    local halloween_cauldron = HalloweenInterface(halloween)
	
	    local function compareContribution(a, b)
	      return a.value > b.value
	    end
	
	    function halloween.reset()
	      halloween.rounds = math.random(2, 4)
	      halloween.timestamp = os.time() + math.random(15, 30) * 60 * 1000
	      halloween.state = WAIT
	      halloween.cauldron.active = false
	    end
	
	    function halloween.resetForceFlags()
	      halloween.forceNext = false
	      halloween.forceCollect = false
	      halloween.forceCauldron = false
	    end
	
	    function halloween.isCauldronAllowed()
	      local roomName = room.lowerName
	      local isCauldron = string.find(roomName, "cauldron", 1, true)
	      local isVillage = string.find(roomName, "village", 1, true)
	      return isCauldron and not isVillage
	    end
	
	    if halloween.isCauldronAllowed() then
	      newMap = function()
	        tfm.exec.newGame('<C><P PKAUTHOR="Halloween Ritual"/><Z><S><S T="12" X="400" Y="200" L="800" H="400" P="0,0,0.3,0.2,0,0,0,0" o="324650" c="4" i="0,0,199af526a9c.png"/><S T="12" X="408" Y="399" L="800" H="20" P="0,0,0.3,0.2,0,0,0,0" o="324650" m=""/><S T="12" X="359" Y="243" L="10" H="28" P="0,0,0.3,0.2,-20,0,0,0" o="324650" m=""/><S T="12" X="362" Y="322" L="10" H="28" P="0,0,0.5,0.2,20,0,0,0" o="324650" m=""/><S T="12" X="410" Y="328" L="10" H="28" P="0,0,0.3,0.2,0,0,0,0" o="324650" m=""/><S T="12" X="448" Y="323" L="10" H="32" P="0,0,0.5,0.2,-40,0,0,0" o="324650" m=""/><S T="12" X="460" Y="239" L="10" H="28" P="0,0,0.3,0.2,30,0,0,0" o="324650" m=""/><S T="13" X="380" Y="279" L="40" P="0,0,0.3,0.2,0,0,0,0" o="324650" m=""/><S T="13" X="434" Y="278" L="40" P="0,0,0.3,0.2,0,0,0,0" o="324650" m=""/><S T="13" X="406" Y="290" L="40" P="0,0,0.3,0.2,0,0,0,0" o="324650" m=""/><S T="12" X="407" Y="241" L="100" H="12" P="0,0,0.3,0,0,0,0,0" o="324650" m=""/><S T="12" X="400" Y="-5" L="1500" H="10" P="0,0,0.3,0.2,0,0,0,0" o="324650" m=""/><S T="13" X="155" Y="301" L="31" P="0,0,0.3,0.2,0,0,0,0" o="324650" m=""/><S T="13" X="631" Y="299" L="29" P="0,0,0.3,0.2,0,0,0,0" o="324650" m=""/><S T="13" X="675" Y="346" L="24" P="0,0,0.3,0.2,0,0,0,0" o="324650" m=""/><S T="12" X="223" Y="349" L="19" H="38" P="0,0,0.3,0.2,-10,0,0,0" o="324650" m=""/><S T="12" X="564" Y="323" L="19" H="38" P="0,0,0.3,0.2,10,0,0,0" o="324650" m=""/><S T="12" X="60" Y="238" L="20" H="101" P="0,0,0.3,0.2,-10,0,0,0" o="324650" m=""/></S><D><P X="428" Y="-316" T="19" C="329cd2" P="0,0"/><DS X="408" Y="225"/></D><O/><L/></Z></C>')
	        ui.setMapName("Halloween Ritual")
	      end
	    end
	
	    newCmd({ name = "halloween",
	      rank = "admin",
	      fn = function(player, args, cmd)
	        local subcmd = args[1]
	
	        if subcmd == "collect" then
	          halloween.forceCollect = true
	          halloween.forceNext = true
	          tfm.exec.chatMessage("<J>Halloween collection phase will be forced on next map", player)
	
	        elseif subcmd == "reset" then
	          halloween.reset()
	          halloween.resetForceFlags()
	          tfm.exec.chatMessage("<J>Halloween event reseted.", player)
	
	        elseif subcmd == "timer" then
	        local duration = tonumber(args[2])
	        if not duration or duration < 1 then
	            tfm.exec.chatMessage("<R>Usage: !halloween timer <seconds>", player)
	          return
	        end
	
	        if halloween.cauldron.active then
	          halloween.cauldron.endTime = os.time() + (duration * 1000)
	          tfm.exec.setGameTime(duration)
	            tfm.exec.chatMessage("<J>Cauldron timer set to " .. duration .. " seconds.", player)
	          else
	            tfm.exec.chatMessage("<R>No active cauldron session!", player)
	          end
	
	        elseif subcmd == "give" then
	          local targetPlayer = args[2]
	          local amount = tonumber(args[3])
	
	          if not targetPlayer or not amount then
	            tfm.exec.chatMessage("<R>Usage: !halloween give <player> <amount>", player)
	            return
	          end
	
	          if not in_room[targetPlayer] then
	            tfm.exec.chatMessage("<R>Player not found in room!", player)
	            return
	          end
	
	          local file = players_file[targetPlayer]
	          if not file then
	            tfm.exec.chatMessage("<R>Player data not loaded!", player)
	            return
	          end
	
	          file:updateItem(halloween.potionEcIndex, 0, amount)
	          savePlayerData(targetPlayer)
	
	          tfm.exec.chatMessage("<J>Gave " .. amount .. " potions to " .. targetPlayer, player)
	
	        elseif subcmd == "setmat" then
	          local targetPlayer = args[2]
	
	          if not targetPlayer then
	            tfm.exec.chatMessage("<R>Usage: !halloween setmat <player>", player)
	            return
	          end
	
	          if not in_room[targetPlayer] then
	            tfm.exec.chatMessage("<R>Player not found in room!", player)
	            return
	          end
	
	          local file = players_file[targetPlayer]
	          if not file then
	            tfm.exec.chatMessage("<R>Player data not loaded!", player)
	            return
	          end
	
	          local count = tonumber(args[3]) or 99
	          local index = tonumber(args[4])
	
	          local material
	          for i = 1, halloween.materialTypes do
	            if not index or index == i then
	              material = halloween.materials[i]
	              file:updateItem(material.ec, 0, count)
	            end
	          end
	
	          savePlayerData(targetPlayer)
	          tfm.exec.chatMessage("<J>Set materials to " .. count .. " for " .. targetPlayer, player)
	
	        elseif subcmd == "status" then
	          local stateNames = {"WAIT", "COLLECT", "DEPOSIT", "DISTRIBUTING"}
	          local stateName = stateNames[halloween.state + 1] or "UNKNOWN"
	          local roomName = room.lowerName or room.name or "unknown"
	          local isCauldronRoom = string.find(roomName, "cauldron", 1, true) ~= nil
	
	          tfm.exec.chatMessage("<J>State: " .. stateName .. " | Room: " .. roomName .. " (Cauldron: " .. tostring(isCauldronRoom) .. ") | Rounds: " .. tostring(halloween.rounds) .. " | Active: " .. tostring(halloween.cauldron.active) .. " | Time: " .. tostring(halloween.timestamp) .. "/" .. tostring(os.time()), player)
	        else
	          tfm.exec.chatMessage("<J>!halloween [collect, reset, timer, give, setmat, status]", player)
	      end
	    end })
	
	    local function selectMaterial(difficulty)
	      local totalWeight = 0
	      for i=1, halloween.materialTypes do
	        local mat = halloween.materials[i]
	        local weight = mat.weight
	        if mat.rarity == 2 then
	          weight = weight * (1 + (difficulty - 1) * 0.8)
	        elseif mat.rarity == 3 then
	          weight = weight * (1 + (difficulty - 1) * 1.5)
	        end
	        totalWeight = totalWeight + weight
	      end
	
	      local random = math.random() * totalWeight
	      local current = 0
	      for i=1, halloween.materialTypes do
	        local mat = halloween.materials[i]
	        local weight = mat.weight
	        if mat.rarity == 2 then
	          weight = weight * (1 + (difficulty - 1) * 0.8)
	        elseif mat.rarity == 3 then
	          weight = weight * (1 + (difficulty - 1) * 1.5)
	        end
	        current = current + weight
	        if random <= current then
	          return i
	        end
	      end
	      return 1
	    end
	
	    function halloween.createCollectibles()
	      local difficulty = current_difficulty or 1
	      local num = 3
	      local item
	
	      for i=1, num do
	        item = { x = math.random(50, 1580), y = math.random(50, 700), type = selectMaterial(difficulty) }
	        halloween.collect.items[i] = item
	        if not halloween.collect.bonus_rev[i] then
	          halloween.collect.bonus_rev[i] = allocateId("bonus", 20000)
	          halloween.collect.bonus[halloween.collect.bonus_rev[i]] = i
	        end
	      end
	      halloween.collect.items._len = num
	
	      local msgIndex = math.min(5, math.random(1, 5))
	      translatedChatMessage("halloween_msg_" .. msgIndex)
	      translatedChatMessage("halloween_collect_hint")
	    end
	
	    function halloween.resetRound()
	      for i=1, 3 do
	        halloween.collect.images[i] = {}
	        halloween.collect.items[i] = {}
	        halloween.collect.collected[i] = {}
	      end
	      halloween.state = WAIT
	    end
	
	    function halloween.initRound()
	      halloween.rounds = halloween.rounds - 1
	
	      if halloween.rounds > 0 or halloween.timestamp > os.time() then
	        halloween.resetRound()
	        return
	      end
	
	      halloween.reset()
	      halloween.state = COLLECT
	      halloween.createCollectibles()
	      halloween.render()
	    end
	
	    function halloween.render(target)
	      if not target then
	        for name in next, in_room do
	          halloween.render(name)
	        end
	        return
	      end
	
	      if halloween.state == COLLECT and halloween.collect.items._len then
	        local item, material
	        local images = halloween.collect.images
	        for i=1, halloween.collect.items._len do
	          item = halloween.collect.items[i]
	          material = halloween.materials[item.type]
	          if not halloween.collect.collected[i][target] then
	            images[i][target] = tfm.exec.addImage(material.image, "!999", item.x, item.y, target, 1, 1, 0, 1, 0.5, 0.5, true)
	            tfm.exec.addBonus(0, item.x, item.y, halloween.collect.bonus_rev[i], 0, false, target)
	          else
	            tfm.exec.addImage(material.image, "!999", item.x, item.y, target, 1, 1, 0, 0.3, 0.5, 0.5, true)
	          end
	        end
	      end
	    end
	
	    local function startCauldronSession()
	      halloween.state = DEPOSIT
	      halloween.cauldron.active = true
	      halloween.cauldron.endTime = os.time() + halloween.cauldron.duration
	      halloween.cauldron.ready = {}
	      halloween.cauldron.readyCount = 0
	      halloween.cauldron.depositCount = 0
	      halloween_cauldron.clearAllDeposits()
	      halloween_cauldron.updateCauldronDisplay()
	      tfm.exec.setGameTime(600)
	
	      for name in next, in_room do
	        halloween_cauldron.hide(name)
	        halloween_cauldron.show(name)
	      end
	
	      translatedChatMessage("halloween_cauldron_ritual_begin")
	    end
	
	    local function finalizeCauldronSession()
	      if halloween.state == DISTRIBUTING then
	        return
	      end
	
	      halloween.cauldron.active = false
	      halloween.state = DISTRIBUTING
	
	      local allDeposits = halloween_cauldron.getAllDeposits()
	      local hasDeposits = false
	
	      for i=1, halloween.materialTypes do
	        for _, amount in next, allDeposits[i] do
	          if amount > 0 then
	            hasDeposits = true
	            break
	          end
	        end
	        if hasDeposits then break end
	      end
	
	      if not hasDeposits then
	        translatedChatMessage("halloween_cauldron_no_offerings")
	        ui.removeTextArea(halloween.cauldron.labels.potTA)
	        --ui.removeTextArea(halloween.cauldron.labels.timerTA)
	        return
	      end
	
	      local maxPossibleValue = 0
	      for i=1, halloween.materialTypes do
	        maxPossibleValue = maxPossibleValue + (100 * halloween.materials[i].rarity)
	      end
	
	      local playerValues, remove = {}, {}
	      local totalValue = 0
	      local file, material
	
	      for i=1, halloween.materialTypes do
	        material = halloween.materials[i]
	        for player, amount in next, allDeposits[i] do
	          file = players_file[player]
	          if file and in_room[player] and file:getItemAmount(material.ec, 0) >= amount then
	            playerValues[player] = (playerValues[player] or 0) + (amount * material.rarity)
	          else
	            remove[player] = true
	            allDeposits[i][player] = 0
	          end
	        end
	      end
	
	      for player, playerValue in next, playerValues do
	        if not remove[player] then
	          totalValue = totalValue + playerValue
	        end
	      end
	
	      for player in next, remove do
	        playerValues[player] = nil
	      end
	
	      if totalValue <= 0 then
	        translatedChatMessage("halloween_cauldron_fizzles")
	        return
	      end
	
	      local potionRatio = 100 / maxPossibleValue
	      local totalPotion = math.floor(totalValue * potionRatio)
	      local topContributors = {}
	      local participants, contributionRatio, potionReward = 0
	      local actualTotalPotions = 0
	
	      for player, playerValue in next, playerValues do
	        participants = participants + 1
	        file = players_file[player]
	        contributionRatio = playerValue / totalValue
	        potionReward = math.ceil(totalPotion * contributionRatio)
	
	        for i=1, halloween.materialTypes do
	          amount = allDeposits[i][player]
	          if amount and amount > 0 and halloween.materials[i] then
	            file:updateItem(halloween.materials[i].ec, 0, -amount)
	          end
	        end
	
	        if potionReward > 0 then
	          file:updateItem(halloween.potionEcIndex, 0, potionReward)
	          actualTotalPotions = actualTotalPotions + potionReward
	        end
	
	        savePlayerData(player)
	        translatedChatMessage("halloween_cauldron_reward", player, potionReward, math.floor(contributionRatio * 100))
	
	        table.insert(topContributors, {
	          name = player,
	          value = playerValue,
	          ratio = math.floor(contributionRatio * 100),
	          reward = potionReward
	        })
	      end
	
	      table.sort(topContributors, compareContribution)
	      translatedChatMessage("halloween_cauldron_complete", nil, participants, actualTotalPotions)
	
	      for i = 1, math.min(3, #topContributors) do
	        local contributor = topContributors[i]
	        translatedChatMessage("halloween_cauldron_top_contributor", nil, i, contributor.name, contributor.ratio, contributor.reward)
	      end
	
	      halloween_cauldron.clearAllDeposits()
	
	      for name in next, in_room do
	        halloween_cauldron.hide(name)
	      end
	
	      ui.removeTextArea(halloween.cauldron.labels.potTA)
	      translatedChatMessage("halloween_cauldron_ritual_end")
	      translatedChatMessage("halloween_cauldron_hint")
	      halloween.cauldron.endTime = os.time() + 30000
	      tfm.exec.setGameTime(30)
	    end
	
	    local function updateCauldronTimer()
	      local currentTime = os.time()
	      local remaining = halloween.cauldron.endTime - currentTime
	
	      if halloween.state == DEPOSIT and halloween.cauldron.active then
	        if remaining <= 0 then
	          finalizeCauldronSession()
	          return
	        end
	        local remainingSeconds = math.floor(remaining / 1000)
	        
	        if remainingSeconds == 10 then
	          if actual_player_count < halloween.minPlayers then
	            translatedChatMessage("halloween_cauldron_need_players")
	            halloween.cauldron.endTime = os.time() + 300000
	            tfm.exec.setGameTime(30)
	            return
	          end
	        end
	        
	        if remainingSeconds <= 10 then
	          halloween_cauldron.disableDeposits()
	          finalizeCauldronSession()
	          return
	        end
	        
	        local mm = math.floor(remainingSeconds / 60)
	        local ss = remainingSeconds % 60
	        local label = string.format("<p align='center'><font size='13'><B><N>%02d:%02d", mm, ss)
	        ui.updateTextArea(halloween.cauldron.labels.timerTA, label)
	
	      elseif halloween.state == DISTRIBUTING then
	        if remaining <= 0 then
	          startCauldronSession()
	        else
	          local remainingSeconds = math.floor(remaining / 1000)
	          local mm = math.floor(remainingSeconds / 60)
	          local ss = remainingSeconds % 60
	          local label = string.format("<p align='center'><font size='13'><B><R>%02d:%02d", mm, ss)
	
	          ui.updateTextArea(halloween.cauldron.labels.timerTA, label)
	        end
	      elseif remaining <= 0 and halloween.cauldron.endTime > 0 then
	        startCauldronSession()
	      end
	    end
	
	    halloween.reset()
	    halloween.resetForceFlags()
	
	    onEvent("NewGame", function()
	      if halloween.isCauldronAllowed() then
	        startCauldronSession()
	        return
	      end
	
	      local shouldRun = stats_enabled or halloween.forceNext or halloween.forceCollect or halloween.forceCauldron
	
	      if shouldRun then
	        if halloween.forceCauldron then
	          halloween.state = DEPOSIT
	          startCauldronSession()
	          halloween.forceCauldron = false
	        elseif halloween.forceCollect then
	          halloween.state = COLLECT
	          halloween.createCollectibles()
	          halloween.render()
	          halloween.forceCollect = false
	        else
	          halloween.initRound()
	        end
	        halloween.resetForceFlags()
	      else
	        halloween.resetRound()
	      end
	    end)
	
	    onEvent("PlayerBonusGrabbed", function(player, bonus)
	      if halloween.state ~= COLLECT then return end
	      local cindex = halloween.collect.bonus[bonus]
	      if not cindex then return end
	      local item = halloween.collect.items[cindex]
	      if not item then return end
	      if halloween.collect.collected[cindex][player] then return end
	
	      local pdata = players_file[player]
	      if not pdata then return end
	
	      local material = halloween.materials[item.type]
	      local currentAmount = pdata:getItemAmount(material.ec, 0)
	
	      if currentAmount >= 100 then
	        translatedChatMessage("halloween_material_limit", player)
	        return
	      end
	
	      halloween.collect.collected[cindex][player] = true
	      pdata:updateItem(material.ec, 0, 1)
	      savePlayerData(player)
	
	      local mat = halloween.materials[item.type]
	      local materialName = translatedMessage(mat.name, player)
	      translatedChatMessage("halloween_found_material", player, materialName)
	
	      local images = halloween.collect.images[cindex]
	      if images[player] then
	        tfm.exec.removeImage(images[player], true)
	        tfm.exec.addImage(mat.image, "!999", item.x, item.y, player, 1, 1, 0, 0.3, 0.5, 0.5, true)
	        images[player] = nil
	      end
	    end)
	
	    onEvent("PlayerDataParsed", function(player, init)
	      if halloween.isCauldronAllowed() then
	        if halloween.cauldron.active and halloween.state == DEPOSIT then
	          halloween_cauldron.show(player)
	        end
	        return
	      end
	      if halloween.state == WAIT then return end
	      
	      if halloween.state == COLLECT then
	        translatedChatMessage("halloween_collect_hint", player)
	      end
	      
	      halloween.render(player)
	      if halloween.isCauldronAllowed() and halloween.cauldron.active then
	        halloween_cauldron.show(player)
	        halloween_cauldron.updateCauldronDisplay()
	      end
	    end)
	
	    onEvent("NewPlayer", function(player)
	      if halloween.state == COLLECT then
	        local msgIndex = math.min(5, math.random(1, 5))
	        translatedChatMessage("halloween_msg_" .. msgIndex, player)
	      end
	    end)
	
	    onEvent("PlayerLeft", function(player)
	      if halloween.collect.images[player] then
	        halloween.collect.images[player] = nil
	      end
	
	      if halloween.state == DEPOSIT and halloween.cauldron.active then
	        if halloween_cauldron.hasDeposits(player) then
	          halloween.cauldron.depositCount = halloween.cauldron.depositCount - 1
	          if halloween.cauldron.ready[player] then
	            halloween.cauldron.readyCount = halloween.cauldron.readyCount - 1
	          end
	        end
	        halloween.cauldron.ready[player] = nil
	        halloween_cauldron.clearPlayerDeposits(player)
	        halloween_cauldron.updateCauldronDisplay()
	      end
	    end)
	
	    onEvent("TextAreaCallback", function(id, player, event)
	      if event == "cauldron_clear_all" then
	        halloween_cauldron.clearAll(player)
	        return
	      elseif event == "cauldron_add_all" then
	        halloween_cauldron.addAll(player)
	        return
	      elseif event == "cauldron_ready" then
	        if not halloween_cauldron.hasDeposits(player) then
	          return
	        end
	        
	        if halloween.cauldron.ready[player] then
	          halloween.cauldron.ready[player] = nil
	          halloween.cauldron.readyCount = halloween.cauldron.readyCount - 1
	          halloween_cauldron.updateReadyButton(player)
	          return
	        end
	        
	        halloween.cauldron.ready[player] = true
	        halloween.cauldron.readyCount = halloween.cauldron.readyCount + 1
	        halloween_cauldron.updateReadyButton(player)
	        
	        if halloween.cauldron.depositCount > 0 and halloween.cauldron.readyCount == halloween.cauldron.depositCount then
	          local remaining = halloween.cauldron.endTime - os.time()
	          if math.floor(remaining / 1000) > 15 then
	            halloween.cauldron.endTime = os.time() + 15000
	            tfm.exec.setGameTime(15)
	          end
	        end
	      end
	    end)
	
	    onEvent("Loop", function()
	      if halloween.state == DEPOSIT or halloween.state == DISTRIBUTING then
	        updateCauldronTimer()
	      end
	    end)
	  end
	end
	--[[ End of file modes/parkour/events/halloween.lua ]]--
	--[[ File modes/parkour/events/init.lua ]]--
	newCmd({ name = "event",
		rank = "admin",
		fn = function(player, args)
	    if args._len == 0 then
	      local names = {}
	      for name in next, activeEvents do
	        names[#names + 1] = name
	      end
	      sendChatFmt('Active events: <j>%s', player, table.concat(names, ' '))
	      return
	    end
	
	    local name = args[1]
	    local evt = activeEvents[name]
	
	    if args._len == 1 then
	      if evt then
	        local rel = '-'
	        if evt.timestamp then
	          rel = math.ceil((evt.timestamp - os.time()) / 1000) / 60
	          rel = ' (in ' .. rel .. ' minutes)'
	        end
	        sendChatFmt(
	          '<j>rounds: <n>%s\n<j>timestamp: <n>%s%s', player,
	          tostring(evt.rounds), tostring(evt.timestamp), rel
	        )
	        return
	      end
	
	      local file = players_file[name]
	      if not file or not file.ec then
	        return sendChatFmt('<r>Player not found', player)
	      end
	      return sendChatFmt('%s event coins: <n>%s', player, name,  table.concat(file.ec, ' '))
	    end
	
	    if not evt then
	      return sendChatFmt('<r>Invalid event name', player)
	    end
	
	    if not evt.debug then
	      return sendChatFmt('<r>Event has no debug function', player)
	    end
	
	    evt.debug(player, args[0], args._len, args)
	  end
	})
	
	newCmd({ name = "snow",
		fn = function()
			tfm.exec.snow(0, 10)
		end })
	--[[ End of file modes/parkour/events/init.lua ]]--
	--[[ File modes/parkour/events/lemonade.lua ]]--
	do
	  local day = tonumber(os.date("%d"))
	  local month = tonumber(os.date("%m"))
	  local is_lemonade_time = month == 8 or month == 9 or force_lemonade_debug
	
	  local function isLemonadeRoom()
	    local roomName = room.lowerName
	    local isLemonade = string.find(roomName, "lemonade", 1, true)
	    local isVillage = string.find(roomName, "village", 1, true)
	    return isLemonade and not isVillage
	  end
	
	  if is_lemonade_time then
	    local WAIT, COLLECT, TRADE = 0, 1, 2
	    local lemonade = {
	      ev = tonumber(os.date("%Y")) % 100 * 10000 + 930, -- end date (yymmdd), see syncEventRun
	      hint = {},
	      hint2 = {},
	      bonus = {},
	      bonus_rev = {},
	      collectibles = {
	        -- ec index, image
	        { 3, "ice", "img@197ed411401" },
	        { 4, "sugar", "img@197ed41077c" },
	        { 5, "water", "img@197ed410214" },
	        { 6, "lemon", "img@197ed3a7e0a" },
	      },
	      jug = {
	        -- ids = {},
	        -- progress = {},
	        x = 571, y = 431,
	        "img@198241a0cb3", -- empty
	        "img@198241a1567", -- lemon
	        "img@198241a22cd", -- water
	        "img@198241a2d2a", -- sugar
	        "img@198241a380c", -- mix
	        "img@198241a4666", -- ice
	      },
	      countTA = {
	        -- x, y, id, width
	        [2] = { 650, 395, nil, 40 },
	        [3] = { 817, 390 },
	        [4] = { 471, 395 },
	        [5] = { 791, 380 },
	        [6] = { 505, 395 },
	      },
	      buttonTA = {
	        -- progress, ec index, x, y, w, h, ta id
	        lemon = { 1, 6, 505, 425, 25, 20 },
	        water = { 2, 5, 793, 402, 25, 41 },
	        sugar = { 3, 4, 475, 425, 20, 20 },
	        mix = { 4, nil, 612, 418, 28, 27 },
	        ice = { 5, 3, 824, 410, 24, 34 },
	        glass = { 6, nil, 704, 417, 23, 28 },
	      },
	      state = WAIT,
	    }
	    activeEvents.lemonade = lemonade
	
	    -- counter ta ids
	    for i=2, 6 do
	      lemonade.countTA[i][3] = allocateId("textarea", 40000)
	    end
	
	    -- button ta ids
	    for _, ta in next, lemonade.buttonTA do
	      ta[7] = allocateId("textarea", 40000)
	    end
	
	    -- bonus id for item pickups
	    for i=1, 3 do
	      lemonade.bonus_rev[i] = allocateId("bonus", 20000)
	      lemonade.bonus[lemonade.bonus_rev[i]] = i
	    end
	
	    local xml = [[<C><P L="1500" H="600" PKAUTHOR="Lemonade Festival"/><Z><S><S T="0" X="750" Y="545" L="1502" H="10" P="0,0,0.3,0.2,0,0,0,0" N="" m=""/><S T="12" X="748" Y="274" L="1495" H="546" P="0,0,0.3,0.2,0,0,0,0" o="324650" c="4" i="0,0,19ecc87a0f6.png"/><S T="0" X="-5" Y="263" L="11" H="568" P="0,0,0.3,0.2,0,0,0,0" m=""/><S T="4" X="517" Y="479" L="33" H="10" P="0,0,20,0.2,0,0,0,0" m=""/><S T="4" X="560" Y="479" L="34" H="10" P="0,0,20,0.2,0,0,0,0" m=""/><S T="4" X="626" Y="479" L="33" H="10" P="0,0,20,0.2,0,0,0,0" m=""/><S T="4" X="692" Y="479" L="32" H="10" P="0,0,20,0.2,0,0,0,0" m=""/><S T="4" X="769" Y="479" L="68" H="10" P="0,0,20,0.2,0,0,0,0" m=""/><S T="0" X="666" Y="310" L="269" H="48" P="0,0,0.3,0.2,0,0,0,0" m=""/><S T="16" X="256" Y="374" L="10" H="116" P="0,0,0.3,0.2,55,0,0,0" m=""/><S T="16" X="311" Y="404" L="10" H="206" P="0,0,0.3,0.2,90,0,0,0" m=""/><S T="16" X="355" Y="369" L="10" H="128" P="0,0,0.3,0.2,120,0,0,0" m=""/><S T="16" X="305" Y="331" L="10" H="20" P="0,0,0.3,0.2,0,0,0,0" m=""/><S T="4" X="1040" Y="264" L="10" H="401" P="0,0,20,0.2,0,0,0,0" m=""/><S T="0" X="1140" Y="520" L="156" H="10" P="0,0,0.3,0.2,0,0,0,0" m=""/><S T="0" X="1338" Y="520" L="153" H="10" P="0,0,0.3,0.2,0,0,0,0" m=""/><S T="0" X="1507" Y="265" L="10" H="573" P="0,0,0.3,0.2,0,0,0,0" m=""/><S T="12" X="750" Y="-40" L="1500" H="70" P="0,0,0.3,0.2,0,0,0,0" o="6A7495" N=""/><S T="4" X="331" Y="223" L="10" H="238" P="0,0,20,0.2,0,0,0,0" m=""/></S><D><P X="142" Y="519" T="68" P="0,0"/><P X="157" Y="519" T="68" P="0,0"/><P X="800" Y="-15" T="19" C="329cd2" P="0,0"/><DS X="1454" Y="524"/></D><O><O X="600" Y="-40" C="22" P="0"/></O><L/></Z></C>]]
	    lemonade.map = xml
	
	    if isLemonadeRoom() then
	      lemonade.state = TRADE
	
	      newMap = function()
	        tfm.exec.newGame(xml)
	      end
	    end
	
	    function lemonade.resetWait()
	      lemonade.state = WAIT
	      lemonade.can_collect = nil
	      lemonade.jug.ids = nil
	      lemonade.jug.progress = nil
	      lemonade.items = nil
	    end
	
	    function lemonade.resetRound()
	      lemonade.rounds = math.random(2, 4)
	      lemonade.timestamp = os.time() + math.random(15, 35) * 60 * 1000
	    end
	
	    function lemonade.reset()
	      lemonade.resetWait()
	      lemonade.resetRound()
	    end
	
	    function lemonade.debug(player, cmd, quantity, args)
	      lemonade.rounds = 0
	      lemonade.timestamp = 0
	      tfm.exec.chatMessage("<J>Lemonade items will appear next round", player)
	    end
	
	    function lemonade.renderJug(player)
	      local jug = lemonade.jug
	      if jug.ids[player] then
	        tfm.exec.removeImage(jug.ids[player], true)
	      end
	      jug.ids[player] = tfm.exec.addImage(
	        jug[jug.progress[player]], "!999",
	        jug.x, jug.y, player, 1, 1, 0, 1, 0.5, 0.5, true
	      )
	    end
	
	    function lemonade.render(target)
	      if not target then
	        for name in next, in_room do
	          lemonade.render(name)
	        end
	        return
	      end
	
	      local file = players_file[target]
	      if not file then return end
	
	      if file.settings[6] == 1 then
	        translatedChatMessage("lemonade_welcome", target)
	      end
	
	      if lemonade.state == COLLECT then
	        local items, item, collectible = lemonade.items
	        local seen = {}
	        for i=1, #items do
	          item = items[i]
	          collectible = lemonade.collectibles[item.i]
	
	          if lemonade.can_collect[i][target] ~= false then
	            lemonade.can_collect[i][target] = tfm.exec.addImage(collectible[3], "!999", item.x, item.y, target, 1, 1, 0, 1, 0.5, 0.5)
	            tfm.exec.addBonus(0, item.x, item.y, lemonade.bonus_rev[i], 0, false, target)
	
	            if not seen[item.i] then
	              seen[item.i] = true
	              translatedChatMessage("lemonade_" .. collectible[2], target)
	            end
	          else
	            tfm.exec.addImage(collectible[3], "!999", item.x, item.y, target, 1, 1, 0, 0.3, 0.5, 0.5)
	          end
	        end
	      elseif lemonade.state == TRADE then
	        map_name = nil
	        ui.setMapName("Lemonade Festival")
	
	        lemonade.jug.progress[target] = 1
	        lemonade.renderJug(target)
	
	        for ecIndex, ta in next, lemonade.countTA do
	          ui.addTextArea(
	            ta[3], "<vp><p align='center'><font color='#000000' size='18'>" .. file:getItemAmount(ecIndex, 0),
	            target, ta[1], ta[2], ta[4] or 30, nil, 0, 0, 0, false
	          )
	        end
	
	        for kind, ta in next, lemonade.buttonTA do
	          ui.addTextArea(
	            ta[7], "<a href='event:lemonade_" .. kind .. "'><font size='50'>  ",
	            target, ta[3], ta[4], ta[5], ta[6], 0, 0, 0, false
	          )
	        end
	      end
	    end
	
	    function lemonade.updateCounter(target, ecIndex)
	      local ta = lemonade.countTA[ecIndex]
	      local file = players_file[target]
	      if not ta or not file then return end
	      ui.updateTextArea(ta[3], "<vp><p align='center'><font color='#000000' size='18'>" .. file:getItemAmount(ecIndex, 0), target)
	    end
	
	    function lemonade.initTrade()
	      lemonade.reset()
	      lemonade.state = TRADE
	      lemonade.jug.ids = {}
	      lemonade.jug.progress = {}
	      lemonade.render()
	      tfm.exec.setGameTime(360)
	    end
	
	    function lemonade.initRound()
	      lemonade.rounds = lemonade.rounds - 1
	
	      if lemonade.rounds > 0 or lemonade.timestamp > os.time() then
	        lemonade.resetWait()
	        return
	      end
	
	      lemonade.resetRound()
	      lemonade.state = COLLECT
	      lemonade.can_collect = {}
	
	      lemonade.generate(current_difficulty)
	
	      for i=1, 3 do
	        lemonade.can_collect[i] = {}
	      end
	
	      lemonade.render()
	    end
	
	    function lemonade.generate(difficulty)
	      difficulty = math.max(1, math.min(3, difficulty))
	
	      lemonade.items = {}
	      for i=1, difficulty do
	        lemonade.items[i] = {
	          i = math.random(1, #lemonade.collectibles),
	          x = math.random(50, 750),
	          y = math.random(50, 350),
	        }
	      end
	    end
	
	    function lemonade.getCollectible(player, index)
	      local item = lemonade.items[index]
	      if not item then return end
	      local img = lemonade.can_collect[index][player]
	      if not img then return end
	      local collectible = lemonade.collectibles[item.i]
	      return collectible, item, img
	    end
	
	    function lemonade.collect(player, index)
	      local collectible, item, img = lemonade.getCollectible(player, index)
	      tfm.exec.removeImage(img, true)
	      tfm.exec.addImage(collectible[3], "!999", item.x, item.y, player, 1, 1, 0, 0.3, 0.5, 0.5, true)
	      lemonade.can_collect[index][player] = false
	    end
	
	    lemonade.reset()
	
	    onEvent("NewGame", function()
	      if isLemonadeRoom() then
	        lemonade.initTrade()
	        return
	      end
	
	      if stats_enabled then
	        lemonade.initRound()
	      else
	        lemonade.resetWait()
	      end
	    end)
	
	    onEvent("PlayerDataParsed", function(player, init)
	      if lemonade.state == WAIT then return end
	      lemonade.render(player)
	    end)
	
	    onEvent("PlayerBonusGrabbed", function(player, bonus)
	      if lemonade.state ~= COLLECT or review_mode then return end
	
	      local index = lemonade.bonus[bonus]
	      if not index then return end
	
	      local pdata = players_file[player]
	      if not pdata then return end
	
	      local collectible = lemonade.getCollectible(player, index)
	      local ecIndex = collectible and collectible[1]
	      if not ecIndex then return end
	
	      -- limit to 10 per item
	      if pdata:getItemAmount(ecIndex, 0) == 10 then
	        translatedChatMessage("lemonade_toomuch", player)
	        return
	      end
	
	      lemonade.collect(player, index)
	      pdata:updateItem(ecIndex, 0, 1)
	      savePlayerData(player)
	      translatedChatMessage("lemonade_found", player)
	
	      if not lemonade.hint[player] then
	        translatedChatMessage("lemonade_craft_hint", player)
	        lemonade.hint[player] = true
	      end
	    end)
	
	    onEvent("TextAreaCallback", function(id, player, event)
	      if lemonade.state ~= TRADE or review_mode then return end
	      if event:sub(1, 9) ~= "lemonade_" then return end
	      if not checkCooldown(player, "lemonadeta", 500) then return end
	      local param = event:sub(10)
	
	      local file = players_file[player]
	      if not file then return end
	
	      local btn = lemonade.buttonTA[param]
	      local p = tfm.get.room.playerList[player]
	      if not btn or not p or btn[7] ~= id then return end
	
	      -- make sure it has the item
	      if btn[2] and file:getItemAmount(btn[2], 0) < 1 then
	        return
	      end
	
	      if lemonade.jug.progress[player] ~= btn[1] then
	        return
	      end
	
	      if lemonade.jug.progress[player] == 6 then
	        lemonade.jug.progress[player] = 1
	        lemonade.renderJug(player)
	
	        -- limited to 100 lemonades
	        if file:getItemAmount(2, 0) > 99 then
	          translatedChatMessage("lemonade_toomuch_lemonade", player)
	          return
	        end
	
	        -- check ingredients first
	        for i=3, 6 do
	          if file:getItemAmount(i, 0) < 1 then
	            translatedChatMessage("insufficient_event_coins", player)
	            return
	          end
	        end
	
	        -- make sure player receives the lemonade first
	        if not file:updateItem(2, 0, 1) then return end
	
	        -- remove 1 of each ingredient
	        for i=3, 6 do file:updateItem(i, 0, -1) end
	        for i=2, 6 do lemonade.updateCounter(player, i) end
	        savePlayerData(player)
	
	        if not lemonade.hint2[player] then
	          translatedChatMessage("lemonade_reward_hint", player)
	          lemonade.hint2[player] = true
	        end
	        return
	      end
	
	      lemonade.jug.progress[player] = lemonade.jug.progress[player] + 1
	      lemonade.renderJug(player)
	    end)
	  end
	end
	--[[ End of file modes/parkour/events/lemonade.lua ]]--
	--[[ File modes/parkour/events/party.lua ]]--
	do
	local function initParty()
	
	local party = {}
	activeEvents.party = party
	
	local partyHost = {}
	
	local function isPartyHost(name)
	  local time = partyHost[name]
	  if not time then return end
	  if os.time() > time then
	    partyHost[name] = nil
	    return
	  end
	  return true
	end
	
	newCmd({ name = "partyhost",
	  rank = "admin",
	  fn = function(player, args, cmd)
	  if not args[1] then
	    local now = os.time()
	    sendChatFmt('<j>Party Hosts:', player)
	    for name, expires in next, partyHost do
	      if now < expires then
	        sendChatFmt("<v>%s<BL>: %s min", player, name, (expires-now) / 60 / 1000)
	      end
	    end
	    return
	  end
	
	  chatlogCmd(cmd, player, args)
	
	  local time = os.time() + 60 * 60 * 1000 -- 1 hour
	
	  if args[2] then
	    time = tonumber(args[2])
	    if not time and args[2] ~= "remove" then
	      sendChatFmt('<r>Second parameter should be either "remove" or a number in minutes', player)
	      return
	    end
	
	    if time then
	      time = os.time() + time * 60 * 1000
	    end
	  end
	
	  if args[1] == '*' and args[2] == 'remove' then
	    partyHost = {}
	    sendChatFmt('<r>Party host list is clear now!', player)
	    return
	  end
	
	  partyHost[args[1]] = time or nil
	  if partyHost[args[1]] then
	    sendChatFmt('<vp>%s is a party host now!', player, args[1])
	  else
	    sendChatFmt('<r>%s is not a party host anymore!', player, args[1])
	  end
	end })
	
	newCmd({ name = "link",
	  min_args = 1,
	  fn = function(player, args, cmd)
	  if not ranks.admin[player] and not isPartyHost(player) then
	    return
	  end
	
	  if not args[1] then return end
	  if not args[2] then 
	    args[2] = player
	  end
	
	  local firstPlayer = args[1]
	  local secondPlayer = args[2]
	
	  if not ranks.admin[player] and (not victory[firstPlayer] or not victory[secondPlayer]) then
	    return sendChatFmt('<r>Target players must complete the map', player)
	  end
	
	  tfm.exec.linkMice(firstPlayer, secondPlayer, true)
	
	  if not ranks.admin[player] then
	    chatlogCmd(cmd, player, args, partyHost)
	  end
	end })
	
	newCmd({ name = "size",
	  min_args = 2,
	  fn = function(player, args, cmd)
	  if not ranks.admin[player] and not isPartyHost(player) then return end
	
	  local target = args[1]
	  if not room.playerList[target] then
	    return sendChatFmt('<r>Target player is not in the room', player)
	  end
	  if not ranks.admin[player] and not victory[target] then
	    return sendChatFmt('<r>Target player must complete the map', player)
	  end
	
	  local size = tonumber(args[2])
	  if not size then
	    return sendChatFmt('<r>Second parameter should be a number', player)
	  end
	
	  tfm.exec.changePlayerSize(target, size)
	
	  if not ranks.admin[player] then
	    chatlogCmd(cmd, player, args, partyHost)
	  end
	end })
	
	newCmd({ name = "look",
	  min_args = 1,
	  fn = function(player, args, cmd)
	  if not ranks.admin[player] and not isPartyHost(player) then return end
	
	  local target = args[1]
	  local look = args[2]
	
	  if target ~= "*" and not room.playerList[target] then
	    return sendChatFmt('<r>Target player is not in the room', player)
	  end
	
	  if target == "*" then
	    for target, info in next, playerList do
	      tfm.exec.setPlayerLook(target, look or info.look)
	    end
	  else
	    local info = room.playerList[target]
	    tfm.exec.setPlayerLook(target, look or info.look)
	  end
	
	  if not ranks.admin[player] then
	    chatlogCmd(cmd, player, args, partyHost)
	  end
	end })
	
	newCmd({ name = "npc",
	  min_args = 1,
	  rank = "admin",
	  fn = function(player, args, cmd)
	  local info = room.playerList[player]
	  if not info then return end
	
	  local name = args[1]
	  local look = args[2] ~= 'remove' and args[2] ~= 'default' and args[2] or nil
	  local x = args[2] == 'remove' and -9000 or info.x
	  local y = args[2] == 'remove' and -9000 or info.y
	  local title = args[3]
	  local lookLeft = args[4] == 'left'
	  local lookAtPlayer = args[4] == 'auto'
	  local female = args[5] == 'f'
	
	  tfm.exec.addNPC(name, {
	    x = x,
	    y = y,
	    title = title,
	    look = look,
	    female = female,
	    lookLeft = lookLeft,
	    lookAtPlayer = lookAtPlayer,
	  })
	
	  if not ranks.admin[player] then
	    chatlogCmd(cmd, player, args, partyHost)
	  end
	end })
	
	local mouseImages = {}
	local function applyImage(player, img, factorY)
	  if mouseImages[player] and mouseImages[player][0] then return img[2] or 0 end
	  return tfm.exec.addImage(img[1], img[10] .. player, img[5], img[6], nil, img[3] * img[4] * img[9], img[4] * factorY, 0, img[7], 0.5 * img[3] * img[9], 0.5, false)
	end
	
	newCmd({ name = "image",
	  fn = function(player, args, cmd)
	  if args._len == 0 then
	    if mouseImages[player] then
	      mouseImages[player][0] = not mouseImages[player][0]
	      if mouseImages[player][0] then
	        if mouseImages[player][2] then
	          tfm.exec.removeImage(mouseImages[player][2], false)
	        end
	        killPlayer(player, true)
	      end
	    end
	    return
	  end
	
	  if not ranks.admin[player] and not isPartyHost(player) then return end
	
	  local playerName = args[1]
	  local imageURL = args[2]
	  local scale = tonumber(args[3]) or 1
	  local offsetX = tonumber(args[4]) or 0
	  local offsetY = tonumber(args[5]) or 0
	  local opacity = tonumber(args[6]) or 1
	  local invert = scale < 0 and -1 or 1
	  local alwaysActive = false
	  local imgTarget = '%'
	
	  scale = math.abs(scale)
	
	  if imageURL then
	    alwaysActive = ranks.admin[player] and imageURL:sub(1, 1) == '*'
	    imageURL = alwaysActive and imageURL:sub(2) or imageURL
	    imgTarget = imageURL:sub(1, 1) == '$' and '$' or '%'
	    imageURL = imgTarget == '$' and imageURL:sub(2) or imageURL
	  end
	
	  if not ranks.admin[player] then
	    chatlogCmd(cmd, player, args, partyHost)
	  end
	
	  if not imageURL then
	    return sendChatFmt('<r>Missing image parameter', player)
	  end
	
	  if playerName == "*" then
	    if imageURL == "remove" then
	      for _, img in next, mouseImages do
	        if img[2] then
	          tfm.exec.removeImage(img[2], false)
	        end
	      end
	      mouseImages = {}
	      return
	    elseif imageURL then
	      for name in next, in_room do	
	        if mouseImages[name] and mouseImages[name][2] then
	          tfm.exec.removeImage(mouseImages[name][2], false)
	        end
	
	        local img = {imageURL, nil, 1, scale, offsetX, offsetY, opacity, alwaysActive, invert, imgTarget}
	        img[0] = mouseImages[name] and mouseImages[name][0]
	        if alwaysActive or victory[name] then
	          img[2] = applyImage(name, img, 1)
	          if not img[2] then
	            return translatedChatMessage("invalid_syntax", player)
	          end
	        end
	
	        mouseImages[name] = img
	        translatedChatMessage("new_image", name)
	      end
	      return
	    end
	  end
	
	  if not playerName or not room.playerList[playerName] then
	    return sendChatFmt('<r>Target player is not in the room', player)
	  end
	
	  if mouseImages[playerName] and mouseImages[playerName][2] then
	    tfm.exec.removeImage(mouseImages[playerName][2], false)
	  end
	
	  if imageURL == "remove" then
	    mouseImages[playerName] = nil
	    return
	  elseif not mouseImages[playerName] or mouseImages[playerName][1] ~= imageURL then
	    translatedChatMessage("new_image", playerName)
	  end
	
	  local img = {imageURL, nil, 1, scale, offsetX, offsetY, opacity, alwaysActive, invert, imgTarget}
	  img[0] = mouseImages[playerName] and mouseImages[playerName][0]
	  if alwaysActive or victory[playerName] then
	    img[2] = applyImage(playerName, img, 1)
	    if not img[2] then
	      return translatedChatMessage("invalid_syntax", player)
	    end
	  end
	  mouseImages[playerName] = img
	end })
	
	onEvent("Keyboard", function(player, key, down)
	  local img = mouseImages[player]
	
	  if not img or img[0] or not img[8] and not victory[player] then return end
	  if not (key == 0 or key == 2 or key == 3) then return end
	
	  if img[2] then
	    tfm.exec.removeImage(img[2], false)
	  end
	
	  if key == 2 then
	    img[3] = 1
	    img[2] = applyImage(player, img, 1)
	  elseif key == 0 then
	    img[3] = -1
	    img[2] = applyImage(player, img, 1)
	  elseif key == 3 then
	    img[2] = applyImage(player, img, down and 0.5 or 1)
	  end
	end)
	
	end
	initParty()
	end
	--[[ End of file modes/parkour/events/party.lua ]]--
	--[[ End of directory modes/parkour/events ]]--
	--[[ File modes/parkour/moderation.lua ]]--
	do
	local to_do = {}
	local pdataRequest = {}
	local cached_files = {
		[tostring(files["sanction"])] = false,
	}
	local reported = {}
	local sanction_state, file_sanctions = { mods={} }, {}
	
	-- if it doesn't require save, we can call callback right away using cache
	-- returns true if it hits the cache
	local function schedule(fileid, save, callback, a, b, c, d)
		if not save and cached_files[tostring(files[fileid])] then
			callback(cached_files[tostring(files[fileid])], a, b, c, d)
			return true
		end
	
		to_do[#to_do + 1] = { fileid, save, callback, a, b, c, d }
	end
	
	-- by principle the room player is in has the most up to date player data
	-- and changing player data outside of player's current room is not allowed
	-- so whether you want to save it or not we can return the cached pdata
	-- also returns true if data is from the cache
	local function schedule_player(name, save, callback, timeoutCallback)
		if players_file[name] then
			callback(players_file[name])
			if save then
				savePlayerData(name)
			end
			return true
		end
		pdataRequest[name] = { callback, os.time() + 1000, save, timeoutCallback }
		system.loadPlayerData(name)
	end
	
	local function checkWeeklyWinners(player, data)
		if not room.playerList[player] then return end
		local id = tostring(room.playerList[player].id)
	
		if not weeklyfile or not weeklyfile.wl or not weeklyfile.wl[id] then 
			return
		end
	
		if os.time() < weeklyfile.wl[id] then
			return
		end
	
		if data.badges[3] ~= 1 then
			data.badges[3] = 1
			NewBadgeInterface:show(player, 3, 1)
			savePlayerData(player)
		end
	
		schedule("leaderboard", true, function(filedata)
			filedata.weekly.wl[id] = nil
		end)
	end
	
	local function getSanction(id, data)
		local sanction
	
		if sanction_state.parsed then
			sanction = file_sanctions[id]
		else
			data = "\1" .. data .. "\1"
			sanction = SplitRW.find(data, "sanction", id)
		end
	
		return sanction, data
	end
	
	local function updateSanctionFile(sanction, data, sanction_data)
		if sanction_state.parsed then
			SplitRW.update(sanction_state, sanction, "sanction")
		else
			sanction_data = SplitRW.updateSingle(sanction_data, sanction, "sanction")
			data.sanction.data = sanction_data:sub(2, -2)
			data.sanction.ts = os.time()
		end
	end
	
	local function sendBanLog(player, time, target, minutes)
		if not time then
			sendChatFmt("<j>%s has been unbanned.", target, player)
		elseif time > 2 then
			sendChatFmt("<j>%s has been banned for %s minutes.", target, player, minutes)
		elseif time == 2 then
			sendChatFmt("<j>%s has been banned permanently.", target, player)
		else
			sendChatFmt("<j>%s has been unbanned.", target, player)
		end
	end
	
	local function cacheBans(sanctions, map, start, last)
		local id, t, sanction
		local now = os.time()
	
		for i=start, last do
			id = map[i]
			sanction = sanctions[id]
			t = sanction.time
	
			if t == 1 or t == 2 or now < t then
				bans[id] = sanction.timestamp
			end
		end
	end
	
	local function applyBan(player, pdata, data)
		local now = os.time()
		local sanction = file_sanctions[data.id]
	
		if sanction and sanction.timestamp ~= pdata.lastsanction then
			pdata.bancount = sanction.level
			pdata.lastsanction = sanction.timestamp
			pdata.bannedby = sanction_state.mods[sanction.info] or sanction.info
			pdata.banned = sanction.time
	
			savePlayerData(player)
	
			local minutes = pdata.banned and math.ceil((pdata.banned - os.time()) / 1000 / 60)
			if ranks.hidden[pdata.bannedby] then
				for moderator in next, in_room do
					if ranks.admin[moderator] or ranks.mod[moderator] then
						sendBanLog(player, pdata.banned, moderator, minutes)
					end
				end
			else
				sendBanLog(player, pdata.banned, nil, minutes)
			end
		end
	
		if pdata.banned and (pdata.banned == 2 or os.time() < pdata.banned) then
			if pdata.banned == 2 then
				translatedChatMessage("permbanned", player)
			else
				local minutes = math.ceil((pdata.banned - os.time()) / 1000 / 60)
				if minutes > 0 then
					translatedChatMessage("tempbanned", player, minutes)
				end
			end
		end
	end
	
	local function checkBansInRoom()
		local pdata, data
		for player in next, in_room do
			pdata = players_file[player]
			data = room.playerList[player]
	
			if data and pdata then
				applyBan(player, pdata, data)
				checkBan(player, pdata, data.id)
			end
		end
	end
	
	onEvent("GameDataLoaded", function(data, fileid)
		local action
		local save
		local len = #to_do
	
		for index = 1, len do
			action = to_do[index]
			if files[action[1]] == tonumber(fileid) then
				if not action[3](data, action[4], action[5], action[6], action[7]) then
					save = save or action[2]
				end
				to_do[index] = false
			end
		end
	
		for index = len, 1, -1 do
			if not to_do[index] then
				table.remove(to_do, index)
			end
		end
	
		if cached_files[fileid] ~= nil then
			cached_files[fileid] = data
		end
	
		if data.sanction then
			local skip = false -- skips parsing if already parsed
	
			-- should re-parse?
			if SplitRW.shouldParse(data.sanction, sanction_state) then
				-- we can reuse existing items table
				-- as long as we never delete sanctions
				sanction_state = {
					items = sanction_state.items,
					mods = data.sanction.mods,
					ts = data.sanction.ts,
				}
			elseif sanction_state.parsed then
				skip = true
			end
	
			if not skip then
				file_sanctions = SplitRW.parse(data.sanction.data, sanction_state, 500, "sanction")
				cacheBans(file_sanctions, sanction_state.indexMap, sanction_state.prev, sanction_state.index - 1)
			end
	
			checkBansInRoom()
	
			local updated = SplitRW.dump(sanction_state)
			if updated then
				data.sanction.ts = os.time()
				data.sanction.data = updated
				save = true
			end
		end
	
		if save or (data.ranking or data.weekly) then
			eventSavingFile(fileid, data)
		end
	end)
	
	local function playerDataRequests(player, data)
		local fetchData = pdataRequest[player]
		if fetchData then
			fetchData[1](data)
	
			if fetchData[3] then
				system.savePlayerData(player, json.encode(data))
			end
	
			pdataRequest[player] = nil
		end
	end
	
	local function updateSanctions(playerID, playerName, time, moderator, minutes)
		playerID = tonumber(playerID)
		playerName = playerName or playerID
	
		if not playerID then
			return sendChatFmt('<r>Invalid player id', moderator)
		end
	
		schedule("sanction", true, function(data)
			local now = os.time()
			local sanction, sanction_data = getSanction(playerID, data.sanction.data)
	
			time = time or (now + minutes * 60 * 1000)
	
			if time > 0 then
				if sanction and (sanction.time == 2 or sanction.time > now) and not minutes then
					sendChatFmt("<r>%s is banned already.", moderator, playerName)
					return true
				end
			else
				if not sanction or sanction.time < 1 then
					sendChatFmt("<r>%s doesn't seem to be banned.", moderator, playerName)
					return true
				end
			end
	
			local sanctionLevel = sanction and sanction.level or 0
			if time == 1 then
				sanctionLevel = math.min(4, sanctionLevel + 1)
				if sanctionLevel == 1 then
					time = now + 86400000 -- 1 day
					minutes = 1440
				elseif sanctionLevel == 2 then
					time = now + 86400000 * 7
					minutes = 10080
				elseif sanctionLevel == 3 then
					time = now + 86400000 * 30
					minutes = 43200
				else
					time = 2 -- permanent ban
					minutes = 2
				end
			elseif time == -1 then
				sanctionLevel = math.max(0, sanctionLevel - 1)
				time = 0
				minutes = 0
			end
	
			local mods = data.sanction.mods
			local mod_index = table_find(mods, moderator)
	
			if not mod_index then
				mods[1 + #mods] = moderator
				mod_index = #mods
			end
	
			local packet = {
				playerID,
				playerName,
				time,
				moderator,
				minutes,
				sanction and sanction.timestamp or "-",
				sanction and sanction.time or "-",
				sanction and (mods[sanction.info] or sanction.info) or "-",
				sanction and sanction.level or "-",
			}
	
			if not sanction then
				sanction = {
					id = playerID,
				}
			end
	
			sanction.timestamp = now
			sanction.time = time
			sanction.info = mod_index
			sanction.level = sanctionLevel
	
			updateSanctionFile(sanction, data, sanction_data)
			sendPacket(
				"common",
				packets.rooms.ban_logs,
				table.concat(packet, "\000")
			)
			sendBanLog(playerID, time, moderator, minutes)
		end)
	end
	
	newCmd({ name = {"ban", "unban"},
		perm = "ban",
		min_args = 1,
		log = true,
		chatlog = true,
		fn = function(player, args)
		local targetPlayer = args[1]
		local moderator = player
		local time = args[0] == 'ban' and 1 or -1 -- ban time changes depending on players previous bans
	
		-- Ban by player id
		if tonumber(targetPlayer) then
			tfm.exec.chatMessage("<v>[#] <J>Scheduled the command.", player)
			updateSanctions(targetPlayer, nil, time, moderator)
			return
		end
	
		targetPlayer = capitalize(targetPlayer)
		if not string.find(targetPlayer, "#", 1, true) then
			targetPlayer = targetPlayer .. "#0000"
		end
	
		tfm.exec.chatMessage("<v>[#] <J>Scheduled the command.", player)
		-- Ban a player using their name (in the room)
		local roomPlayer = room.playerList[targetPlayer]
		if roomPlayer then
			updateSanctions(roomPlayer.id, targetPlayer, time, moderator)
			return
		end
	
		reported[targetPlayer] = nil
	
		-- Ban a player using their name
		schedule_player(targetPlayer, false, function(pdata)
			if not pdata.playerid then
				tfm.exec.chatMessage("<v>[#] <r>The player cannot be (un)banned this way, try player id.", player)
				return
			end
	
			updateSanctions(pdata.playerid, targetPlayer, time, moderator)
		end, function()
			tfm.exec.chatMessage("<v>[#] <r>Player doesn't seem to be online, try player id.", player)
		end)
	end })
	
	local function handleAdminBan(player, ban, targetPlayer, playerID, sanctionTime, minutes)
		-- Ban using name (must be in the same room)
		tfm.exec.chatMessage("<v>[#] <J>Scheduled the command.", player)
		if not playerID then
			local roomPlayer = room.playerList[targetPlayer]
	
			if not roomPlayer then
				tfm.exec.chatMessage("<v>[#] <r>You cannot ban a player with their player name if you don't share the same room. Please use their player ID instead.", player)
				return
			end
	
			updateSanctions(roomPlayer.id, targetPlayer, sanctionTime, player, minutes)
			return
		end
	
		-- Ban by player id
		updateSanctions(playerID, nil, sanctionTime, player, minutes)
	end
	
	newCmd({ name = "pban",
		rank = "admin",
		min_args = 2,
		fn = function(player, args)
		local isPerma = args[2] == "perma"
		local minutes = tonumber(args[2])
		local targetPlayer = args[1]
		local playerID = tonumber(targetPlayer)
		local sanctionTime
	
		if isPerma or minutes == 1 then
			minutes = 1
			sanctionTime = 2
		end
	
		if not minutes or minutes < 0 then
			return translatedChatMessage("invalid_syntax", player)
		end
	
		handleAdminBan(player, true, targetPlayer, playerID, sanctionTime, minutes)
		chatlogCmd(cmd, player, args)
		logCmd(cmd, player, args)
	end })
	
	newCmd({ name = "punban",
		rank = "admin",
		min_args = 1,
		log = true,
		chatlog = true,
		fn = function(player, args)
		local targetPlayer = args[1]
		local playerID = tonumber(targetPlayer)
		handleAdminBan(player, false, targetPlayer, playerID, 0, 0)
	end })
	
	newCmd({ name = {"addmap", "removemap"},
		perm = "manage_maps",
		min_args = 2,
		fn = function(player, args)
		local diffMap = {
			diff1="maps", diff2="maps2", diff3="maps3", diff4="maps4", diff5="maps5",
			d1="maps", d2="maps2", d3="maps3", d4="maps4", d5="maps5",
			["1"]="maps", ["2"]="maps2", ["3"]="maps3", ["4"]="maps4", ["5"]="maps5",
		}
		local rotation = diffMap[args[1]]
		if not rotation then
			tfm.exec.chatMessage("<v>[#] <r>Type a valid difficulty: diff1-5", player)
			return
		end
	
		local diffIndex = tonumber(rotation:sub(5,5))
		local codeMap, indexList = {}, {}
		local mapcode, rotation_index
		local addmap = args[0] == "addmap"
	
		for i=2,args._len do
			mapcode = args[i]:gsub("^@", "")
			mapcode = tonumber(mapcode)
			if not mapcode then
				return tfm.exec.chatMessage("<v>[#] <r>Invalid map code: " .. args[i], player)
			end
	
			if not codeMap[mapcode] then
				rotation_index = table_find(maps[diffIndex].list, mapcode)
	
				if addmap and rotation_index then
					tfm.exec.chatMessage("<v>[#] <r>Map @" .. mapcode .. " is already in rotation.", player)
					return
				elseif not addmap and not rotation_index then
					tfm.exec.chatMessage("<v>[#] <r>Map @" .. mapcode .. " is not in rotation.", player)
					return
				else
					indexList[1 + #indexList] = rotation_index or mapcode
					codeMap[mapcode] = true
				end
			end
		end
	
		if #indexList == 0 then
			return
		end
	
		table.sort(indexList)
		tfm.exec.chatMessage("<v>[#] <j>Scheduled map update job.", player)
		schedule("init", true, function(data)
			local rotation_table = data[rotation]
	
			if addmap then
				for mapcode in next, codeMap do
					rotation_table[1 + #rotation_table] = mapcode
				end
			else
				local index
				for i=#indexList, 1, -1 do
					index = indexList[i]
					indexList[i] = rotation_table[index]
					table.remove(rotation_table, index)
				end
			end
	
			tfm.exec.chatMessage("<v>[#] <j>Updated maps: " .. table.concat(indexList, ' '), player)
		end)
	
		chatlogCmd(cmd, player, args, ranks.mapper)
		logCmd(cmd, player, args)
	end })
	
	local function printSanctions(target, kind, name, pid, timestamp, time, level, mod, minutes)
		local banState = ""
	
		if not time then
			banState = "has never been banned before "
		elseif time == 0 then
			banState = "was unbanned "
		elseif time == 2 or time > os.time() then
			banState = "is <r>currently banned</r> "
		else
			banState = "was banned "
		end
	
		local byMod = mod and ("by <bv>" .. mod .. "</bv> ") or ""
		local forMinutes = ""
		local onDate = ""
		local minRemaining = ""
	
		if timestamp then
			if time then
				if time == 2 then
					forMinutes = "permanently "
				elseif time > 2 then
					local minutes = math.floor((time - timestamp) / 1000 / 60)
					forMinutes = "for <v>" .. minutes .. "</v> minutes "
				end
			end
	
			onDate = "on <bl>" .. os.date("%B %d %Y %H:%M.%S", timestamp) .. "</bl> (france time) "
		end
	
		if time and minutes then
			forMinutes = "for <v>" .. minutes .. "</v> minutes "
		end
	
		if time and time > 2 then
			local minutes = math.floor((time - os.time()) / 1000 / 60)
	
			if minutes >= 0 then
				minRemaining = "and has <v>" .. minutes .. "</v> minutes remaining "
			end
		end
	
		tfm.exec.chatMessage(
			("<v>[#] <n>(%s) <n2>%s</n2> %s%s%s%s%s<g>[level %s] [ts %s] [pid %s]"):format(
				kind,
				name,
				banState,
				byMod,
				forMinutes,
				onDate,
				minRemaining,
				level or 0,
				time or "-",
				pid or "-"
			),
			target
		)
	end
	
	local function printSanctionOnLoad(data, targetID, targetName, player)
		local file = getSanction(targetID, data.sanction.data)
		if not file then
			tfm.exec.chatMessage(
				("<v>[#] <r>%s not found in file data"):format(targetID),
				player
			)
			return
		end
		printSanctions(
			player,
			'file',
			targetName or targetID,
			targetID,
			file.timestamp,
			file.time,
			file.level,
			tostring(data.sanction.mods[file.info] or file.info)
		)
	end
	
	newCmd({ name = {"sanctions", "bancount", "baninfo"},
		perm = "view_sanctions",
		min_args = 1,
		fn = function(player, args, cmd)
		local targetName = capitalize(args[1])
		local targetID = tonumber(targetName)
	
		if targetID then
			targetName = nil
		else
			if not string.find(targetName, "#", 1, true) then
				targetName = targetName .. "#0000"
			end
	
			if room.playerList[targetName] then
				targetID = room.playerList[targetName].id
			end
		end
	
		if ranks.admin[player] then
			if args[2] == "reset" then
				if not targetID then
					tfm.exec.chatMessage("<v>[#] <r>You must provide a player id.", player)
					return
				end
	
				tfm.exec.chatMessage("<v>[#] <J>Scheduled the command.", player)
				schedule("sanction", true, function(data)
					local file, sanction_data = getSanction(targetID, data.sanction.data)
					if not file or not file.level or file.level == 0 then
						tfm.exec.chatMessage(
							("<v>[#] <j>%s's sanction level is already at zero."):format(
								targetName or targetID
							),
							player
						)
						return true
					end
	
					file.level = 0
					updateSanctionFile(file, data, sanction_data)
					tfm.exec.chatMessage(
						("<v>[#] <j>%s's sanction level has been reset."):format(
							targetName or targetID
						),
						player
					)
				end)
	
				chatlogCmd(cmd, player, args)
				logCmd(cmd, player, args)
	
				return
			end
		end
	
		if targetName then
			local is_cached = schedule_player(targetName, false, function(pdata)
				if pdata.kill or pdata.killed then
					printSanctions(
						player,
						'powerban',
						targetName,
						pdata.playerid,
						pdata.killed ~= 0 and pdata.kill ~= 0 and
						(pdata.killed - pdata.kill * 60 * 1000) or nil,
						pdata.killed ~= 0 and pdata.killed or nil,
						'-',
						pdata.killedby,
						pdata.kill
					)
				end
	
				printSanctions(
					player,
					'pdata',
					targetName,
					pdata.playerid,
					pdata.lastsanction,
					pdata.banned,
					pdata.bancount,
					pdata.bannedby
				)
	
				if not targetID and pdata.playerid then
					targetID = pdata.playerid
					local is_cached = schedule("sanction", false, printSanctionOnLoad, targetID, targetName, player)
					if not is_cached then
						sendChatFmt("Checking file data for %s's sanctions...", player, targetName)
					end
				end
			end, function()
				sendChatFmt('<r>Could not load player data for %s, try id', player, targetName)
			end)
			if not is_cached then
				sendChatFmt("Checking player data for %s's sanctions...", player, targetName)
			end
		end
	
		if targetID then
			local is_cached = schedule("sanction", false, printSanctionOnLoad, targetID, targetName, player)
			if not is_cached then
				sendChatFmt("Checking file data for %s's sanctions...", player, targetID)
			end
		end
	end })
	
	newCmd({ name = "kill",
		perm = "kill",
		min_args = 2,
		fn = function(player, args)
		local requestplayer = capitalize(args[1])
		local killedTime = tonumber(args[2])
	
		if not killedTime then
			tfm.exec.chatMessage("<v>[#] <r>" ..args[2].. " doesn't seem like a number.", player)
			return
		end
		
		if not string.find(requestplayer, "#", 1, true) then
			requestplayer = requestplayer .. "#0000"
		end
	
		local roomPlayer = room.playerList[requestplayer]
		if not in_room[requestplayer] or not roomPlayer then
			tfm.exec.chatMessage("<v>[#] <r>" ..requestplayer.. " isn't here.", player)
			return
		end
	
		reported[requestplayer] = nil
	
		chatlogCmd(cmd, player, args)
		schedule_player(requestplayer, true, function(pdata)
			sendPacket(
				"common",
				packets.rooms.kill_logs,
				requestplayer .. "\000" ..
				killedTime .. "\000" ..
				player .. "\000" ..
				roomPlayer.id .. "\000" ..
				(args[3] or '') .. "\000" ..
				pdata.killed .. "\000" ..
				pdata.kill .. "\000" ..
				(pdata.killedby or '-')
			)
	
			pdata.killedby = player
			pdata.killed = os.time() + killedTime * 60 * 1000
			pdata.kill = killedTime
	
			tfm.exec.chatMessage("<v>[#] <V>"..requestplayer.. " <j>can't use their powers for <b>"..killedTime.."</b> minutes.", nil)
			translatedChatMessage("killed", requestplayer, killedTime)
			checkKill(requestplayer)
		end)
	end })
	
	newCmd({ name = "setrank",
		rank = "admin",
		min_args = 2,
		fn = function(player, args)
		local targetPlayer = capitalize(args[1])
		local newRanks = {}
		local ID = 0
	
		if not string.find(targetPlayer, "#", 1, true) then
			targetPlayer = targetPlayer .. "#0000"
		end
	
		if args[2] ~= "none" then
			for i = 2, #args do
				if ranks_id[args[i]] then
					ID = ID + ranks_id[args[i]]
					newRanks[args[i]] = true
				else
					return tfm.exec.chatMessage("<v>[#] <r>Invalid rank: " .. args[i], player)
				end
			end
		end
	
		if ID == 0 then
			player_ranks[targetPlayer] = nil
			ID = nil
			tfm.exec.chatMessage("<v>[#] <r>All ranks removed from " .. targetPlayer, player)
		else
			player_ranks[targetPlayer] = newRanks
			tfm.exec.chatMessage("<v>[#] <r>Ranks has been set.", player)
		end
	
		schedule("init", true, function(data)
			data.ranks[targetPlayer] = ID
		end)
		logCmd(cmd, player, args)
	end })
	
	newCmd({ name = "file",
		rank = "admin",
		min_args = 2,
		fn = function(player, args, cmd)
		local fileName = args[1]
	
		if fileName == "weekly" then
			local fileAction = args[2]
			if fileAction == "view" then
				if weeklyfile and weeklyfile.ts and weeklyfile.wl then
					tfm.exec.chatMessage(('<v>[#] <j>Timestamp: %s <bl>(%s)'):format(
						tonumber(weeklyfile.ts) and os.date("%Y %B %d", weeklyfile.ts) or '???',
						tostring(weeklyfile.ts)
					), player)
					tfm.exec.chatMessage("<v>[#] <j>Unclaimed badge winners:", player)
	
					for name, ts in next, weeklyfile.wl do
						tfm.exec.chatMessage(('<v>%s<bl>: %s <g>(%s)'):format(
							name,
							tonumber(ts) and os.date("%Y %B %d", ts) or '???',
							tostring(ts)
						), player)
					end
				else
					tfm.exec.chatMessage("<v>[#] <j>The file has not been loaded yet or does not exist.", player)
				end
	
			elseif fileAction == "last" then
				local date = "???"
				if last_weekly_reset_ts then
					date = os.date("%Y %B %d", last_weekly_reset_ts)
				end
				tfm.exec.chatMessage(
					("<v>[#] <j>Last weekly reset: <j>%s <bl>(%s)"):format(
						date,
						tostring(last_weekly_reset_ts)
					),
					player
				)
	
			elseif fileAction == "add" then
				if args._len < 3 then
					translatedChatMessage("invalid_syntax", player)
					return
				end
	
				local count = tonumber(args[4]) or 100
	
				local requestplayer = capitalize(args[3])
				if not string.find(requestplayer, "#", 1, true) then
					requestplayer = requestplayer .. "#0000"
				end
	
				schedule_player(requestplayer, true, function(pdata)
					pdata.week[1] = pdata.week[1] + count
					tfm.exec.chatMessage("<v>[#] <j>"..requestplayer.."'s new weekly count: "..pdata.week[1], player)
				end)
	
				chatlogCmd(cmd, player, args)
				logCmd(cmd, player, args)
			end
		elseif fileName == "maps" then
			local category = args[2]
			local len
			for j=1,5 do
				if category == "all" or category == tostring(j) then
					len = maps[j].count
					tfm.exec.chatMessage("<v>[#] <v>diff" .. tostring(j) .. " maps: " .. tostring(len), player)
					printList(maps[j].list, 20, len, player)
				end
			end
		elseif fileName == "staff" then
			local rankName = args[2]
			if rankName == "all" then
				local list, count
				for staffName, hasRanks in next, player_ranks do
					list, count = {}, 0
					for rankName in next, hasRanks do
						count = count + 1
						list[count] = rankName
					end
					tfm.exec.chatMessage("<v>[#] <v>" .. staffName .. "<bl>: " .. table.concat(list, ' '), player)
				end
				return
			end
	
			local list = ranks[rankName]
			if not list then
				tfm.exec.chatMessage("<v>[#] <r>Invalid rank namme.", player)
				return
			end
	
			tfm.exec.chatMessage("<v>[#] <j>" .. rankName .. ":", player)
			printList(list, 10, list._count, player)
		end
	end })
	
	newCmd({ name = {"announcement", "announce"},
		rank = "manager",
		min_args = 1,
		log = true,
		chatlog = true,
		fn = function(player, args, cmd)
			local text = table.concat(args, " ")
			tfm.exec.chatMessage("<ROSE>Ξ [Parkour] <N>" .. text)
		end })
	
	newCmd({ name = "report",
		fn = function(playerName, args, cmd)
		if is_tribe then
			return
		end
	
		local pdata = players_file[playerName]
		local player = room.playerList[playerName]
		if not pdata or not player or not pdata.report or bans[player.id] then
			return
		end
	
		local timestamp = os.time()
		local regDate = player.registrationDate
		-- Accounts registered less than 1 week ago
		if not regDate or regDate > timestamp - 7 * 24 * 60 * 60 * 1000 then
			return
		end
	
		if args._len == 0 then
			toggleInterface(ReportInterface, playerName)
			return
		end
	
		if ReportValidReasons[args[1]] then
			ReportInterface:show(playerName, args[1])
			return
		end
	
		local reportedName = args[1]:lower():gsub('^+?[a-z]', string.upper)
		local reportedPlayer = room.playerList[reportedName]
		if not reportedPlayer then
			return translatedChatMessage("reported_not_here", playerName)
		end
		if reportedPlayer.id == 0 or reportedName:sub(1, 1) == "*" or bans[reportedPlayer.id] or reportedName == playerName then
			return translatedChatMessage("reported_invalid", playerName)
		end
	
		if args._len == 1 then
			ReportInterface:show(playerName, nil, reportedName)
			return
		end
	
		local reason = table.concat(args, ' ', 2, args._len)
		if #reason < 3 then
			return translatedChatMessage("reason_too_short", playerName)
		end
	
		if reason == "troll" or reason == "force" then
			local reported_data = players_file[reportedName]
	
			if not reported_data or (reported_data.killed and reported_data.killed > os.time()) then
				return translatedChatMessage("report_invalid", playerName)
			end
		end
	
		if reported[reportedName] then
			if reported[reportedName][playerName] then
				return translatedChatMessage("report_done", playerName)
			end
		else
			reported[reportedName] = {}
		end
	
		reported[reportedName][playerName] = true
	
		sendPacket(
			"common", packets.rooms.report,
			timestamp .. "\000" ..
			player.id .. "\000" ..
			playerName .. "\000" ..
			reportedPlayer.id .. "\000" ..
			reportedName .. "\000" ..
			room.shortName .. "\000" ..
			reason
		)
		translatedChatMessage("report_done", playerName)
		chatlogCmd(cmd, playerName, args)
	end })
	
	newCmd({ name = "karma",
		rank = "admin",
		min_args = 1,
		fn = function(playerName, args, cmd)
		local target = args[1]:lower():gsub('^+?[a-z]', string.upper)
		local pdata = players_file[target]
		if not room.playerList[target] or not pdata then
			return translatedChatMessage("invalid_syntax", playerName)
		end
	
		if args._len == 1 then
			if pdata.report then
				tfm.exec.chatMessage('<v>[#] <vp>' .. target .. ' can use !report.', playerName)
			else
				tfm.exec.chatMessage('<v>[#] <r>' .. target .. ' cannot use !report.', playerName)
			end
			return
		end
	
		local yes = args[2] == 'yes'
		if not yes and args[2] ~= 'no' then
			return translatedChatMessage("invalid_syntax", playerName)
		end
	
		if pdata.report == yes then
			tfm.exec.chatMessage('<v>[#] <bl>Nothing changed.', playerName)
			return
		end
	
		pdata.report = yes
		pdata.karma = playerName
		savePlayerData(target)
		tfm.exec.chatMessage('<v>[#] <n>Done.', playerName)
		chatlogCmd(cmd, playerName, args)
		logCmd(cmd, playerName, args)
	end })
	
	newCmd({ name = "skip",
		perm = "skip_map",
		min_args = 1,
		fn = function(playerName, args, cmd)
		if os.time() < map_change_cd and not review_mode then
			tfm.exec.chatMessage("<v>[#] <r>You need to wait a few seconds before changing the map.", playerName)
			return
		end
	
		local reason = table.concat(args, ' ')
		local mapCode = room.currentMap
		local uniquePlayers = room.uniquePlayers
	
		if not review_mode then
			sendPacket("common", packets.rooms.skip_map, room.shortName .. "\000" .. playerName .. "\000" .. reason .. "\000" .. mapCode .. "\000" .. uniquePlayers .. "\000" .. player_count .. "\000" .. victory_count .. "\000" .. actual_player_count)
		end
	
		newMap()
		chatlogCmd(cmd, playerName, args)
	end })
	
	newCmd({ name = "sync",
		rank = "mod",
		fn = function(playerName, args, cmd)
		if args._len == 0 then
			return sendChatFmt("<j>Current sync: <v>%s", playerName, tfm.exec.getPlayerSync())
		end
	
		local target = args[1]
		if not in_room[target] then
			return sendChatFmt("<r>Player isn't in the room.", playerName)
		end
	
		tfm.exec.setPlayerSync(target)
		sendChatFmt("<j>New sync: <v>%s", playerName, target)
	
		chatlogCmd(cmd, playerName, args)
		logCmd(cmd, playerName, args)
	end })
	
	newCmd({ name = "kick",
		rank = "admin",
		min_args = 1,
		fn = function(playerName, args, cmd)
		if playerName ~= "Parkour#0568" then
			return
		end
	
		local target = args[1]
	
		if target == "*" then
			for name in next, room.playerList do
				tfm.exec.kickPlayer(name)
			end
			return
		end
	
		if args[2] then
			local file = players_file[target]
			if file and in_room[target] then
				file.kick = tonumber(args[2])
				savePlayerData(target)
			end
		end
	
		tfm.exec.kickPlayer(target)
		chatlogCmd(cmd, playerName, args)
		logCmd(cmd, playerName, args)
	end })
	
	newCmd({ name = "claim",
		rank = "admin",
		min_args = 3,
		fn = function(playerName, args)
		if playerName ~= "Parkour#0568" then return end
	
		local target, nonce, nextCmd = args[1], args[2], args[3]
		local file = players_file[target]
		if not file then return end
	
		nonce = tonumber(nonce)
		if not nonce or file.claim and file.claim >= nonce then return end
	
		file.claim = nonce
		savePlayerData(target)
	
		chatlogCmd(cmd, playerName, args)
		args.chatlogged = false
	
		table.remove(args, 1)
		table.remove(args, 1)
		table.remove(args, 1)
		args[0] = string.lower(nextCmd)
		args._len = args._len - 3
		args[-1] = table.concat(args, ' ', 0, args._len)
		execCmd(playerName, args)
		translatedChatMessage("claim_done", target)
	end })
	
	newCmd({ name = "ping",
		perm = "ping",
		fn = function(playerName, args)
		local target = args[1] or playerName
		local targetPlayer = target and room.playerList[target]
	
		if not targetPlayer then
			return tfm.exec.chatMessage('<v>[#] <r>Player isn\'t in the room.', playerName)
		end
	
		tfm.exec.chatMessage('<v>[#] ' .. target .. '<n>\'s average latency: <bl>~' .. targetPlayer.averageLatency, playerName)
	end })
	
	onEvent("PacketReceived", function(channel, id, packet)
		if channel ~= "bots" then return end
	
		if id == packets.bots.report_feedback then
			local reported_name, handler, response, target = string.match(
				packet,
				"^([^\000]+)\000([^\000]+)\000([^\000]*)\000([^\000]*)$"
			)
	
			if in_room[handler] and not target then
				eventChatCommand(handler, "sanctions " .. reported_name)
			end
	
			if response == "" then return end
			local report = reported[reported_name]
			if target ~= "" then
				if report then
					report[target] = nil
				end
				translatedChatMessage("report_" .. response, target)
			elseif report then
				reported[reported_name] = nil
				for target in next, report do
					translatedChatMessage("report_" .. response, target)
				end
			end
		end
	end)
	
	onEvent("PlayerDataParsed", checkWeeklyWinners)
	onEvent("PlayerDataParsed", playerDataRequests)
	onEvent("PlayerDataParsed", function(player, data)
		if data and data.kick and (data.kick == 1 or os.time() < data.kick) then
			tfm.exec.kickPlayer(player)
		end
	end)
	onEvent("OutPlayerDataParsed", playerDataRequests)
	
	onEvent("Loop", function(elapsed)
		local now = os.time()
		
		local to_remove, count = {}, 0
		for player, data in next, pdataRequest do
			if now >= data[2] then
				count = count + 1
				to_remove[count] = player
			end
		end
		
		local name
		for idx = 1, count do
			name = to_remove[idx]
			if pdataRequest[name][4] then
				pdataRequest[name][4](name)
			end
			pdataRequest[name] = nil
		end
	end)
	end
	--[[ End of file modes/parkour/moderation.lua ]]--
	--[[ File modes/parkour/map_stats.lua ]]--
	do
	  local PLAYER_TRESHOLD = 8
	  local RATIO_TRESHOLD = 0.5
	
	  local stats, views
	
	  onEvent("NewGame", function()
	    if stats and views and stats._len > 0 and stats._valid >= (RATIO_TRESHOLD * stats._len) then
	      local view_count = 0
	
	      for _ in next, views do
	        view_count = view_count + 1
	      end
	
	      local freqgroups = {}
	      local index
	      local valid
	
	      for i=1, stats._len do
	        index = math.floor(stats[i][1] / 10) + 1
	        index = math.min(index, 31) -- 5min+
	
	        -- total time, freq, total completions
	        freqgroups[index] = freqgroups[index] or {0, 0, 0}
	        freqgroups[index][1] = freqgroups[index][1] + stats[i][1]
	        freqgroups[index][2] = freqgroups[index][2] + stats[i][2]
	        freqgroups[index][3] = freqgroups[index][3] + 1
	      end
	
	      local to_send, count = {}, 0
	
	      for i=1, 31 do
	        if freqgroups[i] then
	          -- convert to average values
	          to_send[count + 1] = math.floor(freqgroups[i][1] / freqgroups[i][3])
	          to_send[count + 2] = math.floor(freqgroups[i][2] / freqgroups[i][3])
	          to_send[count + 3] = freqgroups[i][3]
	          count = count + 3
	        end
	      end
	
				sendPacket(
					"common",
					packets.rooms.map_stats,
					room.shortName .. "\000" ..
					stats.code .. "\000" ..
					view_count .. "\000" ..
	        table.concat(to_send, "\000")
				)
	    end
	
	    stats, views = nil, nil
	
	    if submode == "smol" or tfm_mode == "village" then return end
	    if not room.xmlMapInfo or (room.xmlMapInfo.permCode ~= 41 and room.xmlMapInfo.permCode ~= 42) then return end
	
	    stats = {
	      code = (room.mirroredMap and "f" or "") .. room.currentMap,
	      _len = 0,
	      _valid = 0,
	    }
	    views = {}
	
	    for player in next, in_room do
	      if player:sub(1, 1) ~= "*" then
	        views[player] = true
	      end
	    end
	  end)
	
	  onEvent("NewPlayer", function(player)
	    if not views then return end
	
	    views[player] = true
	  end)
	
	  onEvent("PlayerCompleted", function(player, info, file)
	    if not stats then return end
	
	    local time = (os.time() - (times.generated[player] or times.map_start)) / 1000
	
	    stats._len = stats._len + 1
	    stats[stats._len] = { time, file.c }
	
	    if stats_enabled and room.uniquePlayers >= PLAYER_TRESHOLD then
	      stats._valid = stats._valid + 1
	    end
	  end)
	end
	--[[ End of file modes/parkour/map_stats.lua ]]--
	--[[ File modes/parkour/init.lua ]]--
	--[[ End of file modes/parkour/init.lua ]]--
	--[[ End of package modes/parkour ]]--

	if tfm_mode == "village" then
		--[[ Package modes/village ]]--
		--[[ File modes/village/npc.lua ]]--
		local parkour_npc
		local npc_actions = {}
		
		local function split(str)
		  local arr, len = {}, 0
		  for val in string.gmatch(str, '[^;]+') do
		    len = len + 1
		    arr[len] = val
		  end
		  return arr, len
		end
		
		onEvent("NewPlayer", function(player, init)
		  if init then return end
		  if not parkour_npc then return end
		
		  for name, npc in next, parkour_npc do
		    if npc.active then
		      tfm.exec.addNPC(name, npc, player)
		    end
		  end
		end)
		
		onEvent("GameDataLoaded", function(data)
			if data.ranks then -- init file loaded
		    if parkour_npc then return end
		    scheduleFile("npc")
		    return
			end
		
			if data.npc then
				parkour_npc = data.npc
		
		    -- changes 4 times a day (6 hour intervals)
		    local now = os.time()
		    local counter = math.floor(now / (1000 * 60 * 60 * 6))
		    local day, month, year = os.date("%d"), os.date("%m"), os.date("%Y")
		    local def, start_ts, end_ts
		
		    for name, npc in next, parkour_npc do
		      if npc.active == 0 then
		        npc.active = false
		      elseif npc.active == 1 then
		        npc.active = true
		      elseif npc.active > 200000000 then
		        npc.active = now < npc.active
		      elseif npc.active > 100000000 then
		        ms, ds, me, de = tostring(npc.active):match('1(%d%d)(%d%d)(%d%d)(%d%d)')
		        start_ts = os.time({ year=year, month=ms, day=ds })
		        end_ts = os.time({ year=year, month=me, day=de })
		        if ms > me then
		          npc.active = now > start_ts or now < end_ts
		        else
		          npc.active = now > start_ts and now < end_ts
		        end
		      else
		        npc.active = (counter % npc.active) == 0
		      end
		
		      if npc.active then
		        def = split(npc.definition)
		        npc.name = name
		        npc.param = split(npc.param)
		        npc.x = tonumber(def[1])
		        npc.y = tonumber(def[2])
		        npc.title = tonumber(def[3])
		        npc.female = def[4] == "1"
		        npc.lookAtPlayer = true
		        npc.interactive = true
		        tfm.exec.addNPC(name, npc)
		      end
		    end
			end
		end)
		
		onEvent("TalkToNPC", function(player, name)
		  if not parkour_npc then return end
		  local npc = parkour_npc[name]
		  if not npc or not npc.active then return end
		  local action = npc_actions[npc.action]
		  if not action then return end
		  action(player, npc)
		end)
		
		newCmd({ name = "pos",
			fn = function(player)
		    local info = room.playerList[player]
		    if not info then return end
				sendChatFmt("%s;%s", player, info.x, info.y)
			end })
		--[[ End of file modes/village/npc.lua ]]--
		--[[ File modes/village/actions.lua ]]--
		local npc_shop = {}
		
		local function parseSellerNpc(npc, reward)
		  local coin_type = tonumber(npc.param[1])
		  local price = tonumber(npc.param[2])
		  local amount = tonumber(npc.param[3])
		  local message, left_image, right_image = npc.param[4], npc.param[5], npc.param[6]
		
		  local shop = {
		    name = npc.name,
		    message = message,
		    left_disabled = true,
		    left_image = left_image,
		    left_amount = price,
		    right_amount = amount,
		    right_button = "buy",
		    right_image = right_image,
		    coin_type = coin_type,
		    reward = reward,
		  }
		
		  if reward == 'power' then
		    shop.power_id = tonumber(npc.param[7])
		  elseif reward == 'badge' then
		    shop.badge_group = tonumber(npc.param[7])
		    shop.badge_index = tonumber(npc.param[8])
		  elseif reward == 'skin' then
		    shop.skin_id = tonumber(npc.param[7])
		  end
		
		  return shop
		end
		
		function npc_actions.sell_power(player, npc)
		  local shop = npc_shop[npc.name]
		  if not shop then
		    shop = parseSellerNpc(npc, 'power')
		    npc_shop[npc.name] = shop
		  end
		  NPCInterface:show(player, shop)
		end
		
		function npc_actions.sell_badge(player, npc)
		  local shop = npc_shop[npc.name]
		  if not shop then
		    shop = parseSellerNpc(npc, 'badge')
		    npc_shop[npc.name] = shop
		  end
		  NPCInterface:show(player, shop)
		end
		
		function npc_actions.sell_skin(player, npc)
		  local shop = npc_shop[npc.name]
		  if not shop then
		    shop = parseSellerNpc(npc, 'skin')
		    npc_shop[npc.name] = shop
		  end
		  NPCInterface:show(player, shop)
		end
		
		function npc_actions.multishop(player, npc)
		  local shop = npc_shop[npc.name]
		  if not shop then
		    local skin_id, skin, currency
		    local message = npc.param[1]
		    local first = {}
		
		    shop = first
		
		    for i=2, #npc.param do
		      skin_id = tonumber(npc.param[i])
		      skin = shop_skins[skin_id]
		
		      if skin then
		        currency = shop_currencies[skin.currency]
		
		        if currency then
		          shop.next = {
		            name = npc.name,
		            message = message,
		            left_disabled = true,
		            left_image = currency.shop_img or currency.img or currency.coin_img,
		            left_amount = skin.price,
		            right_amount = 1,
		            right_button = "buy",
		            right_image = skin.shop_img or skin.img,
		            coin_type = currency.id,
		            reward = "skin",
		            skin_id = skin_id,
		            prev = shop,
		          }
		          shop = shop.next
		        end
		      end
		    end
		
		    if not first.next then return end
		
		    if first.next == shop then
		      first = shop
		      shop.prev = nil
		      shop.next = nil
		    else
		      shop.next = first.next
		      first.next.prev = shop
		      first = shop
		    end
		
		    npc_shop[npc.name] = first
		  end
		  NPCInterface:show(player, shop)
		end
		
		function npc_actions.chat(player, npc)
		  if not checkCooldown(player, "npc_" .. npc.name, 5000) then return end
		  local msg_type = npc.param[1]
		  local key = npc.param[2]
		  if msg_type == 'random' then
		    local first = npc.param[3]
		    local last = npc.param[4]
		    key = key .. '_' .. math.random(first, last)
		  end
		  translatedChatMessage(key, player)
		end
		
		onEvent("TradeNPC", function(player, shop)
		  local file = players_file[player]
		  if not shop or not file then return end
		
		  if shop.coin_type == 0 then
		    if file.coins < shop.left_amount then
		      NPCInterface:update(player, shop, "insufficient_coins")
		      return
		    end
		  else
		    if file:getItemAmount(shop.coin_type, 0) < shop.left_amount then
		      NPCInterface:update(player, shop, "insufficient_event_coins")
		      return
		    end
		  end
		
		  if shop.reward == 'power' then
		    if not file:updateItem(shop.power_id, 8, shop.right_amount) then return end
		    translatedChatMessage("npc_thanks", player)
		  elseif shop.reward == 'badge' then
		    if file.badges[shop.badge_group] == shop.badge_index then
		      if NPCInterface.open[player] then
		        NPCInterface:update(player, shop, "npc_already_have")
		      end
		      return translatedChatMessage("npc_already_have", player)
		    end
		    file.badges[shop.badge_group] = shop.badge_index
		    if shop.badge_index > 0 then
		      NewBadgeInterface:show(player, shop.badge_group, shop.badge_index)
		    end
		  elseif shop.reward == 'skin' then
		    if file:findItem(shop.skin_id) then
		      if NPCInterface.open[player] then
		        NPCInterface:update(player, shop, "npc_already_have")
		      end
		      return translatedChatMessage("npc_already_have", player)
		    end
		    if not rewardSkin(player, shop.skin_id) then return end
		  else
		    return
		  end
		
		  if shop.coin_type == 0 then
		    file.coins = file.coins - shop.left_amount
		  else
		    file:updateItem(shop.coin_type, 0, -shop.left_amount)
		  end
		
		  savePlayerData(player)
		
		  if NPCInterface.open[player] then
		    NPCInterface:update(player, shop, "npc_thanks")
		  end
		end)
		--[[ End of file modes/village/actions.lua ]]--
		--[[ File modes/village/init.lua ]]--
		tfm.exec.newGame = function() end
		
		onEvent("NewPlayer", function(player, init)
		  victory[player] = 0
		  setNameColor(player)
		end)
		
		onEvent("Loop", function(time, remaining)
		  if remaining < 10000 then
		    tfm.exec.setGameTime(3600)
		  end
		end)
		
		onEvent("GameStart", function()
		  cooldownMultiplier = 2
		  room_max_players = 200
		  tfm.exec.setRoomMaxPlayers(room_max_players)
		end)
		--[[ End of file modes/village/init.lua ]]--
		--[[ End of package modes/village ]]--
	end

	if submode == "smol" then
		--[[ Package modes/smol ]]--
		--[[ File modes/smol/tinyfier.lua ]]--
		local is_smol = true
		local in_room = {}
		local next_xml
		local next_load
		local map_code, map_author
		local chair_x, chair_y
		local chair_prop = {
			type = 14,
			width = 32,
			height = 11,
			friction = 0.3,
			restitution = 0.2
		}
		
		local function tinyfy(prop, val)
			return prop .. '="' .. (tonumber(val) / 2) .. '"'
		end
		
		local function tinyfyPoints(prop, x, y)
			return " " .. prop .. '="' .. (tonumber(x) / 2) .. "," .. (tonumber(y) / 2) .. '"'
		end
		
		local newGame = tfm.exec.newGame
		function tfm.exec.newGame(arg)
			is_smol = false
			return newGame(arg)
		end
		
		onEvent("NewPlayer", function(player)
			if chair_x and chair_y then
				tfm.exec.addImage(
					"176c51d7288.png", "_51",
					chair_x - 18, chair_y - 31,
					player
				)
				tfm.exec.addPhysicObject(0, chair_x, chair_y - 7, chair_prop)
			end
			if not string.find(room.name, "test", 1, true) then
				-- has to be disabled, because size is already handled by normal parkour
				tfm.exec.changePlayerSize(player, 0.5)
			end
			in_room[player] = true
		end)
		
		onEvent("PlayerLeft", function(player)
			in_room[player] = nil
		end)
		
		onEvent("NewGame", function()
			if not is_smol then
				map_author = room.xmlMapInfo.author
				map_core = room.currentMap
				next_load = os.time() + 3000
		
				next_xml = string.gsub(
					room.xmlMapInfo.xml, '([XYLH])%s*=%s*"([^"]+)"', tinyfy
				)
				next_xml = next_xml:gsub(' (P%d)%s*=%s*"(.-),(.-)"', tinyfyPoints) -- joints
		
				local chair = string.match(
					next_xml,
					'<P[^>]+T="19"[^>]+C="329cd2"[^>]+/>'
				)
				if not chair then
					chair = string.match(
						next_xml,
						'<P[^>]+C%s*=%s*"329cd2"[^>]+T%s*=%s*"19"[^>]+/>'
					)
				end
		
				chair_x, chair_y = nil, nil
				if not chair then return end
		
				for prop, val in string.gmatch(chair, '([XY])%s*=%s*"([^"]+)"') do
					if prop == "X" then
						chair_x = tonumber(val)
					else
						chair_y = tonumber(val)
					end
				end
		
				-- remove chair
				next_xml = string.gsub(next_xml, chair, "")
				-- replace with nail
				next_xml = string.gsub(
					next_xml,
					"</O>",
					'<O C="22" X="' .. chair_x .. '" P="0" Y="' .. (chair_y - 20) .. '" /></O>'
				)
		
			elseif chair_x and chair_y then
				tfm.exec.addImage(
					"176c51d7288.png", "_51",
					chair_x - 18, chair_y - 31
				)
				tfm.exec.addPhysicObject(0, chair_x, chair_y - 7, chair_prop)
			end
		end)
		
		onEvent("Loop", function()
			if next_load and os.time() >= next_load then
				next_load = nil
				is_smol = true
				newGame(next_xml, room.mirroredMap)
			end
		end)
		--[[ End of file modes/smol/tinyfier.lua ]]--
		--[[ End of package modes/smol ]]--

	-- migrated modules
	elseif submode == "freezertag" then
		migrateSubmode(onEvent, "freezertag")
	elseif submode == "rocketlaunch" then
		migrateSubmode(onEvent, "freezertag", "rocketlaunch")
	elseif submode == "records" then
		migrateSubmode(onEvent, "records", "parkour")
	end

	eventGameStart()
end

if is_tribe then
	initialize_parkour()
else
	local pos
	if starting == "*#" then
		module_name = string.match(room.name, "^%*#([a-z]+)")
		pos = #module_name + 3
	elseif starting == "@#" then
		module_name = string.match(room.name, "^@#([a-z]+)")
		pos = #module_name + 3
	else
		module_name = string.match(room.name, "^[a-z][a-z]%-#([a-z]+)")
		pos = #module_name + 5
	end

	submode = string.match(room.name, "^[^a-zA-Z]-([a-z_]+)", pos)

	local nameLength = string.len(room.name)
	if nameLength > 45 then 
		local password = generateRandomString(10)
		tfm.exec.setRoomPassword(password)
		translatedChatMessage("room_name_length")
		return 
	end

	if starting == "@#" then
		--[[ Package modes/bots ]]--
		--[[ File modes/parkour/filemanagers.lua ]]--
		local filemanagers = {
			["17"] = FileManager.new({
				type = "dictionary",
				map = {
					{
						name = "ranks",
						type = "dictionary",
						objects = {
							type = "number"
						}
					},
					{
						name = "maps",
						type = "array",
						objects = {
							type = "number"
						}
					},
					{
						name = "maps2",
						type = "array",
						objects = {
							type = "number"
						}
					},
					{
						name = "maps3",
						type = "array",
						objects = {
							type = "number"
						}
					},
					{
						name = "maps4",
						type = "array",
						objects = {
							type = "number"
						}
					},
					{
						name = "maps5",
						type = "array",
						objects = {
							type = "number"
						}
					},
					{
						name = "map_polls",
						type = "array",
						objects = {
							type = "number"
						}
					},
				}
			}):disableValidityChecks():prepare(),
		
			["77"] = FileManager.new({
				type = "dictionary",
				map = {
					{
						name = "ranking",
						type = "string",
					},
					{
						name = "weekly",
						type = "dictionary",
						map = {
							{
								name = "ranks",
								type = "string",
							},
							{
								name = "ts",
								type = "string"
							},
							{
								name = "wl",
								type = "dictionary",
								objects = {
									type= "number"
								}
							}
						}
					},
					{
						name = "coinranking",
						type = "string",
					},
					{
						name = "diff1ranking",
						type = "string",
					},
					{
						name = "diff2ranking",
						type = "string",
					},
					{
						name = "diff3ranking",
						type = "string",
					},
				}
			}):disableValidityChecks():prepare(),
		
			["63"] = FileManager.new({
				type = "dictionary",
				map = {
					{
						name = "sanction",
						type = "dictionary",
						map = {
							{ name = "ts", type = "number" },
							{ name = "mods", type = "array", objects = { type = "string" } },
							{ name = "data", type = "string" },
						}
					}
				}
			}):disableValidityChecks():prepare(),
		
			["54"] = FileManager.new({
				type = "dictionary",
				map = {
					{
						name = "shop",
						type = "dictionary",
						map = {
							{
								name = "ts",
								type = "number",
							},
							{
								name = "last_id",
								type = "number",
							},
							{
								name = "skins",
								type = "string"
							},
						}
					}
				}
			}):disableValidityChecks():prepare(),
		
			["51"] = FileManager.new({
				type = "dictionary",
				map = {
					{
						name = "npc",
						type = "dictionary",
						objects = { -- key is npc name
							type = "dictionary",
							map = {
								{
									name = "action",
									type = "string"
								},
								{
									name = "param",
									type = "string"
								},
								{
									name = "active",
									type = "number"
								},
								{
									name = "look",
									type = "string"
								},
								{
									name = "definition",
									type = "string"
								},
							}
						}
					}
				}
			}):disableValidityChecks():prepare(),
		}
		--[[ End of file modes/parkour/filemanagers.lua ]]--
		--[[ File modes/parkour/ranks.lua ]]--
		ranks = {
			admin = {_count = 0},
			bot = {_count = 0},
			manager = {_count = 0},
			mod = {_count = 0},
			mapper = {_count = 0},
			trainee = {_count = 0},
			translator = {_count = 0},
			hidden = {_count = 0}
		}
		local ranks_id = {
			admin = 2 ^ 0,
			manager = 2 ^ 1,
			mod = 2 ^ 2,
			mapper = 2 ^ 3,
			trainee = 2 ^ 4,
			translator = 2 ^ 5,
			bot = 2 ^ 6,
			hidden = 2 ^ 7
		}
		
		do
		local ranks_permissions = {
			admin = {
				set_name_color = true,
				give_command = true,
				view_creators = true,
			}, -- will get every permission
			bot = {
			}, -- will get every permission
			manager = {
				force_stats = true,
				set_room_limit = true,
				set_map_time = true,
				hide = true,
				handle_map_polls = true,
				see_map_polls = true,
				see_hidden_staff = true,
				manage_maps = true,
			},
			mod = {
				view_creators = true,
				ping = true,
				ban = true,
				unban = true,
				spectate = true,
				set_spectate = true,
				get_player_room = true,
				load_custom_map = true,
				kill = true,
				see_private_maps = true,
				use_tracker = true,
				hide = true,
				see_hidden_staff = true,
				view_sanctions = true,
				skip_map = true,
			},
			mapper = {
				change_map = true,
				load_custom_map = true,
				enable_review = true,
				hide = true,
				spectate = true,
				start_round_poll = true,
				see_map_polls = true,
				set_map_time_review = true,
				see_hidden_mapper = true,
				set_room_limit_review = true,
			},
			trainee = {
				ping = true,
				ban = true,
				kill = true,
				spectate = true,
				get_player_room = true,
				see_private_maps = true,
				use_tracker = true,
				see_hidden_staff = true,
				view_sanctions = true,
			},
			translator = {
				hide = true
			},
			hidden = {}
		}
		player_ranks = {}
		perms = {}
		
		for rank, perms in next, ranks_permissions do
			if rank ~= "admin" and rank ~= "bot" then
				for perm_name, allowed in next, perms do
					ranks_permissions.admin[perm_name] = allowed
					ranks_permissions.bot[perm_name] = allowed
				end
			end
		end
		
		onEvent("GameDataLoaded", function(data)
			if data.ranks then
				ranks, perms, player_ranks = {
					admin = {_count = 0},
					bot = {_count = 0},
					manager = {_count = 0},
					mod = {_count = 0},
					mapper = {_count = 0},
					trainee = {_count = 0},
					translator = {_count = 0},
					hidden = {_count = 0}
				}, {}, {}
				local player_perms, _player_ranks
				for player, rank in next, data.ranks do
					player_perms, _player_ranks = {}, {}
					for name, id in next, ranks_id do
						if bit32.band(rank, id) > 0 then
							_player_ranks[name] = true
							ranks[name][player] = true
							ranks[name]._count = ranks[name]._count + 1
							ranks[name][ ranks[name]._count ] = player
							for perm, enabled in next, ranks_permissions[name] do
								player_perms[perm] = enabled
							end
						end
					end
					player_ranks[player] = _player_ranks
					perms[player] = player_perms
				end
			end
		end)
		end
		--[[ End of file modes/parkour/ranks.lua ]]--
		--[[ File modes/bots/init.lua ]]--
		local addTextArea
		do
			local add = ui.addTextArea
			local gsub = string.gsub
			function addTextArea(id, data, target)
				return add(id, gsub(data, "([Hh][Tt])([Tt][Pp])", "%1<%2"), target)
			end
		end
		
		local loading_file_time = os.time()
		local pdata_requested = {}
		local pdata_updates = {}
		local file_updates
		
		local bit = bit or bit32
		local callbacks = {
			send_room = bit.lshift(2, 8) + 255,
			load_map = bit.lshift(11, 8) + 255,
			load_file = bit.lshift(40, 8) + 255,
			load_pdata = bit.lshift(41, 8) + 255,
			send_update = bit.lshift(42, 8) + 255,
			update_file = bit.lshift(43, 8) + 255,
			update_pdata_bot = bit.lshift(44, 8) + 255,
			show_textarea = bit.lshift(45, 8) + 255,
		}
		local textareas = {
			heartbeat = 1 + 255,
			file_action_status = 2 + 255,
			pdata_update_status = 3 + 255,
			bot_room_pw = 4 + 255,
		}
		
		local parkour_bot = "Parkour#0568"
		local bot_joined = false
		
		local function apply_file_operation(data, operation, file, raw_data)
			local action = operation[2]
			if action == 'fetch' then
				tfm.exec.playMusic('file:' .. tostring(file), tostring(raw_data), 0, false, false, parkour_bot)
				return
			elseif action == 'backup' then
				system.saveFile(raw_data, operation[3])
				return
			elseif action == 'fetch_field' then
				local current = data
				for j=3, #operation do
					if not current[operation[j]] then
						return "field not found"
					end
					current = current[operation[j]]
				end
		
				tfm.exec.playMusic(
					'field:' .. tostring(file) .. ':' .. table.concat(operation, '.', 3),
					json.encode(current),
					0, false, false, parkour_bot
				)
				return
			elseif action == 'set_field' then
				local done, parsed = pcall(json.decode, operation[3])
				if not done then
					return "invalid value: " .. tostring(operation[3])
				end
		
				local current = data
				for j=4, #operation-1 do
					if not current[operation[j]] then
						return "field not found: " .. tostring(operation[j])
					end
					current = current[operation[j]]
				end
		
				current[operation[#operation]] = parsed
		
				return
			elseif action == 'get_skin' then
				local id = tonumber(operation[3])
				if not id then return "invalid id" end
		
				local data = "\1" .. data.shop.skins .. "\1"
				local skin = SplitRW.find(data, "shop", id)
		
				tfm.exec.playMusic(
					'skin:' .. tostring(id),
					json.encode(skin),
					0, false, false, parkour_bot
				)
				return
			elseif action == 'set_skin' then
				local done, skin = pcall(json.decode, operation[3])
				if not done then
					return "invalid value: " .. tostring(operation[3])
				end
		
				if not skin.id then
					skin.id = data.shop.last_id + 1
				end
				if not skin.tab then return "need tab" end
		
				local shop_data = "\1" .. data.shop.skins .. "\1"
				shop_data = SplitRW.updateSingle(shop_data, skin, "shop")
		
				if shop_data then
					data.shop.ts = os.time()
					data.shop.last_id = math.max(data.shop.last_id, skin.id)
					data.shop.skins = shop_data:sub(2, -2)
				end
		
				tfm.exec.playMusic(
					'skin:' .. tostring(id),
					json.encode(skin),
					0, false, false, parkour_bot
				)
				return
			elseif action == 'get_sanction' then
				if not data.sanction then
					return "no sanction field"
				end
		
				local playerid = tonumber(operation[3])
				if not playerid then
					return "invalid player id"
				end
		
				local sanction_data = "\1" .. data.sanction.data .. "\1"
				local sanction = SplitRW.find(sanction_data, "sanction", playerid)
		
				tfm.exec.playMusic(
					'sanctiondata:' .. tostring(playerid),
					json.encode(sanction),
					0, false, false, parkour_bot
				)
				return
			elseif action == 'sanction' then
				if not data.sanction then
					return "no sanction field"
				end
		
				local playerid, moderator = operation[3], operation[4]
				playerid = tonumber(playerid)
				if not playerid then
					return "invalid player id"
				end
				if not moderator then
					return "invalid moderator"
				end
		
				local sanction_data = "\1" .. data.sanction.data .. "\1"
				local prev_sanction = SplitRW.find(sanction_data, "sanction", playerid)
				local time, level = tonumber(operation[5]), tonumber(operation[6])
				local mods = data.sanction.mods
				local mod_index = table_find(mods, moderator)
				local now = os.time()
		
				if not mod_index then
					mods[1 + #mods] = moderator
					mod_index = #mods
				end
		
				local sanctionLevel = prev_sanction and prev_sanction.level or 0
				if level then
					if operation[6]:sub(1,1) == '+' or operation[6]:sub(1,1) == '-' then
						sanctionLevel = math.min(4, math.max(0, sanctionLevel + level))
					else
						sanctionLevel = level
					end
				end
		
				if not time then
					if sanctionLevel == 1 then
						time = now + 86400000 -- 1 day
					elseif sanctionLevel == 2 then
						time = now + 86400000 * 7
					elseif sanctionLevel == 3 then
						time = now + 86400000 * 30
					elseif sanctionLevel == 4 then
						time = 2 -- permanent ban
					else
						time = 0 -- unban
					end
				end
		
				local new_sanction = {
					id = playerid,
					timestamp = now,
					time = time,
					info = mod_index,
					level = sanctionLevel,
				}
				sanction_data = SplitRW.updateSingle(sanction_data, new_sanction, "sanction")
				if sanction_data then
					data.sanction.ts = now
					data.sanction.data = sanction_data:sub(2, -2)
				end
		
				tfm.exec.playMusic(
					'sanction:' .. tostring(playerid),
					json.encode({
						prev = prev_sanction,
						current = new_sanction,
					}),
					0, false, false, parkour_bot
				)
				return
			elseif action == 'addmap' then
				local list = data[operation[3]]
				if not list then
					return "list not found"
				end
				local mapcode
				for i=4, #operation do
					mapcode = tonumber(operation[i])
					if not mapcode then
						return "invalid mapcode " .. operation[i]
					end
					list[1+#list] = mapcode
				end
				return
			elseif action == 'removemap' then
				local list = data[operation[3]]
				if not list then
					return "list not found"
				end
				local mapcode
				local indexList = {}
				local index
				for i=4, #operation do
					mapcode = tonumber(operation[i])
					if not mapcode then
						return "invalid mapcode " .. operation[i]
					end
					index = table_find(list, mapcode)
					if index then
						indexList[#indexList + 1] = index
					end
				end
				table.sort(indexList)
				for i=#indexList, 1, -1 do
					table.remove(list, indexList[i])
				end
				return
			end
			return "invalid action"
		end
		
		onEvent("NewPlayer", function(player)
			if player ~= parkour_bot then
				if not bot_joined then
					events.Loop._count = 0
				end
				return
			end
		
			bot_joined = true
			file_updates = nil
		
			local password = generateRandomString(10)
			tfm.exec.setRoomPassword(password)
			addTextArea(textareas.bot_room_pw, password, parkour_bot)
		end)
		
		onEvent("PlayerLeft", function(player)
			if player == parkour_bot then
				events.Loop._count = 0
			end
		end)
		
		onEvent("TextAreaCallback", function(id, player, data)
			if player ~= parkour_bot then return end
		
			if id == callbacks.send_room then
				local packet_id, packet = string.match(data, "^(%d+)\000(.*)$")
				packet_id = tonumber(packet_id)
				if not packet_id then return end
		
				eventSendingPacket(packet_id, packet)
		
			elseif id == callbacks.send_update then
				local seconds = tonumber(data)
				if not seconds then return end
		
				eventSendingPacket(packets.bots.game_update, tostring(os.time() + seconds * 1000))
		
			elseif id == callbacks.load_map then
				tfm.exec.newGame(data)
		
			elseif id == callbacks.load_file then
				local file_id = tonumber(data)
		
				if not file_id or file_id < 0 or file_id > 100 then
					addTextArea(
						textareas.file_action_status,
						tostring(data) .. "\000invalid file id",
						parkour_bot
					)
					return
				end
		
				if os.time() < loading_file_time then
					addTextArea(
						textareas.file_action_status,
						file_id .. "\000too early",
						parkour_bot
					)
					return
				end
		
				loading_file_time = os.time() + 11000
				system.loadFile(file_id)
		
			elseif id == callbacks.load_pdata then
				pdata_requested[data] = os.time() + 2000
				system.loadPlayerData(data)
		
			elseif id == callbacks.update_file then
				if data == "" then
					file_updates = nil
					return
				end
		
				local params = {}
		
				for value in data:gmatch('[^\000]+') do
					params[1 + #params] = value
				end
		
				if not file_updates then
					file_updates = {}
				end
		
				file_updates[1 + #file_updates] = params
		
			elseif id == callbacks.update_pdata_bot then
				local player, fields = string.match(data, "([^\000]+)\000([^\000]+)")
				pdata_updates[player] = fields
				if not pdata_requested[player] then
					pdata_requested[player] = os.time() + 2000
					system.loadPlayerData(player)
				end
		
			elseif id == callbacks.show_textarea then
				local id, target, text = string.match(data, "([^\000]+)\000([^\000]+)\000([^\000]+)")
				ui.addTextArea(id, text, target, 0, 30, nil, nil, 1, 0, 0.8, true)
		
			end
		end)
		
		onEvent("SendingPacket", function(id, packet)
			if id == packets.bots.announce then -- !announcement
				tfm.exec.chatMessage("<vi>[#parkour] <d>" .. packet)
			end
		
			sendPacket("bots", id, packet)
		end)
		
		onEvent("PacketReceived", function(channel, id, packet, map, time)
			if channel == "common" then
				if id <= 255 then -- see textareas
					addTextArea(id, packet, parkour_bot)
				end
			elseif channel == "victory" then
				tfm.exec.playMusic('victory', tostring(packet), 0, false, false, parkour_bot)
			end
		end)
		
		onEvent("Loop", function()
			addTextArea(textareas.heartbeat, "", parkour_bot)
		
			local clear = {}
			local now = os.time()
			for name, ts in next, pdata_requested do
				if now > ts then
					clear[1+#clear] = name
				end
			end
			for i=1, #clear do
				pdata_requested[clear[i]] = nil
				pdata_updates[clear[i]] = nil
			end
		end)
		
		onEvent("FileLoaded", function(file, raw_data)
			if not file_updates then
				tfm.exec.playMusic('file:' .. tostring(file), tostring(raw_data), 0, false, false, parkour_bot)
				return
			end
		
			local manager = filemanagers[tostring(file)]
			if not manager then
				file_updates = nil
				addTextArea(
					textareas.file_action_status,
					file .. '\000no manager',
					parkour_bot
				)
				return
			end
		
			local data = manager:load(raw_data, true)
			local reason, operation
		
			for i=1, #file_updates do
				operation = file_updates[i]
				if operation[1] ~= file then
					file_updates = nil
					addTextArea(
						textareas.file_action_status,
						file .. '\000file id mismatch: ' .. tostring(operation[1]) .. ' at ' .. i,
						parkour_bot
					)
					return
				end
		
				reason = apply_file_operation(data, operation, file, raw_data)
				if reason then
					file_updates = nil
					addTextArea(
						textareas.file_action_status,
						file .. '\000' .. reason,
						parkour_bot
					)
					return
				end
			end
		
			file_updates = nil
			data = manager:dump(data)
			if data then
				system.saveFile(data, file)
			end
		
			addTextArea(
				textareas.file_action_status,
				file .. '\000',
				parkour_bot
			)
		end)
		
		onEvent("PlayerDataLoaded", function(player, file)
			if not pdata_requested[player] then return end
			pdata_requested[player] = nil
			tfm.exec.playMusic('pdata:' .. tostring(player), tostring(file), 0, false, false, parkour_bot)
		
			if not pdata_updates[player] then
				return
			end
			local fields = pdata_updates[player]
			pdata_updates[player] = nil
		
			local done, data = pcall(json.decode, file)
			if not done then
				addTextArea(
					textareas.pdata_update_status,
					player .. '\000Invalid json',
					parkour_bot
				)
				return
			end
		
			if data.v ~= data_version then
				addTextArea(
					textareas.pdata_update_status,
					player .. '\000Invalid version',
					parkour_bot
				)
				return
			end
		
			local key, value, done, parsed
			for fieldPair in fields:gmatch('([^\001]+)') do
				key, value = fieldPair:match('([^\002]+)\002([^\002]+)')
				done, parsed = pcall(json.decode, value)
				if not done then
					addTextArea(
						textareas.pdata_update_status,
						player .. '\000Invalid value ' .. tostring(value) .. ' at ' .. tostring(key),
						parkour_bot
					)
					return
				end
		
				data[key] = parsed
			end
		
			system.savePlayerData(
				player,
				json.encode(data)
			)
			addTextArea(
				textareas.pdata_update_status,
				player .. '\000',
				parkour_bot
			)
		end)
		
		tfm.exec.disableAutoNewGame(true)
		tfm.exec.disableAutoTimeLeft(true)
		tfm.exec.disableAfkDeath(true)
		tfm.exec.disableAutoShaman(true)
		tfm.exec.disableMortCommand(true)
		tfm.exec.newGame(0)
		tfm.exec.setRoomMaxPlayers(50)
		--[[ End of file modes/bots/init.lua ]]--
		--[[ End of package modes/bots ]]--
	else
		initialize_parkour()
	end
end

for player in next, room.playerList do
	eventNewPlayer(player, true)
end

initializingModule = false