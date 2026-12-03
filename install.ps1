#Requires -Version 7.6

$Manifest = "$PSScriptRoot/winget-packages.json"
$UserManifest = "$PSScriptRoot/winget-packages.user.json"

function Main {
    $packages = (Get-Content $Manifest -Raw -Encoding UTF8 | ConvertFrom-Json).packages

    if (Test-Path $UserManifest) {
        Write-Host "ユーザーマニフェストが見つかりました。ユーザーマニフェストのパッケージを追加します"
        $userPackages = (Get-Content $UserManifest -Raw -Encoding UTF8 | ConvertFrom-Json).packages
        $packages += $userPackages
    }

    $packages | Foreach-Object { Install-Package $_ }
    Write-Host "winget install が終了しました"
}

function Install-Package {
    param (
        $Package
    )
    begin {
        $index = 1
    }
    process {
        Write-Host "($index) Processing $($Package.id)..."

        if ($Package.disabled) {
            Write-Host "'disabled' が設定されているので、スキップします"
            Write-Host
            # winget pin remove + winget uninstallしてもいいかも？
            return
        }

        if ($Package.skip_install) {
            Write-Host "'skip_install' が設定されているので、インストールをスキップします"
        }
        elseif ($Package.device -and $env:COMPUTERNAME -notin $Package.device) {
            Write-Host "インストール対象外のデバイスなので、インストールをスキップします"
        }
        else {
            $installArgs = @(
                "--exact"
                "--id"
                $Package.id
                "--source"
                $Package.source
                "--accept-package-agreements"
                "--accept-source-agreements"
            )
            if ($Package.pin) {
                $installArgs += "--no-upgrade"
            }
            if ($Package.option) {
                $installArgs += $Package.option
            }

            Write-Host "Executing 'winget install $installArgs'..."
            winget install @installArgs
        }

        if ($Package.pin) {
            Write-Host "ピンを設定しています…"
            winget pin add --exact --id $Package.id --blocking
        }
        else {
            Write-Host "ピンを除去しています…"
            winget pin remove --exact --id $Package.id
        }

        Write-Host
        $index += 1
    }
}

Main
