// DexiSampler.pas is part of
//
// DEXiLibrary, DEXi Decision Modeling Software Library
//
// Copyright (C) 2023-2025 Marko Bohanec
//
// DEXiLibrary is free software, distributed under terms of the GNU General Public License
// as published by the Free Software Foundation, either version 3 of the License,
// or (at your option) any later version.
//
// ----------
// DexiSampler.pas implements a data sampling class: given a list of input discrete
// (distributable) attributes, it generates data samples from this space.
// ----------

namespace DexiLibrary;

interface

 uses
  RemObjects.Elements.RTL,
  DexiUtils;

type
  EDexiSamplerError = public class(EDexiError);

type
  DexiSampler = public class
  protected
    fInputs: DexiAttributeList;
    fScaleSizes: IntArray;
    fVectors: Vectors;
    method GetSampleSize: Integer; virtual;
  public
    class const MaxSpaceSize = high(Integer) - 1;
    constructor (aInputs: DexiAttributeList);
    method Restart; virtual;
    method Sample: IntArray; virtual;
    method Next: Boolean; virtual;
    property SampleSize: Integer read GetSampleSize;
    property SpaceSize: Integer read fVectors.Count;
  end;

type
  DexiRandomSampler = public class (DexiSampler)
  protected
    fSampleSize: Integer;
    fSampleIndex: Integer;
    method GetSampleSize: Integer; override;
  public
    constructor (aInputs: DexiAttributeList; aSampleSize: Integer);
    method Restart; override;
    method Sample: IntArray; override;
    method Next: Boolean; override;
  end;

type
  DexiRandomDistinctSampler = public class (DexiRandomSampler)
  protected
    fSampledIndices: IntArray;
  public
    class method SampleIndices(aSpace, aSample: Integer): IntArray;
    constructor (aInputs: DexiAttributeList; aSampleSize: Integer);
    method Restart; override;
    method Sample: IntArray; override;
  end;

implementation

{$IFDEF JAVA}
  {$HIDE W0}
{$ENDIF}

{$REGION DexiSampler}

constructor DexiSampler(aInputs: DexiAttributeList);
begin
  inherited constructor;
  fInputs := aInputs;
  var lSpaceSize := DexiAttribute.SpaceSizeOf(fInputs);
  if lSpaceSize <= 0 then
    raise new EDexiSamplerError("Input attributes' scales are inappropriate for sampling");
  if lSpaceSize > MaxSpaceSize then
    raise new EDexiSamplerError($"Too large space size {lSpaceSize}; exceeds the maximum of {MaxSpaceSize}");
  var lLow := Utils.NewIntArray(fInputs.Count, 0);
  var lHigh := Utils.NewIntArray(fInputs.Count, 0);
  fScaleSizes := Utils.NewIntArray(fInputs.Count, -1);
  for i := 0 to fInputs.Count - 1 do
    begin
      var lScale := fInputs[i]:Scale;
      if DexiScale.ScaleIsDistributable(lScale) then
        begin
          fScaleSizes[i] := lScale.Count;
          lHigh[i] := lScale.Count - 1
        end
      else
        raise new EDexiSamplerError($"Scale of input {i} is not distributable");
    end;
  fVectors := new Vectors(lLow, lHigh);
  fVectors.First;
end;

method DexiSampler.GetSampleSize: Integer;
begin
  result := fVectors.Count;
end;

method DexiSampler.Restart;
begin
  fVectors.First;
end;

method DexiSampler.Sample: IntArray;
begin
  result := fVectors.Vector;
end;

method DexiSampler.Next: Boolean;
begin
  result := fVectors.Next;
end;

{$ENDREGION}

{$REGION DexiRandomSampler}

constructor DexiRandomSampler(aInputs: DexiAttributeList; aSampleSize: Integer);
begin
  inherited constructor (aInputs);
  fSampleSize := aSampleSize;
  fSampleIndex := 0;
end;

method DexiRandomSampler.GetSampleSize: Integer;
begin
  result := fSampleSize;
end;

method DexiRandomSampler.Restart;
begin
  fSampleIndex := 0;
end;

method DexiRandomSampler.Sample: IntArray;
begin
  var lRandom := Utils.NextIntRandom(0, fVectors.Count - 1);
  fVectors.Index := lRandom;
  result := fVectors.Vector;
  inc(fSampleIndex);
end;

method DexiRandomSampler.Next: Boolean;
begin
  result := fSampleIndex < fSampleSize;
end;

{$ENDREGION}

{$REGION DexiRandomDistinctSampler}

constructor DexiRandomDistinctSampler(aInputs: DexiAttributeList; aSampleSize: Integer);
begin
  inherited constructor (aInputs, aSampleSize);
  if fSampleSize > fVectors.Count then
    raise new EDexiSamplerError($"Sample size {fSampleSize} must be smaller than space size {fVectors.Count}");
  fSampledIndices := SampleIndices(SpaceSize, SampleSize);
  fSampleIndex := 0;
end;

/// <summary>
/// Samples aSample distinct indices from [0, aSpace - 1] using space-efficient Fisher–Yates.
/// </summary>
class method DexiRandomDistinctSampler.SampleIndices(aSpace, aSample: Integer): IntArray;
require
  aSpace >= 0;
  aSample >= 0;
  aSpace >= aSample;
begin
  result := Utils.NewIntArray(aSample, -1);
  var lMap := new Dictionary<Integer, Integer>;
  for i := 0 to aSample - 1 do
    begin
      var j := Utils.NextIntRandom(i, aSpace - 1);
      var valI := if lMap.ContainsKey(i) then lMap[i] else i;
      var valJ := if lMap.ContainsKey(j) then lMap[j] else j;
      lMap[i] := valJ;
      lMap[j] := valI;
    end;
  for i := 0 to aSample - 1 do
    result[i] := if lMap.ContainsKey(i) then lMap[i] else i;
end;

method DexiRandomDistinctSampler.Restart;
begin
  fSampleIndex := 0;
end;

method DexiRandomDistinctSampler.Sample: IntArray;
begin
  fVectors.Index := fSampledIndices[fSampleIndex];
  result := fVectors.Vector;
  inc(fSampleIndex);
end;

{$ENDREGION}

end.
