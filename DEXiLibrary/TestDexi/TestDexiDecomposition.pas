namespace DexiLibrary.Tests;

interface

{-$DEFINE STRESS}

uses
  DEXiUtils,
  DEXiLibrary,
  RemObjects.Elements.RTL,
  RemObjects.Elements.EUnit;

type
  DexiDecompositionTest = public class(DexiLibraryTest)
  private
  protected
    method CheckDecompositionMatrix(aFnc: DexiTabularFunction; aA1, aA2: Integer);
    method CheckDecomposer(aFnc: DexiTabularFunction; aA1, aA2: Integer; aClasses: List<Integer>);
  public
    method TestDecompositionOnCar;
    method TestDecompositionOnAgriFood;
  end;

implementation

{$IFDEF JAVA}
  {$HIDE W0}
{$ENDIF}

method DexiDecompositionTest.CheckDecompositionMatrix(aFnc: DexiTabularFunction; aA1, aA2: Integer);
begin
  var lMatrix := new DecompositionMatrix(aFnc, aA1, aA2);
  Assert.IsNotNil(lMatrix);
  Assert.AreEqual(lMatrix.Arg1, aA1);
  Assert.AreEqual(lMatrix.Arg2, aA2);
  Assert.AreEqual(lMatrix.Len1, aFnc.ArgValCount[aA1]);
  Assert.AreEqual(lMatrix.Len2, aFnc.ArgValCount[aA2]);
  Assert.AreEqual(lMatrix.LenVal, aFnc.Count div lMatrix.Len1 div lMatrix.Len2);
end;

method DexiDecompositionTest.CheckDecomposer(aFnc: DexiTabularFunction; aA1, aA2: Integer; aClasses: List<Integer>);
begin
  var lDecomposer := new DexMatrixDecomposer(aFnc, aA1, aA2);
  Assert.IsNotNil(lDecomposer);
  Assert.AreEqual(lDecomposer.Count, aClasses[0]);
  aClasses.RemoveAt(0);
end;

method DexiDecompositionTest.TestDecompositionOnCar;
begin
  var M := DexiLibraryTest.LoadModel('Car.dxi');
  Assert.IsNotNil(M);
  var lAtt := M.AttributeByName('COMFORT');
  Assert.IsNotNil(lAtt:Funct);
  var lFunct := lAtt.Funct as DexiTabularFunction;
  var lClasses := new List<Integer>([4, 4, 4]);
  for i := 0 to lAtt.InpCount - 2 do
    for j := i + 1 to lAtt.InpCount - 1 do
      begin
        CheckDecompositionMatrix(lFunct, i, j);
        CheckDecomposer(lFunct, i, j, lClasses);
      end;
end;

method DexiDecompositionTest.TestDecompositionOnAgriFood;
begin
  var M := DexiLibraryTest.LoadModel('AgriFoodChainIntegrated.dxi');
  Assert.IsNotNil(M);
  var lAtt := M.AttributeByName('EnvironmentalPillar');
  Assert.IsNotNil(lAtt:Funct);
  var lFunct := lAtt.Funct as DexiTabularFunction;
  var lClasses := new List<Integer>([5, 5, 5, 5, 5, 5, 5, 5, 5, 5]);
  for i := 0 to lAtt.InpCount - 2 do
    for j := i + 1 to lAtt.InpCount - 1 do
      begin
        CheckDecompositionMatrix(lFunct, i, j);
        CheckDecomposer(lFunct, i, j, lClasses);
      end;
end;

end.
