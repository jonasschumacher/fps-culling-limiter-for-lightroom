local LrApplication     = import 'LrApplication'
local LrDialogs         = import 'LrDialogs'
local LrTasks           = import 'LrTasks'
local LrView            = import 'LrView'
local LrBinding         = import 'LrBinding'
local LrPrefs           = import 'LrPrefs'
local LrFunctionContext = import 'LrFunctionContext'
local LrProgressScope   = import 'LrProgressScope'
local ExceedLogic       = require 'ExceedLogic'

local prefs             = LrPrefs.prefsForPlugin()

local function showLimitDialog(currentLimit)
  local limit

  LrFunctionContext.callWithContext('photoPerSecDialog', function(context)
    local f = LrView.osFactory()
    local props = LrBinding.makePropertyTable(context)

    props.limitStr = tostring(currentLimit)

    local contents = f:row {
      spacing = f:control_spacing(),
      f:static_text { title = 'Máximo de fotos por segundo:' },
      f:edit_field {
        value = LrView.bind { key = 'limitStr', bind_to_object = props },
        width_in_chars = 5,
        immediate = true,
      },
    }

    local action = LrDialogs.presentModalDialog {
      title = 'FPS Culling Limiter for Lightroom',
      contents = contents,
    }

    if action == 'ok' then
      limit = ExceedLogic.parseLimit(props.limitStr)
    end
  end)

  return limit
end

local function checkSelectedPhotos(catalog)
  local photos = catalog:getTargetPhotos()

  if not photos or #photos == 0 then
    LrDialogs.message('Nenhuma foto selecionada', 'Selecione fotos na grade antes de rodar.', 'info')

    return nil
  end

  return photos
end

local function collectPhotoData(photos, progressScope)
  local items = {}
  local noDate = 0
  local totalPhotos = #photos

  for i, photo in ipairs(photos) do
    if progressScope:isCanceled() then
      return nil, nil
    end

    progressScope:setPortionComplete(i, totalPhotos)
    progressScope:setCaption(string.format("Processando %d de %d", i, totalPhotos))

    local t = photo:getRawMetadata('dateTimeOriginal')

    if t == nil then
      noDate = noDate + 1
    else
      items[#items + 1] = {
        photo = photo,
        second = ExceedLogic.truncateSecond(t),
        fileName = photo:getFormattedMetadata('fileName') or '',
      }
    end

    if i % 100 == 0 then
      LrTasks.yield()
    end
  end

  return items, noDate
end

local function applyRedLabels(catalog, exceeding)
  catalog:withWriteAccessDo('Marcar fotos excedentes por segundo', function()
    for _, item in ipairs(exceeding) do
      item.photo:setRawMetadata('colorNameForLabel', 'red')
    end
  end)
end

LrTasks.startAsyncTask(function()
  local currentLimit = tonumber(prefs.limit) or 12
  local limit = showLimitDialog(currentLimit)

  if limit == nil or type(limit) ~= "number" or limit <= 0 then
    return
  end

  prefs.limit = limit

  local catalog = LrApplication.activeCatalog()
  local photos = checkSelectedPhotos(catalog)

  if not photos then
    return
  end

  local confirm = LrDialogs.confirm(
    'Atenção',
    string.format('%d foto(s) serão analisadas. \nAs fotos excedentes serão marcadas em vermelho. \nDeseja continuar?',
      #photos),
    'Continuar', 'Cancelar'
  )

  if confirm ~= 'ok' then
    return
  end

  local progressScope = LrProgressScope { title = 'Processando fotos excedentes...', cannotCancel = false }
  local items, noDate = collectPhotoData(photos, progressScope)

  if not items then
    progressScope:done()
    return
  end

  local exceeding = ExceedLogic.computeExceeding(items, limit)

  if #exceeding > 0 then
    progressScope:setCaption("Aplicando marcações vermelhas")
    applyRedLabels(catalog, exceeding)
  end

  progressScope:done()

  local secs = {}
  for _, item in ipairs(exceeding) do secs[item.second] = true end
  local nSecs = 0
  for _ in pairs(secs) do nSecs = nSecs + 1 end

  LrDialogs.message(
    'Concluído',
    string.format('%d foto(s) marcada(s) em vermelho.\n%d segundo(s) com excesso.\n%d foto(s) sem data ignorada(s).',
      #exceeding, nSecs, noDate),
    'info'
  )
end)
