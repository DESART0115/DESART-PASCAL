unit UFormTools;
{ Herramientas del disenador de formularios.
  Reciben la hoja como parametro para no depender de la ventana principal. }
{$mode delphi}{$H+}{$CODEPAGE UTF8}

interface

uses
  Classes, SysUtils, Types, UWidgets;

{ Ejecuta una herramienta de formulario por indice.
  Devuelve True si la operacion se ha realizado.
  Mensaje recibe el texto de estado o el aviso pendiente.
  El indice 20 (TabOrder) lo gestiona la ventana principal. }
function EjecutarFormTool(Hoja: THojaDiseno; Idx: Integer;
  out Mensaje: string): Boolean;

implementation

function EjecutarFormTool(Hoja: THojaDiseno; Idx: Integer;
  out Mensaje: string): Boolean;
var
  c: TDesComp;
  sel, fw, fh, w, h, i, j, n, k, x, y, gap, totalW, totalH, refW, refH,
    minL, maxR, minT, maxB, tmp: Integer;
  idxs: array of Integer;
  horizontal: Boolean;
  anyUnlocked: Boolean;

  function AnchoDe(ix: Integer): Integer;
  begin
    Result := Hoja.Comps[ix].R.Right - Hoja.Comps[ix].R.Left;
  end;

  function AltoDe(ix: Integer): Integer;
  begin
    Result := Hoja.Comps[ix].R.Bottom - Hoja.Comps[ix].R.Top;
  end;

  procedure Poner(ix, l, t, an, al: Integer);
  var
    cc: TDesComp;
  begin
    cc := Hoja.Comps[ix];
    cc.R := Rect(l, t, l + an, t + al);
    Hoja.Comps[ix] := cc;
    Hoja.SincronizarControl(ix);
  end;

