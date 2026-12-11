namespace DexiLibrary.Tests;

{$HIDE W28} // obsolete methods

interface

uses
  DEXiUtils,
  DEXiLibrary,
  RemObjects.Elements.RTL,
  RemObjects.Elements.EUnit;

type
  DexiDomlemTest = public class(DexiLibraryTest)
  protected
	public
    method TestDomlemTableStandard;
    method TestDomlemCar;
  end;

implementation

{$IFDEF JAVA}
  {$HIDE W0}
{$ENDIF}

method DexiDomlemTest.TestDomlemTableStandard;
begin
  var Model := LoadModel('Car.dxi');
  var lCar := Model.AttributeByName('CAR');
  var fTable := lCar.Funct as DexiTabularFunction;
  var lTable := new DomlemDecisionTable(fTable);
  var lAllArgs := Utils.RangeArray(lTable.Table.ArgCount, 0);

  // Ge
  for a := 0 to lTable.Table.ArgCount - 1 do
    for v1 := 0 to fTable.ArgValCount[a] - 2 do
      for v2 := v1 to fTable.ArgValCount[a] - 1 do
        if v1 = v2 then
          begin
            Assert.IsTrue(lTable.Ge(a, v1, v2));
            Assert.IsTrue(lTable.Ge(a, v2, v1));
          end
        else
          begin
            Assert.IsFalse(lTable.Ge(a, v1, v2));
            Assert.IsTrue(lTable.Ge(a, v2, v1));
          end;

  // Dominates
  for r1 := 0 to fTable.Count - 1 do
    for r2 := 0 to fTable.Count - 1 do
      begin
        var lDominates := lTable.Dominates(r1, r2, lAllArgs);
        var lComp := fTable.CompareRules(r1, r2);
        if lDominates then
          Assert.IsTrue((lComp = PrefCompare.Equal) or (lComp = PrefCompare.Greater))
        else
          Assert.IsTrue((lComp = PrefCompare.No) or (lComp = PrefCompare.Lower));
        for a := 0 to lTable.Table.ArgCount - 1 do
          begin
            lDominates := lTable.Dominates(r1, r2, [a]);
            lComp := fTable.CompareArgument(a, fTable.ArgVal[a, r1], fTable.ArgVal[a, r2]);
            if lDominates then
              Assert.IsTrue((lComp = PrefCompare.Equal) or (lComp = PrefCompare.Greater))
            else
              Assert.IsTrue((lComp = PrefCompare.No) or (lComp = PrefCompare.Lower));
          end;
      end;

  // DPlus
  var lAllRules := Utils.RangeArray(fTable.Count, 0);
  var lRules := lTable.DPlus(0, lAllArgs);
  Assert.IsTrue(Utils.IntArrayEq(lRules, lAllRules));
  for a := 0 to lTable.Table.ArgCount - 1 do
    begin
      lRules := lTable.DPlus(0, [a]);
      Assert.IsTrue(Utils.IntArrayEq(lRules, lAllRules));
    end;
  lRules := lTable.DPlus(fTable.Count - 1, lAllArgs);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [fTable.Count - 1]));
  lRules := lTable.DPlus(fTable.Count - 1, [0]);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [8, 9, 10, 11]));
  lRules := lTable.DPlus(fTable.Count - 1, [1]);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [3, 7, 11]));
  lRules := lTable.DPlus(5, lAllArgs);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [5, 6, 7, 9, 10, 11]));

  // DMinus
  lRules := lTable.DMinus(0, lAllArgs);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [0]));
  lRules := lTable.DMinus(0, [0]);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [0, 1, 2, 3]));
  lRules := lTable.DMinus(0, [1]);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [0, 4, 8]));
  lRules := lTable.DMinus(fTable.Count - 1, lAllArgs);
  Assert.IsTrue(Utils.IntArrayEq(lRules, lAllRules));
  lRules := lTable.DMinus(fTable.Count - 1, [0]);
  Assert.IsTrue(Utils.IntArrayEq(lRules, lAllRules));
  lRules := lTable.DMinus(fTable.Count - 1, [1]);
  Assert.IsTrue(Utils.IntArrayEq(lRules, lAllRules));
  lRules := lTable.DMinus(5, lAllArgs);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [0, 1, 4, 5]));

  // ClGeq
  lRules := lTable.ClGeq(0);
  Assert.IsTrue(Utils.IntArrayEq(lRules, lAllRules));
  lRules := lTable.ClGeq(1);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [5, 6, 7, 9, 10, 11]));
  lRules := lTable.ClGeq(2);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [6, 7, 9, 10, 11]));
  lRules := lTable.ClGeq(3);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [7, 10, 11]));
  lRules := lTable.ClGeq(4);
  Assert.IsTrue(Utils.IntArrayEq(lRules, []));

  // ClLeq
  lRules := lTable.ClLEq(0);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [0, 1, 2, 3, 4, 8]));
  lRules := lTable.ClLEq(1);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [0, 1, 2, 3, 4, 5, 8]));
  lRules := lTable.ClLEq(2);
  Assert.IsTrue(Utils.IntArrayEq(lRules, [0, 1, 2, 3, 4, 5, 6, 8, 9]));
  lRules := lTable.ClLEq(3);
  Assert.IsTrue(Utils.IntArrayEq(lRules, lAllRules));
  lRules := lTable.ClLEq(4);
  Assert.IsTrue(Utils.IntArrayEq(lRules, lAllRules));

  // PositiveRegion
  lRules := lTable.PositiveRegion(lAllArgs);
  Assert.IsTrue(Utils.IsSubset(lRules, lAllRules) and Utils.IsSubset(lAllRules, lRules));
