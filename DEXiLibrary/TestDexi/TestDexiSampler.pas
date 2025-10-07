namespace DexiLibrary.Tests;

interface

{-$DEFINE STRESS}

uses
  DEXiUtils,
  DEXiLibrary,
  RemObjects.Elements.RTL,
  RemObjects.Elements.EUnit;

type
  DexiSamplerTest = public class(DexiLibraryTest)
  private
  protected
  public
    method TestSamplerSynthetic;
    method TestSamplerOnCar;
    {$IFDEF STRESS}
    method TestSamplerStress;
    {$ENDIF}
    method TestRandomSamplerSynthetic;
    method TestSampleIndices;
    method TestRandomDistinctSamplerSynthetic;
    method TestRandomDistinctSamplerOnCar;
  end;

implementation

{$IFDEF JAVA}
  {$HIDE W0}
{$ENDIF}

method DexiSamplerTest.TestSamplerSynthetic;
begin
  var A := new DexiAttribute('A');
  var B := new DexiAttribute('B');
  A.Scale := new DexiDiscreteScale(['0', '1', '2']);
  B.Scale := new DexiDiscreteScale(['0', '1']);
  var lSampler := new DexiSampler(new DexiAttributeList([A, B]));
  Assert.AreEqual(lSampler.SampleSize, 2*3);
  var i := 0;
  var lExpected := new List<String>(["0;0", "0;1", "1;0", "1;1", "2;0", "2;1"]);
  repeat
    Assert.AreEqual(Utils.IntArrayToStr(lSampler.Sample), lExpected[i]);
    inc(i);
  until not lSampler.Next;
end;

method DexiSamplerTest.TestSamplerOnCar;
begin
  var M := DexiLibraryTest.LoadModel('Car.dxi');
  Assert.IsNotNil(M);
  var R := M.Root;
  var lInputs := R.CollectBasicForExpansion;
  var lSampler := new DexiSampler(lInputs);
  Assert.AreEqual(lSampler.SampleSize, 972);
  var i := 0;
  repeat
    inc(i);
  until not lSampler.Next;
  Assert.AreEqual(i, 972);
end;

{$IFDEF STRESS}
method DexiSamplerTest.TestSamplerStress;
begin
  var A := new DexiAttribute('A');
  A.Scale := new DexiDiscreteScale(['0', '1', '2', '3']);
  var lInputs := new DexiAttributeList;
  repeat
    lInputs.Add(A);
    try
      var lSampler := new DexiSampler(lInputs);
      writeLn($"Stress test for {lInputs.Count} attributes, size {lSampler.SampleSize}");
      var i := 0;
      repeat
        inc(i);
      until not lSampler.Next;
      Assert.AreEqual(i, lSampler.SampleSize);
    except on E: Exception do
      begin
        writeLn(E.Message);
        readLn;
        exit;
      end;
    end;
  until false;
end;
{$ENDIF}

method DexiSamplerTest.TestRandomSamplerSynthetic;
begin
  const SAMPLES = 100;
  var A := new DexiAttribute('A');
  var B := new DexiAttribute('B');
  A.Scale := new DexiDiscreteScale(['0', '1', '2']);
  B.Scale := new DexiDiscreteScale(['0', '1']);
  var lSampler := new DexiRandomSampler(new DexiAttributeList([A, B]), SAMPLES);
  Assert.AreEqual(lSampler.SampleSize, SAMPLES);
  var lExpected := new List<String>(["0;0", "0;1", "1;0", "1;1", "2;0", "2;1"]);
  var lCount := Utils.NewIntArray(lExpected.Count, 0);
  var i := 0;
  repeat
    var lSample := Utils.IntArrayToStr(lSampler.Sample);
    var lIndex := lExpected.IndexOf(lSample);
//    writeLn($"{i}: {lSample} {lIndex}");
    Assert.IsTrue(0 <= lIndex <= lExpected.Count - 1);
    inc(lCount[lIndex]);
    inc(i);
  until not lSampler.Next;
  Assert.AreEqual(i, SAMPLES);
//  writeLn(Utils.IntArrayToStr(lCount));
  for j := low(lCount) to high(lCount) do
    Assert.IsTrue(lCount[j] > 0);
end;

method DexiSamplerTest.TestSampleIndices;
begin
  const SPACE = 50;
  for SAMPLE := 0 to SPACE do
    begin
      var lIndices := DexiRandomDistinctSampler.SampleIndices(SPACE, SAMPLE);
      Assert.IsNotNil(lIndices);
      Assert.AreEqual(length(lIndices), SAMPLE);
      for i := low(lIndices) to high(lIndices) do
        begin
          // checking range
          Assert.IsTrue(0 <= lIndices[i] < SPACE);
          // checking distinct
          var lValue := lIndices[i];
          lIndices[i] := -1;
          Assert.IsFalse(Utils.IntArrayContains(lIndices, lValue));
        end;
    end;
end;

method DexiSamplerTest.TestRandomDistinctSamplerSynthetic;
begin
  const SAMPLES = 5;
  var A := new DexiAttribute('A');
  var B := new DexiAttribute('B');
  A.Scale := new DexiDiscreteScale(['0', '1', '2']);
  B.Scale := new DexiDiscreteScale(['0', '1']);
  var lSampler := new DexiRandomDistinctSampler(new DexiAttributeList([A, B]), SAMPLES);
  Assert.AreEqual(lSampler.SampleSize, SAMPLES);
  var lExpected := new List<String>(["0;0", "0;1", "1;0", "1;1", "2;0", "2;1"]);
  var i := 0;
  repeat
    var lSample := Utils.IntArrayToStr(lSampler.Sample);
    Assert.IsTrue(lExpected.Contains(lSample));
    lExpected.Remove(lSample);
    inc(i);
  until not lSampler.Next;
  Assert.AreEqual(i, SAMPLES);
end;

method DexiSamplerTest.TestRandomDistinctSamplerOnCar;
begin
  var M := DexiLibraryTest.LoadModel('Car.dxi');
  Assert.IsNotNil(M);
  var R := M.Root;
  var lInputs := R.CollectBasicForExpansion;
  var SAMPLE := 972 div 2;
  var lSampler := new DexiRandomDistinctSampler(lInputs, SAMPLE);
  Assert.AreEqual(lSampler.SpaceSize, 972);
  Assert.AreEqual(lSampler.SampleSize, SAMPLE);
  var lResults := new List<String>;
  repeat
    var lSample := Utils.IntArrayToStr(lSampler.Sample);
    Assert.IsFalse(lResults.Contains(lSample));
    lResults.Add(lSample);
    Assert.IsTrue(lResults.Contains(lSample));
  until not lSampler.Next;
  Assert.AreEqual(lResults.Count, SAMPLE);
end;

end.
