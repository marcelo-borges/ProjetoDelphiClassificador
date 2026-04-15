program Nasajon;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  {$IFDEF HASAMIGA}
  athreads,
  {$ENDIF}
  Interfaces,
  Forms, uprincipal, uProcessamentoController, uIBGEService, uMunicipio,
  uStringUtils, uCSVService, uMatchService, uEstatisticaService, opensslsockets;

{$R *.res}

begin
  RequireDerivedFormResource:=True;
  Application.MainFormOnTaskbar:=True;
  Application.Initialize;
  Application.CreateForm(TfrmPrincipal, frmPrincipal);
  Application.Run;
end.

