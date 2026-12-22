@echo off
rem Obsidian portabile per Windows: programma e vault sulla chiavetta
set "DIR=%~dp0"
set "VAULT=%DIR%vault"
set "VAULT_JSON=%VAULT:\=\\%"

rem pulizia delle cartelle temporanee dei vecchi avvii (quelle in uso vengono saltate)
for /d %%D in ("%TEMP%\obsidian-portable-*") do rmdir /s /q "%%D" 2>nul

set "CFG=%TEMP%\obsidian-portable-%RANDOM%%RANDOM%"
mkdir "%CFG%"
> "%CFG%\obsidian.json" echo {"vaults":{"a1b2c3d4e5f60718":{"path":"%VAULT_JSON%","ts":1700000000000,"open":true}}}

rem avvia Obsidian senza aspettarlo: questa finestra si chiude subito
start "" "%DIR%app-windows\Obsidian.exe" --user-data-dir="%CFG%"
exit
