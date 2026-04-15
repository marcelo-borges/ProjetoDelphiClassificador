unit uPrincipal;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  uProcessamentoController, uMunicipio;

type
  TFrmPrincipal = class(TForm)
    btnProcessar: TButton;
    lblStatusIBGE: TLabel;
    MemoLog: TMemo;
    TimerStatus: TTimer;
    procedure btnProcessarClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure TimerStatusTimer(Sender: TObject);
  private
    FController: TProcessamentoController;
    procedure AdicionarLog(const AMensagem: string);
  public
  end;

var
  FrmPrincipal: TFrmPrincipal;

implementation

{$R *.lfm}

procedure TFrmPrincipal.FormCreate(Sender: TObject);
begin
  FController := TProcessamentoController.Create;
  FController.IniciarCargaIBGE;

  lblStatusIBGE.Caption := 'Carregando dados do IBGE...';
  MemoLog.Clear;
  AdicionarLog('Sistema iniciado.');
  AdicionarLog('Carga do IBGE iniciada em segundo plano.');
end;

procedure TFrmPrincipal.FormDestroy(Sender: TObject);
begin
  FController.Free;
end;

procedure TFrmPrincipal.TimerStatusTimer(Sender: TObject);
begin
  lblStatusIBGE.Caption := FController.ObterMensagemStatusIBGE;
end;

procedure TFrmPrincipal.btnProcessarClick(Sender: TObject);
var
  CaminhoEntrada: string;
  CaminhoSaida: string;
begin
  CaminhoEntrada := ExtractFilePath(Application.ExeName) + 'data/input.csv';
  CaminhoSaida := ExtractFilePath(Application.ExeName) + 'data/resultado.csv';

  if not FController.IBGECarregado then
  begin
    ShowMessage('Os dados do IBGE ainda estão sendo carregados.');
    Exit;
  end;

  if not FileExists(CaminhoEntrada) then
  begin
    ShowMessage('Arquivo input.csv não encontrado.');
    Exit;
  end;

  if FController.ProcessarArquivo(CaminhoEntrada, CaminhoSaida) then
  begin
    MemoLog.Lines.Assign(FController.Log);
    MemoLog.Lines.Add('Estatísticas:');
    MemoLog.Lines.Add(FController.ObterJsonEstatisticas);
    ShowMessage('Processamento concluído.');
  end
  else
  begin
    MemoLog.Lines.Assign(FController.Log);
    ShowMessage('Não foi possível processar o arquivo.');
  end;
end;

procedure TFrmPrincipal.AdicionarLog(const AMensagem: string);
begin
  MemoLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + ' - ' + AMensagem);
end;

end.
