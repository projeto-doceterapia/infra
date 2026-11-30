# HTTP sign-in used to confirm the first user. The body carries the password, so
# neither it nor the request details are ever printed.

function Test-SistemaRespondendo {
    param([Parameter(Mandatory = $true)][string]$Url)
    $progresso = $ProgressPreference
    $ProgressPreference = 'SilentlyContinue'
    try {
        $resposta = Invoke-WebRequest -Uri $Url -Method Get -UseBasicParsing -TimeoutSec 3
        return ([int]$resposta.StatusCode -lt 400)
    }
    catch {
        return $false
    }
    finally {
        $ProgressPreference = $progresso
    }
}

function Invoke-LoginUsuario {
    # Returns the HTTP status, or 0 when the server did not answer.
    param(
        [Parameter(Mandatory = $true)][string]$Url,
        [AllowEmptyString()][string]$Email,
        [AllowEmptyString()][string]$Senha
    )
    $corpo = @{ email = $Email; senha = $Senha } | ConvertTo-Json -Compress
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($corpo)
    $progresso = $ProgressPreference
    $ProgressPreference = 'SilentlyContinue'
    try {
        # The Origin header makes the request look like the browser's, so a
        # proxy or CORS fault that would block the web app shows up here too.
        $origem = ([uri]$Url).GetLeftPart([System.UriPartial]::Authority)
        $resposta = Invoke-WebRequest -Uri $Url -Method Post -UseBasicParsing -TimeoutSec 15 `
            -ContentType 'application/json; charset=utf-8' -Body $bytes -Headers @{ Origin = $origem }
        return [int]$resposta.StatusCode
    }
    catch {
        $respostaErro = $_.Exception.Response
        if ($null -ne $respostaErro) {
            return [int]$respostaErro.StatusCode
        }
        return 0
    }
    finally {
        $ProgressPreference = $progresso
    }
}
