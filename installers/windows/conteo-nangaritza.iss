; Build with Inno Setup 6.2+ on Windows: ISCC.exe installers\windows\conteo-nangaritza.iss
#define ProductName "Conteo Nangaritza"
#define PayloadDir "conteo-nangaritza-payload"

[Setup]
AppId={{C0827292-28EF-43E4-84CC-3C2A4432730B}
AppName={#ProductName}
AppVersion=0.1.0
AppPublisher=Conteo
DefaultDirName={tmp}\{#PayloadDir}
DisableDirPage=yes
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
OutputDir=..\..\dist
OutputBaseFilename=Conteo-Nangaritza-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
Uninstallable=no

[Languages]
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Messages]
spanish.WelcomeLabel1=Instalador local de Conteo Nangaritza
spanish.WelcomeLabel2=Requiere Docker Desktop en ejecución. Solo usa HTTP en 127.0.0.1.

[Files]
; Explicit runtime allowlist: never package arbitrary local or untracked files.
Source: "..\..\Dockerfile"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\compose.yaml"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\requirements.txt"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\app.py"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\catalog_page.py"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\pilot-registration.html"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\pilot-panel.html"; DestDir: "{tmp}\{#PayloadDir}"; Flags: ignoreversion
Source: "..\..\catalogs\*"; DestDir: "{tmp}\{#PayloadDir}\catalogs"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\..\fixtures\*"; DestDir: "{tmp}\{#PayloadDir}\fixtures"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "..\..\design\saraguro-actas\01-captura.html"; DestDir: "{tmp}\{#PayloadDir}\design\saraguro-actas"; Flags: ignoreversion
Source: "install.ps1"; DestDir: "{tmp}\{#PayloadDir}\installers\windows"; Flags: ignoreversion

[Code]
procedure CurStepChanged(CurStep: TSetupStep);
var
  ResultCode: Integer;
begin
  if CurStep = ssPostInstall then begin
    WizardForm.StatusLabel.Caption := 'Instalando Conteo Nangaritza con Docker Desktop...';
    if not Exec(ExpandConstant('{sys}\WindowsPowerShell\v1.0\powershell.exe'),
      '-NoProfile -ExecutionPolicy Bypass -File "' + ExpandConstant('{tmp}\{#PayloadDir}\installers\windows\install.ps1') + '"',
      '', SW_HIDE, ewWaitUntilTerminated, ResultCode) then
      RaiseException('No se pudo iniciar el instalador de Conteo Nangaritza.')
    else if ResultCode <> 0 then
      RaiseException(Format('La instalación de Conteo Nangaritza falló (código %d).', [ResultCode]));
  end;
end;
