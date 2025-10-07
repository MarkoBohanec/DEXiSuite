// DexiDecomposition.pas is part of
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
// DexiDecomposition.pas implements decision table decomposition.
// ----------

namespace DexiLibrary;

interface

 uses
  RemObjects.Elements.RTL,
  DexiUtils;

type
  DecompositionMatrix = public class
  private
    fFunct: DexiTabularFunction;
    fArg1: Integer;
    fArg2: Integer;
    fLen1: Integer;
    fLen2: Integer;
    fLenVal: Integer;
    fMatrix: array of array of DexiValueArray;
  protected
    method GetValues(aArgIdx1, aArgIdx2: Integer): DexiValueArray;
    method GetValues(aArgs: IntArray): DexiValueArray;
    method GetValue(aArgIdx1, aArgIdx2, aValIdx: Integer): DexiValue;
    method SetValue(aArgIdx1, aArgIdx2, aValIdx: Integer; aValue: DexiValue);
    method Decompose;
  public
    class const CompareMethod = DexiValueMethod.Set;
    class method CompareValues(aValues1, aValues2: DexiValueArray): Boolean;
    constructor (aFunct: DexiTabularFunction; aArg1, aArg2: Integer);
    method ReduceVector(aVec: IntArray): IntArray;
    property Attribute: DexiAttribute read fFunct.Attribute;
    property Funct: DexiTabularFunction read fFunct;
    property Arg1: Integer read fArg1;
    property Arg2: Integer read fArg2;
    property Len1: Integer read fLen1;
    property Len2: Integer read fLen2;
    property LenVal: Integer read fLenVal;
    property Values[aArgIdx1, aArgIdx2: Integer]: DexiValueArray read GetValues;
    property Values[aArgs: IntArray]: DexiValueArray read GetValues;
    property Value[aArgIdx1, aArgIdx2, aValIdx: Integer]: DexiValue read GetValue;
  end;

type
  DexMatrixDecomposer = public class
  private
    fMatrix: DecompositionMatrix;
    fDecomposition: List<List<IntArray>>;
  public
    constructor (aFunct: DexiTabularFunction; aArg1, aArg2: Integer);
    method Decompose;
    method ClassOf(aPair: IntArray): Integer;
    property Matrix: DecompositionMatrix read fMatrix;
    property Decomposition: List<List<IntArray>> read fDecomposition;
    property Count: Integer read fDecomposition.Count;
  end;

implementation

{$IFDEF JAVA}
  {$HIDE W0}
{$ENDIF}

{$REGION DecompositionMatrix}

class method DecompositionMatrix.CompareValues(aValues1, aValues2: DexiValueArray): Boolean;
begin
  result := false;
  if length(aValues1) <> length(aValues2) then
    exit;
  for i := low(aValues1) to high(aValues2) do
    begin
      var lVal1 := aValues1[i];
      var lVal2 := aValues2[i];
      if Utils.BothNil(lVal1, lVal2) then {ok}
      else if not Utils.BothNonNil(lVal1, lVal2) then exit
      else if lVal1.CompareWith(lVal2, CompareMethod) <> PrefCompare.Equal then exit;
    end;
  result := true;
end;

constructor DecompositionMatrix(aFunct: DexiTabularFunction; aArg1, aArg2: Integer);
require
  aFunct <> nil;
  aFunct.ArgCount > 2;
  aArg1 <> aArg2;
  0 <= aArg1 < aFunct.ArgCount;
  0 <= aArg2 < aFunct.ArgCount;
begin
  inherited constructor;
  fFunct := aFunct;
  fArg1 := aArg1;
  fArg2 := aArg2;
  fLen1 := fFunct.ArgValCount[fArg1];
  fLen2 := fFunct.ArgValCount[fArg2];
  fLenVal := fFunct.Count div fLen1 div fLen2;
  fMatrix := new (array of DexiValueArray)[fLen1];
  for i := low(fMatrix) to high (fMatrix) do
    begin
      var lArray := new DexiValueArray[fLen2];
      fMatrix[i] := lArray;
      for j := low(lArray) to high(lArray) do
        lArray[j] := new DexiValue[fLenVal];
    end;
  Decompose;