end;

method DexiDomlemTest.TestDomlemCar;

const
rCar = "if PRICE ≥ medium and TECH.CHAR. ≥ acc then CAR ≥ acc
if PRICE ≥ medium and TECH.CHAR. ≥ good then CAR ≥ good
if PRICE ≥ low and TECH.CHAR. ≥ acc then CAR ≥ good
if PRICE ≥ medium and TECH.CHAR. ≥ exc then CAR ≥ exc
if PRICE ≥ low and TECH.CHAR. ≥ good then CAR ≥ exc
if PRICE ≤ high then CAR ≤ unacc
if TECH.CHAR. ≤ bad then CAR ≤ unacc
if PRICE ≤ high then CAR ≤ acc
if TECH.CHAR. ≤ bad then CAR ≤ acc
if PRICE ≤ medium and TECH.CHAR. ≤ acc then CAR ≤ acc
if PRICE ≤ high then CAR ≤ good
if TECH.CHAR. ≤ bad then CAR ≤ good
if TECH.CHAR. ≤ acc then CAR ≤ good
if PRICE ≤ medium and TECH.CHAR. ≤ good then CAR ≤ good
";
rPrice = "if BUY.PRICE ≥ medium and MAINT.PRICE ≥ medium then PRICE ≥ medium
if BUY.PRICE ≥ medium and MAINT.PRICE ≥ low then PRICE ≥ low
if BUY.PRICE ≥ low and MAINT.PRICE ≥ medium then PRICE ≥ low
if BUY.PRICE ≤ high then PRICE ≤ high
if MAINT.PRICE ≤ high then PRICE ≤ high
if BUY.PRICE ≤ high then PRICE ≤ medium
if MAINT.PRICE ≤ high then PRICE ≤ medium
if BUY.PRICE ≤ medium and MAINT.PRICE ≤ medium then PRICE ≤ medium
";

