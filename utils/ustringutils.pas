unit uStringUtils;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TStringUtils = class
  public
    class function RemoverAcentos(const ATexto: string): string;
    class function NormalizarTexto(const ATexto: string): string;
    class function NormalizarRegiao(const ATexto: string): string;
  end;

implementation

class function TStringUtils.RemoverAcentos(const ATexto: string): string;
var
  S: string;
begin
  S := ATexto;

  S := StringReplace(S, 'á', 'a', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'à', 'a', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ã', 'a', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'â', 'a', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ä', 'a', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'é', 'e', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'è', 'e', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ê', 'e', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ë', 'e', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'í', 'i', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ì', 'i', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'î', 'i', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ï', 'i', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ó', 'o', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ò', 'o', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'õ', 'o', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ô', 'o', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ö', 'o', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ú', 'u', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ù', 'u', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'û', 'u', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ü', 'u', [rfReplaceAll, rfIgnoreCase]);
  S := StringReplace(S, 'ç', 'c', [rfReplaceAll, rfIgnoreCase]);
  Result := S;
end;

class function TStringUtils.NormalizarTexto(const ATexto: string): string;
begin
  Result := Trim(LowerCase(RemoverAcentos(ATexto)));
  while Pos('  ', Result) > 0 do
    Result := StringReplace(Result, '  ', ' ', [rfReplaceAll]);
end;

class function TStringUtils.NormalizarRegiao(const ATexto: string): string;
begin
  Result := Trim(LowerCase(ATexto));
  Result := StringReplace(Result, '-', '-', [rfReplaceAll]);
  Result := StringReplace(Result, '–', '-', [rfReplaceAll]);
  Result := StringReplace(Result, '—', '-', [rfReplaceAll]);
end;

end.
