unit uMatchService;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Math, Generics.Collections, uMunicipio, uStringUtils;

type
  TMatchService = class
  private
    function DistanciaLevenshtein(const ATexto1, ATexto2: string): Integer;
    function Similaridade(const ATexto1, ATexto2: string): Double;
    function EscolherCandidatoExato(ALista: specialize TObjectList<TMunicipio>): TMunicipio;
  public
    function EncontrarMelhorMunicipio(const ANomeMunicipio: string;
      AMunicipios: specialize TObjectList<TMunicipio>): TMunicipio;
  end;

implementation

function TMatchService.DistanciaLevenshtein(const ATexto1, ATexto2: string): Integer;
var
  I, J, Custo: Integer;
  Matriz: array of array of Integer;
begin
  SetLength(Matriz, Length(ATexto1) + 1, Length(ATexto2) + 1);

  for I := 0 to Length(ATexto1) do
    Matriz[I][0] := I;

  for J := 0 to Length(ATexto2) do
    Matriz[0][J] := J;

  for I := 1 to Length(ATexto1) do
  begin
    for J := 1 to Length(ATexto2) do
    begin
      if ATexto1[I] = ATexto2[J] then
        Custo := 0
      else
        Custo := 1;

      Matriz[I][J] := Min(
        Min(Matriz[I - 1][J] + 1, Matriz[I][J - 1] + 1),
        Matriz[I - 1][J - 1] + Custo
      );
    end;
  end;

  Result := Matriz[Length(ATexto1)][Length(ATexto2)];
end;

function TMatchService.Similaridade(const ATexto1, ATexto2: string): Double;
var
  Distancia: Integer;
  TamanhoMaximo: Integer;
begin
  Distancia := DistanciaLevenshtein(ATexto1, ATexto2);
  TamanhoMaximo := Max(Length(ATexto1), Length(ATexto2));

  if TamanhoMaximo = 0 then
    Exit(1);

  Result := 1 - (Distancia / TamanhoMaximo);
end;

function TMatchService.EscolherCandidatoExato(
  ALista: specialize TObjectList<TMunicipio>
): TMunicipio;
var
  M: TMunicipio;
begin
  Result := nil;

  if (ALista = nil) or (ALista.Count = 0) then
    Exit;

  if ALista.Count = 1 then
    Exit(ALista[0]);

  for M in ALista do
    if UpperCase(M.UF) = 'SP' then
      Exit(M);

  Result := ALista[0];
end;

function TMatchService.EncontrarMelhorMunicipio(const ANomeMunicipio: string;
  AMunicipios: specialize TObjectList<TMunicipio>): TMunicipio;
var
  NomeNormalizado: string;
  I: Integer;
  MunicipioAtual: TMunicipio;
  MelhorSimilaridade: Double;
  SimilaridadeAtual: Double;
  CandidatosExatos: specialize TObjectList<TMunicipio>;
  CandidatosAproximados: specialize TObjectList<TMunicipio>;
begin
  Result := nil;
  NomeNormalizado := TStringUtils.NormalizarTexto(ANomeMunicipio);

  CandidatosExatos := specialize TObjectList<TMunicipio>.Create(False);
  try
    for I := 0 to AMunicipios.Count - 1 do
    begin
      MunicipioAtual := AMunicipios[I];
      if MunicipioAtual.NomeNormalizado = NomeNormalizado then
        CandidatosExatos.Add(MunicipioAtual);
    end;

    if CandidatosExatos.Count > 0 then
      Exit(EscolherCandidatoExato(CandidatosExatos));
  finally
    CandidatosExatos.Free;
  end;

  MelhorSimilaridade := 0;
  CandidatosAproximados := specialize TObjectList<TMunicipio>.Create(False);
  try
    for I := 0 to AMunicipios.Count - 1 do
    begin
      MunicipioAtual := AMunicipios[I];
      SimilaridadeAtual := Similaridade(NomeNormalizado, MunicipioAtual.NomeNormalizado);

      if SimilaridadeAtual > MelhorSimilaridade then
      begin
        MelhorSimilaridade := SimilaridadeAtual;
        CandidatosAproximados.Clear;
        CandidatosAproximados.Add(MunicipioAtual);
      end
      else if Abs(SimilaridadeAtual - MelhorSimilaridade) < 0.00001 then
      begin
        CandidatosAproximados.Add(MunicipioAtual);
      end;
    end;

    if (MelhorSimilaridade >= 0.85) and (CandidatosAproximados.Count > 0) then
      Result := EscolherCandidatoExato(CandidatosAproximados);
  finally
    CandidatosAproximados.Free;
  end;
end;

end.
