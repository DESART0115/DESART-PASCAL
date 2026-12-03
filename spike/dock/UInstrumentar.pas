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

unit UInstrumentar;
{$mode delphi}{$H+}

{ Genera una copia del fuente con las sentencias WriteLn de cada traza
  insertadas justo antes de la linea configurada. No modifica el buffer
  del editor: el resultado se compila en un archivo temporal. }

interface

uses
  Classes, Contnrs, SysUtils, UTraza;

function InstrumentarFuente(const Src: string; Trazas: TObjectList;
  Sistema: TSistemaTrazas; MapaLineas: TStrings = nil): string;

implementation

function InstrumentarFuente(const Src: string; Trazas: TObjectList;
  Sistema: TSistemaTrazas; MapaLineas: TStrings = nil): string;
var
  original, salida, contadores, vars: TStringList;
  i, j, q, k, mainBegin, procLine, usesLine, nvars, declPoint: Integer;
  t: TTrazapunto;
  line, indent, lowerTrim, procName, forVar, forStart, textoTraza: string;
  stmt, args, prefixExpr, cond, idContador, stmtsLinea: string;
  baseLine, nivelStr: string;
  necesitaSysUtils, necesitaExcepcion, tieneActivas, tienePuntoYComa: Boolean;

  function EsEstructural(const lt: string): Boolean;
  var x: string;
  begin
    x := lt;
    Result := (x = '') or
      (Pos('program ', x) = 1) or (Pos('unit ', x) = 1) or
      (Pos('uses ', x) = 1) or (x = 'uses') or
      (Pos('type ', x) = 1) or (x = 'type') or
      (Pos('var ', x) = 1) or (x = 'var') or
      (Pos('const ', x) = 1) or (x = 'const') or
      (Pos('procedure ', x) = 1) or (Pos('function ', x) = 1) or
      (Pos('constructor ', x) = 1) or (Pos('destructor ', x) = 1) or
      (Pos('begin', x) = 1) or (Pos('end', x) = 1) or
      (Pos('interface', x) = 1) or (Pos('implementation', x) = 1) or
      (Pos('initialization', x) = 1) or (Pos('finalization', x) = 1) or
      (Pos('{$', x) = 1) or (Pos('//', x) = 1) or (Pos('{', x) = 1) or (Pos('(*', x) = 1) or
      (Pos('label ', x) = 1) or (x = 'else') or (Pos('else ', x) = 1) or
      (x = 'except') or (x = 'finally') or (x = 'private') or (x = 'public') or
      (x = 'protected') or (x = 'published') or
      (Pos('for ', x) = 1) or (Pos('while ', x) = 1) or (Pos('if ', x) = 1) or
      (Pos('case ', x) = 1) or (Pos('repeat', x) = 1) or (Pos('until ', x) = 1) or
      (Pos('try', x) = 1) or (Pos('with ', x) = 1) or (Pos('asm', x) = 1) or
      (Pos('class ', x) = 1) or (Pos('record', x) = 1) or (Pos('object', x) = 1);
  end;

  function SafeId(const s: string): string;
  var c: Char;
  begin
    Result := '';
    for c in s do
      if CharInSet(c, ['a'..'z', 'A'..'Z', '0'..'9', '_']) then
        Result := Result + c
      else
        Result := Result + '_';
    if Result = '' then Result := 't';
  end;

  procedure SplitVars(const s: string; Lista: TStringList);
  var p, ini, depth: Integer; c: Char; parte: string;
  begin
    Lista.Clear;
    ini := 1;
    depth := 0;
    for p := 1 to Length(s) do
    begin
      c := s[p];
      if c in ['(', '['] then Inc(depth)
      else if c in [')', ']'] then Dec(depth)
      else if (c = ',') and (depth = 0) then
      begin
        parte := Trim(Copy(s, ini, p - ini));
        if parte <> '' then Lista.Add(parte);
        ini := p + 1;
      end;
    end;
    parte := Trim(Copy(s, ini, MaxInt));
    if parte <> '' then Lista.Add(parte);
  end;

  function BuscarProcLine(Linea: Integer): Integer;
  var p: Integer; l: string;
  begin
    Result := -1;
    if (mainBegin >= 0) and ((Linea - 1) > mainBegin) then Exit;
    for p := Linea - 2 downto 0 do
    begin
      l := LowerCase(Trim(original[p]));
      if (Pos('procedure ', l) = 1) or (Pos('function ', l) = 1) or
         (Pos('constructor ', l) = 1) or (Pos('destructor ', l) = 1) then
      begin
        Result := p;
        Exit;
      end;
    end;
  end;

  function NombreProc(const s: string): string;
  var p: Integer; l: string;
  begin
    Result := Trim(s);
    p := Pos(';', Result); if p > 0 then Result := Trim(Copy(Result, 1, p - 1));
    p := Pos('(', Result); if p > 0 then Result := Trim(Copy(Result, 1, p - 1));
    l := LowerCase(Result);
    if Pos('procedure ', l) = 1 then Result := Trim(Copy(Result, 11, MaxInt))
    else if Pos('function ', l) = 1 then Result := Trim(Copy(Result, 10, MaxInt))
    else if Pos('constructor ', l) = 1 then Result := Trim(Copy(Result, 13, MaxInt))
    else if Pos('destructor ', l) = 1 then Result := Trim(Copy(Result, 12, MaxInt));
    p := Pos(':', Result); if p > 0 then Result := Trim(Copy(Result, 1, p - 1));
    p := Pos('.', Result); if p > 0 then Result := Trim(Copy(Result, p + 1, MaxInt));
  end;

  function IndentOf(const s: string): Integer;
  var k: Integer;
  begin
    Result := 0;
    k := 1;
    while (k <= Length(s)) and (s[k] in [' ', #9]) do
    begin
      Inc(Result);
      Inc(k);
    end;
  end;

  function EsFinDeBloque(const s: string): Boolean;
  var l: string;
  begin
    l := LowerCase(Trim(s));
    Result := (l = 'end') or (l = 'end;') or (Pos('end;', l) = 1) or
              (Pos('end //', l) = 1) or (Pos('end {', l) = 1);
  end;

  procedure LeerFor(q: Integer; out V, S: string);
  var p: Integer; src: string;
  begin
    V := '';
    S := '';
    src := Trim(original[q]);
    p := Pos(':=', src);
    if p > 0 then
    begin
      V := Trim(Copy(src, 5, p - 5));
      S := Trim(Copy(src, p + 2, MaxInt));
      p := Pos(' to ', LowerCase(S)); if p > 0 then S := Trim(Copy(S, 1, p - 1));
      p := Pos(' downto ', LowerCase(S)); if p > 0 then S := Trim(Copy(S, 1, p - 1));
      p := Pos(' do', LowerCase(S)); if p > 0 then S := Trim(Copy(S, 1, p - 1));
    end;
  end;

  procedure BuscarFor(Linea: Integer; out V, S: string);
  var q, k, forIndent, lineIndent: Integer; l: string; cerrado: Boolean;
  begin
    V := '';
    S := '';
    if (Linea < 1) or (Linea > original.Count) then Exit;
    lineIndent := IndentOf(original[Linea - 1]);
    for q := Linea - 2 downto 0 do
    begin
      l := LowerCase(Trim(original[q]));
      if (Pos('procedure ', l) = 1) or (Pos('function ', l) = 1) or
         (Pos('constructor ', l) = 1) or (Pos('destructor ', l) = 1) then Break;
      if (q = mainBegin) then Break;
      if Pos('for ', l) = 1 then
      begin
        forIndent := IndentOf(original[q]);
        if lineIndent <= forIndent then Continue;
        cerrado := False;
        for k := q + 1 to Linea - 2 do
          if EsFinDeBloque(original[k]) and (IndentOf(original[k]) <= forIndent) then
          begin
            cerrado := True;
            Break;
          end;
        if cerrado then Continue;
        LeerFor(q, V, S);
        Exit;
      end;
    end;
  end;

  function SiguienteEsElse(Idx: Integer): Boolean;
  var p: Integer;
  begin
    Result := False;
    p := Idx + 1;
    while (p < original.Count) and (Trim(original[p]) = '') do Inc(p);
    if p < original.Count then
      Result := LowerCase(Trim(original[p])) = 'else';
  end;

  function EsCuerpoSimple(Idx: Integer): Boolean;
  var p: Integer; l: string;
  begin
    Result := False;
    p := Idx - 1;
    while (p >= 0) and (Trim(original[p]) = '') do Dec(p);
    if p < 0 then Exit;
    l := LowerCase(Trim(original[p]));
    p := Pos('//', l);
    if p > 0 then l := Trim(Copy(l, 1, p - 1));
    Result := (l = 'else') or (l = 'do') or
      ((Length(l) >= 3) and (Copy(l, Length(l) - 2, 3) = ' do')) or
      ((Length(l) >= 5) and (Copy(l, Length(l) - 4, 5) = ' then')) or
      ((l <> '') and (l[Length(l)] = ':'));
  end;

begin
  if MapaLineas <> nil then MapaLineas.Clear;
  Result := Src;
  if (Trazas = nil) or (Trazas.Count = 0) or (Sistema = nil) then Exit;
  if (not Sistema.Creado) or (not Sistema.Activo) then Exit;

  tieneActivas := False;
  for i := 0 to Trazas.Count - 1 do
    if TTrazapunto(Trazas[i]).Activa then
    begin
      tieneActivas := True;
      Break;
    end;
  if not tieneActivas then Exit;

  original := TStringList.Create;
  salida := TStringList.Create;
  contadores := TStringList.Create;
  vars := TStringList.Create;
  try
    original.Text := Src;
    if original.Count = 0 then Exit;

    necesitaSysUtils := Sistema.IncluirFechaHora;
    necesitaExcepcion := (Sistema.Nivel = ntError) or (Sistema.Nivel = ntCritico);
    if necesitaExcepcion then necesitaSysUtils := True;
    if Sistema.Variable <> '' then necesitaSysUtils := True;

    if necesitaSysUtils then
    begin
      usesLine := -1;
      for i := 0 to original.Count - 1 do
        if Pos('uses', LowerCase(Trim(original[i]))) = 1 then
        begin
          usesLine := i;
          Break;
        end;
      if usesLine >= 0 then
      begin
        j := usesLine;
        while (j < original.Count) and (Pos(';', original[j]) = 0) do Inc(j);
        if (j < original.Count) and (Pos('sysutils', LowerCase(original.Text)) = 0) then
          original[j] := StringReplace(original[j], ';', ', SysUtils;', []);
      end
      else
        for i := 0 to original.Count - 1 do
          if Pos('program ', LowerCase(Trim(original[i]))) = 1 then
          begin
            original[i] := TrimRight(original[i]) + ' uses SysUtils;';
            Break;
          end;
    end;

    { Punto donde declarar variables y funciones auxiliares: justo despues
      del uses (o de implementation/program), para que sean visibles dentro
      de las rutinas donde se insertan las trazas. }
    declPoint := -1;
    for i := 0 to original.Count - 1 do
      if Pos('program ', LowerCase(Trim(original[i]))) = 1 then
      begin
        declPoint := i;
        Break;
      end;
    if declPoint < 0 then
      for i := 0 to original.Count - 1 do
        if LowerCase(Trim(original[i])) = 'implementation' then
        begin
          declPoint := i;
          Break;
        end;
    if declPoint < 0 then
      for i := 0 to original.Count - 1 do
        if Pos('unit ', LowerCase(Trim(original[i]))) = 1 then
        begin
          declPoint := i;
          Break;
        end;
    if declPoint < 0 then declPoint := 0;
    for i := declPoint to original.Count - 1 do
    begin
      lowerTrim := LowerCase(Trim(original[i]));
      if Pos('uses', lowerTrim) = 1 then
      begin
        j := i;
        while (j < original.Count) and (Pos(';', original[j]) = 0) do Inc(j);
        if j < original.Count then declPoint := j;
        Break;
      end;
      if (Pos('procedure ', lowerTrim) = 1) or (Pos('function ', lowerTrim) = 1) or
         (lowerTrim = 'begin') then Break;
    end;

    mainBegin := -1;
    for i := original.Count - 1 downto 0 do
    begin
      lowerTrim := LowerCase(Trim(original[i]));
      if (lowerTrim = 'begin') and (Length(original[i]) = Length(Trim(original[i]))) then
      begin
        mainBegin := i;
        Break;
      end;
    end;
    if mainBegin < 0 then
      for i := original.Count - 1 downto 0 do
        if LowerCase(Trim(original[i])) = 'begin' then
        begin
          mainBegin := i;
          Break;
        end;

    { Contadores del filtro "Valor": se declaran en declPoint para que
      esten visibles dentro de cualquier rutina. }
    for i := 0 to Trazas.Count - 1 do
    begin
      t := TTrazapunto(Trazas[i]);
      if not t.Activa then Continue;
      if Sistema.Valor > 1 then
      begin
        BuscarFor(t.Linea, forVar, forStart);
        if forVar <> '' then
        begin
          idContador := '__dt_L' + IntToStr(t.Linea) + '_' + IntToStr(i);
          if contadores.IndexOf(idContador) < 0 then contadores.Add(idContador);
        end;
      end;
    end;

    for i := 0 to original.Count - 1 do
    begin
      if i = declPoint + 1 then
      begin
        if contadores.Count > 0 then
        begin
          line := 'var ';
          for j := 0 to contadores.Count - 1 do
          begin
            if j > 0 then line := line + ', ';
            line := line + contadores[j];
          end;
          line := line + ': Integer;';
          salida.Add(line);
        end;
        if necesitaExcepcion then
          salida.Add('function __dt_ExceptionText: string; forward;');
        if Sistema.Variable <> '' then
          salida.Add('function __dt_Fmt(const V: Double): string; forward;');
      end;

      if i = mainBegin then
      begin
        if necesitaExcepcion then
        begin
          salida.Add('function __dt_ExceptionText: string;');
          salida.Add('begin');
          salida.Add('  if ExceptObject <> nil then');
          salida.Add('    Result := ExceptObject.ClassName + '': '' + Exception(ExceptObject).Message');
          salida.Add('  else');
          salida.Add('    Result := ''sin excepcion'';');
          salida.Add('end;');
        end;
        if Sistema.Variable <> '' then
        begin
          salida.Add('function __dt_Fmt(const V: Double): string;');
          salida.Add('begin');
          salida.Add('  Result := Format(' + QuotedStr('%f') + ', [V]);');
          salida.Add('  Result := StringReplace(Result, ' + QuotedStr(',') + ', ' + QuotedStr('.') + ', [rfReplaceAll]);');
          salida.Add('end;');
        end;
      end;

      line := original[i];
      lowerTrim := LowerCase(Trim(line));
      stmtsLinea := '';
      if not EsEstructural(lowerTrim) then
      begin
        for j := 0 to Trazas.Count - 1 do
        begin
          t := TTrazapunto(Trazas[j]);
          if (not t.Activa) or (t.Linea <> i + 1) then Continue;

          nivelStr := NombreNivel(Sistema.Nivel);
          procName := '';
          procLine := BuscarProcLine(t.Linea);
          if (procLine >= 0) and Sistema.IncluirProc then
            procName := NombreProc(original[procLine]);

          textoTraza := Sistema.Texto;

          prefixExpr := QuotedStr('[' + nivelStr + '] ');
          if Sistema.IncluirFechaHora then
            prefixExpr := prefixExpr + ' + FormatDateTime(' + QuotedStr('dd/mm/yyyy hh:nn:ss') + ', Now) + ' + QuotedStr(' - ' + IntToStr(t.Linea))
          else
            prefixExpr := prefixExpr + ' + ' + QuotedStr(IntToStr(t.Linea));
          if (Sistema.IncluirProc) and (procName <> '') then
            prefixExpr := prefixExpr + ' + ' + QuotedStr(' - ' + procName);
          if textoTraza <> '' then
            prefixExpr := prefixExpr + ' + ' + QuotedStr(' - ' + textoTraza);

          SplitVars(Sistema.Variable, vars);
          args := prefixExpr;
          nvars := vars.Count;
          if nvars > 0 then
          begin
            if textoTraza <> '' then
            begin
              if textoTraza[Length(textoTraza)] = ':' then
                args := args + ', ' + QuotedStr(' ')
              else if textoTraza[Length(textoTraza)] <> ' ' then
                args := args + ', ' + QuotedStr(': ');
            end;
            if nvars = 1 then
              args := args + ', ' + '__dt_Fmt(' + vars[0] + ')'
            else
              for q := 0 to nvars - 1 do
              begin
                if q > 0 then args := args + ', ' + QuotedStr(' | ');
                args := args + ', ' + QuotedStr(vars[q] + '=') + ', ' + '__dt_Fmt(' + vars[q] + ')';
              end;
          end;

          forVar := '';
          forStart := '';
          if (Sistema.Valor > 1) or (Sistema.Nivel = ntError) or (Sistema.Nivel = ntCritico) then
            BuscarFor(t.Linea, forVar, forStart);

          if (Sistema.Nivel = ntError) or (Sistema.Nivel = ntCritico) then
          begin
            if forVar <> '' then
              args := args + ', ' + QuotedStr(' - For ' + forVar + '=') + ', ' + forVar;
            args := args + ', ' + QuotedStr(' - Excepcion: ') + ', __dt_ExceptionText';
          end;

          cond := '';
          if (Sistema.Valor > 1) and (forVar <> '') then
          begin
            idContador := '__dt_L' + IntToStr(t.Linea) + '_' + IntToStr(j);
            cond := idContador + ' := ' + idContador + ' + 1; if ((' + idContador + ' - 1) mod ' + IntToStr(Sistema.Valor) + ' = 0) then ';
          end;
          stmt := cond + 'WriteLn(' + args + ');';
          stmtsLinea := stmtsLinea + stmt + ' ';
        end;
      end;

      if stmtsLinea <> '' then
      begin
        indent := '';
        k := 1;
        while (k <= Length(line)) and (line[k] in [' ', #9]) do
        begin
          indent := indent + line[k];
          Inc(k);
        end;
        if EsCuerpoSimple(i) then
        begin
          baseLine := TrimRight(line);
          tienePuntoYComa := (baseLine <> '') and (baseLine[Length(baseLine)] = ';');
          if tienePuntoYComa then
            baseLine := TrimRight(Copy(baseLine, 1, Length(baseLine) - 1));
          if MapaLineas <> nil then MapaLineas.AddObject(IntToStr(i + 1), TObject(PtrInt(salida.Count + 1)));
          if SiguienteEsElse(i) then
            salida.Add(indent + 'begin ' + stmtsLinea + TrimLeft(baseLine) + ' end')
          else
            salida.Add(indent + 'begin ' + stmtsLinea + TrimLeft(baseLine) + ' end;');
        end
        else
        begin
          salida.Add(indent + stmtsLinea);
          if MapaLineas <> nil then MapaLineas.AddObject(IntToStr(i + 1), TObject(PtrInt(salida.Count + 1)));
          salida.Add(line);
        end;
      end
      else
      begin
        if MapaLineas <> nil then MapaLineas.AddObject(IntToStr(i + 1), TObject(PtrInt(salida.Count + 1)));
        salida.Add(line);
        if (i = mainBegin) and (contadores.Count > 0) then
          for j := 0 to contadores.Count - 1 do
            salida.Add('  ' + contadores[j] + ' := 0;');
      end;
    end;

    Result := salida.Text;
  finally
    vars.Free;
    contadores.Free;
    salida.Free;
    original.Free;
  end;
end;


end.
