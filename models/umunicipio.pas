unit uMunicipio;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, fgl, Generics.Collections;

type
  TStatusCargaIBGE = (scNaoIniciado, scCarregando, scCarregado, scErro);
  TStatusResultado = (srOK, srNaoEncontrado, srErroAPI, srAmbiguo);

  TMunicipio = class
  private
    FIdIBGE: Integer;
    FNome: string;
    FNomeNormalizado: string;
    FRegiao: string;
    FUF: string;
    procedure SetIdIBGE(AValue: Integer);
    procedure SetNome(AValue: string);
    procedure SetNomeNormalizado(AValue: string);
    procedure SetRegiao(AValue: string);
    procedure SetUF(AValue: string);
  public
    property Nome: string read FNome write SetNome;
    property NomeNormalizado: string read FNomeNormalizado write SetNomeNormalizado;
    property UF: string read FUF write SetUF;
    property Regiao: string read FRegiao write SetRegiao;
    property IdIBGE: Integer read FIdIBGE write SetIdIBGE;
  end;

  { TLinhaEntrada }

  TLinhaEntrada = class
   private
     FMunicipio: string;
     FPopulacao: Integer;
     procedure SetMunicipio(AValue: string);
     procedure SetPopulacao(AValue: Integer);
   public
     property Municipio: string read FMunicipio write SetMunicipio;
     property Populacao: Integer read FPopulacao write SetPopulacao;
   end;

   { TResultadoMunicipio }

   TResultadoMunicipio = class
   private
     FMunicipioInput: string;
     FPopulacaoInput: Integer;
     FMunicipioIBGE: string;
     FUF: string;
     FRegiao: string;
     FIdIBGE: Integer;
     FStatus: TStatusResultado;
     procedure SetIdIBGE(AValue: Integer);
     procedure SetMunicipioIBGE(AValue: string);
     procedure SetMunicipioInput(AValue: string);
     procedure SetPopulacaoInput(AValue: Integer);
     procedure SetRegiao(AValue: string);
     procedure SetStatus(AValue: TStatusResultado);
     procedure SetUF(AValue: string);
   public
     property MunicipioInput: string read FMunicipioInput write SetMunicipioInput;
     property PopulacaoInput: Integer read FPopulacaoInput write SetPopulacaoInput;
     property MunicipioIBGE: string read FMunicipioIBGE write SetMunicipioIBGE;
     property UF: string read FUF write SetUF;
     property Regiao: string read FRegiao write SetRegiao;
     property IdIBGE: Integer read FIdIBGE write SetIdIBGE;
     property Status: TStatusResultado read FStatus write SetStatus;
   end;

   TEstatisticas = class
   private
     FTotalMunicipios: Integer;
     FTotalOK: Integer;
     FTotalNaoEncontrado: Integer;
     FTotalErroAPI: Integer;
     FPopTotalOK: Integer;
     FMediaNorte: Double;
     FMediaNordeste: Double;
     FMediaCentroOeste: Double;
     FMediaSudeste: Double;
     FMediaSul: Double;
     procedure SetMediaCentroOeste(AValue: Double);
     procedure SetMediaNordeste(AValue: Double);
     procedure SetMediaNorte(AValue: Double);
     procedure SetMediaSudeste(AValue: Double);
     procedure SetMediaSul(AValue: Double);
     procedure SetPopTotalOK(AValue: Integer);
     procedure SetTotalErroAPI(AValue: Integer);
     procedure SetTotalMunicipios(AValue: Integer);
     procedure SetTotalNaoEncontrado(AValue: Integer);
     procedure SetTotalOK(AValue: Integer);
   public
     property TotalMunicipios: Integer read FTotalMunicipios write SetTotalMunicipios;
     property TotalOK: Integer read FTotalOK write SetTotalOK;
     property TotalNaoEncontrado: Integer read FTotalNaoEncontrado write SetTotalNaoEncontrado;
     property TotalErroAPI: Integer read FTotalErroAPI write SetTotalErroAPI;
     property PopTotalOK: Integer read FPopTotalOK write SetPopTotalOK;
     property MediaNorte: Double read FMediaNorte write SetMediaNorte;
     property MediaNordeste: Double read FMediaNordeste write SetMediaNordeste;
     property MediaCentroOeste: Double read FMediaCentroOeste write SetMediaCentroOeste;
     property MediaSudeste: Double read FMediaSudeste write SetMediaSudeste;
     property MediaSul: Double read FMediaSul write SetMediaSul;
   end;

   TMunicipioList =  class(specialize TObjectList<TMunicipio>);
   TLinhaEntradaList = class(specialize TObjectList<TLinhaEntrada>);
   TResultadoMunicipioList = class(specialize TObjectList<TResultadoMunicipio>);

