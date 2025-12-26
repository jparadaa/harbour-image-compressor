@echo off

if not defined DevEnvDir (       
  call "%ProgramFiles%\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvarsall.bat" x86_x64
)

rem ==== Eliminación segura de archivos previos ====
if exist compresor.exe del compresor.exe
if exist compresor.exp del compresor.exp
if exist compresor.lib del compresor.lib
rem ===============================================

c:\harbour\bin\hbmk2 compresor.hbp -comp=msvc64

IF ERRORLEVEL 1 GOTO COMPILEERROR


@cls
compresor.exe

GOTO EXIT

:COMPILEERROR

echo *** Error 

pause

:EXIT