unit uEstatisticaService;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, fpjson, uMunicipio;

type
  TEstatisticaService = class
  public
    function CalcularEstatisticas(AResultados: TResultadoMunicipioList): TEstatisticas;
    function MontarJsonEstatisticas(AEstatisticas: TEstatisticas): string;
  end;

implementation

function TEstatisticaService.CalcularEstatisticas(
  AResultados: TResultadoMunicipioList): TEstatisticas;
var
  I: Integer;
  Item: TResultadoMunicipio;
  SomaNorte, SomaNordeste, SomaCentroOeste, SomaSudeste, SomaSul: Int64;
  QtdNorte, QtdNordeste, QtdCentroOeste, QtdSudeste, QtdSul: Integer;
begin
  Result := TEstatisticas.Create;

  SomaNorte := 0;
  SomaNordeste := 0;
  SomaCentroOeste := 0;
  SomaSudeste := 0;
  SomaSul := 0;

  QtdNorte := 0;
  QtdNordeste := 0;
  QtdCentroOeste := 0;
  QtdSudeste := 0;
  QtdSul := 0;

  Result.TotalMunicipios := AResultados.Count;

  for I := 0 to AResultados.Count - 1 do
  begin
    Item := AResultados[I];

    case Item.Status of
      srOK:
      begin
        Result.TotalOK := Result.TotalOK + 1;
        Result.PopTotalOK := Result.PopTotalOK + Item.PopulacaoInput;

        if SameText(Item.Regiao, 'Norte') then
        begin
          SomaNorte := SomaNorte + Item.PopulacaoInput;
          Inc(QtdNorte);
        end
        else if SameText(Item.Regiao, 'Nordeste') then
        begin
          SomaNordeste := SomaNordeste + Item.PopulacaoInput;
          QtdNorte := QtdNorte + 1;
        end
        else if SameText(Item.Regiao, 'Centro-Oeste') then
        begin
          SomaCentroOeste := SomaCentroOeste + Item.PopulacaoInput;
          QtdNordeste := QtdNordeste + 1;
        end
        else if SameText(Item.Regiao, 'Sudeste') then
        begin
          SomaSudeste := SomaSudeste + Item.PopulacaoInput;
          QtdSudeste := QtdSudeste + 1;
        end
        else if SameText(Item.Regiao, 'Sul') then
        begin
          SomaSul := SomaSul + Item.PopulacaoInput;
          QtdSul := QtdSul + 1;
        end;
      end;

      srNaoEncontrado: Result.TotalNaoEncontrado := Result.TotalNaoEncontrado + 1;
      srErroAPI: Result.TotalErroAPI := Result.TotalErroAPI + 1;
      srAmbiguo: Result.TotalNaoEncontrado := Result.TotalNaoEncontrado + 1;
    end;
  end;

  if QtdNorte > 0 then
    Result.MediaNorte := SomaNorte / QtdNorte;

  if QtdNordeste > 0 then
    Result.MediaNordeste := SomaNordeste / QtdNordeste;

  if QtdCentroOeste > 0 then
    Result.MediaCentroOeste := SomaCentroOeste / QtdCentroOeste;

  if QtdSudeste > 0 then
    Result.MediaSudeste := SomaSudeste / QtdSudeste;

  if QtdSul > 0 then
    Result.MediaSul := SomaSul / QtdSul;
end;

function TEstatisticaService.MontarJsonEstatisticas(
  AEstatisticas: TEstatisticas): string;
var
  JsonPrincipal: TJSONObject;
  JsonStats: TJSONObject;
  JsonMedias: TJSONObject;
begin
  JsonPrincipal := TJSONObject.Create;
  try
    JsonStats := TJSONObject.Create;
    JsonMedias := TJSONObject.Create;

    JsonMedias.Add('Norte', AEstatisticas.MediaNorte);
    JsonMedias.Add('Nordeste', AEstatisticas.MediaNordeste);
    JsonMedias.Add('Centro-Oeste', AEstatisticas.MediaCentroOeste);
    JsonMedias.Add('Sudeste', AEstatisticas.MediaSudeste);
    JsonMedias.Add('Sul', AEstatisticas.MediaSul);
    JsonStats.Add('total_municipios', AEstatisticas.TotalMunicipios);
    JsonStats.Add('total_ok', AEstatisticas.TotalOK);
    JsonStats.Add('total_nao_encontrado', AEstatisticas.TotalNaoEncontrado);
    JsonStats.Add('total_erro_api', AEstatisticas.TotalErroAPI);
    JsonStats.Add('pop_total_ok', AEstatisticas.PopTotalOK);
    JsonStats.Add('medias_por_regiao', JsonMedias);

    JsonPrincipal.Add('stats', JsonStats);

    Result := JsonPrincipal.AsJSON;
  finally
    JsonPrincipal.Free;
  end;
end;

end.
