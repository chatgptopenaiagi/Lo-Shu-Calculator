Unicode true
!include "MUI2.nsh"
!include "FileFunc.nsh"
!include "x64.nsh"
!define APP "Lo Shu Calculator"
!define EXE "lo_shu_calculator.exe"
!define UNKEY "Software\Microsoft\Windows\CurrentVersion\Uninstall\LoShuCalculator"
!define MUI_ICON "app_icon.ico"
!define MUI_UNICON "app_icon.ico"
!define MUI_ABORTWARNING
!define MUI_LANGDLL_ALLLANGUAGES
Name "${APP}"
OutFile "Lo-Shu-Calculator-1.0.0-Windows-x64.exe"
InstallDir "$LOCALAPPDATA\Programs\Lo Shu Calculator"
RequestExecutionLevel user
SetCompressor /SOLID lzma
ManifestDPIAware true
VIProductVersion "1.0.0.1"
VIAddVersionKey "ProductName" "${APP}"
VIAddVersionKey "ProductVersion" "1.0.0"
VIAddVersionKey "FileVersion" "1.0.0"
VIAddVersionKey "FileDescription" "Lo Shu Calculator 1.0.0 (x64)"
VIAddVersionKey "LegalCopyright" "Copyright (c) 2026 Lo Shu Calculator contributors"
!insertmacro MUI_PAGE_WELCOME
!insertmacro MUI_PAGE_DIRECTORY
!insertmacro MUI_PAGE_INSTFILES
!insertmacro MUI_PAGE_FINISH
!insertmacro MUI_UNPAGE_CONFIRM
!insertmacro MUI_UNPAGE_INSTFILES
!insertmacro MUI_LANGUAGE "English"
!insertmacro MUI_LANGUAGE "Romanian"
!insertmacro MUI_LANGUAGE "German"

LangString WrongCPU ${LANG_ENGLISH} "Windows x64 is required."
LangString WrongCPU ${LANG_ROMANIAN} "Este necesar Windows x64."
LangString WrongCPU ${LANG_GERMAN} "Windows x64 ist erforderlich."
LangString Occupied ${LANG_ENGLISH} "Choose an empty folder or remove the previous installation first."
LangString Occupied ${LANG_ROMANIAN} "Alege un dosar gol sau dezinstalează mai întâi versiunea anterioară."
LangString Occupied ${LANG_GERMAN} "Wähle einen leeren Ordner oder entferne zuerst die vorherige Installation."

Function .onInit
  ${IfNot} ${Silent}
    !insertmacro MUI_LANGDLL_DISPLAY
  ${EndIf}
  ${IfNot} ${RunningX64}
    MessageBox MB_OK|MB_ICONSTOP "$(WrongCPU)" /SD IDOK
    Abort
  ${EndIf}
FunctionEnd

Section
  SetShellVarContext current
  SetRegView 64
  ${GetParameters} $0
  ClearErrors
  ${GetOptions} $0 "/ExtractOnly" $1
  ${If} ${Errors}
    StrCpy $2 "install"
    ReadRegStr $0 HKCU "${UNKEY}" "InstallLocation"
    ${If} $0 != ""
      IfFileExists "$0\${EXE}" occupied
    ${EndIf}
  ${Else}
    StrCpy $2 "extract"
  ${EndIf}
  IfFileExists "$INSTDIR\*.*" occupied
  SetOutPath "$INSTDIR"
  SetOverwrite off
  File /r "payload\*.*"
  ${If} $2 == "install"
    WriteUninstaller "$INSTDIR\Uninstall.exe"
    CreateShortCut "$SMPROGRAMS\${APP}.lnk" "$INSTDIR\${EXE}"
    WriteRegStr HKCU "${UNKEY}" "DisplayName" "${APP}"
    WriteRegStr HKCU "${UNKEY}" "DisplayVersion" "1.0.0"
    WriteRegStr HKCU "${UNKEY}" "Publisher" "Lo Shu Calculator contributors"
    WriteRegStr HKCU "${UNKEY}" "DisplayIcon" "$INSTDIR\${EXE}"
    WriteRegStr HKCU "${UNKEY}" "InstallLocation" "$INSTDIR"
    WriteRegStr HKCU "${UNKEY}" "UninstallString" '"$INSTDIR\Uninstall.exe"'
    WriteRegDWORD HKCU "${UNKEY}" "NoModify" 1
    WriteRegDWORD HKCU "${UNKEY}" "NoRepair" 1
    WriteRegStr HKCU "${UNKEY}" "Language" "$LANGUAGE"
  ${EndIf}
  Goto done
occupied:
  MessageBox MB_OK|MB_ICONSTOP "$(Occupied)" /SD IDOK
  SetErrorLevel 2
  Abort
done:
SectionEnd

Function un.onInit
  SetRegView 64
  ReadRegStr $0 HKCU "${UNKEY}" "InstallLocation"
  ${If} $0 != $INSTDIR
    Abort
  ${EndIf}
  ReadRegStr $LANGUAGE HKCU "${UNKEY}" "Language"
FunctionEnd

Section "Uninstall"
  SetShellVarContext current
  SetRegView 64
  Delete "$SMPROGRAMS\${APP}.lnk"
  !include "remove-files.nsh"
  Delete "$INSTDIR\Uninstall.exe"
  RMDir "$INSTDIR"
  DeleteRegKey HKCU "${UNKEY}"
SectionEnd
