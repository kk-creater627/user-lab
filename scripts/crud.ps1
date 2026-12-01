$ErrorActionPreference = 'Continue'
$base = 'http://localhost:8080/api/users'

function Show($title) { Write-Host ""; Write-Host "===== $title =====" }

function Call {
  param([string]$Name, [string]$Method, [string]$Uri, [string]$Body)
  $p = @{ Method = $Method; Uri = $Uri; UseBasicParsing = $true }
  if ($Body) { $p.ContentType = 'application/json'; $p.Body = $Body }
  try {
    $r = Invoke-WebRequest @p
    Write-Host ("[{0}] HTTP {1}" -f $Name, [int]$r.StatusCode)
    if ($r.Content) { Write-Host ("   body: " + $r.Content) }
    return $r
  } catch {
    $code = 'ERR'
    if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
    Write-Host ("[{0}] HTTP {1}" -f $Name, $code)
    return $null
  }
}

Show "1. POST 新增用户"
$r = Call 'POST /api/users' 'Post' $base '{"name":"Alice","email":"alice@example.com"}'
$u = $r.Content | ConvertFrom-Json
Write-Host ("新增后返回 id = {0}" -f $u.id)

Show "2. GET 查询列表"
Call 'GET /api/users' 'Get' $base | Out-Null

Show "3. GET 查询单条"
Call ("GET /api/users/{0}" -f $u.id) 'Get' "$base/$($u.id)" | Out-Null

Show "4. PUT 修改"
Call ("PUT /api/users/{0}" -f $u.id) 'Put' "$base/$($u.id)" '{"name":"Alice Lee","email":"alice.lee@example.com"}' | Out-Null

Show "5. GET 修改后确认"
Call ("GET /api/users/{0}" -f $u.id) 'Get' "$base/$($u.id)" | Out-Null

Show "6. DELETE 删除"
Call ("DELETE /api/users/{0}" -f $u.id) 'Delete' "$base/$($u.id)" | Out-Null

Show "7. 删除后再查询（预期 404）"
Call ("GET /api/users/{0}" -f $u.id) 'Get' "$base/$($u.id)" | Out-Null

Show "8. name 为三个空格（预期 400）"
Call 'POST /api/users' 'Post' $base '{"name":"   ","email":"bob@example.com"}' | Out-Null

Show "9. email 非法（预期 400）"
Call 'POST /api/users' 'Post' $base '{"name":"Bob","email":"abc"}' | Out-Null

Show "10. 再新增两条有效记录"
$c = Call 'POST /api/users Carol' 'Post' $base '{"name":"Carol","email":"carol@example.com"}'
$d = Call 'POST /api/users David' 'Post' $base '{"name":"David","email":"david@example.com"}'
Write-Host ("Carol id = {0}, David id = {1}" -f ($c.Content | ConvertFrom-Json).id, ($d.Content | ConvertFrom-Json).id)

Show "11. 中文姓名写入（验证字符集）"
$bytes = [System.Text.Encoding]::UTF8.GetBytes('{"name":"王小明","email":"wang@example.com"}')
try {
  $r = Invoke-WebRequest -Method Post -Uri $base -ContentType 'application/json; charset=utf-8' -Body $bytes -UseBasicParsing
  Write-Host ("[POST /api/users 王小明] HTTP {0}" -f [int]$r.StatusCode)
  Write-Host "   已按 UTF-8 编码发送请求体"
} catch {
  Write-Host ("[POST /api/users 王小明] HTTP {0}" -f [int]$_.Exception.Response.StatusCode)
}

Show "12. 最终列表"
Call 'GET /api/users' 'Get' $base | Out-Null
