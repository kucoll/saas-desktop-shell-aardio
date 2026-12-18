#define MyAppName "SaaS桌面客户端"
; 【关键】必须与 aardio 生成的 exe 文件名完全一致
#define MyAppExeName "SaaSDesktopShell_aardio.exe"
#define MyAppPublisher "YourCompany"

#ifndef MyAppVersion
  #define MyAppVersion "1.0.0"
#endif

#ifndef SourceDir
  #define SourceDir "dist"
#endif

#ifndef OutDir
  #define OutDir "release_artifacts\v" + MyAppVersion
#endif

[Setup]
AppId={{9A4C3F2B-1D5E-4A6B-8C9D-0E1F2A3B4C5D}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={localappdata}\Programs\SaaSDesktopShell_aardio
DefaultGroupName={#MyAppName}
PrivilegesRequired=lowest
OutputDir={#OutDir}
OutputBaseFilename=SaaSDesktopShell_Setup_v{#MyAppVersion}
; 注意：图标路径指向 res\app.ico
SetupIconFile=res\app.ico
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
CloseApplications=force

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"

[Files]
Source: "{#SourceDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(MyAppName, '&', '&&')}}"; Flags: nowait postinstall