rTechChar = "if COMFORT ≥ medium and SAFETY ≥ medium then TECH.CHAR. ≥ acc
if COMFORT ≥ medium and SAFETY ≥ high then TECH.CHAR. ≥ good
if COMFORT ≥ high and SAFETY ≥ medium then TECH.CHAR. ≥ good
if COMFORT ≥ high and SAFETY ≥ high then TECH.CHAR. ≥ exc
if COMFORT ≤ small then TECH.CHAR. ≤ bad
if SAFETY ≤ small then TECH.CHAR. ≤ bad
if COMFORT ≤ small then TECH.CHAR. ≤ acc
if SAFETY ≤ small then TECH.CHAR. ≤ acc
if COMFORT ≤ medium and SAFETY ≤ medium then TECH.CHAR. ≤ acc
if COMFORT ≤ small then TECH.CHAR. ≤ good
if COMFORT ≤ medium then TECH.CHAR. ≤ good
if SAFETY ≤ small then TECH.CHAR. ≤ good
if SAFETY ≤ medium then TECH.CHAR. ≤ good
";

rComfort = "if #PERS ≥ 3-4 and #DOORS ≥ 3 and LUGGAGE ≥ medium then COMFORT ≥ medium
if #PERS ≥ 3-4 and #DOORS ≥ 4 and LUGGAGE ≥ big then COMFORT ≥ high
if #PERS ≥ more and #DOORS ≥ 3 and LUGGAGE ≥ big then COMFORT ≥ high
if #PERS ≥ more and #DOORS ≥ 4 and LUGGAGE ≥ medium then COMFORT ≥ high
if #PERS ≤ to_2 then COMFORT ≤ small
if LUGGAGE ≤ small then COMFORT ≤ small
if #DOORS ≤ 2 then COMFORT ≤ small
if #PERS ≤ to_2 then COMFORT ≤ medium
if LUGGAGE ≤ small then COMFORT ≤ medium
if #DOORS ≤ 2 then COMFORT ≤ medium
if #PERS ≤ 3-4 and #DOORS ≤ 3 then COMFORT ≤ medium
if #PERS ≤ 3-4 and LUGGAGE ≤ medium then COMFORT ≤ medium
if #DOORS ≤ 3 and LUGGAGE ≤ medium then COMFORT ≤ medium
";

begin
  var Model := LoadModel('Car.dxi');
  var lCar := Model.AttributeByName('CAR');
  var fTable := lCar.Funct as DexiTabularFunction;
  var lTable := new DomlemDecisionTable(fTable);
  var lAllArgs := Utils.RangeArray(lTable.Table.ArgCount, 0);
  var rules := DomlemAlgorithm.InduceRules(lTable, lAllArgs);
  var text := lTable.RuleText(rules);
  Assert.AreEqual(text, rCar);

  var lPrice := Model.AttributeByName('PRICE');
  fTable := lPrice.Funct as DexiTabularFunction;
  lTable := new DomlemDecisionTable(fTable);
  lAllArgs := Utils.RangeArray(lTable.Table.ArgCount, 0);
  rules := DomlemAlgorithm.InduceRules(lTable, lAllArgs);
  text := lTable.RuleText(rules);
  Assert.AreEqual(text, rPrice);

  var lTechChar := Model.AttributeByName('TECH.CHAR.');
  fTable := lTechChar.Funct as DexiTabularFunction;
  lTable := new DomlemDecisionTable(fTable);
  lAllArgs := Utils.RangeArray(lTable.Table.ArgCount, 0);
  rules := DomlemAlgorithm.InduceRules(lTable, lAllArgs);
  text := lTable.RuleText(rules);
  Assert.AreEqual(text, rTechChar);

  var lComfort := Model.AttributeByName('COMFORT');
  fTable := lComfort.Funct as DexiTabularFunction;
  lTable := new DomlemDecisionTable(fTable);
  lAllArgs := Utils.RangeArray(lTable.Table.ArgCount, 0);
  rules := DomlemAlgorithm.InduceRules(lTable, lAllArgs);
  text := lTable.RuleText(rules);
  Assert.AreEqual(text, rComfort);
end;

end.
