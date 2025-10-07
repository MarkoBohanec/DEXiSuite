// DexiWeights.pas is part of
//
// DEXiLibrary, DEXi Decision Modeling Software Library
//
// Copyright (C) 2025 Marko Bohanec
//
// DEXiLibrary is free software, distributed under terms of the GNU General Public License
// as published by the Free Software Foundation, either version 3 of the License,
// or (at your option) any later version.
//
// ----------
// DexiWeights.pas implements
//   - DexiWeightsTree: Weights calculator in attribute subtee
// ----------

namespace DexiLibrary;

interface

 uses
  DexiUtils,
  RemObjects.Elements.RTL;

type
  DexiWeightType = public enum (Linear, LinNorm, InfGain, GainRatio, GiniGain, ChiSquare);

type
  DexiWeightTree = public class
  private
    fRoot: DexiAttribute;
    fAttributes: DexiAttributeList;
    fLocalWeights: Dictionary<DexiWeightType, FltArray>;
    fGlobalWeights: Dictionary<DexiWeightType, FltArray>;
  protected
    method CalculateLocalWeights(aType: DexiWeightType);
    method CalculateGlobalWeights(aType: DexiWeightType);
    method AssureLocalWeights(aType: DexiWeightType);
    method AssureGlobalWeights(aType: DexiWeightType);
  public
    constructor (aRoot: DexiAttribute);
    method IndexOf(aAtt: DexiAttribute): Integer;
    method InpIndices(aAtt: DexiAttribute): IntArray;
    method Weights(aType: DexiWeightType; aLocal: Boolean): FltArray;
    method LocalWeights(aType: DexiWeightType): FltArray;
    method GlobalWeights(aType: DexiWeightType): FltArray;
    method Weight(aAtt: DexiAttribute; aType: DexiWeightType; aLocal: Boolean): Float;
    method LocalWeight(aAtt: DexiAttribute; aType: DexiWeightType): Float;
    method GlobalWeight(aAtt: DexiAttribute; aType: DexiWeightType): Float;
    property Attributes: DexiAttributeList read fAttributes;
  end;

implementation

{$IFDEF JAVA}
  {$HIDE W0}
{$ENDIF}

{$REGION DexiWeightTree}

constructor DexiWeightTree(aRoot: DexiAttribute);
require
  aRoot <> nil;
begin
  inherited constructor;
  fRoot := aRoot;
  fAttributes := fRoot.CollectInputs(true);
  for each lAtt in fAttributes do
    if (lAtt:Funct <> nil) and (lAtt.Funct is DexiTabularFunction) then
      DexiTabularFunction(lAtt.Funct).CalcActualWeights(true);
  fLocalWeights := new Dictionary<DexiWeightType, FltArray>;
  fGlobalWeights := new Dictionary<DexiWeightType, FltArray>;
end;

method DexiWeightTree.IndexOf(aAtt: DexiAttribute): Integer;
begin
  result := fAttributes.IndexOf(aAtt);
end;

method DexiWeightTree.InpIndices(aAtt: DexiAttribute): IntArray;
begin
  if (aAtt = nil) or (aAtt.InpCount = 0) then
    exit nil;
  result := Utils.NewIntArray(aAtt.InpCount, -1);
  for lIdx := 0 to aAtt.InpCount - 1 do
    result[lIdx] := IndexOf(aAtt.Inputs[lIdx]);
end;

method DexiWeightTree.CalculateLocalWeights(aType: DexiWeightType);
begin
  var lWeights := Utils.NewFltArray(fAttributes.Count, -1.0);
  for lIdx := 0 to fAttributes.Count - 1 do
    begin
      var lAtt := fAttributes[lIdx];
      if (lAtt:Funct = nil) or (lAtt.Funct is not DexiTabularFunction) then
        continue;
      var lFunct := lAtt.Funct as DexiTabularFunction;
      lFunct.CalcActualWeights(true);
      if not lFunct.CanUseWeights then
        continue;
      var lInpWeights := 
        case aType of
          DexiWeightType.Linear:    lFunct.ActualWeights;
          DexiWeightType.LinNorm:   lFunct.NormActualWeights;
          DexiWeightType.InfGain:   lFunct.InformationGain(true);
          DexiWeightType.GainRatio: lFunct.GainRatio(true);
          DexiWeightType.GiniGain:  lFunct.GiniGain(true);
          DexiWeightType.ChiSquare: lFunct.ChiSquare(true);
        end;
      if length(lInpWeights) <> lAtt.InpCount then
        continue;
      Values.NormSum(var lInpWeights, 1.0);
      var lInpIdxs := InpIndices(lAtt);
      for i := low(lInpIdxs) to high(lInpIdxs) do
        lWeights[lInpIdxs[i]] := lInpWeights[i];
    end;
  fLocalWeights.Add(aType, lWeights);
end;

method DexiWeightTree.CalculateGlobalWeights(aType: DexiWeightType);
begin
  AssureLocalWeights(aType);
  var lLocalWeights := LocalWeights(aType);
  var lGlobalWeights := Utils.CopyFltArray(lLocalWeights);
  for lIdx := 0 to fAttributes.Count - 1 do
    begin
      var lAtt := fAttributes[lIdx];
      var lParent := lAtt.Parent;
      var lParIdx := IndexOf(lParent);
      var lW :=
        if (lParIdx < 0) or (lLocalWeights[lParIdx] < 0) then 1.0
        else lGlobalWeights[lParIdx];
      lGlobalWeights[lIdx] := lW * lLocalWeights[lIdx];
    end;
  fGlobalWeights.Add(aType, lGlobalWeights);
end;

method DexiWeightTree.AssureLocalWeights(aType: DexiWeightType);
begin
  if not fLocalWeights.ContainsKey(aType) then
    CalculateLocalWeights(aType);
end;

method DexiWeightTree.AssureGlobalWeights(aType: DexiWeightType);
begin
  if not fGlobalWeights.ContainsKey(aType) then
    CalculateGlobalWeights(aType);
end;

method DexiWeightTree.Weights(aType: DexiWeightType; aLocal: Boolean): FltArray;
begin
  if aLocal then
    begin
      AssureLocalWeights(aType);
      result := fLocalWeights[aType];
    end
  else
    begin
      AssureGlobalWeights(aType);
      result := fGlobalWeights[aType];
    end
end;

method DexiWeightTree.LocalWeights(aType: DexiWeightType): FltArray;
begin
  AssureLocalWeights(aType);
  result := fLocalWeights[aType];
end;

method DexiWeightTree.GlobalWeights(aType: DexiWeightType): FltArray;
begin
  AssureGlobalWeights(aType);
  result := fGlobalWeights[aType];
end;

method DexiWeightTree.Weight(aAtt: DexiAttribute; aType: DexiWeightType; aLocal: Boolean): Float;
begin
  var lWeights := Weights(aType, aLocal);
  var lIdx := IndexOf(aAtt);
  result := lWeights[lIdx];
end;

method DexiWeightTree.LocalWeight(aAtt: DexiAttribute; aType: DexiWeightType): Float;
begin
  var lWeights := LocalWeights(aType);
  var lIdx := IndexOf(aAtt);
  result := lWeights[lIdx];
end;

method DexiWeightTree.GlobalWeight(aAtt: DexiAttribute; aType: DexiWeightType): Float;
begin
  var lWeights := GlobalWeights(aType);
  var lIdx := IndexOf(aAtt);
  result := lWeights[lIdx];
end;

{$ENDREGION}

end.
