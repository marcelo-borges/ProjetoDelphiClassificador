unit uCSVService;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, StrUtils, uMunicipio;

type
  TCSVService = class
  public
    function LerArquivoEntrada(const ACaminhoArquivo: string): TLinhaEntradaList;
    procedure GerarArquivoResultado(const ACaminhoArquivo: string;
      AResultados: TResultadoMunicipioList);
    function StatusParaTexto(AStatus: TStatusResultado): string;
  end;

implementation

function TCSVService.LerArquivoEntrada(const ACaminhoArquivo: string): TLinhaEntradaList;
var
  Linhas: TStringList;
  I: Integer;
  Linha: string;
  Partes: TStringArray;
  Item: TLinhaEntrada;
begin
  Result := TLinhaEntradaList.Create(True);

  Linhas := TStringList.Create;
  try
    Linhas.LoadFromFile(ACaminhoArquivo);

    for I := 1 to Linhas.Count - 1 do
    begin
      Linha := Trim(Linhas[I]);
      if Linha = '' then
        Continue;

      Partes := SplitString(Linha, ',');
      if Length(Partes) < 2 then
        Continue;

      Item := TLinhaEntrada.Create;
      Item.Municipio := Trim(Partes[0]);
      Item.Populacao := StrToInt64Def(Trim(Partes[1]), 0);

      Result.Add(Item);
    end;
  finally
    Linhas.Free;
  end;
end;

procedure TCSVService.GerarArquivoResultado(const ACaminhoArquivo: string;
  AResultados: TResultadoMunicipioList);
var
  Arquivo: TextFile;
  I: Integer;
  Item: TResultadoMunicipio;
begin
  AssignFile(Arquivo, ACaminhoArquivo);
  Rewrite(Arquivo);
  try
    Writeln(Arquivo, 'municipio_input,populacao_input,municipio_ibge,uf,regiao,id_ibge,status');

    for I := 0 to AResultados.Count - 1 do
    begin
      Item := AResultados[I];

      Writeln(Arquivo,
        Item.MunicipioInput + ',' +
        IntToStr(Item.PopulacaoInput) + ',' +
        Item.MunicipioIBGE + ',' +
        Item.UF + ',' +
        Item.Regiao + ',' +
        IntToStr(Item.IdIBGE) + ',' +
        StatusParaTexto(Item.Status)
      );
    end;
  finally
    CloseFile(Arquivo);
  end;
end;

function TCSVService.StatusParaTexto(AStatus: TStatusResultado): string;
begin
  case AStatus of
    srOK: Result := 'OK';
    srNaoEncontrado: Result := 'NAO_ENCONTRADO';
    srErroAPI: Result := 'ERRO_API';
    srAmbiguo: Result := 'AMBIGUO';
  else
    Result := 'NAO_ENCONTRADO';
  end;
end;

end.
