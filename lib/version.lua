-- バージョン解析・比較ロジック
-- Intel OneAPIのバージョンフォーマット対応（例：2025.3.1, 2024.2.x）

local version = {}

-- バージョン文字列を数値配列に分解
-- 例：2025.3.1 → {2025, 3, 1}
function version.parse(version_str)
  local parts = {}
  for part in string.gmatch(version_str, "[^.]+") do
    local num = tonumber(part)
    if num then
      table.insert(parts, num)
    elseif part == "x" then
      -- "x" はワイルドカードとして任意の値を表す
      table.insert(parts, -1)
    else
      -- 数値以外は0と見なす
      table.insert(parts, 0)
    end
  end
  return parts
end

-- バージョンを比較（a > b なら1、a == b なら0、a < b なら-1）
function version.compare(ver_a, ver_b)
  local parts_a = version.parse(ver_a)
  local parts_b = version.parse(ver_b)
  
  local max_len = math.max(#parts_a, #parts_b)
  
  for i = 1, max_len do
    local val_a = parts_a[i] or 0
    local val_b = parts_b[i] or 0
    
    -- -1 (x) はワイルドカードなので比較しない
    if val_a == -1 or val_b == -1 then
      goto continue
    end
    
    if val_a > val_b then
      return 1
    elseif val_a < val_b then
      return -1
    end
    
    ::continue::
  end
  
  return 0
end

-- バージョンが条件に合致するか判定
-- 条件形式：">= 2024.0.0", "< 2026.0.0", "== 2025.3.1"
function version.match(version_str, constraint)
  -- 簡単な演算子パース
  local op, constraint_ver = string.match(constraint, "^([<>=]+)%s*(.+)$")
  if not op or not constraint_ver then
    return false
  end
  
  local cmp = version.compare(version_str, constraint_ver)
  
  if string.find(op, "==") or string.find(op, "=") then
    return cmp == 0
  elseif string.find(op, ">") and string.find(op, "=") then
    return cmp >= 0
  elseif string.find(op, ">") then
    return cmp > 0
  elseif string.find(op, "<") and string.find(op, "=") then
    return cmp <= 0
  elseif string.find(op, "<") then
    return cmp < 0
  end
  
  return false
end

-- バージョンリストをソート（降順）
function version.sort_descending(versions)
  local sorted = {}
  for _, v in ipairs(versions) do
    table.insert(sorted, v)
  end
  
  table.sort(sorted, function(a, b)
    return version.compare(a, b) > 0
  end)
  
  return sorted
end

-- 利用可能なバージョンから最新版を取得
function version.get_latest(versions)
  if #versions == 0 then
    return nil
  end
  local sorted = version.sort_descending(versions)
  return sorted[1]
end

-- バージョンが新しい形式か判定（2020年以降）
function version.is_valid_oneapi_version(ver)
  local parts = version.parse(ver)
  if #parts < 1 then
    return false
  end
  -- OneAPI 2020年以降
  return parts[1] >= 2020 and parts[1] < 2100
end

return version
