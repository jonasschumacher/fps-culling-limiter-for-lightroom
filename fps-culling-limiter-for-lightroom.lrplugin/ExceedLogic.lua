local ExceedLogic = {}

function ExceedLogic.parseLimit(s)
  local n = tonumber(s)
  if n == nil then return nil end
  if n ~= math.floor(n) then return nil end
  if n < 1 then return nil end
  return n
end

function ExceedLogic.truncateSecond(t)
  local num = tonumber(t)
  return num and math.floor(num) or 0
end

function ExceedLogic.computeExceeding(items, limit)
  local groups = {}
  local sortedSeconds = {}

  for i, it in ipairs(items) do
    local key = it.second
    if groups[key] == nil then
      groups[key] = {}
      sortedSeconds[#sortedSeconds + 1] = key
    end
    local g = groups[key]
    g[#g + 1] = { item = it, idx = i }
  end

  table.sort(sortedSeconds)

  local result = {}

  for _, second in ipairs(sortedSeconds) do
    local group = groups[second]

    table.sort(group, function(a, b)
      if a.item.fileName ~= b.item.fileName then
        return a.item.fileName < b.item.fileName
      end
      return a.idx < b.idx
    end)

    for pos = limit + 1, #group do
      result[#result + 1] = group[pos].item
    end
  end

  return result
end

return ExceedLogic