implementation

{ TMunicipio }

procedure TMunicipio.SetNome(AValue: string);
begin
  FNome := AValue;
end;

procedure TMunicipio.SetIdIBGE(AValue: Integer);
begin
  FIdIBGE := AValue;
end;

procedure TMunicipio.SetNomeNormalizado(AValue: string);
begin
  FNomeNormalizado := AValue;
end;

procedure TMunicipio.SetRegiao(AValue: string);
begin
  FRegiao := AValue;
end;

procedure TMunicipio.SetUF(AValue: string);
begin
  FUF := AValue;
end;

{ TLinhaEntrada }

procedure TLinhaEntrada.SetMunicipio(AValue: string);
begin
  FMunicipio := AValue;
end;

procedure TLinhaEntrada.SetPopulacao(AValue: Integer);
begin
  FPopulacao := AValue;
end;

{ TResultadoMunicipio }

procedure TResultadoMunicipio.SetIdIBGE(AValue: Integer);
begin
  FIdIBGE := AValue;
end;

procedure TResultadoMunicipio.SetMunicipioIBGE(AValue: string);
begin
  FMunicipioIBGE := AValue;
end;

procedure TResultadoMunicipio.SetMunicipioInput(AValue: string);
begin
  FMunicipioInput := AValue;
end;

procedure TResultadoMunicipio.SetPopulacaoInput(AValue: Integer);
begin
  FPopulacaoInput := AValue;
end;

procedure TResultadoMunicipio.SetRegiao(AValue: string);
begin
  FRegiao := AValue;
end;

procedure TResultadoMunicipio.SetStatus(AValue: TStatusResultado);
begin
  FStatus := AValue;
end;

procedure TResultadoMunicipio.SetUF(AValue: string);
begin
  FUF := AValue;
end;

{ TEstatisticas }

procedure TEstatisticas.SetMediaCentroOeste(AValue: Double);
begin
  FMediaCentroOeste := AValue;
end;

procedure TEstatisticas.SetMediaNordeste(AValue: Double);
begin
  FMediaNordeste := AValue;
end;

procedure TEstatisticas.SetMediaNorte(AValue: Double);
begin
  FMediaNorte := AValue;
end;

procedure TEstatisticas.SetMediaSudeste(AValue: Double);
begin
  FMediaSudeste := AValue;
end;

procedure TEstatisticas.SetMediaSul(AValue: Double);
begin
  if FMediaSul=AValue then Exit;
  FMediaSul:=AValue;
end;

procedure TEstatisticas.SetPopTotalOK(AValue: Integer);
begin
  FPopTotalOK := AValue;
end;

procedure TEstatisticas.SetTotalErroAPI(AValue: Integer);
begin
  FTotalErroAPI := AValue;
end;

procedure TEstatisticas.SetTotalMunicipios(AValue: Integer);
begin
  FTotalMunicipios := AValue;
end;

procedure TEstatisticas.SetTotalNaoEncontrado(AValue: Integer);
begin
  FTotalNaoEncontrado := AValue;
end;

procedure TEstatisticas.SetTotalOK(AValue: Integer);
begin
  FTotalOK := AValue;
end;

end.

