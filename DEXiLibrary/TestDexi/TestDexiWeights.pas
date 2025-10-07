namespace DexiLibrary.Tests;

interface

uses
  DEXiUtils,
  DEXiLibrary,
  RemObjects.Elements.RTL,
  RemObjects.Elements.EUnit;

{$HIDE W28} // obsolete methods

type
  DexiWeightsTest = public class(DexiLibraryTest)
  private
  protected
  public
    method TestWeightsCar;
  end;

implementation

method DexiWeightsTest.TestWeightsCar;
// correct array values copied from a previous implementation in reports
begin
  var Model := LoadModel('Car.dxi');
  var lWeights := new DexiWeightTree(Model.Root);

  var lWei := lWeights.LocalWeights(DexiWeightType.Linear);
  Assert.IsTrue(Utils.FltArrayEq(lWei,
    [-1,-1,0.6,0.5,0.5,0.4,0.5,0.390995,0.218009,0.390995,0.5], 0.0001));

  lWei := lWeights.GlobalWeights(DexiWeightType.Linear);
  Assert.IsTrue(Utils.FltArrayEq(lWei,
    [-1,-1,0.6,0.3,0.3,0.4,0.2,0.078199,0.043602,0.078199,0.2], 0.0001));

  lWei := lWeights.LocalWeights(DexiWeightType.LinNorm);
  Assert.IsTrue(Utils.FltArrayEq(lWei,
    [-1,-1,0.5,0.5,0.5,0.5,0.5,0.352564,0.294872,0.352564,0.5], 0.0001));

  lWei := lWeights.GlobalWeights(DexiWeightType.LinNorm);
  Assert.IsTrue(Utils.FltArrayEq(lWei,
    [-1,-1,0.5,0.25,0.25,0.5,0.25,0.088141,0.073717,0.088141,0.25], 0.0001));

  lWei := lWeights.LocalWeights(DexiWeightType.InfGain);
  Assert.IsTrue(Utils.FltArrayEq(lWei,
    [-1,-1,0.443085,0.5,0.5,0.556915,0.5,0.366354,0.267292,0.366354,0.5], 0.0001));

  lWei := lWeights.GlobalWeights(DexiWeightType.InfGain);
  Assert.IsTrue(Utils.FltArrayEq(lWei,
    [-1,-1,0.443085,0.221542,0.221542,0.556914,0.278457,0.102013,0.074429,0.102013,0.278457], 0.0001));

  lWei := lWeights.LocalWeights(DexiWeightType.GainRatio);
  Assert.IsTrue(Utils.FltArrayEq(lWei,
    [-1,-1,0.500984,0.5,0.5,0.499016,0.5,0.387868,0.2242636,0.387868,0.5], 0.0001));

  lWei := lWeights.GlobalWeights(DexiWeightType.GainRatio);
  Assert.IsTrue(Utils.FltArrayEq(lWei,
    [-1,-1,0.50098431,0.250492,0.250492,0.499016,0.249508,0.096776,0.055955,0.096776,0.249508], 0.0001));

  lWei := lWeights.LocalWeights(DexiWeightType.GiniGain);
  Assert.IsTrue(Utils.FltArrayEq(lWei,
    [-1,-1,0.482759,0.5,0.5,0.517241,0.5,0.371585,0.256831,0.371585,0.5], 0.0001));

  lWei := lWeights.GlobalWeights(DexiWeightType.GiniGain);
  Assert.IsTrue(Utils.FltArrayEq(lWei,
    [-1,-1,0.482759,0.241379,0.241379,0.517241,0.258621,0.096099,0.066422,0.096099,0.258621], 0.0001));

  lWei := lWeights.LocalWeights(DexiWeightType.ChiSquare);
  Assert.IsTrue(Utils.FltArrayEq(lWei,
    [-1,-1,0.428571,0.5,0.5,0.571429,0.5,0.369195,0.261610,0.369195,0.5], 0.0001));
  lWei := lWeights.GlobalWeights(DexiWeightType.ChiSquare);
  Assert.IsTrue(Utils.FltArrayEq(lWei,
    [-1,-1,0.428571,0.214286,0.214286,0.571429,0.285714,0.105484,0.074746,0.105484,0.2857143], 0.0001));
end;

end.
