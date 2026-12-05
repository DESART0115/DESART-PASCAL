{ Desart Pascal IDE
  Copyright (C) 2026 DESART0115

  This program is free software: you can redistribute it and/or modify
  it under the terms of the GNU General Public License as published by
  the Free Software Foundation, either version 3 of the License, or
  (at your option) any later version.

  This program is distributed in the hope that it will be useful,
  but WITHOUT ANY WARRANTY; without even the implied warranty of
  MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
  GNU General Public License for more details.

  You should have received a copy of the GNU General Public License
  along with this program.  If not, see <https://www.gnu.org/licenses/>.
}

unit UDepurador;
{$mode delphi}{$H+}

{ Sesion interactiva con gdb sobre tuberias (stdin/stdout).
  Permite cargar el ejecutable, definir breakpoints, ejecutar,
  continuar, saltar, entrar y detener. El IDE hace polling con Leer. }

interface

uses
  Windows, SysUtils;

type
  TDepuradorGDB = class
  private
    FInW: THandle;
    FOutR: THandle;
    FPI: TProcessInformation;
    FIniciado: Boolean;
    procedure Enviar(const C: string);
  public
    constructor Create;
    destructor Destroy; override;
    function Iniciar(const RutaGDB, RutaExe, Directorio: string): Boolean;
    procedure Comando(const C: string);
    procedure Cargar(const RutaExe: string);
    procedure Breakpoint(const Archivo: string; Linea: Integer);
    procedure Ejecutar;
    procedure Continuar;
    procedure Paso;
    procedure Entrar;
procedure Salir;
procedure Pausa;
    procedure Detener;
    function Leer: string;
    property Iniciado: Boolean read FIniciado;
    property PID: DWORD read FPI.dwProcessId;
  end;

implementation

procedure MatarArbol(PID: DWORD);
var
  si: TStartupInfo;
  pi: TProcessInformation;
  cmd: string;
begin
  FillChar(si, SizeOf(si), 0);
  si.cb := SizeOf(si);
  cmd := 'taskkill.exe /F /T /PID ' + IntToStr(PID);
  if CreateProcess(nil, PChar(cmd), nil, nil, False, CREATE_NO_WINDOW, nil, nil, si, pi) then
  begin
    WaitForSingleObject(pi.hProcess, 2000);
    CloseHandle(pi.hThread);
    CloseHandle(pi.hProcess);
  end;
end;

constructor TDepuradorGDB.Create;
begin
  inherited Create;
  FInW := 0;
  FOutR := 0;
  FIniciado := False;
  FillChar(FPI, SizeOf(FPI), 0);
end;

destructor TDepuradorGDB.Destroy;
begin
  Detener;
  inherited Destroy;
end;

function TDepuradorGDB.Iniciar(const RutaGDB, RutaExe, Directorio: string): Boolean;
var
  sa: TSecurityAttributes;
  hInR, hOutW: THandle;
  si: TStartupInfo;
  cmd: string;
begin
  Result := False;
  if RutaExe = '' then Exit;
  FillChar(sa, SizeOf(sa), 0);
  sa.nLength := SizeOf(sa);
  sa.bInheritHandle := True;
  if not CreatePipe(hInR, FInW, @sa, 0) then Exit;
  if not CreatePipe(FOutR, hOutW, @sa, 0) then
  begin
    CloseHandle(hInR);
    CloseHandle(FInW);
    FInW := 0;
    Exit;
  end;
  SetHandleInformation(FInW, HANDLE_FLAG_INHERIT, 0);
  SetHandleInformation(FOutR, HANDLE_FLAG_INHERIT, 0);
  FillChar(si, SizeOf(si), 0);
  si.cb := SizeOf(si);
  si.dwFlags := STARTF_USESTDHANDLES;
  si.hStdInput := hInR;
  si.hStdOutput := hOutW;
  si.hStdError := hOutW;
  cmd := '"' + RutaGDB + '" -q --nx';
  FillChar(FPI, SizeOf(FPI), 0);
  if not CreateProcess(nil, PChar(cmd), nil, nil, True, CREATE_NO_WINDOW, nil,
    PChar(Directorio), si, FPI) then
  begin
    CloseHandle(hInR);
    CloseHandle(hOutW);
    CloseHandle(FInW);
    CloseHandle(FOutR);
    FInW := 0;
    FOutR := 0;
    Exit;
  end;
  CloseHandle(hInR);
  CloseHandle(hOutW);
  FIniciado := True;
  Result := True;
end;

procedure TDepuradorGDB.Enviar(const C: string);
var
  w: DWORD;
begin
  if (FInW = 0) or (C = '') then Exit;
  WriteFile(FInW, C[1], Length(C), w, nil);
end;

procedure TDepuradorGDB.Comando(const C: string);
begin
  Enviar(C + #10);
end;

procedure TDepuradorGDB.Cargar(const RutaExe: string);
begin
  Comando('file "' + StringReplace(RutaExe, '\', '/', [rfReplaceAll]) + '"');
end;

procedure TDepuradorGDB.Breakpoint(const Archivo: string; Linea: Integer);
begin
  Comando('break "' + StringReplace(Archivo, '\', '/', [rfReplaceAll]) + ':' + IntToStr(Linea) + '"');
end;

procedure TDepuradorGDB.Ejecutar;
begin
  Comando('run');
end;

procedure TDepuradorGDB.Continuar;
begin
  Comando('continue');
end;

procedure TDepuradorGDB.Paso;
begin
  Comando('next');
end;

procedure TDepuradorGDB.Entrar;
begin
  Comando('step');
end;

procedure TDepuradorGDB.Salir;
begin
  Comando('finish');
end;

procedure TDepuradorGDB.Pausa;
begin
  Comando('interrupt');
end;

function TDepuradorGDB.Leer: string;
var
  buf: array[0..8191] of AnsiChar;
  n, avail: DWORD;
  s: string;
begin
  Result := '';
  if FOutR = 0 then Exit;
  repeat
    avail := 0;
    if not PeekNamedPipe(FOutR, nil, 0, nil, @avail, nil) then Break;
    if avail = 0 then Break;
    if avail > SizeOf(buf) then avail := SizeOf(buf);
    if not ReadFile(FOutR, buf, avail, n, nil) then Break;
    if n = 0 then Break;
    SetLength(s, n);
    Move(buf[0], s[1], n);
    Result := Result + s;
  until False;
end;

procedure TDepuradorGDB.Detener;
var
  pid: DWORD;
begin
  if not FIniciado then Exit;
  pid := FPI.dwProcessId;
  Enviar('kill' + #10);
  Enviar('quit' + #10);
  Sleep(120);
  if pid <> 0 then MatarArbol(pid);
  TerminateProcess(FPI.hProcess, 1);
  CloseHandle(FPI.hThread);
  CloseHandle(FPI.hProcess);
  if FInW <> 0 then CloseHandle(FInW);
  if FOutR <> 0 then CloseHandle(FOutR);
  FInW := 0;
  FOutR := 0;
  FillChar(FPI, SizeOf(FPI), 0);
  FIniciado := False;
end;

end.
