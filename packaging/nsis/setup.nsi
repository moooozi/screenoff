!define APP_NAME "ScreenOff"
!define APP_EXE "screenoff.exe"
!define APP_DIRECTORY "$PROGRAMFILES64\ScreenOff"
!define APP_USER_DIRECTORY "$LOCALAPPDATA\Programs\ScreenOff"
!define APP_KEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\dev.zidane.screenoff"
!define APP_PREVIOUS_KEY "${APP_KEY}_is1"
!define APP_PUBLISHER "M Zidane"
!define APP_DESCRIPTION "Toggle secondary monitors from the Windows tray or with Ctrl+Alt+T."
!define APP_ICON "${__FILEDIR__}\..\..\icons\app_icon.ico"
!define APP_LOGO "${__FILEDIR__}\..\..\icons\app_icon.svg"
!include "LogicLib.nsh"

!macro DiscoverPrevious
  ${If} $ExistingKey == ""
    ClearErrors
    ReadRegStr $0 SHCTX "${APP_PREVIOUS_KEY}" "InstallLocation"
    ${IfNot} ${Errors}
      ; Inno stores a trailing backslash on the registered location.
      StrCpy $1 $0 1 -1
      ${If} $1 == "\"
        StrCpy $0 $0 -1
      ${EndIf}
      StrCpy $INSTDIR $0
      StrCpy $ExistingKey "${APP_PREVIOUS_KEY}"
      StrCpy $ExistingKind "inno"
    ${EndIf}
  ${EndIf}
!macroend

!macro PrepareApplication
  !insertmacro CheckApplicationClosed
!macroend

!macro CheckApplicationClosed
  ${If} $ExistingKey != ""
    StrCpy $OwnedPath "${APP_EXE}"
    Call ValidateOwnedPath
    ${If} ${FileExists} "$INSTDIR\${APP_EXE}"
      System::Call 'kernel32::CreateFileW(w "$INSTDIR\${APP_EXE}", i 0x40000000, i 7, p 0, i 3, i 0x80, p 0) p.r0'
      ${If} $0 == -1
        StrCpy $Failure "Close ScreenOff from the system tray, then try again."
        Call Fail
      ${EndIf}
      System::Call 'kernel32::CloseHandle(p r0)'
    ${EndIf}
  ${EndIf}
!macroend

!macro RemovePrevious
  ReadRegStr $0 SHCTX "${APP_PREVIOUS_KEY}" "Inno Setup: Icon Group"
  ${If} $ExistingKind != "inno"
  ${OrIf} $INSTDIR != $DefaultDirectory
  ${OrIf} $OldUninstaller != '"$INSTDIR\unins000.exe"'
  ${OrIf} $0 != "${APP_NAME}"
    StrCpy $Failure "Remove the previous version with its original uninstaller, then run Setup again."
    Call Fail
  ${EndIf}
  !insertmacro CheckApplicationClosed
  StrCpy $OwnedPath "unins000.exe"
  Call ValidateOwnedPath
  StrCpy $OwnedPath "unins000.dat"
  Call ValidateOwnedPath
  SetOutPath "$TEMP"
  ; The old uninstaller removes the whole directory and kills processes by
  ; image name. Retire only the files and registration owned by this scope.
  ClearErrors
  ${If} $Action == "uninstall"
    Delete "$INSTDIR\${APP_EXE}"
  ${EndIf}
  Delete "$INSTDIR\unins000.exe"
  Delete "$INSTDIR\unins000.dat"
  Delete "$SMPROGRAMS\${APP_NAME}\${APP_NAME}.lnk"
  ${If} ${Errors}
    StrCpy $Failure "The previous ScreenOff files could not be removed."
    Call Fail
  ${EndIf}
  ClearErrors
  DeleteRegKey SHCTX "${APP_PREVIOUS_KEY}"
  ${If} ${Errors}
    StrCpy $Failure "The previous ScreenOff registration could not be removed."
    Call Fail
  ${EndIf}
  RMDir "$SMPROGRAMS\${APP_NAME}"
  ${If} $Action == "uninstall"
    RMDir "$INSTDIR"
  ${EndIf}
!macroend

!include "$%SCREENOFF_NSIS_KIT%\setup.nsh"
