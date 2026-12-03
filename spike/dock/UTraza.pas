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

unit UTraza;
{$mode delphi}{$H+}

interface

uses
  Classes;

type
  TNivelTraza = (ntInfo, ntAdvertencia, ntError, ntCritico);

  { Marcador de traza: solo indica la linea. La configuracion (texto,
    variables, valor, nivel...) vive en el sistema de trazas del documento. }
  TTrazapunto = class
  public
    Linea: Integer;          { linea 1-based en el editor }
    Activa: Boolean;
    constructor Create(ALinea: Integer = 0);
  end;

  { Unica configuracion del sistema de trazas de un documento. Todos los
    marcadores de traza la comparten; no se rellena por cada linea. }
  TSistemaTrazas = class
  public
    Creado: Boolean;         { el usuario ya ha definido el sistema }
    Activo: Boolean;
    Texto: string;           { mensaje que se escribe antes del valor }
    Variable: string;        { una o varias variables separadas por comas }
    Valor: Integer;          { 0/1 = siempre; N = en 0, N, 2N... dentro de un for }
    Nivel: TNivelTraza;      { INFO, ADVERTENCIA, ERROR, CRITICO }
    IncluirFechaHora: Boolean;
    IncluirProc: Boolean;    { incluir nombre de funcion/procedure }
    constructor Create;
    procedure Assign(Origen: TSistemaTrazas);
  end;

  { Punto de ruptura visual. La depuracion real se conectara mas adelante. }
  TBreakpoint = class
  public
    Linea: Integer;
    Activo: Boolean;
    constructor Create(ALinea: Integer);
  end;

function NombreNivel(N: TNivelTraza): string;

implementation

function NombreNivel(N: TNivelTraza): string;
begin
  case N of
    ntAdvertencia: Result := 'ADVERTENCIA';
    ntError:       Result := 'ERROR';
    ntCritico:     Result := 'CRITICO';
  else
    Result := 'INFO';
  end;
end;

constructor TTrazapunto.Create(ALinea: Integer);
begin
  inherited Create;
  Linea := ALinea;
  Activa := True;
end;

constructor TSistemaTrazas.Create;
begin
  inherited Create;
  Creado := False;
  Activo := True;
  Texto := '';
  Variable := '';
  Valor := 1;
  Nivel := ntInfo;
  IncluirFechaHora := True;
  IncluirProc := True;
end;

procedure TSistemaTrazas.Assign(Origen: TSistemaTrazas);
begin
  if Origen = nil then Exit;
  Creado := Origen.Creado;
  Activo := Origen.Activo;
  Texto := Origen.Texto;
  Variable := Origen.Variable;
  Valor := Origen.Valor;
  Nivel := Origen.Nivel;
  IncluirFechaHora := Origen.IncluirFechaHora;
  IncluirProc := Origen.IncluirProc;
end;

constructor TBreakpoint.Create(ALinea: Integer);
begin
  inherited Create;
  Linea := ALinea;
  Activo := True;
end;

end.