begin
  Result := False;
  Mensaje := '';
  if Hoja = nil then Exit;

  { pendientes }
  if (Idx >= 21) and (Idx <= 23) then
  begin
    if Idx = 21 then Mensaje := 'Orden de creacion: pendiente'
    else if Idx = 22 then Mensaje := 'Opciones de rejilla: pendiente'
    else Mensaje := 'Alinear: pendiente';
    Exit;
  end;

  { TabOrder lo resuelve la ventana principal }
  if Idx = 20 then Exit;

  { Alinear la seleccion entre si }
  if (Hoja.SelCount > 1) and (Idx >= 0) and (Idx <= 16) then
  begin
    n := Hoja.SelCount;
    SetLength(idxs, n);
    for i := 0 to n - 1 do idxs[i] := Hoja.SelIndex(i);
    fw := Hoja.FormRect.Right - Hoja.FormRect.Left;
    fh := Hoja.FormRect.Bottom - Hoja.FormRect.Top;
    minL := Hoja.Comps[idxs[0]].R.Left;
    maxR := Hoja.Comps[idxs[0]].R.Right;
    minT := Hoja.Comps[idxs[0]].R.Top;
    maxB := Hoja.Comps[idxs[0]].R.Bottom;
    for i := 1 to n - 1 do
    begin
      if Hoja.Comps[idxs[i]].R.Left < minL then minL := Hoja.Comps[idxs[i]].R.Left;
      if Hoja.Comps[idxs[i]].R.Right > maxR then maxR := Hoja.Comps[idxs[i]].R.Right;
      if Hoja.Comps[idxs[i]].R.Top < minT then minT := Hoja.Comps[idxs[i]].R.Top;
      if Hoja.Comps[idxs[i]].R.Bottom > maxB then maxB := Hoja.Comps[idxs[i]].R.Bottom;
    end;
    for i := 0 to n - 1 do
    begin
      w := AnchoDe(idxs[i]);
      h := AltoDe(idxs[i]);
      case Idx of
        0: Poner(idxs[i], minL, Hoja.Comps[idxs[i]].R.Top, w, h);
        1: Poner(idxs[i], ((minL + maxR) div 2) - (w div 2),
                 Hoja.Comps[idxs[i]].R.Top, w, h);
        2: Poner(idxs[i], maxR - w, Hoja.Comps[idxs[i]].R.Top, w, h);
        3: Poner(idxs[i], Hoja.Comps[idxs[i]].R.Left, minT, w, h);
        4: Poner(idxs[i], Hoja.Comps[idxs[i]].R.Left,
                 ((minT + maxB) div 2) - (h div 2), w, h);
        5: Poner(idxs[i], Hoja.Comps[idxs[i]].R.Left, maxB - h, w, h);
        15: Poner(idxs[i], (fw - w) div 2, Hoja.Comps[idxs[i]].R.Top, w, h);
        16: Poner(idxs[i], Hoja.Comps[idxs[i]].R.Left,
                  ((fh - 22) - h) div 2, w, h);
      end;
    end;
    Result := True;
    Exit;
  end;

  { Operaciones con seleccion multiple: tamano, distribucion, espaciado }
  if (Idx >= 6) and (Idx <= 14) then
  begin
    n := Hoja.SelCount;
    if n < 2 then
    begin
      Mensaje := 'Selecciona al menos dos componentes (Ctrl o Shift)';
      Exit;
    end;
    SetLength(idxs, n);
    for i := 0 to n - 1 do idxs[i] := Hoja.SelIndex(i);

    horizontal := True;
    if Idx = 10 then horizontal := False;
    if (Idx = 11) or (Idx = 12) or (Idx = 13) or (Idx = 14) then
    begin
      minL := Hoja.Comps[idxs[0]].R.Left;
      maxR := Hoja.Comps[idxs[0]].R.Right;
      minT := Hoja.Comps[idxs[0]].R.Top;
      maxB := Hoja.Comps[idxs[0]].R.Bottom;
      for i := 1 to n - 1 do
      begin
        if Hoja.Comps[idxs[i]].R.Left < minL then minL := Hoja.Comps[idxs[i]].R.Left;
        if Hoja.Comps[idxs[i]].R.Right > maxR then maxR := Hoja.Comps[idxs[i]].R.Right;
        if Hoja.Comps[idxs[i]].R.Top < minT then minT := Hoja.Comps[idxs[i]].R.Top;
        if Hoja.Comps[idxs[i]].R.Bottom > maxB then maxB := Hoja.Comps[idxs[i]].R.Bottom;
      end;
      horizontal := (maxR - minL) >= (maxB - minT);
    end;

    for i := 0 to n - 2 do
      for j := 0 to n - 2 - i do
        if horizontal then
        begin
          if Hoja.Comps[idxs[j]].R.Left > Hoja.Comps[idxs[j + 1]].R.Left then
          begin tmp := idxs[j]; idxs[j] := idxs[j + 1]; idxs[j + 1] := tmp; end;
        end
        else
        begin
          if Hoja.Comps[idxs[j]].R.Top > Hoja.Comps[idxs[j + 1]].R.Top then
          begin tmp := idxs[j]; idxs[j] := idxs[j + 1]; idxs[j + 1] := tmp; end;
        end;

    case Idx of
      6: begin
        refW := AnchoDe(idxs[n - 1]);
        for i := 0 to n - 1 do
          Poner(idxs[i], Hoja.Comps[idxs[i]].R.Left,
            Hoja.Comps[idxs[i]].R.Top, refW, AltoDe(idxs[i]));
      end;
      7: begin
        refH := AltoDe(idxs[n - 1]);
        for i := 0 to n - 1 do
          Poner(idxs[i], Hoja.Comps[idxs[i]].R.Left,
            Hoja.Comps[idxs[i]].R.Top, AnchoDe(idxs[i]), refH);
      end;
      8: begin
        refW := AnchoDe(idxs[n - 1]);
        refH := AltoDe(idxs[n - 1]);
        for i := 0 to n - 1 do
          Poner(idxs[i], Hoja.Comps[idxs[i]].R.Left,
            Hoja.Comps[idxs[i]].R.Top, refW, refH);
      end;
      9, 10, 11, 14: begin
        if horizontal then
        begin
          minL := Hoja.Comps[idxs[0]].R.Left;
          totalW := 0;
          for i := 0 to n - 1 do Inc(totalW, AnchoDe(idxs[i]));
          if Idx = 14 then gap := 0
          else gap := (Hoja.Comps[idxs[n - 1]].R.Right - minL - totalW) div (n - 1);
          x := minL;
          for i := 0 to n - 1 do
          begin
            Poner(idxs[i], x, Hoja.Comps[idxs[i]].R.Top,
              AnchoDe(idxs[i]), AltoDe(idxs[i]));
            x := x + AnchoDe(idxs[i]) + gap;
          end;
        end
        else
        begin
          minT := Hoja.Comps[idxs[0]].R.Top;
          totalH := 0;
          for i := 0 to n - 1 do Inc(totalH, AltoDe(idxs[i]));
          if Idx = 14 then gap := 0
          else gap := (Hoja.Comps[idxs[n - 1]].R.Bottom - minT - totalH) div (n - 1);
          y := minT;
          for i := 0 to n - 1 do
          begin
            Poner(idxs[i], Hoja.Comps[idxs[i]].R.Left, y,
              AnchoDe(idxs[i]), AltoDe(idxs[i]));
            y := y + AltoDe(idxs[i]) + gap;
          end;
        end;
      end;
      12, 13: begin
        k := 4;
        if Idx = 13 then k := -4;
        for i := 1 to n - 1 do
          if horizontal then
          begin
            x := Hoja.Comps[idxs[i]].R.Left + k * i;
            if x < 0 then x := 0;
            Poner(idxs[i], x, Hoja.Comps[idxs[i]].R.Top,
              AnchoDe(idxs[i]), AltoDe(idxs[i]));
          end
          else
          begin
            y := Hoja.Comps[idxs[i]].R.Top + k * i;
            if y < 0 then y := 0;
            Poner(idxs[i], Hoja.Comps[idxs[i]].R.Left, y,
              AnchoDe(idxs[i]), AltoDe(idxs[i]));
          end;
      end;
    end;
    Result := True;
    Exit;
  end;

  { Una sola seleccion }
  if Hoja.SelComp < 0 then
  begin
    Mensaje := 'Selecciona un componente en el formulario';
    Exit;
  end;
  sel := Hoja.SelComp;
  c := Hoja.Comps[sel];
  fw := Hoja.FormRect.Right - Hoja.FormRect.Left;
  fh := Hoja.FormRect.Bottom - Hoja.FormRect.Top;
  w := c.R.Right - c.R.Left;
  h := c.R.Bottom - c.R.Top;
  case Idx of
    0: begin c.R.Left := 0; c.R.Right := w; end;
    1: begin c.R.Left := (fw - w) div 2; c.R.Right := c.R.Left + w; end;
    2: begin c.R.Right := fw; c.R.Left := fw - w; end;
    3: begin c.R.Top := 0; c.R.Bottom := h; end;
    4: begin c.R.Top := ((fh - 22) - h) div 2; c.R.Bottom := c.R.Top + h; end;
    5: begin c.R.Bottom := fh - 22; c.R.Top := fh - 22 - h; end;
    15: begin c.R.Left := (fw - w) div 2; c.R.Right := c.R.Left + w; end;
    16: begin c.R.Top := ((fh - 22) - h) div 2; c.R.Bottom := c.R.Top + h; end;
    17: begin
      Hoja.Comps[sel] := c;
      Hoja.TraerAlFrente;
      Result := True;
      Exit;
    end;
    18: begin
      Hoja.Comps[sel] := c;
      Hoja.EnviarAlFondo;
      Result := True;
      Exit;
    end;
    19: begin
      if Hoja.SelCount > 1 then
      begin
        n := Hoja.SelCount;
        anyUnlocked := False;
        for i := 0 to n - 1 do
          if not Hoja.Comps[Hoja.SelIndex(i)].Locked then
            anyUnlocked := True;
        for i := 0 to n - 1 do
        begin
          j := Hoja.SelIndex(i);
          c := Hoja.Comps[j];
          c.Locked := anyUnlocked;
          Hoja.Comps[j] := c;
        end;
      end
      else
      begin
        c.Locked := not c.Locked;
        Hoja.Comps[sel] := c;
      end;
      if anyUnlocked then Mensaje := 'Componentes bloqueados'
      else Mensaje := 'Componentes desbloqueados';
      Result := True;
      Exit;
    end;
  else
    Mensaje := 'Esta herramienta necesita seleccion multiple (pendiente)';
    Exit;
  end;
  Hoja.Comps[sel] := c;
  if c.Control <> nil then
    c.Control.SetBounds(c.R.Left, c.R.Top, c.R.Right - c.R.Left,
      c.R.Bottom - c.R.Top);
  Result := True;
end;

end.
