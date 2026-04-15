unit uIBGEService;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fphttpclient, fpjson, jsonparser,
  uMunicipio, uStringUtils;

type
  TIBGEService = class;

  TThreadCargaIBGE = class(TThread)
  private
    FServico: TIBGEService;
  protected
    procedure Execute; override;
  public
    constructor Create(AServico: TIBGEService);
  end;

  TIBGEService = class
  private
    FListaMunicipios: TMunicipioList;
    FStatusCarga: TStatusCargaIBGE;
    FMensagemErro: string;
    procedure CarregarMunicipiosInterno;
  public
    constructor Create;
    destructor Destroy; override;

    procedure IniciarCargaEmSegundoPlano;
    function BuscarMunicipioPorNome(const ANome: string): TMunicipio;

    property ListaMunicipios: TMunicipioList read FListaMunicipios;
    property StatusCarga: TStatusCargaIBGE read FStatusCarga;
    property MensagemErro: string read FMensagemErro;
  end;

implementation

uses
  uMatchService;

constructor TThreadCargaIBGE.Create(AServico: TIBGEService);
begin
  inherited Create(True);
  FreeOnTerminate := True;
  FServico := AServico;
end;

procedure TThreadCargaIBGE.Execute;
begin
  FServico.CarregarMunicipiosInterno;
end;

constructor TIBGEService.Create;
begin
  inherited Create;
  FListaMunicipios := TMunicipioList.Create(True);
  FStatusCarga := scNaoIniciado;
  FMensagemErro := '';
end;

destructor TIBGEService.Destroy;
begin
  FListaMunicipios.Free;
  inherited Destroy;
end;

procedure TIBGEService.IniciarCargaEmSegundoPlano;
var
  ThreadCarga: TThreadCargaIBGE;
begin
  if FStatusCarga = scCarregando then
    Exit;

  FStatusCarga := scCarregando;
  FMensagemErro := '';

  ThreadCarga := TThreadCargaIBGE.Create(Self);
  ThreadCarga.Start;
end;

procedure TIBGEService.CarregarMunicipiosInterno;
var
  ClienteHTTP: TFPHTTPClient;
  Resposta: TStringStream;
  JsonBase: TJSONData;
  JsonArray: TJSONArray;
  Item: TJSONData;
  Municipio: TMunicipio;
  I: Integer;
  DadoId: TJSONData;
  DadoNome: TJSONData;
  DadoUF: TJSONData;
  DadoRegiao: TJSONData;
begin
  try
    FListaMunicipios.Clear;

    ClienteHTTP := TFPHTTPClient.Create(nil);
    Resposta := TStringStream.Create('');
    try
      ClienteHTTP.AllowRedirect := True;
      ClienteHTTP.AddHeader('Content-Type', 'application/json');
      ClienteHTTP.AddHeader('Accept', 'application/json');
      ClienteHTTP.AddHeader('User-Agent', 'Nasajon/1.0');
      ClienteHTTP.Get('https://servicodados.ibge.gov.br/api/v1/localidades/municipios', Resposta);

      JsonBase := GetJSON(Resposta.DataString);
      try
        if not (JsonBase is TJSONArray) then
          raise Exception.Create('A resposta da API do IBGE não é um array JSON.');

        JsonArray := TJSONArray(JsonBase);

        for I := 0 to JsonArray.Count - 1 do
        begin
          Item := JsonArray.Items[I];
          if Item = nil then
            Continue;

          DadoId := Item.FindPath('id');
          DadoNome := Item.FindPath('nome');
          DadoUF := Item.FindPath('microrregiao.mesorregiao.UF.sigla');
          DadoRegiao := Item.FindPath('microrregiao.mesorregiao.UF.regiao.nome');

          if (DadoId = nil) or (DadoNome = nil) or (DadoUF = nil) or (DadoRegiao = nil) then
            Continue;

          Municipio := TMunicipio.Create;
          Municipio.IdIBGE := DadoId.AsInteger;
          Municipio.Nome := DadoNome.AsString;
          Municipio.NomeNormalizado := TStringUtils.NormalizarTexto(Municipio.Nome);
          Municipio.UF := DadoUF.AsString;
          Municipio.Regiao := DadoRegiao.AsString;

          FListaMunicipios.Add(Municipio);
        end;
      finally
        JsonBase.Free;
      end;

      FStatusCarga := scCarregado;
    finally
      Resposta.Free;
      ClienteHTTP.Free;
    end;
  except
    on E: Exception do
    begin
      FMensagemErro := E.ClassName + ' - ' + E.Message;
      FStatusCarga := scErro;
    end;
  end;
end;

function TIBGEService.BuscarMunicipioPorNome(const ANome: string): TMunicipio;
var
  MatchService: TMatchService;
begin
  Result := nil;

  if FStatusCarga <> scCarregado then
    Exit;

  MatchService := TMatchService.Create;
  try
    Result := MatchService.EncontrarMelhorMunicipio(ANome, FListaMunicipios);
  finally
    MatchService.Free;
  end;
end;

end.
