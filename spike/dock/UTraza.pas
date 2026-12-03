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

  { Una traza configurable. Varias trazas pueden compartir la misma linea. }
  TTrazapunto = class
  public
    Linea: Integer;          { linea 1-based en el editor }
    Activa: Boolean;
    Texto: string;           { mensaje que se escribe antes del valor }
    Variable: string;        { una o varias variables separadas por comas }
    Valor: Integer;          { 0/1 = siempre; N = en 0, N, 2N... dentro de un for }
    Nivel: TNivelTraza;      { INFO, ADVERTENCIA, ERROR, CRITICO }
    IncluirFechaHora: Boolean;
    IncluirProc: Boolean;    { incluir nombre de funcion/procedure }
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

constructor TBreakpoint.Create(ALinea: Integer);
begin
  inherited Create;
  Linea := ALinea;
  Activo := True;
end;

end.