end;

method DecompositionMatrix.GetValues(aArgIdx1, aArgIdx2: Integer): DexiValueArray;
begin
  result := fMatrix[aArgIdx1][aArgIdx2];
end;

method DecompositionMatrix.GetValues(aArgs: IntArray): DexiValueArray;
require
  length(aArgs) = 2;
begin
  result := GetValues(aArgs[0], aArgs[1]);
end;

method DecompositionMatrix.GetValue(aArgIdx1, aArgIdx2, aValIdx: Integer): DexiValue;
begin
  result := Values[aArgIdx1, aArgIdx2][aValIdx];
end;

method DecompositionMatrix.SetValue(aArgIdx1, aArgIdx2, aValIdx: Integer; aValue: DexiValue);
begin
  fMatrix[aArgIdx1][aArgIdx2][aValIdx] := aValue;
end;

method DecompositionMatrix.ReduceVector(aVec: IntArray): IntArray;
require
  length(aVec) = fFunct.ArgCount;
begin
  result := Utils.NewIntArray(fFunct.ArgCount - 2);
  var o := 0;
  for i := low(aVec) to high(aVec) do
    if (i <> fArg1) and (i <> fArg2) then
      begin
        result[o] := aVec[i];
        inc(o);
      end;
end;

method DecompositionMatrix.Decompose;
begin
  var lRestArgs := fFunct.ArgCount - 2;
  var lLow := Utils.NewIntArray(lRestArgs, 0);
  var lAllHigh := Utils.NewIntArray(fFunct.ArgCount, 0);
  for i := low(lAllHigh) to high(lAllHigh) do
    lAllHigh[i] := fFunct.ArgValCount[i] - 1;
  var lHigh := ReduceVector(lAllHigh);
  var fVectors := new Vectors(lLow, lHigh);
  for r := 0 to fFunct.Count - 1 do
    begin
      var lAllArgs := fFunct.ArgValues[r];
      var lArgs := ReduceVector(lAllArgs);
      var lIndex := fVectors.IndexOf(lArgs);
      var lIdx1 := lAllArgs[fArg1];
      var lIdx2 := lAllArgs[fArg2];
      SetValue(lIdx1, lIdx2, lIndex, fFunct.RuleValue[r]);
    end;
end;

{$ENDREGION}

{$REGION DexMatrixDecomposer}

constructor DexMatrixDecomposer(aFunct: DexiTabularFunction; aArg1, aArg2: Integer);
begin
  inherited constructor;
  fMatrix := new DecompositionMatrix(aFunct, aArg1, aArg2);
  Decompose;
end;

method DexMatrixDecomposer.Decompose;
begin
  fDecomposition := new List<List<IntArray>>;
  var lIndices := new List<IntArray>() withCapacity(fMatrix.Len1 * fMatrix.Len2);
  for i := 0 to fMatrix.Len1 - 1 do
    for j := 0 to fMatrix.Len2 - 1 do
      lIndices.Add([i, j]);
  while lIndices.Count > 0 do
    begin
      var lToRemove := new List<Integer> withCapacity(lIndices.Count);
      var lNewClass := new List<IntArray>;
      lNewClass.Add(lIndices[0]);
      lToRemove.Add(0);
      for i := 1 to lIndices.Count - 1 do
        if DecompositionMatrix.CompareValues(fMatrix.Values[lIndices[0]], fMatrix.Values[lIndices[i]]) then
          begin
            lNewClass.Add(lIndices[i]);
            lToRemove.Add(i);
          end;
      fDecomposition.Add(lNewClass);
      for i := lToRemove.Count - 1 downto 0 do
        lIndices.RemoveAt(lToRemove[i]);
    end;
end;

method DexMatrixDecomposer.ClassOf(aPair: IntArray): Integer;
begin
  result := -1;
  for c := 0 to Count - 1 do
    begin
      var lPairs := Decomposition[c];
      for p := 0 to lPairs.Count - 1 do
        begin
          var lPair := lPairs[p];
          if Utils.IntArrayEq(aPair, lPair) then
            exit c;
        end;
    end;

end;

{$ENDREGION}

end.
