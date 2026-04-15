unit uProcessamentoController;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils,
  uMunicipio, uIBGEService, uCSVService, uEstatisticaService;

type
  TProcessamentoController = class
  private
    FIBGEService: TIBGEService;
    FCSVService: TCSVService;
    FEstatisticaService: TEstatisticaService;
    FUltimosResultados: TResultadoMunicipioList;
    FUltimasEstatisticas: TEstatisticas;
    FLog: TStringList;

    procedure RegistrarLog(const AMensagem: string);
    function MontarDescricaoMatch(const AEntrada: TLinhaEntrada;
      AMunicipioIBGE: TMunicipio): string;

  public
    constructor Create;
    destructor Destroy; override;

    procedure IniciarCargaIBGE;
    function ProcessarArquivo(const ACaminhoEntrada, ACaminhoSaida: string): Boolean;
    function ObterMensagemStatusIBGE: string;
    function ObterJsonEstatisticas: string;
    function IBGECarregado: Boolean;

    property IBGEService: TIBGEService read FIBGEService;
    property UltimosResultados: TResultadoMunicipioList read FUltimosResultados;
    property UltimasEstatisticas: TEstatisticas read FUltimasEstatisticas;
    property Log: TStringList read FLog;
  end;

implementation

constructor TProcessamentoController.Create;
begin
  inherited Create;
  FIBGEService := TIBGEService.Create;
  FCSVService := TCSVService.Create;
  FEstatisticaService := TEstatisticaService.Create;
  FUltimosResultados := TResultadoMunicipioList.Create(True);
  FUltimasEstatisticas := nil;
  FLog := TStringList.Create;
end;

destructor TProcessamentoController.Destroy;
begin
  FLog.Free;
  FUltimasEstatisticas.Free;
  FUltimosResultados.Free;
  FEstatisticaService.Free;
  FCSVService.Free;
  FIBGEService.Free;
  inherited Destroy;
end;

procedure TProcessamentoController.RegistrarLog(const AMensagem: string);
begin
  FLog.Add(FormatDateTime('hh:nn:ss', Now) + ' - ' + AMensagem);
end;

function TProcessamentoController.MontarDescricaoMatch(
  const AEntrada: TLinhaEntrada; AMunicipioIBGE: TMunicipio): string;
begin
  if Assigned(AMunicipioIBGE) then
  begin
    Result :=
      AEntrada.Municipio + ' -> ' +
      AMunicipioIBGE.Nome + ' / ' +
      AMunicipioIBGE.UF + ' / ' +
      AMunicipioIBGE.Regiao;
  end
  else
  begin
    Result := AEntrada.Municipio + ' -> NAO_ENCONTRADO';
  end;
end;

procedure TProcessamentoController.IniciarCargaIBGE;
begin
  RegistrarLog('Iniciando carga do IBGE.');
  FIBGEService.IniciarCargaEmSegundoPlano;
end;

function TProcessamentoController.IBGECarregado: Boolean;
begin
  Result := FIBGEService.StatusCarga = scCarregado;
end;

function TProcessamentoController.ProcessarArquivo(const ACaminhoEntrada,
  ACaminhoSaida: string): Boolean;
var
  Entradas: TLinhaEntradaList;
  I: Integer;
  Entrada: TLinhaEntrada;
  Resultado: TResultadoMunicipio;
  MunicipioIBGE: TMunicipio;
begin
  Result := False;

  if FIBGEService.StatusCarga <> scCarregado then
  begin
    RegistrarLog('Processamento cancelado: dados do IBGE ainda não carregados.');
    Exit;
  end;

  if not FileExists(ACaminhoEntrada) then
  begin
    RegistrarLog('Arquivo de entrada não encontrado: ' + ACaminhoEntrada);
    Exit;
  end;

  FUltimosResultados.Clear;
  FreeAndNil(FUltimasEstatisticas);

  RegistrarLog('Lendo arquivo de entrada: ' + ACaminhoEntrada);
  Entradas := FCSVService.LerArquivoEntrada(ACaminhoEntrada);

  try
    RegistrarLog('Total de municípios lidos: ' + IntToStr(Entradas.Count));

    for I := 0 to Entradas.Count - 1 do
    begin
      Entrada := Entradas[I];
      Resultado := TResultadoMunicipio.Create;

      Resultado.MunicipioInput := Entrada.Municipio;
      Resultado.PopulacaoInput := Entrada.Populacao;
      Resultado.MunicipioIBGE := '';
      Resultado.UF := '';
      Resultado.Regiao := '';
      Resultado.IdIBGE := 0;
      Resultado.Status := srNaoEncontrado;

      try
        MunicipioIBGE := FIBGEService.BuscarMunicipioPorNome(Entrada.Municipio);

        RegistrarLog(MontarDescricaoMatch(Entrada, MunicipioIBGE));

        if Assigned(MunicipioIBGE) then
        begin
          Resultado.MunicipioIBGE := MunicipioIBGE.Nome;
          Resultado.UF := MunicipioIBGE.UF;
          Resultado.Regiao := MunicipioIBGE.Regiao;
          Resultado.IdIBGE := MunicipioIBGE.IdIBGE;
          Resultado.Status := srOK;
        end
        else
        begin
          Resultado.Status := srNaoEncontrado;
        end;
      except
        on E: Exception do
        begin
          Resultado.Status := srErroAPI;
          RegistrarLog('Erro ao processar "' + Entrada.Municipio + '": ' + E.Message);
        end;
      end;

      FUltimosResultados.Add(Resultado);
    end;

    RegistrarLog('Gerando arquivo de saída: ' + ACaminhoSaida);
    FCSVService.GerarArquivoResultado(ACaminhoSaida, FUltimosResultados);

    RegistrarLog('Calculando estatísticas.');
    FUltimasEstatisticas := FEstatisticaService.CalcularEstatisticas(FUltimosResultados);

    RegistrarLog('Processamento concluído com sucesso.');
    Result := True;
  finally
    Entradas.Free;
  end;
end;

function TProcessamentoController.ObterMensagemStatusIBGE: string;
begin
  case FIBGEService.StatusCarga of
    scNaoIniciado:
      Result := 'IBGE não iniciado';

    scCarregando:
      Result := 'Carregando dados do IBGE...';

    scCarregado:
      Result := 'Dados do IBGE carregados';

    scErro:
      Result := 'Erro ao carregar IBGE: ' + FIBGEService.MensagemErro;
  else
    Result := 'Status desconhecido';
  end;
end;

function TProcessamentoController.ObterJsonEstatisticas: string;
begin
  Result := '';

  if Assigned(FUltimasEstatisticas) then
    Result := FEstatisticaService.MontarJsonEstatisticas(FUltimasEstatisticas);
end;

end.